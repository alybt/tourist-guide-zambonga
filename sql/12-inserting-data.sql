-- Insert Default Roles
INSERT INTO Role (role_name, role_description) VALUES
('Tourist', 'Regular user who books tours'),
('Guide', 'Tour guide who provides services'),
('Admin', 'Platform administrator'),
('Super Admin', 'System administrator with full access');

-- Insert Default Actions
INSERT INTO Action (action_name, action_description, action_category) VALUES
('login', 'User logged in', 'authentication'),
('logout', 'User logged out', 'authentication'),
('register', 'New user registered', 'authentication'),
('profile_update', 'Profile information updated', 'profile'),
('booking_created', 'New booking created', 'booking'),
('booking_cancelled', 'Booking cancelled', 'booking'),
('payment_made', 'Payment completed', 'payment'),
('review_posted', 'Review posted', 'review'),
('message_sent', 'Message sent', 'communication'),
('password_change', 'Password changed', 'security');

-- Insert Default Languages
INSERT INTO Languages (languages_name, languages_native_name, languages_code, is_active) VALUES
('English', 'English', 'en', 1),
('Chavacano', 'Chavacano', 'cbk', 1),
('Filipino', 'Filipino', 'fil', 1),
('Cebuano', 'Cebuano', 'ceb', 1),
('Tagalog', 'Tagalog', 'tl', 1),
('Spanish', 'Español', 'es', 1),
('Chinese', '中文', 'zh', 1),
('Japanese', '日本語', 'ja', 1),
('Korean', '한국어', 'ko', 1);

-- Insert Default Companion Categories
INSERT INTO Companion_Category (companion_category_name, age_range_min, age_range_max, description) VALUES
('Infant', 0, 2, 'Children under 2 years old'),
('Child', 3, 12, 'Children between 3-12 years old'),
('Young Adult', 13, 17, 'Teenagers 13-17 years old'),
('Adult', 18, 59, 'Adults 18-59 years old'),
('Senior', 60, 120, 'Senior citizens 60 years and above'),
('PWD', 0, 120, 'Persons with disabilities of any age');

-- Insert Default Platform Settings
INSERT INTO Platform_Settings (setting_key, setting_value, setting_type, setting_category, setting_label, description, is_public) VALUES
('platform_name', 'LocalLens', 'string', 'general', 'Platform Name', 'Name of the platform', 1),
('platform_email', 'support@locallens.com', 'string', 'general', 'Support Email', 'Main support email address', 1),
('commission_rate', '15', 'number', 'payment', 'Commission Rate', 'Platform commission percentage', 0),
('service_fee', '5', 'number', 'payment', 'Service Fee', 'Service fee percentage', 0),
('currency', 'PHP', 'string', 'payment', 'Default Currency', 'Default currency code', 1),
('min_booking_advance', '24', 'number', 'booking', 'Minimum Booking Advance', 'Minimum hours in advance for booking', 1),
('cancellation_window', '48', 'number', 'booking', 'Cancellation Window', 'Hours before tour for free cancellation', 1),
('enable_instant_booking', 'true', 'boolean', 'booking', 'Enable Instant Booking', 'Allow instant booking without guide approval', 1),
('max_participants_default', '10', 'number', 'tour', 'Max Participants Default', 'Default maximum participants per tour', 0),
('guide_verification_required', 'true', 'boolean', 'guide', 'Guide Verification Required', 'Require guide verification before activation', 0);

-- Insert Default Payment Method Categories
INSERT INTO Method_Category (methodcategory_name, methodcategory_type, methodcategory_processing_fee, methodcategory_is_active, payment_gateway) VALUES
('Credit Card', 'card', 3.50, 1, 'PayMongo'),
('Debit Card', 'card', 3.50, 1, 'PayMongo'),
('GCash', 'e-wallet', 2.50, 1, 'PayMongo'),
('PayMaya', 'e-wallet', 2.50, 1, 'PayMongo'),
('Bank Transfer', 'bank', 0.00, 1, 'Manual'),
('Cash', 'cash', 0.00, 1, 'Manual');

-- Insert Default Refund Categories
INSERT INTO CategoryRefund_Name (categoryrefundname_name, description, refund_percentage) VALUES
('Full Refund - More than 48 hours', 'Full refund for cancellations made more than 48 hours before tour', 100.00),
('Partial Refund - 24-48 hours', 'Partial refund for cancellations made 24-48 hours before tour', 50.00),
('No Refund - Less than 24 hours', 'No refund for cancellations made less than 24 hours before tour', 0.00),
('Guide Cancellation', 'Full refund when guide cancels the tour', 100.00),
('Weather Cancellation', 'Full refund for weather-related cancellations', 100.00);