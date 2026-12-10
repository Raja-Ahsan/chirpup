<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Api\Concerns\ResolvesOwnedChild;
use App\Http\Controllers\Controller;
use App\Http\Requests\Api\RenameMelodySongRequest;
use App\Http\Requests\Api\StoreMelodySongRequest;
use App\Models\Child;
use App\Models\MelodySong;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Str;

class MelodySongController extends Controller
{
    use ResolvesOwnedChild;

    public function store(StoreMelodySongRequest $request, Child $child): JsonResponse
    {
        if ($response = $this->ensureOwnedChild($request, $child)) {
            return $response;
        }

        $moodId = $request->string('moodId')->toString();
        $events = $request->input('events', []);
        $instruments = $request->input('instruments');

        if ($instruments === null) {
            $instruments = collect(is_array($events) ? $events : [])
                ->map(fn ($event) => is_array($event) ? ($event['instrument'] ?? null) : null)
                ->filter()
                ->unique()
                ->values()
                ->all();
        }

        $title = $request->input('title');
        if (blank($title)) {
            $count = MelodySong::query()
                ->where('child_id', $child->id)
                ->where('mood_id', $moodId)
                ->count() + 1;
            $title = Str::title(str_replace('_', ' ', $moodId)).' Song '.$count;
        }

        $questId = $request->input('questId');
        if ($request->string('source')->toString() !== 'quest') {
            $questId = null;
        }

        $song = MelodySong::query()->create([
            'child_id' => $child->id,
            'mood_id' => $moodId,
            'source' => $request->string('source')->toString(),
            'quest_id' => $questId,
            'duration_ms' => $request->integer('durationMs'),
            'title' => $title,
            'instruments' => $instruments,
            'events' => $events,
        ]);

        return response()->json([
            'id' => $song->public_id,
            'title' => $song->title,
            'moodId' => $song->mood_id,
            'source' => $song->source,
            'questId' => $song->quest_id,
            'durationMs' => $song->duration_ms,
            'instruments' => $song->instruments ?? [],
            'createdAt' => optional($song->created_at)?->toISOString(),
        ], 201);
    }

    public function index(Request $request, Child $child): JsonResponse
    {
        if ($response = $this->ensureOwnedChild($request, $child)) {
            return $response;
        }

        $songs = MelodySong::query()
            ->where('child_id', $child->id)
            ->when($request->filled('moodId'), fn ($query) => $query->where('mood_id', $request->string('moodId')->toString()))
            ->when($request->filled('source'), fn ($query) => $query->where('source', $request->string('source')->toString()))
            ->orderByDesc('id')
            ->get()
            ->map(fn (MelodySong $song) => [
                'id' => $song->public_id,
                'title' => $song->title,
                'moodId' => $song->mood_id,
                'source' => $song->source,
                'questId' => $song->quest_id,
                'durationMs' => $song->duration_ms,
                'createdAt' => optional($song->created_at)?->toISOString(),
            ])
            ->values()
            ->all();

        return response()->json([
            'songs' => $songs,
        ]);
    }

    public function show(Request $request, Child $child, MelodySong $song): JsonResponse
    {
        if ($response = $this->ensureOwnedChild($request, $child)) {
            return $response;
        }

        if ((int) $song->child_id !== (int) $child->id) {
            return response()->json([
                'success' => false,
                'message' => 'Song not found.',
                'data' => null,
            ], 404);
        }

        return response()->json([
            'id' => $song->public_id,
            'title' => $song->title,
            'moodId' => $song->mood_id,
            'source' => $song->source,
            'questId' => $song->quest_id,
            'durationMs' => $song->duration_ms,
            'createdAt' => optional($song->created_at)?->toISOString(),
            'events' => $song->events ?? [],
        ]);
    }

    public function update(RenameMelodySongRequest $request, Child $child, MelodySong $song): JsonResponse
    {
        if ($response = $this->ensureOwnedChild($request, $child)) {
            return $response;
        }

        if ((int) $song->child_id !== (int) $child->id) {
            return response()->json([
                'success' => false,
                'message' => 'Song not found.',
                'data' => null,
            ], 404);
        }

        $song->update([
            'title' => $request->string('title')->toString(),
        ]);

        return response()->json([
            'id' => $song->public_id,
            'title' => $song->title,
        ]);
    }

    public function destroy(Request $request, Child $child, MelodySong $song): JsonResponse
    {
        if ($response = $this->ensureOwnedChild($request, $child)) {
            return $response;
        }

        if ((int) $song->child_id !== (int) $child->id) {
            return response()->json([
                'success' => false,
                'message' => 'Song not found.',
                'data' => null,
            ], 404);
        }

        $song->delete();

        return response()->json([
            'success' => true,
        ]);
    }
}
