<?php
session_start();
require_once '../../../vendor/autoload.php';
require_once '../config/Database.php';

// Load environment variables
$dotenv = Dotenv\Dotenv::createImmutable('../../');
$dotenv->load();

use App\Controller\AuthController;
use App\Service\AuthService;
use App\Repository\UserLoginRepository;

$pdo = (new Database())->getConnection();

$controller = new AuthController(
    new AuthService(
        new UserLoginRepository($pdo)
    )
);

$controller->googleCallback();