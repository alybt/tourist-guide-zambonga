-- ===============================
-- LOCALLENS DATABASE SCHEMA
-- Hybrid Version - Preserving Location Hierarchy
-- ===============================

SET FOREIGN_KEY_CHECKS = 0;

-- Drop existing tables if they exist
DROP TABLE IF EXISTS Dispute_Evidence;
DROP TABLE IF EXISTS Disputes;
DROP TABLE IF EXISTS Booking_History;
DROP TABLE IF EXISTS Promo_Usage;
DROP TABLE IF EXISTS Promo_Codes;
DROP TABLE IF EXISTS Support_Ticket_Replies;
DROP TABLE IF EXISTS Support_Tickets;
DROP TABLE IF EXISTS Review_Helpful_Votes;
DROP TABLE IF EXISTS Guide_Blocked_Dates;
DROP TABLE IF EXISTS Guide_Availability;
DROP TABLE IF EXISTS Journal_Photos;
DROP TABLE IF EXISTS Journal_Tags;
DROP TABLE IF EXISTS Travel_Journal;
DROP TABLE IF EXISTS Favorites;
DROP TABLE IF EXISTS Notifications;
DROP TABLE IF EXISTS Messages;
DROP TABLE IF EXISTS Conversation_Participants;
DROP TABLE IF EXISTS Conversations;
DROP TABLE IF EXISTS Guide_Documents;
DROP TABLE IF EXISTS Platform_Settings;
DROP TABLE IF EXISTS Review_Image;
DROP TABLE IF EXISTS Rating;
DROP TABLE IF EXISTS Refund;
DROP TABLE IF EXISTS Category_Refund;
DROP TABLE IF EXISTS CategoryRefund_Name;
DROP TABLE IF EXISTS Payment_Transaction;
DROP TABLE IF EXISTS Method;
DROP TABLE IF EXISTS Method_Category;
DROP TABLE IF EXISTS Payment_Info;
DROP TABLE IF EXISTS Booking_Bundle;
DROP TABLE IF EXISTS Booking;
DROP TABLE IF EXISTS Companion;
DROP TABLE IF EXISTS Companion_Category;
DROP TABLE IF EXISTS Request_Package;
DROP TABLE IF EXISTS Tour_Package_Spots;
DROP TABLE IF EXISTS Tour_Package;
DROP TABLE IF EXISTS Tour_Spots_Images;
DROP TABLE IF EXISTS Tour_Spots;
DROP TABLE IF EXISTS Schedule;
DROP TABLE IF EXISTS Number_Of_People;
DROP TABLE IF EXISTS Pricing;
DROP TABLE IF EXISTS Guide_Languages;
DROP TABLE IF EXISTS Languages;
DROP TABLE IF EXISTS Guide;
DROP TABLE IF EXISTS Guide_License;
DROP TABLE IF EXISTS Admin;
DROP TABLE IF EXISTS Activity_View;
DROP TABLE IF EXISTS Activity_Log;
DROP TABLE IF EXISTS Action;
DROP TABLE IF EXISTS Account_Info;
DROP TABLE IF EXISTS Role;
DROP TABLE IF EXISTS User_Login;
DROP TABLE IF EXISTS Person;
DROP TABLE IF EXISTS Contact_Info;
DROP TABLE IF EXISTS Emergency_Info;
DROP TABLE IF EXISTS Address_Info;
DROP TABLE IF EXISTS Barangay;
DROP TABLE IF EXISTS City;
DROP TABLE IF EXISTS Province;
DROP TABLE IF EXISTS Region;
DROP TABLE IF EXISTS Phone_Number;
DROP TABLE IF EXISTS Country;
DROP TABLE IF EXISTS Name_Info;

SET FOREIGN_KEY_CHECKS = 1;

-- ===============================
-- LOCATION HIERARCHY (PRESERVED)
-- ===============================

