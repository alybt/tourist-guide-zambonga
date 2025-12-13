<?php
namespace App\Repository;

use App\Database;
use PDO;

class EmergencyRepository
{
    private PDO $pdo;

    public function __construct()
    {
        $this->pdo = (new Database())->getConnection();
    }

    public function create(string $name, string $relationship, int $phoneId): int
    {
        $stmt = $this->pdo->prepare("
            INSERT INTO Emergency_Info (emergency_Name, emergency_Relationship, phone_ID)
            VALUES (?, ?, ?)
        ");
        $stmt->execute([$name, $relationship, $phoneId]);
        return (int)$this->pdo->lastInsertId();
    }
}