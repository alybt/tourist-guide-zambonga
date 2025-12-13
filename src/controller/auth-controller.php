<?php
// src/controller/AuthController.php

namespace App\Controller;

use App\DTO\LoginRequestDTO;
use App\Service\AuthService;

class AuthController {
    private AuthService $authService;

    public function __construct(AuthService $authService) {
        $this->authService = $authService;
    }

    public function login(): void {
        header('Content-Type: application/json');

        // Only accept POST requests
        if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
            http_response_code(405);
            echo json_encode([
                'success' => false,
                'message' => 'Method not allowed'
            ]);
            return;
        }

        try {
            $input = $this->getInput();

            $loginRequest = new LoginRequestDTO($input);

            $result = $this->authService->login($loginRequest);

            if (!$result['success']) {
                http_response_code(401);
            }

            echo json_encode($result);

        } catch (\Exception $e) {
            error_log("Login error: " . $e->getMessage());
            http_response_code(500);
            echo json_encode([
                'success' => false,
                'message' => 'An error occurred during login. Please try again.'
            ]);
        }
    }

    public function logout(): void {
        header('Content-Type: application/json');

        try {
            $result = $this->authService->logout();

            echo json_encode([
                'success' => $result,
                'message' => $result ? 'Logged out successfully' : 'Logout failed'
            ]);

        } catch (\Exception $e) {
            error_log("Logout error: " . $e->getMessage());
            http_response_code(500);
            echo json_encode([
                'success' => false,
                'message' => 'An error occurred during logout'
            ]);
        }
    }

    public function getCurrentUser(): void {
        header('Content-Type: application/json');

        try {
            if (!$this->authService->isLoggedIn()) {
                http_response_code(401);
                echo json_encode([
                    'success' => false,
                    'message' => 'Not authenticated'
                ]);
                return;
            }

            $user = $this->authService->getCurrentUser();

            echo json_encode([
                'success' => true,
                'user' => $user
            ]);

        } catch (\Exception $e) {
            error_log("Get current user error: " . $e->getMessage());
            http_response_code(500);
            echo json_encode([
                'success' => false,
                'message' => 'An error occurred'
            ]);
        }
    }


    public function checkAuth(): void {
        header('Content-Type: application/json');

        echo json_encode([
            'success' => true,
            'isAuthenticated' => $this->authService->isLoggedIn()
        ]);
    }

    
    public function verifyToken(): void {
        header('Content-Type: application/json');

        try {
            $input = $this->getInput();
            $token = $input['token'] ?? null;

            if (!$token) {
                http_response_code(400);
                echo json_encode([
                    'success' => false,
                    'message' => 'Token is required'
                ]);
                return;
            }

            $userData = $this->authService->verifyToken($token);

            if ($userData) {
                echo json_encode([
                    'success' => true,
                    'valid' => true,
                    'user' => $userData
                ]);
            } else {
                http_response_code(401);
                echo json_encode([
                    'success' => false,
                    'valid' => false,
                    'message' => 'Invalid or expired token'
                ]);
            }

        } catch (\Exception $e) {
            error_log("Token verification error: " . $e->getMessage());
            http_response_code(500);
            echo json_encode([
                'success' => false,
                'message' => 'An error occurred during token verification'
            ]);
        }
    }

    
    private function getInput(): array {
        $contentType = $_SERVER['CONTENT_TYPE'] ?? '';

        // Handle JSON input
        if (strpos($contentType, 'application/json') !== false) {
            $input = json_decode(file_get_contents('php://input'), true);
            return $input ?? [];
        }

        // Handle form data
        return $_POST;
    }
}