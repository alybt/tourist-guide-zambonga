<?php
class Database {
    private $host = 'localhost';
    private $db   = 'your_db';
    private $user = 'tourismo';
    private $pass = '';

    public function getConnection(): PDO {
        $dsn = "mysql:host=$this->host;dbname=$this->db;charset=utf8mb4";
        return new PDO($dsn, $this->user, $this->pass, [
            PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION
        ]);
    }
}