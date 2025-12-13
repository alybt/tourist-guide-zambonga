<?php

namespace App\Repository;

use PDO;
use App\DTO\GoogleLoginRequest;

class UserLoginRepository {
    public function __construct(private PDO $pdo) {}

    public function findByGoogleId(string $googleId): ?array {
        $stmt = $this->pdo->prepare("
            SELECT ul.*, ai.account_status, ai.role_ID, ai.account_profilepic,
                   r.role_name
            FROM User_Login ul
            LEFT JOIN Account_Info ai ON ai.user_ID = ul.user_ID
            LEFT JOIN Role r ON r.role_ID = ai.role_ID
            WHERE ul.google_id = ?
        ");
        $stmt->execute([$googleId]);
        return $stmt->fetch() ?: null;
    }

    public function createFromGoogle(GoogleLoginRequest $dto): int {
        $this->pdo->beginTransaction();

        try {
            // 1. Create minimal Person (you can enhance this later)
            $this->pdo->exec("INSERT INTO Person () VALUES ()");
            $personId = $this->pdo->lastInsertId();

            // 2. Create User_Login
            $stmt = $this->pdo->prepare("
                INSERT INTO User_Login (person_ID, google_id, user_email, user_name, user_password)
                VALUES (?, ?, ?, ?, 'GOOGLE_OAUTH')
            ");
            $stmt->execute([$personId, $dto->googleId, $dto->email, $dto->name ?? $dto->email]);

            $userId = $this->pdo->lastInsertId();

            // 3. Create Account_Info (default role = User)
            $stmt = $this->pdo->prepare("
                INSERT INTO Account_Info (user_ID, role_ID, account_status, account_profilepic)
                VALUES (?, (SELECT role_ID FROM Role WHERE role_name = 'User'), 'Active', ?)
            ");
            $stmt->execute([$userId, $dto->picture]);

            $this->pdo->commit();
            return $userId;
        } catch (\Exception $e) {
            $this->pdo->rollBack();
            throw $e;
        }
    }

    public function updateLastLogin(int $userId): void {
        $this->pdo->prepare("UPDATE User_Login SET last_login = NOW() WHERE user_ID = ?")
                   ->execute([$userId]);
    }

    public function createWithEmail(int $personId, string $email, string $plainPassword): int {
        $hash = password_hash($plainPassword, PASSWORD_DEFAULT);
        $googleId = 'email_' . uniqid();
        $username = explode('@', $email)[0] . rand(10,99);

        $stmt = $this->pdo->prepare("
            INSERT INTO User_Login (person_ID, google_id, user_email, user_name, user_password)
            VALUES (?, ?, ?, ?, ?)
        ");
        $stmt->execute([$personId, $googleId, $email, $username, $hash]);

        return (int)$this->pdo->lastInsertId();
    }
    
}