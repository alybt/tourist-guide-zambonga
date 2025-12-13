<?php
session_start();
require_once '../../vendor/autoload.php';


use App\Repository\CountryRepository;

$countryRepo = new CountryRepository();
$countries = $countryRepo->getAll();
?>

<!DOCTYPE html>
<html lang="en">
<head>
    <!-- Your head content exactly as before -->
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Tourist Registration - Tourismo Zamboanga</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">
    <!-- Your <style> block -->
    <style>
        /* Paste all your CSS here */
    </style>
</head>
<body>
    <!-- Your full form HTML here -->
    <div class="container">
        <div class="card bg-white">
            <!-- Logo, title, form fields exactly as you had -->
            <form id="touristForm">
                <!-- All your inputs -->
                <!-- Country selects with PHP loop -->
                <select class="form-select" name="country_code" required>
                    <option value="">Code</option>
                    <?php foreach($countries as $c): ?>
                        <option value="<?= $c['country_ID'] ?>">
                            <?= htmlspecialchars($c['country_codename'] ?? $c['country_name']) ?>
                        </option>
                    <?php endforeach; ?>
                </select>
                <!-- ... rest of form ... -->
                <button type="submit" class="btn btn-register w-100">
                    Create Tourist Account
                </button>
            </form>
            <!-- Links -->
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
    <script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>

    <script>
        $('#togglePwd').click(function() {
            const pwd = $('#password');
            const type = pwd.attr('type') === 'password' ? 'text' : 'password';
            pwd.attr('type', type);
            $(this).find('i').toggleClass('fa-eye fa-eye-slash');
        });

        $('#password').on('input', function() {
            // strength code
        });

        $('#touristForm').submit(function(e) {
            e.preventDefault();

            if ($('#password').val() !== $('input[name="confirm_password"]').val()) {
                alert('Passwords do not match!');
                return;
            }

            const btn = $(this).find('button[type="submit"]');
            btn.html('Creating Account...').prop('disabled', true);

            $.ajax({
                url: '../../assets/classes/public/register-tourist.php',
                method: 'POST',
                data: $(this).serialize(),
                dataType: 'json',
                success: function(res) {
                    if (res.success) {
                        // Show nice Bootstrap alert
                        $('body').prepend(`
                            <div class="alert alert-success alert-dismissible fade show position-fixed" style="top:20px; left:50%; transform:translateX(-50%); z-index:9999; width:90%; max-width:500px;">
                                <strong>Success!</strong> ${res.message}
                                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                            </div>
                        `);
                        setTimeout(() => window.location.href = res.redirect, 2000);
                    } else {
                        alert(res.message);
                        btn.prop('disabled', false).html('Create Tourist Account');
                    }
                },
                error: function() {
                    alert('Server error. Check console.');
                    btn.prop('disabled', false).html('Create Tourist Account');
                }
            });
        });
    </script>
</body>
</html>