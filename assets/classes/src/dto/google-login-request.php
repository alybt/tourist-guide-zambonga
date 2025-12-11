<?php

namespace App\DTO;

class GoogleLoginRequest
{
    public function __construct(
        public readonly string $idToken,
        public readonly ?string $name = null,
        public readonly ?string $email = null,
        public readonly ?string $picture = null
    ) {}

    public static function fromGooglePayload(object $payload): self
    {
        return new self(
            idToken: $payload->sub ?? '',
            name:    $payload->name ?? $payload->given_name ?? null,
            email:   $payload->email ?? null,
            picture: $payload->picture ?? null
        );
    }
}