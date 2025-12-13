<?php
namespace App\Repository;

use App\Database;
use PDO;

class CountryRepository
{
    private PDO $pdo;

    public function __construct()
    {
        $this->pdo = (new Database())->getConnection();
    }

    public function getAll(): array
    {
        $stmt = $this->pdo->query("SELECT country_ID, country_name, country_codename FROM Country ORDER BY country_name");
        return $stmt->fetchAll();
    }

    public function findById(int $id): ?array
    {
        $stmt = $this->pdo->prepare("SELECT * FROM Country WHERE country_ID = ?");
        $stmt->execute([$id]);
        $row = $stmt->fetch();
        return $row ?: null;
    }
}