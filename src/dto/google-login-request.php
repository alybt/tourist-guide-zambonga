<?php

namespace App\DTO;

class GoogleLoginRequest{
    public function __construct(
        public readonly string $googleId,
        public readonly string $email,
        public readonly ?string $name = null,
        public readonly ?string $picture = null
    ) {}

    public static function fromPayload(object $payload): self{
        return new self(
            googleId: $payload->sub,
            email:    $payload->email,
            name:     $payload->name ?? $payload->given_name ?? null,
            picture:  $payload->picture ?? null
        );
    }
    
}