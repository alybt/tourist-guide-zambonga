<?php
session_start();
require_once '../../../vendor/autoload.php';
use PHPMailer\PHPMailer\PHPMailer;

if (!isset($_SESSION['user_pending'])) {
    die(json_encode(['success' => false]));
}

$user = $_SESSION['user_pending'];

// Generate 6-digit code
$code = sprintf("%06d", mt_rand(0, 999999));
$_SESSION['2fa_code'] = $code;
$_SESSION['2fa_expires'] = time() + 300; // 5 minutes

$mail = new PHPMailer(true);
try {
    $mail->isSMTP();
    $mail->Host       = 'smtp.gmail.com';
    $mail->SMTPAuth   = true;
    $mail->Username   = 'your-email@gmail.com';        // ← CHANGE
    $mail->Password   = 'your-app-password';           // ← Your Gmail App Password
    $mail->SMTPSecure = PHPMailer::ENCRYPTION_STARTTLS;
    $mail->Port       = 587;

    $mail->setFrom('no-reply@tourismozamboanga.com', 'Tourismo Zamboanga');
    $mail->addAddress($user['email']);

    $mail->isHTML(true);
    $mail->Subject = "Your Login Code - Tourismo Zamboanga";
    $mail->Body = "
        <h2>Hello {$user['name']}</h2>
        <p>Your verification code is:</p>
        <h1 style='color:#E5A13E; letter-spacing:5px;'>$code</h1>
        <p>It expires in 5 minutes.</p>
        <p>If you didn't request this, ignore this email.</p>
    ";

    $mail->send();
    echo json_encode(['success' => true]);
} catch (Exception $e) {
    echo json_encode(['success' => false, 'error' => $mail->ErrorInfo]);
}