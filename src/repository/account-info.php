<?php
namespace App\Repository;

use App\Database;
use PDO;

class AccountInfoRepository
{
    private PDO $pdo;

    public function __construct()
    {
        $this->pdo = (new Database())->getConnection();
    }

    public function create(int $userId, int $roleId, string $status = 'Active'): void
    {
        $stmt = $this->pdo->prepare("
            INSERT INTO Account_Info (user_ID, role_ID, account_status)
            VALUES (?, ?, ?)
        ");
        $stmt->execute([$userId, $roleId, $status]);
    }
}