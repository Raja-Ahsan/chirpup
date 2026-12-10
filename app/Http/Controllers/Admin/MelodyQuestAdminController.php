<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\GameCategory;
use App\Models\MelodyInstrument;
use App\Models\MelodyQuest;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\File;
use Illuminate\Validation\Rule;
use Illuminate\Validation\ValidationException;
use Illuminate\View\View;

class MelodyQuestAdminController extends Controller
{
    private const CATEGORY_SLUG = 'music';

    public function index(Request $request, GameCategory $gameCategory): View|RedirectResponse
    {
        if ($redirect = $this->ensureMelodyCategory($gameCategory)) {
            return $redirect;
        }

        $search = trim((string) $request->query('q', ''));

        $quests = MelodyQuest::query()
            ->withCount([
                'instruments as all_instruments_count',
                'instruments as main_instruments_count' => fn ($query) => $query->where('melody_quest_instrument.is_main', true),
            ])
            ->when($search !== '', function ($query) use ($search) {
                $query->where(function ($inner) use ($search) {
                    $inner->where('slug', 'like', "%{$search}%")
                        ->orWhere('energy_label', 'like', "%{$search}%");
                });
            })
            ->orderByDesc('id')
            ->paginate(12)
            ->withQueryString();

        return view('screens.admin.melody-quests.index', [
            'category' => $gameCategory,
            'quests' => $quests,
            'search' => $search,
        ]);
    }

    public function create(GameCategory $gameCategory): View|RedirectResponse
    {
        if ($redirect = $this->ensureMelodyCategory($gameCategory)) {
            return $redirect;
        }

        return view('screens.admin.melody-quests.create', [
            'category' => $gameCategory,
            'instruments' => $this->activeInstruments(),
            'selectedAllIds' => old('all_instrument_ids', []),
            'selectedMainIds' => old('main_instrument_ids', []),
        ]);
    }

    public function store(Request $request, GameCategory $gameCategory): RedirectResponse
    {
        if ($redirect = $this->ensureMelodyCategory($gameCategory)) {
            return $redirect;
        }

        $validated = $this->validated($request);
        $this->assertInstrumentRules($validated);

        $data = collect($validated)->except([
            'intro_image',
            'success_image',
            'fail_image',
            'all_instrument_ids',
            'main_instrument_ids',
        ])->all();

        $data['intro_image'] = $this->storeImage($request, 'intro_image');
        $data['success_image'] = $this->storeImage($request, 'success_image');
        $data['fail_image'] = $this->storeImage($request, 'fail_image');

        $quest = MelodyQuest::query()->create($data);
        $quest->syncInstruments(
            $validated['all_instrument_ids'],
            $validated['main_instrument_ids']
        );

        return redirect()
            ->route('admin.melody-quests.index', $gameCategory)
            ->with('success', 'Quest created successfully.');
    }

    public function edit(GameCategory $gameCategory, MelodyQuest $quest): View|RedirectResponse
    {
        if ($redirect = $this->ensureMelodyCategory($gameCategory)) {
            return $redirect;
        }

        $quest->load('instruments');

        return view('screens.admin.melody-quests.edit', [
            'category' => $gameCategory,
            'quest' => $quest,
            'instruments' => $this->activeInstruments($quest),
            'selectedAllIds' => old(
                'all_instrument_ids',
                $quest->instruments->pluck('id')->map(fn ($id) => (string) $id)->all()
            ),
            'selectedMainIds' => old(
                'main_instrument_ids',
                $quest->instruments
                    ->filter(fn ($instrument) => (bool) $instrument->pivot->is_main)
                    ->pluck('id')
                    ->map(fn ($id) => (string) $id)
                    ->all()
            ),
        ]);
    }

    public function update(Request $request, GameCategory $gameCategory, MelodyQuest $quest): RedirectResponse
    {
        if ($redirect = $this->ensureMelodyCategory($gameCategory)) {
            return $redirect;
        }

        $validated = $this->validated($request, $quest);
        $this->assertInstrumentRules($validated);

        $data = collect($validated)->except([
            'intro_image',
            'success_image',
            'fail_image',
            'all_instrument_ids',
            'main_instrument_ids',
        ])->all();

        foreach (['intro_image', 'success_image', 'fail_image'] as $field) {
            if ($request->hasFile($field)) {
                $this->deleteImageFile($quest->{$field});
                $data[$field] = $this->storeImage($request, $field);
            }
        }

        $quest->update($data);
        $quest->syncInstruments(
            $validated['all_instrument_ids'],
            $validated['main_instrument_ids']
        );

        return redirect()
            ->route('admin.melody-quests.index', $gameCategory)
            ->with('success', 'Quest updated successfully.');
    }

