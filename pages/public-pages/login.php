<?php
session_start();

require_once '../../assets/vendor/autoload.php';

$dotenv = Dotenv\Dotenv::createImmutable(__DIR__ . '/../../');
$dotenv->load();

$GOOGLE_CLIENT_ID = $_ENV['GOOGLE_CLIENT_ID'] ?? '';
?>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Sign In - Tourismo Zamboanga</title>

    <!-- Bootstrap & Icons -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">

    <!-- Google Sign-In SDK -->
    <script src="https://accounts.google.com/gsi/client" async defer></script>

    <style>
        :root {
            --primary: #ffffff;
            --secondary: #213638;
            --accent: #E5A13E;
            --light-accent: #CFE7E5;
            --muted: gainsboro;
        }
        body {
            background: linear-gradient(135deg, var(--secondary) 0%, #2d4a4d 100%);
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            font-family: 'Segoe UI', sans-serif;
        }
        .login-container { max-width: 450px; width: 100%; padding: 20px; }
        .login-card {
            background: white;
            border-radius: 20px;
            padding: 50px 40px;
            box-shadow: 0 15px 40px rgba(0,0,0,0.4);
        }
        .btn-login {
            background: var(--accent);
            color: var(--secondary);
            border: none;
            border-radius: 12px;
            padding: 14px;
            font-weight: 600;
            transition: all 0.3s;
        }
        .btn-login:hover { background: #d89435; transform: scale(1.02); }
        .btn-social {
            border: 2px solid var(--muted);
            background: white;
            color: var(--secondary);
            border-radius: 12px;
            padding: 12px;
            font-weight: 600;
            transition: all 0.3s;
        }
        .btn-social:hover { border-color: var(--accent); transform: translateY(-3px); }
        .password-toggle { cursor: pointer; }
        .divider::before {
            content: ''; position: absolute; left: 0; right: 0; top: 50%;
            height: 1px; background: var(--muted);
        }
        .divider span { background: white; padding: 0 20px; color: #666; }
    </style>
</head>
<body>
    <div class="login-container">
        <div class="login-card">
            <div class="text-center mb-5">
                <i class="fas fa-map-marked-alt fa-3x" style="color:var(--accent)"></i>
                <h2 class="mt-3" style="color:var(--secondary)">Welcome Back</h2>
                <p class="text-muted">Sign in to continue your journey</p>
            </div>

            <!-- Success Alert -->
            <div class="alert alert-success d-none" id="successAlert">
                <i class="fas fa-check-circle me-2"></i> <span id="alertMessage"></span>
            </div>

            <!-- Email/Password Form -->
            <form id="loginForm" class="mb-4">
                <div class="mb-3">
                    <label class="form-label fw-semibold">Email</label>
                    <div class="input-group">
                        <span class="input-group-text"><i class="fas fa-envelope"></i></span>
                        <input type="email" class="form-control" id="email" required placeholder="you@example.com">
                    </div>
                </div>
                <div class="mb-3 position-relative">
                    <label class="form-label fw-semibold">Password</label>
                    <div class="input-group">
                        <span class="input-group-text"><i class="fas fa-lock"></i></span>
                        <input type="password" class="form-control" id="password" required>
                        <i class="fas fa-eye password-toggle position-absolute end-0 top-50 translate-middle-y me-3" id="togglePassword"></i>
                    </div>
                </div>
                <div class="d-flex justify-content-between mb-4">
                    <div class="form-check">
                        <input class="form-check-input" type="checkbox" id="remember">
                        <label class="form-check-label">Remember me</label>
                    </div>
                    <a href="#" class="text-decoration-none" style="color:var(--accent)">Forgot password?</a>
                </div>
                <button type="submit" class="btn btn-login w-100">Sign In</button>
            </form>

            <div class="divider position-relative text-center my-4"><span>or continue with</span></div>

            <!-- Social Buttons -->
            <!-- <div class="d-flex gap-3">
                <button type="button" class="btn btn-social flex-fill" id="customGoogleBtn">
                    <i class="fab fa-google text-danger"></i> Google
                </button>
                <button type="button" class="btn btn-social flex-fill">
                    <i class="fab fa-facebook-f text-primary"></i> Facebook
                </button>
            </div> -->

            <!-- Hidden Real Google Button (required by Google) -->
            <div id="g_id_onload"
                 data-client_id="<?= htmlspecialchars($GOOGLE_CLIENT_ID) ?>"
                 data-callback="handleCredentialResponse"
                 data-auto_prompt="false">
            </div>
            <div class="g_id_signin" data-type="standard" data-size="large" data-theme="outline" data-text="continue_with" data-shape="rectangular"></div>

            <div class="text-center mt-4">
                Don't have an account? <a href="register.html" style="color:var(--accent);font-weight:600">Sign Up</a>
            </div>
        </div>

        <div class="text-center mt-4">
            <a href="../index.php" class="text-white text-decoration-none opacity-75">
                <i class="fas fa-arrow-left me-2"></i> Back to Home
            </a>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
    <script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>

    <script>
        // This function is called by Google automatically
        function handleCredentialResponse(response) {
            console.log("Google token received");

            $.ajax({
                url: 'assets/classes/public/google-callback.php',
                method: 'POST',
                data: { credential: response.credential },
                dataType: 'json',
                success: function(res) {
                    if (res.success) {
                        $('#alertMessage').text('Welcome ' + (res.name || '') + '! Redirecting...');
                        $('#successAlert').removeClass('d-none');
                        setTimeout(() => window.location.href = res.redirect || '../tourist-dashboard.php', 1500);
                    } else if (res.requires_2fa) {
                        alert('2FA required – implement modal here');
                    } else {
                        alert(res.message || 'Login failed');
                    }
                },
                error: function() {
                    alert('Network error. Try again.');
                }
            });
        }

        $(document).ready(function() {
            // Password toggle
            $('#togglePassword').click(function() {
                const field = $('#password');
                const type = field.attr('type') === 'password' ? 'text' : 'password';
                field.attr('type', type);
                $(this).toggleClass('fa-eye fa-eye-slash');
            });

            // Make custom button trigger real Google button
            $('#customGoogleBtn').click(function() {
                // Click the hidden Google button
                const googleBtn = document.querySelector('.g_id_signin div[role=button]');
                if (googleBtn) googleBtn.click();
            });

            // Temporary email/password form
            $('#loginForm').submit(function(e) {
                e.preventDefault();
                alert('Email/password login coming soon!');
            });
        });
    </script>
</body>
</html>