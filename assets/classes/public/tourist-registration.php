<?php
require_once '../../../vendor/autoload.php';

use App\Controller\RegistrationController;

header('Content-Type: application/json');
session_start();

try {
    $controller = new RegistrationController();
    $controller->registerTourist();
} catch (Exception $e) {
    echo json_encode(['success' => false, 'message' => 'Server error']);
}