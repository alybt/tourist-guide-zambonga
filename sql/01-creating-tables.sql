-- ===============================
-- COUNTRY
-- ===============================
CREATE TABLE Country (
    country_ID         INT AUTO_INCREMENT PRIMARY KEY,
    country_name       VARCHAR(100) NOT NULL UNIQUE,
    country_codename   VARCHAR(10),
    country_codenumber VARCHAR(10)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ===============================
-- PHONE NUMBER
-- ===============================
CREATE TABLE Phone_Number (
    phone_ID     INT AUTO_INCREMENT PRIMARY KEY,
    country_ID   INT,
    phone_number VARCHAR(15) NOT NULL,
    FOREIGN KEY (country_ID) REFERENCES Country(country_ID),
    UNIQUE KEY unique_phone_per_country (country_ID, phone_number)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ===============================
-- REGION
-- ===============================
CREATE TABLE Region (
    region_ID   INT AUTO_INCREMENT PRIMARY KEY,
    region_name VARCHAR(100) NOT NULL,
    country_ID  INT NOT NULL,
    FOREIGN KEY (country_ID) REFERENCES Country(country_ID) ON DELETE CASCADE,
    UNIQUE KEY unique_region_per_country (region_name, country_ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ===============================
-- PROVINCE
-- ===============================
CREATE TABLE Province (
    province_ID   INT AUTO_INCREMENT PRIMARY KEY,
    province_name VARCHAR(100) NOT NULL,
    region_ID     INT NOT NULL,
    FOREIGN KEY (region_ID) REFERENCES Region(region_ID) ON DELETE CASCADE,
    UNIQUE KEY unique_province_per_region (province_name, region_ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ===============================
-- CITY
-- ===============================
CREATE TABLE City (
    city_ID      INT AUTO_INCREMENT PRIMARY KEY,
    city_name    VARCHAR(100) NOT NULL,
    province_ID  INT NOT NULL,
    FOREIGN KEY (province_ID) REFERENCES Province(province_ID) ON DELETE CASCADE,
    UNIQUE KEY unique_city_per_province (city_name, province_ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ===============================
-- BARANGAY
-- ===============================
CREATE TABLE Barangay (
    barangay_ID   INT AUTO_INCREMENT PRIMARY KEY,
    barangay_name VARCHAR(100) NOT NULL,
    city_ID       INT NOT NULL,
    FOREIGN KEY (city_ID) REFERENCES City(city_ID) ON DELETE CASCADE,
    UNIQUE KEY unique_barangay_per_city (barangay_name, city_ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ===============================
-- ADDRESS INFO
-- ===============================
CREATE TABLE Address_Info (
    address_ID      INT AUTO_INCREMENT PRIMARY KEY,
    address_houseno VARCHAR(50) NOT NULL,
    address_street  VARCHAR(50) NOT NULL,
    barangay_ID     INT NOT NULL,
    FOREIGN KEY (barangay_ID) REFERENCES Barangay(barangay_ID) ON DELETE CASCADE,
    UNIQUE KEY unique_full_address (address_houseno, address_street, barangay_ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ===============================
-- EMERGENCY CONTACT INFO
-- ===============================
CREATE TABLE Emergency_Info (
    emergency_ID          INT AUTO_INCREMENT PRIMARY KEY,
    emergency_Name        VARCHAR(225) NOT NULL,
    emergency_Relationship VARCHAR(225) NOT NULL,
    phone_ID              INT,
    FOREIGN KEY (phone_ID) REFERENCES Phone_Number(phone_ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ===============================
-- CONTACT INFO
-- ===============================
CREATE TABLE Contact_Info (
    contactinfo_ID INT AUTO_INCREMENT PRIMARY KEY,
    address_ID     INT,
    phone_ID       INT,
    emergency_ID   INT,
    FOREIGN KEY (address_ID) REFERENCES Address_Info(address_ID),
    FOREIGN KEY (phone_ID) REFERENCES Phone_Number(phone_ID),
    FOREIGN KEY (emergency_ID) REFERENCES Emergency_Info(emergency_ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ===============================
-- NAME INFO
-- ===============================
CREATE TABLE Name_Info (
    name_ID     INT AUTO_INCREMENT PRIMARY KEY,
    name_first   VARCHAR(100) NOT NULL,
    name_second  VARCHAR(225),
    name_middle  VARCHAR(225),
    name_last    VARCHAR(225) NOT NULL,
    name_suffix  VARCHAR(225)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ===============================
-- PERSON
-- ===============================
CREATE TABLE Person (
    person_ID         INT AUTO_INCREMENT PRIMARY KEY,
    name_ID           INT,
    contactinfo_ID    INT,
    person_isPWD      TINYINT(4) NOT NULL DEFAULT 0,
    person_Nationality VARCHAR(225),
    person_Gender     VARCHAR(225),
    person_DateOfBirth DATE,
    FOREIGN KEY (name_ID) REFERENCES Name_Info(name_ID),
    FOREIGN KEY (contactinfo_ID) REFERENCES Contact_Info(contactinfo_ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ===============================
-- USER LOGIN
-- ===============================
CREATE TABLE User_Login (
    user_ID       INT AUTO_INCREMENT PRIMARY KEY,
    person_ID     INT,
    google_id  VARCHAR(50) UNIQUE NOT NULL,
    user_email      VARCHAR(100) UNIQUE NOT NULL,
    user_name VARCHAR(100) NOT NULL UNIQUE,
    user_password VARCHAR(255) NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    last_login DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (person_ID) REFERENCES Person(person_ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ===============================
-- ROLE
-- ===============================
CREATE TABLE Role (
    role_ID   INT AUTO_INCREMENT PRIMARY KEY,
    role_name VARCHAR(100) NOT NULL UNIQUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ===============================
-- ACCOUNT INFO
-- ===============================
CREATE TABLE Account_Info (
    account_ID           INT AUTO_INCREMENT PRIMARY KEY,
    user_ID              INT,
    role_ID              INT,
    account_status       ENUM('Active','Suspended','Pending') DEFAULT 'Pending',
    account_rating_score DECIMAL(3,2) DEFAULT 0.00,
    account_created_at   TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    account_profilepic   VARCHAR(500) DEFAULT NULL, 
    account_aboutme      TEXT DEFAULT NULL, 
    account_bio          VARCHAR(255) DEFAULT NULL,
    account_nickname     VARCHAR(100) DEFAULT NULL,
    FOREIGN KEY (user_ID) REFERENCES User_Login(user_ID) ON DELETE CASCADE,
    FOREIGN KEY (role_ID) REFERENCES Role(role_ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
