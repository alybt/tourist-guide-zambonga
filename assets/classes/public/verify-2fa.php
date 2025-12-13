<?php
session_start();
require_once '../../../vendor/autoload.php';

header('Content-Type: application/json');

if (!isset($_SESSION['user_pending']) || !isset($_SESSION['2fa_code'])) {
    echo json_encode(['success' => false, 'message' => 'Session expired']);
    exit;
}

$code = $_POST['code'] ?? '';

if (!$code) {
    echo json_encode(['success' => false, 'message' => 'No code provided']);
    exit;
}

// Check if code has expired
if (time() > $_SESSION['2fa_expires']) {
    unset($_SESSION['2fa_code'], $_SESSION['2fa_expires'], $_SESSION['user_pending']);
    echo json_encode(['success' => false, 'message' => 'Code expired']);
    exit;
}

// Verify the code
if ($code === $_SESSION['2fa_code']) {
    // Code is correct, move user from pending to active session
    $_SESSION['user'] = $_SESSION['user_pending'];
    
    // Clean up 2FA session data
    unset($_SESSION['2fa_code'], $_SESSION['2fa_expires'], $_SESSION['user_pending']);
    
    echo json_encode([
        'success' => true, 
        'redirect' => 'tourist-dashboard.php'
    ]);
} else {
    echo json_encode(['success' => false, 'message' => 'Invalid code']);
}
?>