    public function destroy(GameCategory $gameCategory, MelodyQuest $quest): RedirectResponse
    {
        if ($redirect = $this->ensureMelodyCategory($gameCategory)) {
            return $redirect;
        }

        $this->deleteImageFile($quest->intro_image);
        $this->deleteImageFile($quest->success_image);
        $this->deleteImageFile($quest->fail_image);
        $quest->instruments()->detach();
        $quest->delete();

        return redirect()
            ->route('admin.melody-quests.index', $gameCategory)
            ->with('success', 'Quest deleted successfully.');
    }

    private function ensureMelodyCategory(GameCategory $gameCategory): ?RedirectResponse
    {
        if ($gameCategory->slug !== self::CATEGORY_SLUG) {
            return redirect()
                ->route('admin.games.by-category', $gameCategory)
                ->with('error', 'Quests are only available for Melody Mixer.');
        }

        return null;
    }

    private function activeInstruments(?MelodyQuest $quest = null)
    {
        $selectedIds = $quest
            ? $quest->instruments->pluck('id')->all()
            : [];

        return MelodyInstrument::query()
            ->where(function ($query) use ($selectedIds) {
                $query->where('status', 'active');
                if ($selectedIds !== []) {
                    $query->orWhereIn('id', $selectedIds);
                }
            })
            ->orderBy('name')
            ->get();
    }

    private function validated(Request $request, ?MelodyQuest $quest = null): array
    {
        return $request->validate([
            'slug' => [
                'required',
                'string',
                'max:255',
                'regex:/^[a-z0-9_]+$/',
                Rule::unique('melody_quests', 'slug')->ignore($quest?->id)->whereNull('deleted_at'),
            ],
            'energy_label' => ['required', 'string', 'max:255'],
            'max_instruments' => ['required', 'integer', 'min:1', 'max:10'],
            'reward_stars' => ['required', 'integer', 'min:0', 'max:999999'],
            'reward_coins' => ['required', 'integer', 'min:0', 'max:999999'],
            'status' => ['required', 'string', Rule::in(['active', 'inactive'])],
            'all_instrument_ids' => ['required', 'array', 'min:1'],
            'all_instrument_ids.*' => [
                'integer',
                Rule::exists('melody_instruments', 'id')->where(fn ($query) => $query->where('status', 'active')->whereNull('deleted_at')),
            ],
            'main_instrument_ids' => ['required', 'array'],
            'main_instrument_ids.*' => ['integer'],
            'intro_image' => [$quest ? 'nullable' : 'required', 'image', 'mimes:png,jpg,jpeg,webp', 'max:5120'],
            'success_image' => [$quest ? 'nullable' : 'required', 'image', 'mimes:png,jpg,jpeg,webp', 'max:5120'],
            'fail_image' => [$quest ? 'nullable' : 'required', 'image', 'mimes:png,jpg,jpeg,webp', 'max:5120'],
        ], [
            'slug.regex' => 'Quest id may only contain lowercase letters, numbers, and underscores.',
        ]);
    }

    private function assertInstrumentRules(array $validated): void
    {
        $allIds = collect($validated['all_instrument_ids'] ?? [])->map(fn ($id) => (int) $id)->unique()->values();
        $mainIds = collect($validated['main_instrument_ids'] ?? [])->map(fn ($id) => (int) $id)->unique()->values();
        $max = (int) $validated['max_instruments'];

        if ($mainIds->diff($allIds)->isNotEmpty()) {
            throw ValidationException::withMessages([
                'main_instrument_ids' => 'Main instruments must be selected from all instruments.',
            ]);
        }

        if ($mainIds->count() !== $max) {
            throw ValidationException::withMessages([
                'main_instrument_ids' => "Select exactly {$max} main (correct) instruments.",
            ]);
        }
    }

    private function storeImage(Request $request, string $field): string
    {
        $directory = public_path('assets/melody_quests');
        File::ensureDirectoryExists($directory);

        $filename = uniqid($field.'_', true).'.'.$request->file($field)->getClientOriginalExtension();
        $request->file($field)->move($directory, $filename);

        return $filename;
    }

    private function deleteImageFile(?string $filename): void
    {
        if (! $filename) {
            return;
        }

        $path = public_path('assets/melody_quests/'.$filename);
        if (File::exists($path)) {
            File::delete($path);
        }
    }
}
