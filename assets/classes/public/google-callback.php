<?php
require_once '../vendor/autoload.php';
require_once '../config/Database.php';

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