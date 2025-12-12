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

            session_start();
            $_SESSION['user'] = [
                'id'         => $user['user_ID'],
                'name'       => $user['user_name'],
                'email'      => $user['user_email'],
                'role'       => $user['role_name'],
                'picture'    => $user['account_profilepic'],
                'status'     => $user['account_status']
            ];

            echo json_encode(['success' => true, 'redirect' => '/dashboard.php']);
        } catch (\Exception $e) {
            http_response_code(401);
            echo json_encode(['success' => false, 'message' => $e->getMessage()]);
        }
    }

}