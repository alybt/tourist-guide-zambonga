<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Tourismo Zamboanga</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="assets/css/public-pages/index.css">
    
</head>
<body>
    <!-- Navbar -->
    <?php 
        include 'pages/public-pages/includes/header.php';
    ?>

    <!-- Hero Section -->
    <section class="hero-section">
        <div class="container">
            <div class="hero-content text-center">
                <h1>Discover the World with Local Guides</h1>
                <p>Connect with local guides for authentic, personalized travel experiences</p>
                <div class="hero-search">
                    <div class="input-group">
                        <input type="text" class="form-control" placeholder="Where do you want to explore?">
                        <button class="btn" type="button"><i class="fas fa-search me-2"></i> Search Guides</button>
                    </div>
                </div>
                <div class="mt-4">
                    <small style="opacity: 0.8;">Popular Spots: </small>
                </div>
            </div>
        </div>
    </section>

    <!-- Features Section -->
    <section class="features-section" id="features">
        <div class="container">
            <div class="section-title">
                <h2>Why Choose LocalLens?</h2>
                <p>Experience travel like never before with verified local experts</p>
            </div>
            <div class="row">
                <div class="col-md-4 mb-4">
                    <div class="feature-card">
                        <div class="feature-icon"><i class="fas fa-user-check"></i></div>
                        <h4>Verified Local Guides</h4>
                        <p>All guides are thoroughly vetted and background-checked for your safety and peace of mind</p>
                    </div>
                </div>
                <div class="col-md-4 mb-4">
                    <div class="feature-card">
                        <div class="feature-icon"><i class="fas fa-star"></i></div>
                        <h4>Personalized Experiences</h4>
                        <p>Custom tours tailored to your interests, pace, and preferences for unforgettable memories</p>
                    </div>
                </div>
                <div class="col-md-4 mb-4">
                    <div class="feature-card">
                        <div class="feature-icon"><i class="fas fa-dollar-sign"></i></div>
                        <h4>Best Price Guarantee</h4>
                        <p>Transparent pricing with no hidden fees. Book directly with guides at competitive rates</p>
                    </div>
                </div>
                <div class="col-md-4 mb-4">
                    <div class="feature-card">
                        <div class="feature-icon"><i class="fas fa-comments"></i></div>
                        <h4>Instant Communication</h4>
                        <p>Chat directly with guides to plan your perfect itinerary before you arrive</p>
                    </div>
                </div>
                <div class="col-md-4 mb-4">
                    <div class="feature-card">
                        <div class="feature-icon"><i class="fas fa-shield-alt"></i></div>
                        <h4>Secure Payments</h4>
                        <p>Protected transactions with our secure payment system and money-back guarantee</p>
                    </div>
                </div>
                <div class="col-md-4 mb-4">
                    <div class="feature-card">
                        <div class="feature-icon"><i class="fas fa-headset"></i></div>
                        <h4>24/7 Support</h4>
                        <p>Our customer support team is always available to assist you before, during, and after your tour</p>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- How It Works -->
    <section class="how-it-works" id="how-it-works">
        <div class="container">
            <div class="section-title">
                <h2>How It Works</h2>
                <p>Book your perfect tour in just 3 simple steps</p>
            </div>
            <div class="row">
                <div class="col-md-4">
                    <div class="step-card">
                        <div class="step-number">1</div>
                        <h5>Find Your Guide</h5>
                        <p>Search for guides in your destination and browse their profiles, reviews, and specialties</p>
                    </div>
                </div>
                <div class="col-md-4">
                    <div class="step-card">
                        <div class="step-number">2</div>
                        <h5>Book & Customize</h5>
                        <p>Request a booking or choose a pre-made tour package. Chat with your guide to customize your experience</p>
                    </div>
                </div>
                <div class="col-md-4">
                    <div class="step-card">
                        <div class="step-number">3</div>
                        <h5>Explore & Enjoy</h5>
                        <p>Meet your guide and embark on an unforgettable journey through the eyes of a local</p>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- Popular Destinations -->
    <section class="destinations-section" id="destinations">
        <div class="container">
            <div class="section-title">
                <h2>Popular Destinations</h2>
                <p>Explore the world's most amazing places with local experts</p>
            </div>
            <div class="row">
                <?php 
                    include 'pages/public-pages/includes/tourist-spots-card.php';
                ?>
            </div>
        </div>
    </section>

    <!-- CTA Section -->
    <section class="cta-section" id="become-guide">
        <div class="container">
            <h2>Ready to Start Your Journey?</h2>
            <p>Join thousands of travelers who have discovered the world through local eyes</p>
            <div class="cta-buttons">
                <button class="btn btn-cta-primary">Find a Guide</button>
                <button class="btn btn-cta-secondary">Become a Guide</button>
            </div>
        </div>
    </section>

    <!-- Footer -->
    <?php 
        include 'pages/public-pages/includes/footer.php';
    ?>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
    <script>
        $(document).ready(function() {
            // Navbar scroll effect
            $(window).scroll(function() {
                if ($(this).scrollTop() > 50) {
                    $('.navbar').addClass('scrolled');
                } else {
                    $('.navbar').removeClass('scrolled');
                }
            });

            // Smooth scrolling
            $('a[href^="#"]').on('click', function(e) {
                e.preventDefault();
                const target = $(this.getAttribute('href'));
                if (target.length) {
                    $('html, body').stop().animate({
                        scrollTop: target.offset().top - 70
                    }, 1000);
                }
            });

            // Hero search
            $('.hero-search button').on('click', function() {
                const query = $('.hero-search input').val();
                alert('Searching for guides in: ' + query);
            });

            // CTA buttons
            $('.btn-cta-primary, .btn-get-started').on('click', function() {
                window.location.href = 'search-guides.html';
            });

            $('.btn-cta-secondary').on('click', function() {
                window.location.href = 'become-guide.html';
            });
        });
    </script>
</body>
</html>