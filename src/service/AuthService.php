<?php
// src/service/AuthService.php

namespace App\Service;

use App\DTO\LoginRequestDTO;
use App\DTO\UserDTO;
use App\Repository\UserRepository;
use Firebase\JWT\JWT;
use Firebase\JWT\Key;

class AuthService {
    private UserRepository $userRepository;
    private string $jwtSecret;
    private string $jwtAlgorithm = 'HS256';

    public function __construct(UserRepository $userRepository) {
        $this->userRepository = $userRepository;
        $this->jwtSecret = $_ENV['JWT_SECRET'] ?? 'your-secret-key-change-this';
    }

    public function login(LoginRequestDTO $loginRequest): array {
        $errors = $loginRequest->validate();
        if (!empty($errors)) {
            return [
                'success' => false,
                'message' => 'Validation failed',
                'errors' => $errors
            ];
        }

        $user = $this->userRepository->findByUsername($loginRequest->username);
        
        if (!$user) {
            return [
                'success' => false,
                'message' => 'Invalid username or password'
            ];
        }

        if ($this->userRepository->isAccountLocked($user)) {
            $minutesRemaining = $this->userRepository->getLockTimeRemaining($user);
            return [
                'success' => false,
                'message' => "Account is locked due to multiple failed login attempts. Please try again in {$minutesRemaining} minutes."
            ];
        }

        if ($user['account_status'] !== 'Active') {
            return [
                'success' => false,
                'message' => "Your account is currently {$user['account_status']}. Please contact support."
            ];
        }

        if (!$this->verifyPassword($loginRequest->password, $user['user_password'], $user['password_salt'])) {
            $failedAttempts = ($user['failed_login_attempts'] ?? 0) + 1;
            $this->userRepository->updateFailedLoginAttempts($user['user_ID'], $failedAttempts);

            $remainingAttempts = 5 - $failedAttempts;
            if ($remainingAttempts > 0) {
                return [
                    'success' => false,
                    'message' => "Invalid username or password. {$remainingAttempts} attempts remaining."
                ];
            } else {
                return [
                    'success' => false,
                    'message' => 'Account has been locked due to multiple failed login attempts. Please try again in 30 minutes.'
                ];
            }
        }

        $this->userRepository->resetFailedLoginAttempts($user['user_ID']);

        $this->userRepository->updateLoginTracking($user['user_ID'], $user['account_ID']);

        $this->logLoginActivity($user);

        $userDTO = UserDTO::fromArray($user);

        $token = $this->generateJWT($userDTO, $loginRequest->rememberMe);
        $userDTO->token = $token;

        $this->createSession($userDTO, $loginRequest->rememberMe);

        return [
            'success' => true,
            'message' => 'Login successful',
            'user' => $userDTO->toArray(),
            'token' => $token
        ];
    }

    private function verifyPassword(string $inputPassword, string $storedPassword, ?string $salt): bool {
        if (!empty($salt)) {
            $hashedInput = hash('sha256', $inputPassword . $salt);
            return hash_equals($storedPassword, $hashedInput);
        }

        if (password_verify($inputPassword, $storedPassword)) {
            return true;
        }

        return hash_equals($storedPassword, $inputPassword);
    }

    private function generateJWT(UserDTO $user, bool $rememberMe = false): string {
        $issuedAt = time();
        $expire = $rememberMe ? $issuedAt + (30 * 24 * 60 * 60) : $issuedAt + (24 * 60 * 60); // 30 days or 24 hours

        $payload = [
            'iat' => $issuedAt,
            'exp' => $expire,
            'data' => [
                'userId' => $user->userId,
                'accountId' => $user->accountId,
                'username' => $user->username,
                'email' => $user->email,
                'roleId' => $user->roleId,
                'roleName' => $user->roleName
            ]
        ];

        return JWT::encode($payload, $this->jwtSecret, $this->jwtAlgorithm);
    }

