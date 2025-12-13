<?php
namespace App\Service;

use App\Dto\TouristRegistrationDto;
use App\Repository\{
    NameRepository,
    PhoneRepository,
    EmergencyRepository,
    AddressRepository,
    ContactInfoRepository,
    PersonRepository,
    UserLoginRepository,
    AccountInfoRepository
};

class RegistrationService {
    public function registerTourist(TouristRegistrationDto $dto): array {
        $pdo = (new \App\Database())->getConnection();
        
        try {
            $pdo->beginTransaction();

            // 1. Name
            $nameRepo = new NameRepository();
            $nameId = $nameRepo->create(
                $dto->firstName,
                $dto->middleName,
                $dto->lastName,
                $dto->suffix
            );

            // 2. Phones
            $phoneRepo = new PhoneRepository();
            $mainPhoneId = $phoneRepo->create($dto->countryId, $dto->phone);
            $emergencyPhoneId = $phoneRepo->create($dto->countryId, $dto->emergencyPhone);

            // 3. Emergency Contact
            $emergencyRepo = new EmergencyRepository();
            $emergencyId = $emergencyRepo->create(
                $dto->emergencyName,
                $dto->emergencyRelationship,
                $emergencyPhoneId
            );

            // 4. Address
            $addressRepo = new AddressRepository();
            $addressId = $addressRepo->createSimple(
                $dto->houseNo,
                $dto->street,
                $dto->barangay,
                $dto->city,
                $dto->province,
                $dto->region
            );

            // 5. Contact Info
            $contactRepo = new ContactInfoRepository();
            $contactId = $contactRepo->create($addressId, $mainPhoneId, $emergencyId);

            // 6. Person
            $personRepo = new PersonRepository();
            $personId = $personRepo->create($nameId, $contactId, [
                'is_pwd' => $dto->isPwd,
                'nationality' => $dto->countryId,
                'gender' => $dto->gender,
                'birth_date' => $dto->birthDate
            ]);

            // 7. User Login
            $userRepo = new UserLoginRepository();
            $userId = $userRepo->createWithEmail(
                $personId,
                $dto->email,
                $dto->password
            );

            // 8. Account Info (Tourist role)
            $roleId = 3; 
            $accountRepo = new AccountInfoRepository();
            $accountRepo->create($userId, 3, 'Active');

            $pdo->commit();


            $_SESSION['user_id'] = $userId;
            $_SESSION['role'] = 'Tourist';
            $_SESSION['email'] = $dto->email;
            $_SESSION['name'] = $dto->firstName . ' ' . $dto->lastName;

            return [
                'success' => true,
                'message' => 'Welcome! Account created and logged in.',
                'redirect' => '../../tourist-dashboard.php'
            ];

        } catch (\Exception $e) {
            $pdo->rollBack();
            error_log("Registration failed: " . $e->getMessage());
            return [
                'success' => false,
                'message' => 'Registration failed. Please try again.'
            ];
        }
    }
}