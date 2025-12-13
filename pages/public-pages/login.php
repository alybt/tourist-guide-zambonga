<?php
// pages/public-pages/login.php

require_once __DIR__ . '/../../vendor/autoload.php';

use App\Service\AuthService;
use App\Repository\UserRepository;

if (file_exists(__DIR__ . '/../../.env')) {
    $dotenv = Dotenv\Dotenv::createImmutable(__DIR__ . '/../..');
    $dotenv->load();
}

$db = Database::getInstance();
$userRepository = new UserRepository($db);
$authService = new AuthService($userRepository);

if ($authService->isLoggedIn()) {
    $currentUser = $authService->getCurrentUser();
    switch ($currentUser['roleName']) {
        case 'Tourist':
            header('Location: /pages/tourist/dashboard.php');
            break;
        case 'Guide':
            header('Location: /pages/guide/dashboard.php');
            break;
        case 'Admin':
        case 'Super Admin':
            header('Location: /pages/admin/dashboard.php');
            break;
        default:
            header('Location: /index.php');
    }
    exit;
}
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Sign In - Tourismo Zamboanga</title>

    <!-- Bootstrap 5 -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- Font Awesome -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">

    <style>
        :root {
            --primary-color: #ffffff;
            --secondary-color: #213638;
            --accent: #E5A13E;
            --secondary-accent: #CFE7E5;
            --muted-color: gainsboro;
        }

        body {
            background: linear-gradient(135deg, var(--secondary-color) 0%, #2d4a4d 100%);
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            font-family: 400 1rem 'Segoe UI', sans-serif;
            padding: 20px;
        }

        .login-container {
            width: 100%;
            max-width: 460px;
        }

        .login-card {
            background: var(--primary-color);
            border-radius: 20px;
            padding: 50px 40px;
            box-shadow: 0 15px 40px rgba(0,0,0,0.35);
            animation: slideUp 0.6s ease-out;
        }

        @keyframes slideUp {
            from { opacity: 0; transform: translateY(40px); }
            to   { opacity: 1; transform: translateY(0); }
        }

        .logo i {
            font-size: 3.5rem;
            color: var(--accent);
        }

        .logo h2 {
            color: var(--secondary-color);
            font-weight: 800;
            margin: 15px 0 8px;
        }

        .logo p {
            color: #6c757d;
            font-size: 0.95rem;
        }

        .form-label {
            color: var(--secondary-color);
            font-weight: 600;
            margin-bottom: 8px;
        }

        .form-control, .input-group-text {
            border: 2px solid var(--muted-color);
            border-radius: 12px;
            height: 52px;
            font-size: 1rem;
        }

        .form-control:focus {
            border-color: var(--accent);
            box-shadow: 0 0 0 4px rgba(229, 161, 62, 0.15);
        }

        .input-group-text {
            background: transparent;
            border-right: none;
            color: var(--secondary-color);
        }

        .input-group .form-control {
            border-left: none;
        }

        .input-group:focus-within .input-group-text,
        .input-group:focus-within .form-control {
            border-color: var(--accent);
        }

        .password-toggle {
            position: absolute;
            right: 15px;
            top: 50%;
            transform: translateY(-50%);
            cursor: pointer;
            color: #6c757d;
            z-index: 10;
        }

        .btn-login {
            background: var(--accent);
            color: var(--secondary-color);
            font-weight: 700;
            font-size: 1.1rem;
            padding: 14px;
            border-radius: 12px;
            border: none;
            width: 100%;
            margin-top: 20px;
            transition: all 0.3s;
        }

        .btn-login:hover {
            background: #d89435;
            transform: translateY(-3px);
            box-shadow: 0 8px 20px rgba(229, 161, 62, 0.3);
        }

        .btn-login:disabled {
            opacity: 0.7;
            cursor: not-allowed;
            transform: none;
        }

        .divider {
            text-align: center;
            margin: 30px 0;
            position: relative;
        }

        .divider::before {
            content: '';
            position: absolute;
            top: 50%;
            left: 0; right: 0;
            height: 1px;
            background: var(--muted-color);
        }

        .divider span {
            background: white;
            padding: 0 20px;
            color: #6c757d;
            font-size: 0.9rem;
        }

        .social-login {
            display: flex;
            gap: 15px;
            margin-bottom: 20px;
        }

        .btn-social {
            flex: 1;
            padding: 12px;
            border: 2px solid var(--muted-color);
            border-radius: 12px;
            background: white;
            color: var(--secondary-color);
            font-weight: 600;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 10px;
            transition: all 0.3s;
        }

        .btn-social:hover {
            border-color: var(--accent);
            transform: translateY(-3px);
        }

        .form-check-input:checked {
            background-color: var(--accent);
            border-color: var(--accent);
        }

        .forgot-password, .signup-link a {
            color: var(--accent);
            font-weight: 600;
        }

        .forgot-password:hover, .signup-link a:hover {
            color: #d89435;
            text-decoration: underline;
        }

        .back-home a {
            color: rgba(255,255,255,0.9);
            text-decoration: none;
            font-weight: 600;
        }

        .back-home a:hover { opacity: 1; }

        .alert-custom {
            border-radius: 12px;
            padding: 14px;
            margin-bottom: 20px;
        }
    </style>
</head>
<body>

<div class="login-container">
    <div class="login-card">
        <div class="text-center logo mb-4">
            <i class="fas fa-map-marked-alt"></i>
            <h2>Welcome Back</h2>
            <p>Sign in to continue to Tourismo Zamboanga</p>
        </div>

        <div class="alert alert-danger alert-custom d-none" id="errorAlert" role="alert">
            <i class="fas fa-exclamation-triangle me-2"></i><span id="errorMessage"></span>
        </div>

        <form id="loginForm">
            <div class="mb-4">
                <label for="username" class="form-label">Username or Email</label>
                <div class="input-group">
                    <span class="input-group-text"><i class="fas fa-user"></i></span>
                    <input type="text" class="form-control" id="username" name="username" placeholder="Enter username or email" required>
                </div>
            </div>

            <div class="mb-3">
                <label for="password" class="form-label">Password</label>
                <div class="input-group position-relative">
                    <span class="input-group-text"><i class="fas fa-lock"></i></span>
                    <input type="password" class="form-control" id="password" name="password" placeholder="Enter your password" required>
                    <i class="fas fa-eye password-toggle" id="togglePassword"></i>
                </div>
            </div>

            <div class="d-flex justify-content-between align-items-center mb-4">
                <div class="form-check">
                    <input class="form-check-input" type="checkbox" id="rememberMe" name="remember_me">
                    <label class="form-check-label" for="rememberMe">Remember me</label>
                </div>
                <a href="/pages/public-pages/forgot-password.php" class="forgot-password">Forgot Password?</a>
            </div>

            <button type="submit" class="btn btn-login" id="loginBtn">
                <i class="fas fa-sign-in-alt me-2"></i> Sign In
            </button>
        </form>

        <div class="divider"><span>or continue with</span></div>

        <div class="social-login">
            <button type="button" class="btn btn-social btn-google">
                <i class="fab fa-google"></i> Google
            </button>
            <button type="button" class="btn btn-social btn-facebook">
                <i class="fab fa-facebook-f"></i> Facebook
            </button>
        </div>

        <div class="text-center signup-link mt-4">
            Don't have an account? <a href="/pages/public-pages/tourist-registration.php">Sign Up</a>
        </div>
    </div>

    <div class="text-center back-home mt-4">
        <a href="/index.php"><i class="fas fa-arrow-left me-2"></i>Back to Home</a>
    </div>
</div>

<!-- Scripts -->
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
<script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>

<script>
$(document).ready(function() {
    // Toggle password visibility
    $('#togglePassword').on('click', function() {
        const field = $('#password');
        const type = field.attr('type') === 'password' ? 'text' : 'password';
        field.attr('type', type);
        $(this).toggleClass('fa-eye fa-eye-slash');
    });

    // Form submit
    $('#loginForm').on('submit', async function(e) {
        e.preventDefault();

        $('#errorAlert').addClass('d-none');
        const btn = $('#loginBtn');
        const originalText = btn.html();
        btn.html('<i class="fas fa-spinner fa-spin me-2"></i> Signing In...').prop('disabled', true);

        const formData = new FormData(this);
        const data = {
            username: formData.get('username'),
            password: formData.get('password'),
            remember_me: formData.get('remember_me') === 'on'
        };

        try {
            const response = await fetch('/pages/public-pages/ajax/login.php', {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify(data)
            });

            const result = await response.json();

            if (result.success) {
                $('#errorAlert').removeClass('alert-danger').addClass('alert-success')
                    .html('<i class="fas fa-check-circle me-2"></i> Login successful! Redirecting...')
                    .removeClass('d-none');

                setTimeout(() => {
                    switch(result.user.roleName) {
                        case 'Tourist': window.location.href = '/pages/tourist/dashboard.php'; break;
                        case 'Guide': window.location.href = '/pages/guide/dashboard.php'; break;
                        case 'Admin':
                        case 'Super Admin': window.location.href = '/pages/admin/dashboard.php'; break;
                        default: window.location.href = '/index.php';
                    }
                }, 1200);
            } else {
                $('#errorMessage').text(result.message || 'Invalid credentials');
                $('#errorAlert').removeClass('d-none');
            }
        } catch (err) {
            $('#errorMessage').text('Network error. Please try again.');
            $('#errorAlert').removeClass('d-none');
        } finally {
            btn.html(originalText).prop('disabled', false);
        }
    });

    // Social buttons (optional future integration)
    $('.btn-google, .btn-facebook').on('click', function() {
        alert('Social login coming soon!');
    });
});
</script>

</body>
</html>