<?php

namespace App\Http\Requests\Api;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class StoreMelodyReflectionRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'songId' => ['required', 'string', 'max:255'],
            'inspirationTag' => [
                'required',
                'string',
                Rule::in(['justForFun', 'toFeelStronger', 'toExpressMyself', 'toRelaxMyMind']),
            ],
            'note' => ['nullable', 'string', 'max:5000'],
        ];
    }
}
