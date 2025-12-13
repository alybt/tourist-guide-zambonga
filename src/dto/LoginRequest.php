<?php
namespace App\DTO;

class LoginRequestDTO {
    public string $username;
    public string $password;
    public bool $rememberMe = false;

    public function __construct(array $data) {
        $this->username = trim($data['username'] ?? '');
        $this->password = $data['password'] ?? '';
        $this->rememberMe = isset($data['remember_me']) && $data['remember_me'];
    }

    public function validate(): array {
        $errors = [];

        if (empty($this->username)) {
            $errors['username'] = 'Username is required';
        }

        if (empty($this->password)) {
            $errors['password'] = 'Password is required';
        }

        if (strlen($this->password) < 8 && !empty($this->password)) {
            $errors['password'] = 'Password must be at least 8 characters';
        }

        return $errors;
    }

    public function isValid(): bool {
        return empty($this->validate());
    }
}