<?php
namespace App\Repository;

use App\Database;
use PDO;

class ContactInfoRepository
{
    private PDO $pdo;

    public function __construct()
    {
        $this->pdo = (new Database())->getConnection();
    }

    public function create(int $addressId, int $phoneId, ?int $emergencyId = null): int
    {
        $stmt = $this->pdo->prepare("
            INSERT INTO Contact_Info (address_ID, phone_ID, emergency_ID)
            VALUES (?, ?, ?)
        ");
        $stmt->execute([$addressId, $phoneId, $emergencyId]);
        return (int)$this->pdo->lastInsertId();
    }
}