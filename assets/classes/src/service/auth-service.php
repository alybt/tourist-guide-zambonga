<?php

namespace App\Service;

use App\DTO\GoogleLoginRequest;
use App\Repository\UserLoginRepository;

class AuthService{
    public function __construct(private UserLoginRepository $userRepo) {}

    public function loginWithGoogle(GoogleLoginRequest $request): array{
        // Step 1: Verify Google token
        $payload = $this->verifyGoogleToken($request->idToken);

        if (!$payload || !$payload->email_verified) {
            throw new \Exception('Invalid or unverified Google token');
        }

        $googleId = $payload->sub;
        $email    = $payload->email;
        $name     = $payload->name ?? explode('@', $email)[0];

        // Step 2: Check if user exists
        $user = $this->userRepo->findByGoogleId($googleId);

        if (!$user) {
            // Optional: Auto-create Person record first (simplified)
            $personId = $this->createMinimalPerson();

            // Create user
            $userId = $this->userRepo->createUserFromGoogle(
                new GoogleLoginRequest($googleId, $name, $email, $payload->picture ?? null),
                $personId
            );

            $user = $this->userRepo->findByGoogleId($googleId);
        }

        // Update last login
        $this->userRepo->updateLastLogin($user['user_ID']);

        return $user; // contains user + account + role info
    }

    private function verifyGoogleToken(string $idToken): ?object {
        $response = file_get_contents("https://oauth2.googleapis.com/tokeninfo?id_token=$idToken");
        return json_decode($response) ?: null;
    }

    private function createMinimalPerson(): int {
        global $pdo; // Or inject a PersonRepository
        $stmt = $pdo->prepare("INSERT INTO Person () VALUES ()");
        $stmt->execute();
        return $pdo->lastInsertId();
    }

    public function updateLastLogin(int $userId): void {
        $stmt = $this->pdo->prepare("UPDATE User_Login SET last_login = NOW() WHERE user_ID = ?");
        $stmt->execute([$userId]);
    }
    
}