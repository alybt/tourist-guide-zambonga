```
tourist-guide-zambonga/
├── composer.json
├── index.php
├── mailtrap.env
├── paymongo.env
├── STRUCTURE.md
├── assets/
│   ├── classes/
│   │   ├── config/
│   │   │   └── database.php
│   │   └── public/
│   │       ├── google-callback.php
│   │       ├── send-2fa-code.php
│   │       ├── tourist-registration.php
│   │       └── verify-2fa.php
│   ├── css/
│   │   └── public-pages/
│   └── models/
├── pages/
│   ├── public-pages/
│   │   ├── login.php
│   │   ├── tourist-registration.php
│   │   ├── ajax/
│   │   └── includes/
│   └── tourist/
│       ├── index.php
│       └── includes/
├── sql/
│   ├── 01-creating-tables.sql
│   ├── 02-inserting-countries.sql
│   ├── 03-inserting-regions.sql
│   ├── 04-inserting-provinces.sql
│   ├── 05-inserting-cities.sql
│   ├── 06-inserting-zamboanga-barangay.sql
│   ├── 07-inserting-barangays-01.sql
│   ├── 08-inserting-barangays-02.sql
│   ├── 09-inserting-barangays-03.sql
│   ├── 10-inserting-barangays-04.sql
│   ├── 11-inserting-barangays-05.sql
│   ├── 12-inserting-data.sql
│   └── 13-inserting-view.sql
├── src/
│   ├── database.php
│   ├── controller/
│   │   ├── auth-controller.php
│   │   └── registration-controller.php
│   ├── dto/
│   │   ├── google-login-request.php
│   │   └── tourist-registration-dto.php
│   ├── repository/
│   │   ├── account-info.php
│   │   ├── address-repository.php
│   │   ├── contact-info-repository.php
│   │   ├── country-repository.php
│   │   ├── emergency-repository.php
│   │   ├── name-repository.php
│   │   ├── person-repository.php
│   │   ├── phone-repository.php
│   │   ├── user-login-repository.php
│   │   └── user-login.php
│   └── service/
│       ├── auth-service.php
│       └── registration-service.php
└── vendor/
    ├── autoload.php
    ├── composer/
    ├── firebase/php-jwt/
    ├── google/
    │   ├── apiclient/
    │   ├── apiclient-services/
    │   └── auth/
    ├── graham-campbell/result-type/
    ├── guzzlehttp/
    │   ├── guzzle/
    │   ├── promises/
    │   └── psr7/
    ├── monolog/monolog/
    ├── paragonie/
    │   ├── constant_time_encoding/
    │   └── random_compat/
    ├── phpmailer/phpmailer/
    ├── phpoption/phpoption/
    ├── phpseclib/phpseclib/
    ├── psr/
    │   ├── cache/
    │   ├── container/
    │   ├── http-client/
    │   ├── http-factory/
    │   ├── http-message/
    │   └── log/
    ├── ralouphie/getallheaders/
    ├── symfony/
    │   ├── deprecation-contracts/
    │   ├── http-foundation/
    │   ├── polyfill-ctype/
    │   ├── polyfill-mbstring/
    │   └── polyfill-php80/
    └── vlucas/phpdotenv/
```
