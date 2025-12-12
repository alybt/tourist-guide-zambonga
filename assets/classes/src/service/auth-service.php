<?php

namespace App\Service;

use App\DTO\GoogleLoginRequest;
use App\Repository\UserLoginRepository;

class AuthService {
    public function __construct(private UserLoginRepository $repo) {}

    public function loginWithGoogle(string $idToken): array {
        $payload = $this->verifyGoogleToken($idToken);

        if (!$payload || $payload->aud !== $_ENV['GOOGLE_CLIENT_ID'] || !$payload->email_verified) {
            throw new \Exception('Invalid Google token');
        }

        $dto = GoogleLoginRequest::fromPayload($payload);

        $user = $this->repo->findByGoogleId($dto->googleId);

        if (!$user) {
            $this->repo->createFromGoogle($dto);
            $user = $this->repo->findByGoogleId($dto->googleId);
        }

        $this->repo->updateLastLogin($user['user_ID']);

        return $user;
    }

    private function verifyGoogleToken(string $idToken): object|false {
        $url = "https://oauth2.googleapis.com/tokeninfo?id_token=" . urlencode($idToken);
        $response = file_get_contents($url);
        return $response ? json_decode($response) : false;
    }
    
}