-- Country Table
CREATE TABLE Country (
    country_ID         INT AUTO_INCREMENT PRIMARY KEY,
    country_name       VARCHAR(100) NOT NULL UNIQUE,
    country_codename   VARCHAR(10),
    country_codenumber VARCHAR(10),
    country_timezone   VARCHAR(50),
    created_at         TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_name (country_name),
    INDEX idx_code (country_codename)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Phone Number Table
CREATE TABLE Phone_Number (
    phone_ID     INT AUTO_INCREMENT PRIMARY KEY,
    country_ID   INT,
    phone_number VARCHAR(15) NOT NULL,
    phone_type   ENUM('Mobile','Home','Work','Emergency') DEFAULT 'Mobile',
    is_verified  TINYINT(1) DEFAULT 0,
    created_at   TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (country_ID) REFERENCES Country(country_ID),
    UNIQUE KEY unique_phone_per_country (country_ID, phone_number),
    INDEX idx_phone (phone_number)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Region Table
CREATE TABLE Region (
    region_ID   INT AUTO_INCREMENT PRIMARY KEY,
    region_name VARCHAR(100) NOT NULL,
    country_ID  INT NOT NULL,
    created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (country_ID) REFERENCES Country(country_ID) ON DELETE CASCADE,
    UNIQUE KEY unique_region_per_country (region_name, country_ID),
    INDEX idx_country (country_ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Province Table
CREATE TABLE Province (
    province_ID   INT AUTO_INCREMENT PRIMARY KEY,
    province_name VARCHAR(100) NOT NULL,
    region_ID     INT NOT NULL,
    created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (region_ID) REFERENCES Region(region_ID) ON DELETE CASCADE,
    UNIQUE KEY unique_province_per_region (province_name, region_ID),
    INDEX idx_region (region_ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- City Table
CREATE TABLE City (
    city_ID      INT AUTO_INCREMENT PRIMARY KEY,
    city_name    VARCHAR(100) NOT NULL,
    province_ID  INT NOT NULL,
    latitude     DECIMAL(10, 8),
    longitude    DECIMAL(11, 8),
    is_tourist_destination TINYINT(1) DEFAULT 0,
    created_at   TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (province_ID) REFERENCES Province(province_ID) ON DELETE CASCADE,
    UNIQUE KEY unique_city_per_province (city_name, province_ID),
    INDEX idx_province (province_ID),
    INDEX idx_coordinates (latitude, longitude),
    INDEX idx_tourist (is_tourist_destination)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Barangay Table
CREATE TABLE Barangay (
    barangay_ID   INT AUTO_INCREMENT PRIMARY KEY,
    barangay_name VARCHAR(100) NOT NULL,
    city_ID       INT NOT NULL,
    created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (city_ID) REFERENCES City(city_ID) ON DELETE CASCADE,
    UNIQUE KEY unique_barangay_per_city (barangay_name, city_ID),
    INDEX idx_city (city_ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Address Info Table
CREATE TABLE Address_Info (
    address_ID      INT AUTO_INCREMENT PRIMARY KEY,
    address_houseno VARCHAR(50) NOT NULL,
    address_street  VARCHAR(50) NOT NULL,
    barangay_ID     INT NOT NULL,
    postal_code     VARCHAR(20),
    address_line2   VARCHAR(255),
    landmark        VARCHAR(255),
    created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (barangay_ID) REFERENCES Barangay(barangay_ID) ON DELETE CASCADE,
    UNIQUE KEY unique_full_address (address_houseno, address_street, barangay_ID),
    INDEX idx_barangay (barangay_ID),
    INDEX idx_postal (postal_code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ===============================
-- EMERGENCY & CONTACT INFO
-- ===============================

-- Emergency Contact Info Table
CREATE TABLE Emergency_Info (
    emergency_ID           INT AUTO_INCREMENT PRIMARY KEY,
    emergency_Name         VARCHAR(225) NOT NULL,
    emergency_Relationship VARCHAR(225) NOT NULL,
    phone_ID               INT,
    emergency_email        VARCHAR(100),
    created_at             TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at             TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (phone_ID) REFERENCES Phone_Number(phone_ID) ON DELETE SET NULL,
    INDEX idx_phone (phone_ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Contact Info Table
CREATE TABLE Contact_Info (
    contactinfo_ID    INT AUTO_INCREMENT PRIMARY KEY,
    address_ID        INT,
    phone_ID          INT,
    contactinfo_email VARCHAR(100) NOT NULL UNIQUE,
    emergency_ID      INT,
    is_primary_phone  TINYINT(1) DEFAULT 1,
    is_email_verified TINYINT(1) DEFAULT 0,
    is_phone_verified TINYINT(1) DEFAULT 0,
    created_at        TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at        TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (address_ID) REFERENCES Address_Info(address_ID) ON DELETE SET NULL,
    FOREIGN KEY (phone_ID) REFERENCES Phone_Number(phone_ID) ON DELETE SET NULL,
    FOREIGN KEY (emergency_ID) REFERENCES Emergency_Info(emergency_ID) ON DELETE SET NULL,
    INDEX idx_email (contactinfo_email),
    INDEX idx_phone (phone_ID),
    INDEX idx_address (address_ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ===============================
-- PERSON & NAME INFO
-- ===============================

-- Name Info Table
CREATE TABLE Name_Info (
    name_ID     INT AUTO_INCREMENT PRIMARY KEY,
    name_first  VARCHAR(100) NOT NULL,
    name_second VARCHAR(225),
    name_middle VARCHAR(225),
    name_last   VARCHAR(225) NOT NULL,
    name_suffix VARCHAR(225),
    created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_full_name (name_first, name_last)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Person Table
CREATE TABLE Person (
    person_ID          INT AUTO_INCREMENT PRIMARY KEY,
    name_ID            INT,
    contactinfo_ID     INT,
    person_isPWD       TINYINT(4) NOT NULL DEFAULT 0,
    person_Nationality VARCHAR(225),
    person_Gender      ENUM('Male','Female','Other','Prefer not to say'),
    person_DateOfBirth DATE,
    profile_photo_url  VARCHAR(500),
    bio                TEXT,
    created_at         TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at         TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (name_ID) REFERENCES Name_Info(name_ID) ON DELETE CASCADE,
    FOREIGN KEY (contactinfo_ID) REFERENCES Contact_Info(contactinfo_ID) ON DELETE SET NULL,
    INDEX idx_name (name_ID),
    INDEX idx_contact (contactinfo_ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ===============================
-- USER AUTHENTICATION & ROLES
-- ===============================

-- User Login Table (Enhanced)
CREATE TABLE User_Login (
    user_ID                  INT AUTO_INCREMENT PRIMARY KEY,
    person_ID                INT,
    user_username            VARCHAR(100) NOT NULL UNIQUE,
    user_password            VARCHAR(255) NOT NULL,
    password_salt            VARCHAR(255),
    password_last_changed    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    failed_login_attempts    INT DEFAULT 0,
    account_locked_until     TIMESTAMP NULL,
    password_reset_token     VARCHAR(255),
    password_reset_expires   TIMESTAMP NULL,
    two_factor_enabled       TINYINT(1) DEFAULT 0,
    two_factor_secret        VARCHAR(255),
    created_at               TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at               TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (person_ID) REFERENCES Person(person_ID) ON DELETE CASCADE,
    INDEX idx_username (user_username),
    INDEX idx_reset_token (password_reset_token)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Role Table
CREATE TABLE Role (
    role_ID          INT AUTO_INCREMENT PRIMARY KEY,
    role_name        VARCHAR(100) NOT NULL UNIQUE,
    role_description TEXT,
    role_permissions JSON,
    created_at       TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Account Info Table (Enhanced)
CREATE TABLE Account_Info (
    account_ID           INT AUTO_INCREMENT PRIMARY KEY,
    user_ID              INT,
    role_ID              INT,
    account_status       ENUM('Active','Suspended','Pending','Inactive','Banned','Pending Verification') DEFAULT 'Pending',
    account_rating_score DECIMAL(3,2) DEFAULT 0.00,
    account_rating_count INT DEFAULT 0,
    account_created_at   TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    account_profilepic   VARCHAR(500) DEFAULT NULL,
    account_aboutme      TEXT DEFAULT NULL,
    account_bio          VARCHAR(255) DEFAULT NULL,
    account_nickname     VARCHAR(100) DEFAULT NULL,
    verification_status  ENUM('unverified','pending','verified','rejected') DEFAULT 'unverified',
    verification_date    TIMESTAMP NULL,
    last_login_at        TIMESTAMP NULL,
    login_count          INT DEFAULT 0,
    email_verified_at    TIMESTAMP NULL,
    phone_verified_at    TIMESTAMP NULL,
    preferred_language   VARCHAR(10) DEFAULT 'en',
    preferred_currency   VARCHAR(10) DEFAULT 'PHP',
    timezone             VARCHAR(50) DEFAULT 'Asia/Manila',
    updated_at           TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_ID) REFERENCES User_Login(user_ID) ON DELETE CASCADE,
    FOREIGN KEY (role_ID) REFERENCES Role(role_ID),
    INDEX idx_user (user_ID),
    INDEX idx_role (role_ID),
    INDEX idx_status (account_status),
    INDEX idx_rating (account_rating_score),
    INDEX idx_verification (verification_status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ===============================
-- ACTIVITY LOGGING
-- ===============================

-- Action Table
CREATE TABLE Action (
    action_ID          INT AUTO_INCREMENT PRIMARY KEY,
    action_name        VARCHAR(100) NOT NULL UNIQUE,
    action_description TEXT,
    action_category    VARCHAR(50),
    created_at         TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Activity Log Table (Enhanced)
CREATE TABLE Activity_Log (
    activity_ID          INT AUTO_INCREMENT PRIMARY KEY,
    account_ID           INT,
    action_ID            INT,
    activity_description TEXT,
    activity_details     JSON,
    ip_address           VARCHAR(45),
    user_agent           TEXT,
    activity_timestamp   TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (account_ID) REFERENCES Account_Info(account_ID) ON DELETE CASCADE,
    FOREIGN KEY (action_ID) REFERENCES Action(action_ID),
    INDEX idx_account_time (account_ID, activity_timestamp),
    INDEX idx_action (action_ID),
    INDEX idx_timestamp (activity_timestamp)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Activity View Table
CREATE TABLE Activity_View (
    activity_ID       INT NOT NULL,
    account_ID        INT NOT NULL,
    activity_isViewed TINYINT DEFAULT 0,
    viewed_at         TIMESTAMP NULL,
    PRIMARY KEY (account_ID, activity_ID),
    FOREIGN KEY (account_ID) REFERENCES Account_Info(account_ID) ON DELETE CASCADE,
    FOREIGN KEY (activity_ID) REFERENCES Activity_Log(activity_ID) ON DELETE CASCADE,
    INDEX idx_viewed (activity_isViewed)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ===============================
-- ADMIN MANAGEMENT
-- ===============================

-- Admin Table (Enhanced)
CREATE TABLE Admin (
    admin_ID               INT AUTO_INCREMENT PRIMARY KEY,
    account_ID             INT,
    admin_level            ENUM('Super Admin','Admin','Moderator') DEFAULT 'Moderator',
    admin_permissions      JSON,
    department             VARCHAR(100),
    can_verify_guides      TINYINT(1) DEFAULT 0,
    can_manage_disputes    TINYINT(1) DEFAULT 0,
    can_manage_refunds     TINYINT(1) DEFAULT 0,
    can_manage_content     TINYINT(1) DEFAULT 0,
    can_manage_users       TINYINT(1) DEFAULT 0,
    last_active_at         TIMESTAMP NULL,
    admin_created_at       TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (account_ID) REFERENCES Account_Info(account_ID) ON DELETE CASCADE,
    INDEX idx_account (account_ID),
    INDEX idx_level (admin_level),
    INDEX idx_active (last_active_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ===============================
-- GUIDE SYSTEM
-- ===============================

-- Guide License Table
CREATE TABLE Guide_License (
    license_ID                  INT AUTO_INCREMENT PRIMARY KEY,
    license_number              VARCHAR(100) NOT NULL UNIQUE,
    license_type                VARCHAR(100),
    license_created_date        TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    license_issued_date         DATE,
    license_issued_by           VARCHAR(225),
    license_expiry_date         DATE,
    license_verification_status ENUM('Pending','Revoked','Verified','Active','Expired') NOT NULL DEFAULT 'Pending',
    verified_by                 INT,
    verified_at                 TIMESTAMP NULL,
    document_url                VARCHAR(500),
    notes                       TEXT,
    FOREIGN KEY (verified_by) REFERENCES Admin(admin_ID) ON DELETE SET NULL,
    INDEX idx_status (license_verification_status),
    INDEX idx_expiry (license_expiry_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Languages Table (Expanded)
CREATE TABLE Languages (
    languages_ID          INT AUTO_INCREMENT PRIMARY KEY,
    languages_name        VARCHAR(100) NOT NULL UNIQUE,
    languages_native_name VARCHAR(100),
    languages_code        VARCHAR(10),
    is_active             TINYINT(1) DEFAULT 1,
    created_at            TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Guide Table (Enhanced)
CREATE TABLE Guide (
    guide_ID                INT AUTO_INCREMENT PRIMARY KEY,
    account_ID              INT,
    license_ID              INT,
    guide_bio               TEXT,
    guide_experience_years  INT,
    guide_hourly_rate       DECIMAL(10,2),
    guide_daily_rate        DECIMAL(10,2),
    guide_status            ENUM('Available','Busy','Unavailable','On Leave') DEFAULT 'Available',
    guide_verified          TINYINT(1) DEFAULT 0,
    guide_verified_date     TIMESTAMP NULL,
    total_tours_completed   INT DEFAULT 0,
    total_earnings          DECIMAL(10,2) DEFAULT 0.00,
    cancellation_rate       DECIMAL(5,2) DEFAULT 0.00,
    response_time_hours     INT,
    acceptance_rate         DECIMAL(5,2) DEFAULT 0.00,
    service_area_city_ID    INT,
    max_group_size          INT DEFAULT 10,
    created_at              TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at              TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (account_ID) REFERENCES Account_Info(account_ID) ON DELETE CASCADE,
    FOREIGN KEY (license_ID) REFERENCES Guide_License(license_ID) ON DELETE SET NULL,
    FOREIGN KEY (service_area_city_ID) REFERENCES City(city_ID) ON DELETE SET NULL,
    INDEX idx_account (account_ID),
    INDEX idx_status (guide_status),
    INDEX idx_verified (guide_verified),
    INDEX idx_service_area (service_area_city_ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Guide Languages Junction Table
CREATE TABLE Guide_Languages (
    guide_language_ID  INT AUTO_INCREMENT PRIMARY KEY,
    guide_ID           INT NOT NULL,
    languages_ID       INT NOT NULL,
    proficiency_level  ENUM('Basic','Conversational','Fluent','Native') DEFAULT 'Conversational',
    is_primary         TINYINT(1) DEFAULT 0,
    FOREIGN KEY (guide_ID) REFERENCES Guide(guide_ID) ON DELETE CASCADE,
    FOREIGN KEY (languages_ID) REFERENCES Languages(languages_ID) ON DELETE CASCADE,
    UNIQUE KEY unique_guide_language (guide_ID, languages_ID),
    INDEX idx_guide (guide_ID),
    INDEX idx_language (languages_ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Guide Documents Table
CREATE TABLE Guide_Documents (
    document_ID          INT AUTO_INCREMENT PRIMARY KEY,
    guide_ID             INT NOT NULL,
    document_type        ENUM('id','license','insurance','certification','background_check','business_permit') NOT NULL,
    document_name        VARCHAR(255) NOT NULL,
    document_number      VARCHAR(100),
    document_url         VARCHAR(500) NOT NULL,
    verification_status  ENUM('pending','verified','rejected','expired') DEFAULT 'pending',
    verified_by          INT,
    verified_at          TIMESTAMP NULL,
    rejection_reason     TEXT,
    expiry_date          DATE,
    uploaded_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at           TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (guide_ID) REFERENCES Guide(guide_ID) ON DELETE CASCADE,
    FOREIGN KEY (verified_by) REFERENCES Admin(admin_ID) ON DELETE SET NULL,
    INDEX idx_guide_status (guide_ID, verification_status),
    INDEX idx_guide_type (guide_ID, document_type),
    INDEX idx_expiry (expiry_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ===============================
-- TOUR PACKAGE PRICING
-- ===============================

-- Pricing Table
CREATE TABLE Pricing (
    pricing_ID            INT AUTO_INCREMENT PRIMARY KEY,
    pricing_currency      VARCHAR(10) NOT NULL DEFAULT 'PHP',
    pricing_foradult      DECIMAL(10,2) NOT NULL,
    pricing_forchild      DECIMAL(10,2),
    pricing_foryoungadult DECIMAL(10,2),
    pricing_forsenior     DECIMAL(10,2),
    pricing_forpwd        DECIMAL(10,2),
    include_meal          TINYINT(1) DEFAULT 0,
    pricing_mealfee       DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    transport_fee         DECIMAL(10,2) DEFAULT 0.00,
    pricing_discount      DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    discount_type         ENUM('percentage','fixed') DEFAULT 'percentage',
    created_at            TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at            TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_currency (pricing_currency)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Number of People Table
CREATE TABLE Number_Of_People (
    numberofpeople_ID      INT AUTO_INCREMENT PRIMARY KEY,
    pricing_ID             INT,
    numberofpeople_minimum INT DEFAULT 1,
    numberofpeople_maximum INT NOT NULL,
    numberofpeople_based   VARCHAR(50) NOT NULL,
    created_at             TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (pricing_ID) REFERENCES Pricing(pricing_ID) ON DELETE CASCADE,
    INDEX idx_pricing (pricing_ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Schedule Table
CREATE TABLE Schedule (
    schedule_ID       INT AUTO_INCREMENT PRIMARY KEY,
    numberofpeople_ID INT,
    schedule_days     INT NOT NULL DEFAULT 1,
    schedule_hours    INT,
    start_time        TIME,
    end_time          TIME,
    is_flexible       TINYINT(1) DEFAULT 0,
    created_at        TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (numberofpeople_ID) REFERENCES Number_Of_People(numberofpeople_ID) ON DELETE CASCADE,
    INDEX idx_people (numberofpeople_ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ===============================
-- TOUR SPOTS
-- ===============================

-- Tour Spots Table (Enhanced)
CREATE TABLE Tour_Spots (
    spots_ID          INT AUTO_INCREMENT PRIMARY KEY,
    spots_name        VARCHAR(225) NOT NULL,
    spots_category    ENUM('Historical','Natural','Cultural','Adventure','Religious','Entertainment','Food','Shopping','Beach','Mountain') NOT NULL,
    spots_description TEXT,
    spots_address     VARCHAR(500) NOT NULL,
    city_ID           INT,
    spots_googlelink  VARCHAR(500),
    latitude          DECIMAL(10, 8),
    longitude         DECIMAL(11, 8),
    admission_fee     DECIMAL(10,2),
    opening_hours     VARCHAR(255),
    best_visit_time   VARCHAR(100),
    accessibility_info TEXT,
    spots_rating      DECIMAL(3,2) DEFAULT 0.00,
    spots_rating_count INT DEFAULT 0,
    is_active         TINYINT(1) DEFAULT 1,
    created_at        TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at        TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (city_ID) REFERENCES City(city_ID) ON DELETE SET NULL,
    INDEX idx_city (city_ID),
    INDEX idx_category (spots_category),
    INDEX idx_rating (spots_rating),
    INDEX idx_active (is_active)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Tour Spots Images Table
CREATE TABLE Tour_Spots_Images (
    spotsimage_ID   INT AUTO_INCREMENT PRIMARY KEY,
    spotsimage_PATH VARCHAR(500) NOT NULL,
    spots_ID        INT,
    image_caption   TEXT,
    image_order     INT DEFAULT 0,
    is_primary      TINYINT(1) DEFAULT 0,
    uploaded_at     TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (spots_ID) REFERENCES Tour_Spots(spots_ID) ON DELETE CASCADE,
    INDEX idx_spot (spots_ID),
    INDEX idx_order (spots_ID, image_order)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ===============================
-- TOUR PACKAGES
-- ===============================

-- Tour Package Table (Enhanced)
CREATE TABLE Tour_Package (
    tourpackage_ID        INT AUTO_INCREMENT PRIMARY KEY,
    tourpackage_name      VARCHAR(225) NOT NULL,
    tourpackage_desc      TEXT,
    tourpackage_status    ENUM('Active','Inactive','Draft','Deleted','Rejected by the Admin','Pending Approval') NOT NULL DEFAULT 'Draft',
    guide_ID              INT,
    schedule_ID           INT,
    difficulty_level      ENUM('Easy','Moderate','Challenging','Difficult') DEFAULT 'Easy',
    tourpackage_photo_url VARCHAR(500),
    inclusion_list        TEXT,
    exclusion_list        TEXT,
    what_to_bring         TEXT,
    cancellation_policy   TEXT,
    meeting_point         TEXT,
    meeting_point_city_ID INT,
    view_count            INT DEFAULT 0,
    booking_count         INT DEFAULT 0,
    average_rating        DECIMAL(3,2) DEFAULT 0.00,
    is_featured           TINYINT(1) DEFAULT 0,
    is_instant_booking    TINYINT(1) DEFAULT 0,
    created_at            TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at            TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (guide_ID) REFERENCES Guide(guide_ID) ON DELETE SET NULL ON UPDATE CASCADE,
    FOREIGN KEY (schedule_ID) REFERENCES Schedule(schedule_ID) ON DELETE SET NULL ON UPDATE CASCADE,
    FOREIGN KEY (meeting_point_city_ID) REFERENCES City(city_ID) ON DELETE SET NULL,
    INDEX idx_guide (guide_ID),
    INDEX idx_status (tourpackage_status),
    INDEX idx_featured (is_featured),
    INDEX idx_rating (average_rating),
    INDEX idx_city (meeting_point_city_ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Tour Package Spots Table
CREATE TABLE Tour_Package_Spots (
    packagespot_ID          INT AUTO_INCREMENT PRIMARY KEY,
    tourpackage_ID          INT NOT NULL,
    spots_ID                INT,
    packagespot_activityname VARCHAR(255),
    packagespot_description  TEXT,
    packagespot_starttime    TIME,
    packagespot_endtime      TIME,
    packagespot_day          INT NOT NULL DEFAULT 1,
    packagespot_order        INT DEFAULT 0,
    duration_minutes         INT,
    FOREIGN KEY (tourpackage_ID) REFERENCES Tour_Package(tourpackage_ID) ON DELETE CASCADE,
    FOREIGN KEY (spots_ID) REFERENCES Tour_Spots(spots_ID) ON DELETE SET NULL,
    INDEX idx_package (tourpackage_ID),
    INDEX idx_spot (spots_ID),
    INDEX idx_day_order (tourpackage_ID, packagespot_day, packagespot_order)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Request Package Table
CREATE TABLE Request_Package (
    request_ID         INT AUTO_INCREMENT PRIMARY KEY,
    tourpackage_ID     INT,
    requested_by       INT,
    request_status     ENUM('Pending','Approved','Rejected','Needs Revision') NOT NULL DEFAULT 'Pending',
    rejection_reason   TEXT,
    admin_notes        TEXT,
    reviewed_by        INT,
    request_created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    request_updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    reviewed_at        TIMESTAMP NULL,
    FOREIGN KEY (tourpackage_ID) REFERENCES Tour_Package(tourpackage_ID) ON DELETE CASCADE,
    FOREIGN KEY (requested_by) REFERENCES Guide(guide_ID) ON DELETE SET NULL,
    FOREIGN KEY (reviewed_by) REFERENCES Admin(admin_ID) ON DELETE SET NULL,
    INDEX idx_package (tourpackage_ID),
    INDEX idx_status (request_status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ===============================
-- BOOKING SYSTEM
-- ===============================

-- Companion Category Table
CREATE TABLE Companion_Category (
    companion_category_ID   INT AUTO_INCREMENT PRIMARY KEY,
    companion_category_name ENUM('Infant','Child','Young Adult','Adult','Senior','PWD') NOT NULL UNIQUE,
    age_range_min           INT,
    age_range_max           INT,
    description             TEXT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Companion Table
CREATE TABLE Companion (
    companion_ID          INT AUTO_INCREMENT PRIMARY KEY,
    companion_name        VARCHAR(225) NOT NULL,
    companion_age         INT,
    companion_category_ID INT,
    special_needs         TEXT,
    created_at            TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (companion_category_ID) REFERENCES Companion_Category(companion_category_ID),
    INDEX idx_category (companion_category_ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Booking Table (Enhanced)
CREATE TABLE Booking (
    booking_ID             INT AUTO_INCREMENT PRIMARY KEY,
    tourist_ID             INT,
    booking_isselfincluded TINYINT(4) DEFAULT 0,
    booking_status         ENUM('Pending for Payment','Pending for Approval','Approved','In Progress','Completed','Cancelled','Cancelled - No Refund','Refunded','Failed','Rejected by the Guide','Booking Expired — Payment Not Completed','Booking Expired — Guide Did Not Confirm in Time') NOT NULL DEFAULT 'Pending for Payment',
    booking_created_at     TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    tourpackage_ID         INT,
    booking_start_date     DATE NOT NULL,
    booking_end_date       DATE NOT NULL,
    booking_start_time     TIME,
    booking_end_time       TIME,
    number_of_participants INT NOT NULL DEFAULT 1,
    special_requests       TEXT,
    pickup_location        TEXT,
    dropoff_location       TEXT,
    booking_notes          TEXT,
    itinerary_sent         TINYINT(1) DEFAULT 0,
    itinerary_sent_at      DATETIME,
    confirmed_at           TIMESTAMP NULL,
    cancelled_at           TIMESTAMP NULL,
    cancellation_reason    TEXT,
    cancelled_by           INT,
    updated_at             TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (tourpackage_ID) REFERENCES Tour_Package(tourpackage_ID),
    FOREIGN KEY (tourist_ID) REFERENCES Account_Info(account_ID) ON DELETE CASCADE,
    FOREIGN KEY (cancelled_by) REFERENCES Account_Info(account_ID) ON DELETE SET NULL,
    INDEX idx_tourist (tourist_ID),
    INDEX idx_package (tourpackage_ID),
    INDEX idx_status (booking_status),
    INDEX idx_dates (booking_start_date, booking_end_date),
    INDEX idx_created (booking_created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Booking Bundle Table
CREATE TABLE Booking_Bundle (
    bookingbundle_ID INT AUTO_INCREMENT PRIMARY KEY,
    booking_ID       INT,
    companion_ID     INT,
    FOREIGN KEY (booking_ID) REFERENCES Booking(booking_ID) ON DELETE CASCADE,
    FOREIGN KEY (companion_ID) REFERENCES Companion(companion_ID),
    INDEX idx_booking (booking_ID),
    INDEX idx_companion (companion_ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Booking History Table
CREATE TABLE Booking_History (
    history_ID          INT AUTO_INCREMENT PRIMARY KEY,
    booking_ID          INT NOT NULL,
    modified_by         INT NOT NULL,
    modification_type   ENUM('created','status_change','date_change','participant_change','cancellation','refund','admin_action') NOT NULL,
    field_changed       VARCHAR(100),
    old_value           TEXT,
    new_value           TEXT,
    notes               TEXT,
    ip_address          VARCHAR(45),
    created_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (booking_ID) REFERENCES Booking(booking_ID) ON DELETE CASCADE,
    FOREIGN KEY (modified_by) REFERENCES Account_Info(account_ID) ON DELETE CASCADE,
    INDEX idx_booking (booking_ID, created_at),
    INDEX idx_modified_by (modified_by),
    INDEX idx_type (modification_type)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ===============================
-- PAYMENT SYSTEM
-- ===============================

-- Payment Info Table (Enhanced)
CREATE TABLE Payment_Info (
    paymentinfo_ID           INT AUTO_INCREMENT PRIMARY KEY,
    booking_ID               INT,
    paymentinfo_subtotal     DECIMAL(10,2) NOT NULL,
    paymentinfo_tax          DECIMAL(10,2) DEFAULT 0.00,
    paymentinfo_service_fee  DECIMAL(10,2) DEFAULT 0.00,
    paymentinfo_discount     DECIMAL(10,2) DEFAULT 0.00,
    paymentinfo_total_amount DECIMAL(10,2) NOT NULL,
    promo_code_used          VARCHAR(50),
    payment_status           ENUM('Pending','Paid','Partially Paid','Failed','Refunded','Cancelled') DEFAULT 'Pending',
    paymentinfo_date         TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    paid_at                  TIMESTAMP NULL,
    FOREIGN KEY (booking_ID) REFERENCES Booking(booking_ID) ON DELETE CASCADE,
    INDEX idx_booking (booking_ID),
    INDEX idx_status (payment_status),
    INDEX idx_date (paymentinfo_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Method Category Table (Enhanced)
CREATE TABLE Method_Category (
    methodcategory_ID             INT AUTO_INCREMENT PRIMARY KEY,
    methodcategory_name           VARCHAR(100) NOT NULL UNIQUE,
    methodcategory_type           VARCHAR(100) NOT NULL,
    methodcategory_processing_fee DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    methodcategory_is_active      TINYINT(1) DEFAULT 1,
    payment_gateway               VARCHAR(100),
    requires_verification         TINYINT(1) DEFAULT 0,
    created_at                    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_type (methodcategory_type),
    INDEX idx_active (methodcategory_is_active)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Method Table
CREATE TABLE Method (
    method_ID          INT AUTO_INCREMENT PRIMARY KEY,
    account_ID         INT,
    methodcategory_ID  INT,
    method_amount      DECIMAL(10,2),
    method_currency    VARCHAR(10) DEFAULT 'PHP',
    method_cardnumber  VARCHAR(20),
    method_expmonth    VARCHAR(2),
    method_expyear     VARCHAR(4),
    method_cvc         VARCHAR(4),
    method_name        VARCHAR(100) NOT NULL,
    method_email       VARCHAR(100) NOT NULL,
    method_line1       VARCHAR(150),
    method_city        VARCHAR(100),
    method_postalcode  VARCHAR(20),
    method_country     VARCHAR(10),
    method_status      ENUM('Active','Inactive','Expired') DEFAULT 'Active',
    is_default         TINYINT(1) DEFAULT 0,
    method_created_at  DATETIME DEFAULT CURRENT_TIMESTAMP,
    phone_ID           INT,
    FOREIGN KEY (account_ID) REFERENCES Account_Info(account_ID) ON DELETE CASCADE,
    FOREIGN KEY (methodcategory_ID) REFERENCES Method_Category(methodcategory_ID),
    FOREIGN KEY (phone_ID) REFERENCES Phone_Number(phone_ID) ON DELETE SET NULL ON UPDATE CASCADE,
    INDEX idx_account (account_ID),
    INDEX idx_category (methodcategory_ID),
    INDEX idx_status (method_status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Payment Transaction Table (Enhanced)
CREATE TABLE Payment_Transaction (
    transaction_ID           INT AUTO_INCREMENT PRIMARY KEY,
    paymongo_intent_id       VARCHAR(100),
    paymentinfo_ID           INT,
    method_ID                INT,
    transaction_amount       DECIMAL(10,2) NOT NULL,
    transaction_currency     VARCHAR(10) DEFAULT 'PHP',
    transaction_status       ENUM('Pending','Processing','Completed','Failed','Cancelled','Refunded') DEFAULT 'Pending',
    transaction_reference    VARCHAR(100) UNIQUE,
    payment_gateway          VARCHAR(100),
    gateway_transaction_id   VARCHAR(255),
    gateway_response         TEXT,
    transaction_created_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    transaction_updated_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    completed_at             TIMESTAMP NULL,
    paymongo_refund_id       VARCHAR(100),
    FOREIGN KEY (paymentinfo_ID) REFERENCES Payment_Info(paymentinfo_ID) ON DELETE CASCADE,
    FOREIGN KEY (method_ID) REFERENCES Method(method_ID),
    INDEX idx_payment (paymentinfo_ID),
    INDEX idx_status (transaction_status),
    INDEX idx_reference (transaction_reference),
    INDEX idx_date (transaction_created_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Category Refund Name Table
CREATE TABLE CategoryRefund_Name (
    categoryrefundname_ID   INT AUTO_INCREMENT PRIMARY KEY,
    categoryrefundname_name VARCHAR(225) NOT NULL,
    description             TEXT,
    refund_percentage       DECIMAL(5,2),
    created_at              TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Category Refund Table
CREATE TABLE Category_Refund (
    categoryrefund_ID     INT AUTO_INCREMENT PRIMARY KEY,
    categoryrefundname_ID INT,
    role_ID               INT,
    applies_before_hours  INT,
    created_at            TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (categoryrefundname_ID) REFERENCES CategoryRefund_Name(categoryrefundname_ID),
    FOREIGN KEY (role_ID) REFERENCES Role(role_ID),
    INDEX idx_category (categoryrefundname_ID),
    INDEX idx_role (role_ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Refund Table (Enhanced)
CREATE TABLE Refund (
    refund_ID             INT AUTO_INCREMENT PRIMARY KEY,
    paymongo_refund_id    VARCHAR(100),
    transaction_ID        INT,
    categoryrefund_ID     INT,
    refund_reason         TEXT NOT NULL,
    refund_status         ENUM('Pending','Processing','Approved','Completed','Rejected','Failed') NOT NULL DEFAULT 'Pending',
    refund_requested_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    refund_approval_date  TIMESTAMP NULL,
    refund_completed_date TIMESTAMP NULL,
    refund_processingfee  DECIMAL(10,2) DEFAULT 0.00,
    refund_refundfee      DECIMAL(10,2) DEFAULT 0.00,
    refund_total_amount   DECIMAL(10,2) NOT NULL,
    processed_by          INT,
    rejection_reason      TEXT,
    FOREIGN KEY (transaction_ID) REFERENCES Payment_Transaction(transaction_ID) ON DELETE CASCADE,
    FOREIGN KEY (categoryrefund_ID) REFERENCES Category_Refund(categoryrefund_ID),
    FOREIGN KEY (processed_by) REFERENCES Admin(admin_ID) ON DELETE SET NULL,
    INDEX idx_transaction (transaction_ID),
    INDEX idx_status (refund_status),
    INDEX idx_date (refund_requested_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ===============================
-- RATING & REVIEW SYSTEM
-- ===============================

-- Rating Table (Enhanced)
CREATE TABLE Rating (
    rating_ID                INT AUTO_INCREMENT PRIMARY KEY,
    booking_ID               INT,
    rater_account_ID         INT,
    rating_type              ENUM('Tourist','Guide','Tour Spots','Tour Package') NOT NULL,
    rating_account_ID        INT,
    rating_tourpackage_ID    INT,
    rating_tourspots_ID      INT,
    rating_value             DECIMAL(2,1) NOT NULL CHECK (rating_value BETWEEN 1 AND 5),
    knowledge_rating         DECIMAL(2,1) CHECK (knowledge_rating BETWEEN 1 AND 5),
    communication_rating     DECIMAL(2,1) CHECK (communication_rating BETWEEN 1 AND 5),
    value_rating             DECIMAL(2,1) CHECK (value_rating BETWEEN 1 AND 5),
    professionalism_rating   DECIMAL(2,1) CHECK (professionalism_rating BETWEEN 1 AND 5),
    rating_description       TEXT,
    helpful_count            INT DEFAULT 0,
    response_text            TEXT,
    response_date            TIMESTAMP NULL,
    is_verified              TINYINT(1) DEFAULT 0,
    is_featured              TINYINT(1) DEFAULT 0,
    rating_status            ENUM('Active','Hidden','Flagged','Removed') DEFAULT 'Active',
    rating_date              TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (booking_ID) REFERENCES Booking(booking_ID) ON DELETE SET NULL,
    FOREIGN KEY (rater_account_ID) REFERENCES Account_Info(account_ID) ON DELETE CASCADE,
    FOREIGN KEY (rating_account_ID) REFERENCES Account_Info(account_ID),
    FOREIGN KEY (rating_tourpackage_ID) REFERENCES Tour_Package(tourpackage_ID),
    FOREIGN KEY (rating_tourspots_ID) REFERENCES Tour_Spots(spots_ID),
    INDEX idx_booking (booking_ID),
    INDEX idx_rater (rater_account_ID),
    INDEX idx_type (rating_type),
    INDEX idx_value (rating_value),
    INDEX idx_helpful (helpful_count),
    INDEX idx_status (rating_status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Review Image Table
CREATE TABLE Review_Image (
    review_ID         INT AUTO_INCREMENT PRIMARY KEY,
    rating_ID         INT,
    review_image_path VARCHAR(255) NOT NULL,
    image_order       INT DEFAULT 0,
    review_created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (rating_ID) REFERENCES Rating(rating_ID) ON DELETE CASCADE,
    INDEX idx_rating (rating_ID),
    INDEX idx_order (rating_ID, image_order)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Review Helpful Votes Table
CREATE TABLE Review_Helpful_Votes (
    vote_ID    INT AUTO_INCREMENT PRIMARY KEY,
    rating_ID  INT NOT NULL,
    account_ID INT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (rating_ID) REFERENCES Rating(rating_ID) ON DELETE CASCADE,
    FOREIGN KEY (account_ID) REFERENCES Account_Info(account_ID) ON DELETE CASCADE,
    UNIQUE KEY unique_vote (rating_ID, account_ID),
    INDEX idx_rating (rating_ID),
    INDEX idx_account (account_ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ===============================
-- NEW FEATURES FROM ANALYSIS
-- ===============================

-- Conversations Table
CREATE TABLE Conversations (
    conversation_ID   INT AUTO_INCREMENT PRIMARY KEY,
    conversation_type ENUM('direct','group','support') DEFAULT 'direct',
    conversation_title VARCHAR(255),
    created_at        TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at        TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    last_message_at   TIMESTAMP NULL,
    INDEX idx_last_message (last_message_at),
    INDEX idx_type (conversation_type)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Conversation Participants Table
CREATE TABLE Conversation_Participants (
    participant_ID        INT AUTO_INCREMENT PRIMARY KEY,
    conversation_ID       INT NOT NULL,
    account_ID            INT NOT NULL,
    joined_at             TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    left_at               TIMESTAMP NULL,
    is_active             TINYINT(1) DEFAULT 1,
    unread_count          INT DEFAULT 0,
    last_read_message_ID  INT,
    notification_enabled  TINYINT(1) DEFAULT 1,
    FOREIGN KEY (conversation_ID) REFERENCES Conversations(conversation_ID) ON DELETE CASCADE,
    FOREIGN KEY (account_ID) REFERENCES Account_Info(account_ID) ON DELETE CASCADE,
    UNIQUE KEY unique_participant (conversation_ID, account_ID),
    INDEX idx_account (account_ID),
    INDEX idx_conversation (conversation_ID),
    INDEX idx_unread (unread_count),
    INDEX idx_active (is_active)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Messages Table
CREATE TABLE Messages (
    message_ID          INT AUTO_INCREMENT PRIMARY KEY,
    conversation_ID     INT NOT NULL,
    sender_account_ID   INT NOT NULL,
    message_text        TEXT,
    message_type        ENUM('text','image','file','system','booking_request','booking_update') DEFAULT 'text',
    attachment_url      VARCHAR(500),
    attachment_name     VARCHAR(255),
    attachment_size     INT,
    related_booking_ID  INT,
    is_read             TINYINT(1) DEFAULT 0,
    is_deleted          TINYINT(1) DEFAULT 0,
    is_edited           TINYINT(1) DEFAULT 0,
    edited_at           TIMESTAMP NULL,
    created_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (conversation_ID) REFERENCES Conversations(conversation_ID) ON DELETE CASCADE,
    FOREIGN KEY (sender_account_ID) REFERENCES Account_Info(account_ID) ON DELETE CASCADE,
    FOREIGN KEY (related_booking_ID) REFERENCES Booking(booking_ID) ON DELETE SET NULL,
    INDEX idx_conversation (conversation_ID, created_at),
    INDEX idx_sender (sender_account_ID),
    INDEX idx_read (is_read),
    INDEX idx_deleted (is_deleted)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Notifications Table
CREATE TABLE Notifications (
    notification_ID      INT AUTO_INCREMENT PRIMARY KEY,
    account_ID           INT NOT NULL,
    notification_type    ENUM('booking','message','review','payment','system','guide_verification','dispute','promo','reminder') NOT NULL,
    notification_title   VARCHAR(255) NOT NULL,
    notification_message TEXT NOT NULL,
    related_id           INT,
    related_type         VARCHAR(50),
    action_url           VARCHAR(500),
    action_label         VARCHAR(100),
    priority             ENUM('low','normal','high','urgent') DEFAULT 'normal',
    is_read              TINYINT(1) DEFAULT 0,
    is_archived          TINYINT(1) DEFAULT 0,
    created_at           TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    read_at              TIMESTAMP NULL,
    expires_at           TIMESTAMP NULL,
    FOREIGN KEY (account_ID) REFERENCES Account_Info(account_ID) ON DELETE CASCADE,
    INDEX idx_account_unread (account_ID, is_read),
    INDEX idx_account_archived (account_ID, is_archived),
    INDEX idx_created (created_at),
    INDEX idx_type (notification_type),
    INDEX idx_priority (priority)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Favorites Table
CREATE TABLE Favorites (
    favorite_ID     INT AUTO_INCREMENT PRIMARY KEY,
    account_ID      INT NOT NULL,
    favorite_type   ENUM('guide','package','destination') NOT NULL,
    guide_ID        INT,
    tourpackage_ID  INT,
    spots_ID        INT,
    notes           TEXT,
    created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (account_ID) REFERENCES Account_Info(account_ID) ON DELETE CASCADE,
    FOREIGN KEY (guide_ID) REFERENCES Guide(guide_ID) ON DELETE CASCADE,
    FOREIGN KEY (tourpackage_ID) REFERENCES Tour_Package(tourpackage_ID) ON DELETE CASCADE,
    FOREIGN KEY (spots_ID) REFERENCES Tour_Spots(spots_ID) ON DELETE CASCADE,
    UNIQUE KEY unique_favorite (account_ID, favorite_type, guide_ID, tourpackage_ID, spots_ID),
    INDEX idx_account (account_ID),
    INDEX idx_type (favorite_type),
    INDEX idx_guide (guide_ID),
    INDEX idx_package (tourpackage_ID),
    INDEX idx_spot (spots_ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Travel Journal Table
CREATE TABLE Travel_Journal (
    journal_ID      INT AUTO_INCREMENT PRIMARY KEY,
    account_ID      INT NOT NULL,
    booking_ID      INT,
    journal_title   VARCHAR(255) NOT NULL,
    journal_content TEXT NOT NULL,
    journal_date    DATE NOT NULL,
    city_ID         INT,
    weather         VARCHAR(50),
    mood            ENUM('Amazing','Great','Good','Okay','Disappointing') DEFAULT 'Good',
    is_public       TINYINT(1) DEFAULT 0,
    view_count      INT DEFAULT 0,
    like_count      INT DEFAULT 0,
    created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (account_ID) REFERENCES Account_Info(account_ID) ON DELETE CASCADE,
    FOREIGN KEY (booking_ID) REFERENCES Booking(booking_ID) ON DELETE SET NULL,
    FOREIGN KEY (city_ID) REFERENCES City(city_ID) ON DELETE SET NULL,
    INDEX idx_account (account_ID),
    INDEX idx_booking (booking_ID),
    INDEX idx_date (journal_date),
    INDEX idx_public (is_public),
    INDEX idx_city (city_ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Journal Tags Table
CREATE TABLE Journal_Tags (
    tag_ID     INT AUTO_INCREMENT PRIMARY KEY,
    journal_ID INT NOT NULL,
    tag_name   VARCHAR(50) NOT NULL,
    FOREIGN KEY (journal_ID) REFERENCES Travel_Journal(journal_ID) ON DELETE CASCADE,
    INDEX idx_journal (journal_ID),
    INDEX idx_tag (tag_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Journal Photos Table
CREATE TABLE Journal_Photos (
    photo_ID      INT AUTO_INCREMENT PRIMARY KEY,
    journal_ID    INT NOT NULL,
    photo_url     VARCHAR(500) NOT NULL,
    photo_caption TEXT,
    photo_order   INT DEFAULT 0,
    uploaded_at   TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (journal_ID) REFERENCES Travel_Journal(journal_ID) ON DELETE CASCADE,
    INDEX idx_journal (journal_ID),
    INDEX idx_order (journal_ID, photo_order)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Guide Availability Table
CREATE TABLE Guide_Availability (
    availability_ID   INT AUTO_INCREMENT PRIMARY KEY,
    guide_ID          INT NOT NULL,
    date              DATE NOT NULL,
    time_slot_start   TIME NOT NULL,
    time_slot_end     TIME NOT NULL,
    is_available      TINYINT(1) DEFAULT 1,
    is_booked         TINYINT(1) DEFAULT 0,
    booking_ID        INT,
    max_bookings      INT DEFAULT 1,
    current_bookings  INT DEFAULT 0,
    notes             TEXT,
    created_at        TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at        TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (guide_ID) REFERENCES Guide(guide_ID) ON DELETE CASCADE,
    FOREIGN KEY (booking_ID) REFERENCES Booking(booking_ID) ON DELETE SET NULL,
    UNIQUE KEY unique_timeslot (guide_ID, date, time_slot_start, time_slot_end),
    INDEX idx_guide_date (guide_ID, date),
    INDEX idx_available (is_available),
    INDEX idx_booked (is_booked)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Guide Blocked Dates Table
CREATE TABLE Guide_Blocked_Dates (
    blocked_ID INT AUTO_INCREMENT PRIMARY KEY,
    guide_ID   INT NOT NULL,
    start_date DATE NOT NULL,
    end_date   DATE NOT NULL,
    block_type ENUM('vacation','personal','maintenance','other') DEFAULT 'personal',
    reason     TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (guide_ID) REFERENCES Guide(guide_ID) ON DELETE CASCADE,
    INDEX idx_guide_dates (guide_ID, start_date, end_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Support Tickets Table
CREATE TABLE Support_Tickets (
    ticket_ID           INT AUTO_INCREMENT PRIMARY KEY,
    ticket_number       VARCHAR(50) UNIQUE NOT NULL,
    account_ID          INT NOT NULL,
    assigned_admin_ID   INT,
    ticket_subject      VARCHAR(255) NOT NULL,
    ticket_message      TEXT NOT NULL,
    ticket_category     ENUM('payment','booking','technical','account','guide_verification','dispute','refund','other') NOT NULL,
    ticket_priority     ENUM('low','medium','high','urgent') DEFAULT 'medium',
    ticket_status       ENUM('open','in_progress','waiting_customer','resolved','closed') DEFAULT 'open',
    related_booking_ID  INT,
    satisfaction_rating INT,
    created_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    resolved_at         TIMESTAMP NULL,
    closed_at           TIMESTAMP NULL,
    FOREIGN KEY (account_ID) REFERENCES Account_Info(account_ID) ON DELETE CASCADE,
    FOREIGN KEY (assigned_admin_ID) REFERENCES Admin(admin_ID) ON DELETE SET NULL,
    FOREIGN KEY (related_booking_ID) REFERENCES Booking(booking_ID) ON DELETE SET NULL,
    INDEX idx_account (account_ID),
    INDEX idx_assigned (assigned_admin_ID),
    INDEX idx_status (ticket_status),
    INDEX idx_priority (ticket_priority),
    INDEX idx_number (ticket_number),
    INDEX idx_category (ticket_category)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Support Ticket Replies Table
CREATE TABLE Support_Ticket_Replies (
    reply_ID         INT AUTO_INCREMENT PRIMARY KEY,
    ticket_ID        INT NOT NULL,
    account_ID       INT NOT NULL,
    reply_message    TEXT NOT NULL,
    is_admin_reply   TINYINT(1) DEFAULT 0,
    is_internal_note TINYINT(1) DEFAULT 0,
    attachment_url   VARCHAR(500),
    attachment_name  VARCHAR(255),
    created_at       TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at       TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (ticket_ID) REFERENCES Support_Tickets(ticket_ID) ON DELETE CASCADE,
    FOREIGN KEY (account_ID) REFERENCES Account_Info(account_ID) ON DELETE CASCADE,
    INDEX idx_ticket (ticket_ID, created_at),
    INDEX idx_account (account_ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Promo Codes Table
CREATE TABLE Promo_Codes (
    promo_ID            INT AUTO_INCREMENT PRIMARY KEY,
    promo_code          VARCHAR(50) UNIQUE NOT NULL,
    promo_name          VARCHAR(255) NOT NULL,
    promo_description   TEXT,
    discount_type       ENUM('percentage','fixed','free_service_fee') NOT NULL,
    discount_value      DECIMAL(10,2) NOT NULL,
    min_booking_amount  DECIMAL(10,2) DEFAULT 0,
    max_discount_amount DECIMAL(10,2),
    usage_limit         INT,
    usage_per_user      INT DEFAULT 1,
    usage_count         INT DEFAULT 0,
    applicable_to       ENUM('all','specific_packages','specific_guides','new_users') DEFAULT 'all',
    valid_from          DATETIME NOT NULL,
    valid_until         DATETIME NOT NULL,
    is_active           TINYINT(1) DEFAULT 1,
    created_by          INT,
    created_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (created_by) REFERENCES Admin(admin_ID) ON DELETE SET NULL,
    INDEX idx_code (promo_code),
    INDEX idx_active (is_active),
    INDEX idx_validity (valid_from, valid_until)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Promo Usage Table
CREATE TABLE Promo_Usage (
    usage_ID         INT AUTO_INCREMENT PRIMARY KEY,
    promo_ID         INT NOT NULL,
    account_ID       INT NOT NULL,
    booking_ID       INT NOT NULL,
    discount_applied DECIMAL(10,2) NOT NULL,
    used_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (promo_ID) REFERENCES Promo_Codes(promo_ID) ON DELETE CASCADE,
    FOREIGN KEY (account_ID) REFERENCES Account_Info(account_ID) ON DELETE CASCADE,
    FOREIGN KEY (booking_ID) REFERENCES Booking(booking_ID) ON DELETE CASCADE,
    UNIQUE KEY unique_promo_booking (promo_ID, booking_ID),
    INDEX idx_promo (promo_ID),
    INDEX idx_account (account_ID),
    INDEX idx_booking (booking_ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Disputes Table
CREATE TABLE Disputes (
    dispute_ID        INT AUTO_INCREMENT PRIMARY KEY,
    booking_ID        INT NOT NULL,
    raised_by         INT NOT NULL,
    against_account_ID INT NOT NULL,
    dispute_category  ENUM('service_quality','payment','cancellation','safety','harassment','other') NOT NULL,
    dispute_reason    TEXT NOT NULL,
    dispute_status    ENUM('open','investigating','mediation','resolved','closed','escalated') DEFAULT 'open',
    priority          ENUM('low','medium','high','critical') DEFAULT 'medium',
    resolution_notes  TEXT,
    resolution_action VARCHAR(255),
    resolved_by       INT,
    created_at        TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at        TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    resolved_at       TIMESTAMP NULL,
    FOREIGN KEY (booking_ID) REFERENCES Booking(booking_ID) ON DELETE CASCADE,
    FOREIGN KEY (raised_by) REFERENCES Account_Info(account_ID) ON DELETE CASCADE,
    FOREIGN KEY (against_account_ID) REFERENCES Account_Info(account_ID) ON DELETE CASCADE,
    FOREIGN KEY (resolved_by) REFERENCES Admin(admin_ID) ON DELETE SET NULL,
    INDEX idx_booking (booking_ID),
    INDEX idx_raised_by (raised_by),
    INDEX idx_against (against_account_ID),
    INDEX idx_status (dispute_status),
    INDEX idx_priority (priority)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Dispute Evidence Table
CREATE TABLE Dispute_Evidence (
    evidence_ID          INT AUTO_INCREMENT PRIMARY KEY,
    dispute_ID           INT NOT NULL,
    account_ID           INT NOT NULL,
    evidence_type        ENUM('text','image','document','screenshot','recording') NOT NULL,
    evidence_description TEXT,
    evidence_content     TEXT,
    file_url             VARCHAR(500),
    file_name            VARCHAR(255),
    uploaded_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (dispute_ID) REFERENCES Disputes(dispute_ID) ON DELETE CASCADE,
    FOREIGN KEY (account_ID) REFERENCES Account_Info(account_ID) ON DELETE CASCADE,
    INDEX idx_dispute (dispute_ID),
    INDEX idx_account (account_ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Platform Settings Table
CREATE TABLE Platform_Settings (
    setting_ID       INT AUTO_INCREMENT PRIMARY KEY,
    setting_key      VARCHAR(100) UNIQUE NOT NULL,
    setting_value    TEXT NOT NULL,
    setting_type     ENUM('string','number','boolean','json','text') DEFAULT 'string',
    setting_category VARCHAR(50),
    setting_label    VARCHAR(255),
    description      TEXT,
    is_public        TINYINT(1) DEFAULT 0,
    updated_by       INT,
    created_at       TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at       TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (updated_by) REFERENCES Admin(admin_ID) ON DELETE SET NULL,
    INDEX idx_key (setting_key),
    INDEX idx_category (setting_category)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ===============================
-- VIEWS FOR COMMON QUERIES
-- ===============================

-- Dashboard Statistics View
CREATE VIEW View_Dashboard_Stats AS
SELECT 
    (SELECT COUNT(*) FROM Account_Info WHERE role_ID = (SELECT role_ID FROM Role WHERE role_name = 'Tourist')) AS total_tourists,
    (SELECT COUNT(*) FROM Guide g JOIN Account_Info ai ON g.account_ID = ai.account_ID WHERE ai.account_status = 'Active') AS active_guides,
    (SELECT COUNT(*) FROM Booking WHERE booking_status NOT IN ('Cancelled','Failed')) AS total_bookings,
    (SELECT COUNT(*) FROM Booking WHERE DATE(booking_created_at) = CURDATE()) AS bookings_today,
    (SELECT COUNT(*) FROM Booking WHERE booking_status = 'Pending for Approval') AS pending_bookings,
    (SELECT COALESCE(SUM(paymentinfo_total_amount), 0) FROM Payment_Info WHERE MONTH(paymentinfo_date) = MONTH(CURDATE()) AND YEAR(paymentinfo_date) = YEAR(CURDATE())) AS monthly_revenue,
    (SELECT COUNT(*) FROM Support_Tickets WHERE ticket_status IN ('open','in_progress')) AS open_tickets,
    (SELECT COUNT(*) FROM Disputes WHERE dispute_status IN ('open','investigating')) AS open_disputes;

-- Active Conversations View
CREATE VIEW View_Active_Conversations AS
SELECT 
    c.conversation_ID,
    c.conversation_type,
    c.last_message_at,
    cp.account_ID,
    cp.unread_count,
    (SELECT message_text FROM Messages WHERE conversation_ID = c.conversation_ID ORDER BY created_at DESC LIMIT 1) AS last_message,
    (SELECT sender_account_ID FROM Messages WHERE conversation_ID = c.conversation_ID ORDER BY created_at DESC LIMIT 1) AS last_sender_ID
FROM Conversations c
JOIN Conversation_Participants cp ON c.conversation_ID = cp.conversation_ID
WHERE cp.is_active = 1;

-- Guide Performance View
CREATE VIEW View_Guide_Performance AS
SELECT 
    g.guide_ID,
    g.account_ID,
    ni.name_first,
    ni.name_last,
    ai.account_rating_score,
    ai.account_rating_count,
    g.total_tours_completed,
    g.total_earnings,
    g.cancellation_rate,
    g.acceptance_rate,
    (SELECT COUNT(*) FROM Booking b WHERE b.tourpackage_ID IN (SELECT tourpackage_ID FROM Tour_Package WHERE guide_ID = g.guide_ID) AND b.booking_status = 'Completed') AS completed_bookings,
    (SELECT COUNT(*) FROM Booking b WHERE b.tourpackage_ID IN (SELECT tourpackage_ID FROM Tour_Package WHERE guide_ID = g.guide_ID) AND b.booking_status LIKE 'Cancelled%') AS cancelled_bookings
FROM Guide g
JOIN Account_Info ai ON g.account_ID = ai.account_ID
JOIN User_Login ul ON ai.user_ID = ul.user_ID
JOIN Person p ON ul.person_ID = p.person_ID
JOIN Name_Info ni ON p.name_ID = ni.name_ID;

-- Popular Packages View
CREATE VIEW View_Popular_Packages AS
SELECT 
    tp.tourpackage_ID,
    tp.tourpackage_name,
    tp.average_rating,
    tp.view_count,
    tp.booking_count,
    g.guide_ID,
    ni.name_first AS guide_first_name,
    ni.name_last AS guide_last_name,
    c.city_name AS meeting_city
FROM Tour_Package tp
JOIN Guide g ON tp.guide_ID = g.guide_ID
JOIN Account_Info ai ON g.account_ID = ai.account_ID
JOIN User_Login ul ON ai.user_ID = ul.user_ID
JOIN Person p ON ul.person_ID = p.person_ID
JOIN Name_Info ni ON p.name_ID = ni.name_ID
LEFT JOIN City c ON tp.meeting_point_city_ID = c.city_ID
WHERE tp.tourpackage_status = 'Active'
ORDER BY tp.booking_count DESC, tp.average_rating DESC;
