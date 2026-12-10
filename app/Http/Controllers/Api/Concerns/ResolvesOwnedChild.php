<?php

namespace App\Http\Controllers\Api\Concerns;

use App\Models\Child;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

trait ResolvesOwnedChild
{
    protected function forbiddenChildResponse(): JsonResponse
    {
        return response()->json([
            'success' => false,
            'message' => 'Forbidden.',
            'data' => null,
        ], 403);
    }

    protected function ensureOwnedChild(Request $request, Child $child): ?JsonResponse
    {
        if ($child->user_id !== $request->user()->id) {
            return $this->forbiddenChildResponse();
        }

        return null;
    }
}
