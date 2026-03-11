<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/** @mixin \App\Models\User */
class UserResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'organization_id' => $this->organization_id,
            'role' => $this->role?->value ?? $this->role,
            'first_name' => $this->first_name,
            'last_name' => $this->last_name,
            'name' => $this->name ?? trim(($this->first_name ?? '').' '.($this->last_name ?? '')),
            'email' => $this->email,
            'created_at' => optional($this->created_at)->toIso8601String(),
            'updated_at' => optional($this->updated_at)->toIso8601String(),
        ];
    }
}
