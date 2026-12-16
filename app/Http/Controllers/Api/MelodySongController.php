<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Api\Concerns\ResolvesOwnedChild;
use App\Http\Controllers\Controller;
use App\Http\Requests\Api\RenameMelodySongRequest;
use App\Http\Requests\Api\StoreMelodySongRequest;
use App\Models\Child;
use App\Models\MelodySong;
use App\Models\MelodySongReward;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Str;

class MelodySongController extends Controller
{
    use ResolvesOwnedChild;

    private const SONG_SAVE_STARS = 2;

    private const SONG_SAVE_COINS = 10;

    public function store(StoreMelodySongRequest $request, Child $child): JsonResponse
    {
        if ($response = $this->ensureOwnedChild($request, $child)) {
            return $response;
        }

        $source = $request->string('source')->toString();
        $isQuest = $source === 'quest';

        $moodId = $isQuest
            ? null
            : $request->string('moodId')->toString();

        $questId = $isQuest
            ? $request->string('questId')->toString()
            : null;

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
            if ($isQuest) {
                $count = MelodySong::query()
                    ->where('child_id', $child->id)
                    ->where('source', 'quest')
                    ->count() + 1;
                $title = 'Quest Song '.$count;
            } else {
                $count = MelodySong::query()
                    ->where('child_id', $child->id)
                    ->where('mood_id', $moodId)
                    ->whereIn('source', ['manual', 'generated'])
                    ->count() + 1;
                $title = Str::title(str_replace('_', ' ', (string) $moodId)).' Song '.$count;
            }
        }

        $song = MelodySong::query()->create([
            'child_id' => $child->id,
            'mood_id' => $moodId,
            'source' => $source,
            'quest_id' => $questId,
            'duration_ms' => $request->integer('durationMs'),
            'title' => $title,
            'instruments' => $instruments,
            'events' => $events,
        ]);

        $rewardGranted = $this->maybeGrantSongSaveReward($child, $song);

        return response()->json([
            'id' => $song->public_id,
            'title' => $song->title,
            'moodId' => $song->mood_id,
            'source' => $song->source,
            'questId' => $song->quest_id,
            'durationMs' => $song->duration_ms,
            'createdAt' => optional($song->created_at)?->toISOString(),
            'rewardGranted' => $rewardGranted,
        ], 201);
    }

    public function index(Request $request, Child $child): JsonResponse
    {
        if ($response = $this->ensureOwnedChild($request, $child)) {
            return $response;
        }

        $songs = MelodySong::query()
            ->where('child_id', $child->id)
            ->when($request->filled('source') && $request->string('source')->toString() === 'quest', function ($query) {
                // Quest Songs playlist — no mood
                $query->where('source', 'quest');
            }, function ($query) use ($request) {
                // Mood playlist — manual/generated only (quest songs excluded)
                if ($request->filled('moodId')) {
                    $query->where('mood_id', $request->string('moodId')->toString())
                        ->whereIn('source', ['manual', 'generated']);
                }
            })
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

    /**
     * Grant a small song-save reward at most once per child per calendar day.
     * Returns null when farming-capped for today.
     *
     * @return array{stars: int, coins: int}|null
     */
    private function maybeGrantSongSaveReward(Child $child, MelodySong $song): ?array
    {
        $alreadyGrantedToday = MelodySongReward::query()
            ->where('child_id', $child->id)
            ->whereDate('created_at', today())
            ->exists();

        if ($alreadyGrantedToday) {
            return null;
        }

        MelodySongReward::query()->create([
            'child_id' => $child->id,
            'melody_song_id' => $song->id,
            'stars' => self::SONG_SAVE_STARS,
            'coins' => self::SONG_SAVE_COINS,
        ]);

        return [
            'stars' => self::SONG_SAVE_STARS,
            'coins' => self::SONG_SAVE_COINS,
        ];
    }
}
