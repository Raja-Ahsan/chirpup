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
        $source = (string) $this->input('source');

        return [
            'source' => ['required', 'string', Rule::in(['manual', 'generated', 'quest'])],
            // moodId required for manual/generated; optional/null for quest
            'moodId' => [
                Rule::requiredIf($source !== 'quest'),
                'nullable',
                'string',
                'max:100',
            ],
            // questId required when source = quest
            'questId' => [
                Rule::requiredIf($source === 'quest'),
                'nullable',
                'string',
                'max:255',
            ],
            'durationMs' => ['required', 'integer', 'min:0'],
            'title' => ['nullable', 'string', 'max:255'],
            'instruments' => ['nullable', 'array'],
            'instruments.*' => ['string', 'max:100'],
            'events' => ['required', 'array'],
        ];
    }
}
