<?php

namespace App\Repository;

use PDO;
use App\DTO\GoogleLoginRequest;

class UserLoginRepository{
    public function __construct(private PDO $pdo) {}

    public function findByGoogleId(string $googleId): ?array{
        $stmt = $this->pdo->prepare("
            SELECT ul.*, ai.account_status, ai.role_ID, r.role_name
            FROM User_Login ul
            LEFT JOIN Account_Info ai ON ai.user_ID = ul.user_ID
            LEFT JOIN Role r ON r.role_ID = ai.role_ID
            WHERE ul.google_id = ?
        ");
        $stmt->execute([$googleId]);
        $row = $stmt->fetch(PDO::FETCH_ASSOC);
        return $row ?: null;
    }

    public function findByEmail(string $email): ?array{
        $stmt = $this->pdo->prepare("SELECT * FROM User_Login WHERE user_email = ?");
        $stmt->execute([$email]);
        $row = $stmt->fetch(PDO::FETCH_ASSOC);
        return $row ?: null;
    }

    public function createUserFromGoogle(GoogleLoginRequest $dto, int $personId): int{
        $this->pdo->beginTransaction();

        try {
            // Insert User_Login
            $stmt = $this->pdo->prepare("
                INSERT INTO User_Login 
                (person_ID, google_id, user_email, user_name, user_password)
                VALUES (?, ?, ?, ?, 'google-oauth')
            ");
            $stmt->execute([$personId, $dto->idToken, $dto->email, $dto->name ?? $dto->email]);

            $userId = $this->pdo->lastInsertId();

            // Insert Account_Info with default role 'User'
            $stmt = $this->pdo->prepare("
                INSERT INTO Account_Info 
                (user_ID, role_ID, account_status, account_profilepic)
                VALUES (
                    SELECT ?, role_ID, 'Active', ?
                    FROM Role 
                    WHERE role_name = 'User'
                    LIMIT 1
                )
            ");
            $stmt->execute([$userId, $dto->picture]);

            $this->pdo->commit();
            return $userId;

        } catch (\Exception $e) {
            $this->pdo->rollBack();
            throw $e;
        }
    }

    public function updateLastLogin(int $userId): void
    {
        $stmt = $this->pdo->prepare("UPDATE User_Login SET last_login = NOW() WHERE user_ID = ?");
        $stmt->execute([$userId]);
    }

}