    public function verifyToken(string $token): ?array {
        try {
            $decoded = JWT::decode($token, new Key($this->jwtSecret, $this->jwtAlgorithm));
            return (array)$decoded->data;
        } catch (\Exception $e) {
            error_log("JWT verification failed: " . $e->getMessage());
            return null;
        }
    }

    private function createSession(UserDTO $user, bool $rememberMe): void {
        if (session_status() === PHP_SESSION_NONE) {
            session_start();
        }

        $_SESSION['user_id'] = $user->userId;
        $_SESSION['account_id'] = $user->accountId;
        $_SESSION['username'] = $user->username;
        $_SESSION['email'] = $user->email;
        $_SESSION['role_id'] = $user->roleId;
        $_SESSION['role_name'] = $user->roleName;
        $_SESSION['full_name'] = $user->getFullName();
        $_SESSION['profile_pic'] = $user->profilePic;
        $_SESSION['account_status'] = $user->accountStatus;
        $_SESSION['logged_in'] = true;
        $_SESSION['login_time'] = time();

        if ($rememberMe) {
            $cookieToken = bin2hex(random_bytes(32));
            setcookie('remember_token', $cookieToken, time() + (30 * 24 * 60 * 60), '/', '', true, true);
        }
    }

    private function logLoginActivity(array $user): void {
        $actionId = $this->userRepository->getActionIdByName('login');
        
        if ($actionId) {
            $ipAddress = $_SERVER['REMOTE_ADDR'] ?? null;
            $userAgent = $_SERVER['HTTP_USER_AGENT'] ?? null;
            
            $this->userRepository->logActivity(
                $user['account_ID'],
                $actionId,
                "User {$user['user_username']} logged in",
                $ipAddress,
                $userAgent
            );
        }
    }

    public function logout(): bool {
        if (session_status() === PHP_SESSION_NONE) {
            session_start();
        }

        if (isset($_SESSION['account_id'])) {
            $actionId = $this->userRepository->getActionIdByName('logout');
            if ($actionId) {
                $this->userRepository->logActivity(
                    $_SESSION['account_id'],
                    $actionId,
                    "User logged out",
                    $_SERVER['REMOTE_ADDR'] ?? null,
                    $_SERVER['HTTP_USER_AGENT'] ?? null
                );
            }
        }

        $_SESSION = [];
        
        if (isset($_COOKIE[session_name()])) {
            setcookie(session_name(), '', time() - 3600, '/');
        }
        
        if (isset($_COOKIE['remember_token'])) {
            setcookie('remember_token', '', time() - 3600, '/', '', true, true);
        }

        session_destroy();

        return true;
    }

    public function isLoggedIn(): bool {
        if (session_status() === PHP_SESSION_NONE) {
            session_start();
        }

        return isset($_SESSION['logged_in']) && $_SESSION['logged_in'] === true;
    }

    public function getCurrentUser(): ?array {
        if (!$this->isLoggedIn()) {
            return null;
        }

        return [
            'userId' => $_SESSION['user_id'] ?? null,
            'accountId' => $_SESSION['account_id'] ?? null,
            'username' => $_SESSION['username'] ?? null,
            'email' => $_SESSION['email'] ?? null,
            'roleId' => $_SESSION['role_id'] ?? null,
            'roleName' => $_SESSION['role_name'] ?? null,
            'fullName' => $_SESSION['full_name'] ?? null,
            'profilePic' => $_SESSION['profile_pic'] ?? null,
            'accountStatus' => $_SESSION['account_status'] ?? null
        ];
    }

    public function requireAuth(string $redirectUrl = '/pages/public-pages/login.php'): void {
        if (!$this->isLoggedIn()) {
            header("Location: $redirectUrl");
            exit;
        }
    }

    public function requireRole(string $roleName, string $redirectUrl = '/'): void {
        $this->requireAuth();
        
        if ($_SESSION['role_name'] !== $roleName) {
            header("Location: $redirectUrl");
            exit;
        }
    }
}