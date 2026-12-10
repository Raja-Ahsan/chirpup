<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Api\Concerns\ResolvesOwnedChild;
use App\Http\Controllers\Controller;
use App\Http\Requests\Api\CompleteMelodyQuestRequest;
use App\Models\Child;
use App\Models\MelodyQuest;
use App\Models\MelodyQuestReward;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class MelodyQuestController extends Controller
{
    use ResolvesOwnedChild;

    public function current(Request $request, Child $child): JsonResponse
    {
        if ($response = $this->ensureOwnedChild($request, $child)) {
            return $response;
        }

        $quest = MelodyQuest::query()
            ->with('instruments')
            ->where('status', 'active')
            ->inRandomOrder()
            ->first();

        if (! $quest) {
            return response()->json([
                'hasQuest' => false,
            ]);
        }

        return response()->json([
            'hasQuest' => true,
            'quest' => [
                'id' => $quest->slug,
                'introImage' => $quest->intro_image_path,
                'successImage' => $quest->success_image_path,
                'failImage' => $quest->fail_image_path,
                'energyLabel' => $quest->energy_label,
                'maxInstruments' => $quest->max_instruments,
                'allInstruments' => $quest->allInstrumentSlugs(),
                'mainInstruments' => $quest->mainInstrumentSlugs(),
            ],
        ]);
    }

    public function complete(CompleteMelodyQuestRequest $request, Child $child, MelodyQuest $quest): JsonResponse
    {
        if ($response = $this->ensureOwnedChild($request, $child)) {
            return $response;
        }

        if ($quest->status !== 'active') {
            return response()->json([
                'success' => false,
                'message' => 'Quest not found.',
                'data' => null,
            ], 404);
        }

        $quest->load('instruments');

        $selected = collect($request->input('selectedInstruments', []))
            ->map(fn ($id) => (string) $id)
            ->unique()
            ->sort()
            ->values();

        $main = collect($quest->mainInstrumentSlugs())
            ->map(fn ($id) => (string) $id)
            ->unique()
            ->sort()
            ->values();

        $success = $selected->count() === $main->count()
            && $selected->values()->all() === $main->values()->all();

        $rewardGranted = null;

        if ($success) {
            MelodyQuestReward::query()->create([
                'child_id' => $child->id,
                'melody_quest_id' => $quest->id,
                'stars' => $quest->reward_stars,
                'coins' => $quest->reward_coins,
            ]);

            $rewardGranted = [
                'stars' => $quest->reward_stars,
                'coins' => $quest->reward_coins,
            ];
        }

        return response()->json([
            'questId' => $quest->slug,
            'success' => $success,
            'rewardGranted' => $rewardGranted,
        ]);
    }
}
