<?php
namespace App\Controller;

use App\Dto\TouristRegistrationDto;
use App\Service\RegistrationService;

class RegistrationController {
    private RegistrationService $registrationService;

    public function __construct()
    {
        $this->registrationService = new RegistrationService();
    }

    // Email And Password Registration
    public function registerTourist(): void {
        if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
            http_response_code(405);
            echo json_encode(['success' => false, 'message' => 'Method not allowed']);
            return;
        }

        // Validate password match
        if ($_POST['password'] !== ($_POST['confirm_password'] ?? '')) {
            echo json_encode(['success' => false, 'message' => 'Passwords do not match']);
            return;
        }

        try {
            $dto = new TouristRegistrationDto(
                firstName:              $_POST['first_name'],
                middleName:             $_POST['middle_name'] ?? null,
                lastName:               $_POST['last_name'],
                suffix:                 $_POST['suffix'] ?? null,
                birthDate:              $_POST['birth_date'],
                gender:                 $_POST['gender'],
                isPwd:                  isset($_POST['is_pwd']),
                email:                  $_POST['email'],
                countryId:              (int)$_POST['country'],
                phone:                  $_POST['phone'],
                houseNo:                $_POST['house_no'],
                street:                 $_POST['street'],
                barangay:               $_POST['barangay'],
                city:                   $_POST['city'],
                province:               $_POST['province'],
                region:                 $_POST['region'],
                emergencyName:          $_POST['emergency_name'],
                emergencyRelationship:  $_POST['emergency_relationship'],
                emergencyPhone:         $_POST['emergency_phone'],
                password:               $_POST['password']
            );

            $result = $this->registrationService->registerTourist($dto);

            header('Content-Type: application/json');
            echo json_encode($result);

        } catch (\Exception $e) {
            http_response_code(500);
            echo json_encode([
                'success' => false,
                'message' => 'Server error. Please try again later.'
            ]);
        }
    }

}