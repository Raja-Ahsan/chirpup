<?php

namespace App\Http\Requests\Api;

use Illuminate\Foundation\Http\FormRequest;

class CompleteMelodyQuestRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'selectedInstruments' => ['required', 'array', 'min:1'],
            'selectedInstruments.*' => ['required', 'string', 'max:100'],
            'energyPercent' => ['nullable', 'numeric', 'min:0', 'max:100'],
        ];
    }
}
