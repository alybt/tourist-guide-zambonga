<?php
namespace App\Repository;

use App\Database;
use PDO;

class PersonRepository
{
    private PDO $pdo;

    public function __construct()
    {
        $this->pdo = (new Database())->getConnection();
    }

    public function create(int $nameId, int $contactId, array $data): int
    {
        $stmt = $this->pdo->prepare("
            INSERT INTO Person 
            (name_ID, contactinfo_ID, person_isPWD, person_Nationality, person_Gender, person_DateOfBirth)
            VALUES (?, ?, ?, ?, ?, ?)
        ");
        $stmt->execute([
            $nameId,
            $contactId,
            $data['is_pwd'] ? 1 : 0,
            $data['nationality'],
            $data['gender'],
            $data['birth_date']
        ]);
        return (int)$this->pdo->lastInsertId();
    }
}