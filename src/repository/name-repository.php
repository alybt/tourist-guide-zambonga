<?php
namespace App\Repository;

use App\Database;
use PDO;

class NameRepository
{
    private PDO $pdo;

    public function __construct()
    {
        $this->pdo = (new Database())->getConnection();
    }

    public function create(string $first, ?string $middle, string $last, ?string $suffix): int
    {
        $stmt = $this->pdo->prepare("
            INSERT INTO Name_Info (name_first, name_middle, name_last, name_suffix)
            VALUES (?, ?, ?, ?)
        ");
        $stmt->execute([$first, $middle, $last, $suffix]);
        return (int)$this->pdo->lastInsertId();
    }
}