<?php

namespace App\Controller;

use App\DTO\GoogleLoginRequest;
use App\Service\AuthService;

class AuthController {
    public function __construct(private AuthService $authService) {}

    public function googleCallback(): void {
        if (!isset($_POST['credential'])) {
            http_response_code(400);
            echo json_encode(['error' => 'No credential provided']);
            return;
        }

        $idToken = $_POST['credential'];

        try {
            $request = GoogleLoginRequest::fromGooglePayload(
                $this->verifyGoogleToken($idToken)
            );

            $user = $this->authService->loginWithGoogle($request);

            session_start();
            $_SESSION['user'] = [
                'id'       => $user['user_ID'],
                'name'     => $user['user_name'],
                'email'    => $user['user_email'],
                'role'     => $user['role_name'],
                'status'   => $user['account_status'],
                'picture'  => $user['account_profilepic']
            ];

            echo json_encode(['success' => true, 'redirect' => '/dashboard.php']);

        } catch (\Exception $e) {
            http_response_code(401);
            echo json_encode(['error' => 'Login failed: ' . $e->getMessage()]);
        }
    }

    private function verifyGoogleToken(string $token): object {
        $data = file_get_contents("https://oauth2.googleapis.com/tokeninfo?id_token=$token");
        $payload = json_decode($data);

        if (!$payload || $payload->aud !== 'YOUR_CLIENT_ID.apps.googleusercontent.com') {
            throw new \Exception('Invalid token');
        }
        return $payload;
    }
}