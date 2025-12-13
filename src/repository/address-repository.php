<?php
namespace App\Repository;

use App\Database;
use PDO;

class AddressRepository {
    private PDO $pdo;

    public function __construct()
    {
        $this->pdo = (new Database())->getConnection();
    }

    public function createSimple(
        string $houseNo,
        string $street,
        string $barangay,
        string $city,
        string $province,
        string $region
    ): int {
        $stmt = $this->pdo->prepare("
            INSERT INTO Address_Info (address_houseno, address_street, barangay_ID)
            VALUES (?, ?, 1) -- barangay_ID = 1 as placeholder
        ");
        $stmt->execute(["$houseNo", "$street, $barangay, $city, $province, $region"]);
        return (int)$this->pdo->lastInsertId();
    }
}