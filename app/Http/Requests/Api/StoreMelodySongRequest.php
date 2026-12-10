<?php

namespace App\Http\Requests\Api;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class StoreMelodySongRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'moodId' => ['required', 'string', 'max:100'],
            'source' => ['required', 'string', Rule::in(['manual', 'generated', 'quest'])],
            'questId' => ['nullable', 'string', 'max:255'],
            'durationMs' => ['required', 'integer', 'min:0'],
            'title' => ['nullable', 'string', 'max:255'],
            'instruments' => ['nullable', 'array'],
            'instruments.*' => ['string', 'max:100'],
            'events' => ['required', 'array'],
        ];
    }
}
