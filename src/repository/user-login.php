<?php
namespace App\Repository;

use App\Database;
use PDO;

class UserLoginRepository
{
    private PDO $pdo;

    public function __construct()
    {
        $this->pdo = (new Database())->getConnection();
    }

    public function createWithEmail(int $personId, string $email, string $plainPassword): int
    {
        $hash = password_hash($plainPassword, PASSWORD_DEFAULT);
        $googleId = 'email_' . uniqid();

        $username = explode('@', $email)[0] . rand(10, 99);

        $stmt = $this->pdo->prepare("
            INSERT INTO User_Login 
            (person_ID, google_id, user_email, user_name, user_password)
            VALUES (?, ?, ?, ?, ?)
        ");
        $stmt->execute([$personId, $googleId, $email, $username, $hash]);

        return (int)$this->pdo->lastInsertId();
    }

    public function findByEmail(string $email): ?array
    {
        $stmt = $this->pdo->prepare("SELECT * FROM User_Login WHERE user_email = ?");
        $stmt->execute([$email]);
        $row = $stmt->fetch();
        return $row ?: null;
    }
}