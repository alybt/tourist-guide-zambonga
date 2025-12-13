<?php
// pages/public-pages/ajax/logout.php

require_once __DIR__ . '/../../../vendor/autoload.php';

use App\Controller\AuthController;
use App\Service\AuthService;
use App\Repository\UserRepository;

// Load environment variables
if (file_exists(__DIR__ . '/../../../.env')) {
    $dotenv = Dotenv\Dotenv::createImmutable(__DIR__ . '/../../..');
    $dotenv->load();
}

// Initialize dependencies
$db = Database::getInstance();
$userRepository = new UserRepository($db);
$authService = new AuthService($userRepository);
$authController = new AuthController($authService);

// Handle logout request
$authController->logout();