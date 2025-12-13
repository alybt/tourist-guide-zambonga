<?php
namespace App\Repository;

use App\Database;
use PDO;

class PhoneRepository
{
    private PDO $pdo;

    public function __construct()
    {
        $this->pdo = (new Database())->getConnection();
    }

    public function create(int $countryId, string $phoneNumber): int
    {
        $stmt = $this->pdo->prepare("
            INSERT INTO Phone_Number (country_ID, phone_number)
            VALUES (?, ?)
            ON DUPLICATE KEY UPDATE phone_ID = LAST_INSERT_ID(phone_ID)
        ");
        $stmt->execute([$countryId, $phoneNumber]);
        return (int)$this->pdo->lastInsertId();
    }
}