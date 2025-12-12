<?php

namespace App\Controller;

use App\Service\AuthService;

class AuthController {
    public function __construct(private AuthService $authService) {}

    public function googleCallback(): void {
        header('Content-Type: application/json');

        $credential = $_POST['credential'] ?? '';

        if (!$credential) {
            echo json_encode(['success' => false, 'message' => 'No credential']);
            exit;
        }

        try {
            $user = $this->authService->loginWithGoogle($credential);
            
            // Store user temporarily for 2FA
            session_start();
            $_SESSION['user_pending'] = [
                'id' => $user['user_ID'],
                'name' => $user['user_name'],
                'email' => $user['user_email'],
                'picture' => $user['account_profilepic']
            ];

            echo json_encode([
                'requires_2fa' => true,
                'email' => $user['user_email']
            ]);

        } catch (\Exception $e) {
            http_response_code(401);
            echo json_encode(['success' => false, 'message' => $e->getMessage()]);
        }
    }

}