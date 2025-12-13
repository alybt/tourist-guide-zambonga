<?php

namespace App\DTO;

class UserDTO {
    public ?int $userId = null;
    public ?int $personId = null;
    public ?int $accountId = null;
    public ?string $username = null;
    public ?string $email = null;
    public ?string $firstName = null;
    public ?string $middleName = null;
    public ?string $lastName = null;
    public ?string $suffix = null;
    public ?string $roleName = null;
    public ?int $roleId = null;
    public ?string $accountStatus = null;
    public ?float $ratingScore = null;
    public ?string $profilePic = null;
    public ?string $bio = null;
    public ?string $token = null;
    public ?\DateTime $lastLoginAt = null;

    public static function fromArray(array $data): self {
        $dto = new self();
        $dto->userId = $data['user_ID'] ?? null;
        $dto->personId = $data['person_ID'] ?? null;
        $dto->accountId = $data['account_ID'] ?? null;
        $dto->username = $data['user_username'] ?? null;
        $dto->email = $data['contactinfo_email'] ?? null;
        $dto->firstName = $data['name_first'] ?? null;
        $dto->middleName = $data['name_middle'] ?? null;
        $dto->lastName = $data['name_last'] ?? null;
        $dto->suffix = $data['name_suffix'] ?? null;
        $dto->roleName = $data['role_name'] ?? null;
        $dto->roleId = $data['role_ID'] ?? null;
        $dto->accountStatus = $data['account_status'] ?? null;
        $dto->ratingScore = $data['account_rating_score'] ?? null;
        $dto->profilePic = $data['account_profilepic'] ?? null;
        $dto->bio = $data['account_bio'] ?? null;
        
        if (isset($data['last_login_at'])) {
            $dto->lastLoginAt = new \DateTime($data['last_login_at']);
        }
        
        return $dto;
    }

    public function toArray(): array {
        return [
            'userId' => $this->userId,
            'personId' => $this->personId,
            'accountId' => $this->accountId,
            'username' => $this->username,
            'email' => $this->email,
            'firstName' => $this->firstName,
            'middleName' => $this->middleName,
            'lastName' => $this->lastName,
            'suffix' => $this->suffix,
            'roleName' => $this->roleName,
            'roleId' => $this->roleId,
            'accountStatus' => $this->accountStatus,
            'ratingScore' => $this->ratingScore,
            'profilePic' => $this->profilePic,
            'bio' => $this->bio,
            'token' => $this->token,
            'lastLoginAt' => $this->lastLoginAt?->format('Y-m-d H:i:s')
        ];
    }

    public function getFullName(): string {
        $parts = array_filter([
            $this->firstName,
            $this->middleName,
            $this->lastName,
            $this->suffix
        ]);
        return implode(' ', $parts);
    }
}