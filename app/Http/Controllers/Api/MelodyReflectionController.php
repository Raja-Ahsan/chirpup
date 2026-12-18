<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Api\Concerns\ResolvesOwnedChild;
use App\Http\Controllers\Controller;
use App\Http\Requests\Api\StoreMelodyReflectionRequest;
use App\Models\Child;
use App\Models\MelodyReflection;
use App\Models\MelodyReflectionReward;
use App\Models\MelodySong;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class MelodyReflectionController extends Controller
{
    use ResolvesOwnedChild;

    private const REFLECTION_STARS = 2;

    private const REFLECTION_COINS = 5;

    public function store(StoreMelodyReflectionRequest $request, Child $child): JsonResponse
    {
        if ($response = $this->ensureOwnedChild($request, $child)) {
            return $response;
        }

        $song = MelodySong::query()
            ->where('public_id', $request->string('songId')->toString())
            ->first();

        if (! $song) {
            return response()->json([
                'success' => false,
                'message' => 'Song not found.',
                'data' => null,
            ], 404);
        }

        if ((int) $song->child_id !== (int) $child->id) {
            return $this->forbiddenChildResponse();
        }

        $reflection = MelodyReflection::query()->create([
            'child_id' => $child->id,
            'melody_song_id' => $song->id,
            'inspiration_tag' => $request->string('inspirationTag')->toString(),
            'note' => $request->input('note'),
        ]);

        MelodyReflectionReward::query()->create([
            'child_id' => $child->id,
            'melody_reflection_id' => $reflection->id,
            'stars' => self::REFLECTION_STARS,
            'coins' => self::REFLECTION_COINS,
        ]);

        return response()->json([
            'id' => $reflection->public_id,
            'songId' => $song->public_id,
            'inspirationTag' => $reflection->inspiration_tag,
            'note' => $reflection->note,
            'createdAt' => optional($reflection->created_at)?->toISOString(),
            'stars' => self::REFLECTION_STARS,
            'coins' => self::REFLECTION_COINS,
        ], 201);
    }

    public function index(Request $request, Child $child): JsonResponse
    {
        if ($response = $this->ensureOwnedChild($request, $child)) {
            return $response;
        }

        $reflections = MelodyReflection::query()
            ->with('song')
            ->where('child_id', $child->id)
            ->orderByDesc('id')
            ->get()
            ->map(function (MelodyReflection $reflection) {
                $song = $reflection->song;

                return [
                    'id' => $reflection->public_id,
                    'songId' => $song?->public_id,
                    'songTitle' => $song?->title,
                    'moodId' => $song?->mood_id,
                    'source' => $song?->source,
                    'durationMs' => $song?->duration_ms,
                    'instruments' => $song?->instruments ?? [],
                    'inspirationTag' => $reflection->inspiration_tag,
                    'note' => $reflection->note,
                    'createdAt' => optional($reflection->created_at)?->toISOString(),
                ];
            })
            ->values()
            ->all();

        return response()->json([
            'reflections' => $reflections,
        ]);
    }

    public function destroy(Request $request, Child $child, MelodyReflection $reflection): JsonResponse
    {
        if ($response = $this->ensureOwnedChild($request, $child)) {
            return $response;
        }

        if ((int) $reflection->child_id !== (int) $child->id) {
            return response()->json([
                'success' => false,
                'message' => 'Reflection not found.',
                'data' => null,
            ], 404);
        }

        $reflection->delete();

        return response()->json([
            'success' => true,
        ]);
    }
}
