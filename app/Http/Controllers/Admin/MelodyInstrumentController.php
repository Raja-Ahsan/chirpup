<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\GameCategory;
use App\Models\MelodyInstrument;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\File;
use Illuminate\Validation\Rule;
use Illuminate\View\View;

class MelodyInstrumentController extends Controller
{
    private const CATEGORY_SLUG = 'music';

    public function index(Request $request, GameCategory $gameCategory): View|RedirectResponse
    {
        if ($redirect = $this->ensureMelodyCategory($gameCategory)) {
            return $redirect;
        }

        $search = trim((string) $request->query('q', ''));

        $instruments = MelodyInstrument::query()
            ->when($search !== '', function ($query) use ($search) {
                $query->where(function ($inner) use ($search) {
                    $inner->where('name', 'like', "%{$search}%")
                        ->orWhere('slug', 'like', "%{$search}%");
                });
            })
            ->orderBy('id')
            ->paginate(12)
            ->withQueryString();

        return view('screens.admin.melody-instruments.index', [
            'category' => $gameCategory,
            'instruments' => $instruments,
            'search' => $search,
        ]);
    }

    public function create(GameCategory $gameCategory): View|RedirectResponse
    {
        if ($redirect = $this->ensureMelodyCategory($gameCategory)) {
            return $redirect;
        }

        return view('screens.admin.melody-instruments.create', [
            'category' => $gameCategory,
        ]);
    }

    public function store(Request $request, GameCategory $gameCategory): RedirectResponse
    {
        if ($redirect = $this->ensureMelodyCategory($gameCategory)) {
            return $redirect;
        }

        $data = collect($this->validated($request))->except('preview_image')->all();

        if ($request->hasFile('preview_image')) {
            $data['preview_image'] = $this->storeImage($request);
        }

        MelodyInstrument::query()->create($data);

        return redirect()
            ->route('admin.melody-instruments.index', $gameCategory)
            ->with('success', 'Instrument created successfully.');
    }

    public function edit(GameCategory $gameCategory, MelodyInstrument $instrument): View|RedirectResponse
    {
        if ($redirect = $this->ensureMelodyCategory($gameCategory)) {
            return $redirect;
        }

        return view('screens.admin.melody-instruments.edit', [
            'category' => $gameCategory,
            'instrument' => $instrument,
        ]);
    }

    public function update(Request $request, GameCategory $gameCategory, MelodyInstrument $instrument): RedirectResponse
    {
        if ($redirect = $this->ensureMelodyCategory($gameCategory)) {
            return $redirect;
        }

        $data = collect($this->validated($request, $instrument))->except('preview_image')->all();

        if ($request->hasFile('preview_image')) {
            $this->deleteImageFile($instrument->preview_image);
            $data['preview_image'] = $this->storeImage($request);
        }

        $instrument->update($data);

        return redirect()
            ->route('admin.melody-instruments.index', $gameCategory)
            ->with('success', 'Instrument updated successfully.');
    }

    public function destroy(GameCategory $gameCategory, MelodyInstrument $instrument): RedirectResponse
    {
        if ($redirect = $this->ensureMelodyCategory($gameCategory)) {
            return $redirect;
        }

        $this->deleteImageFile($instrument->preview_image);
        $instrument->delete();

        return redirect()
            ->route('admin.melody-instruments.index', $gameCategory)
            ->with('success', 'Instrument deleted successfully.');
    }

    private function ensureMelodyCategory(GameCategory $gameCategory): ?RedirectResponse
    {
        if ($gameCategory->slug !== self::CATEGORY_SLUG) {
            return redirect()
                ->route('admin.games.by-category', $gameCategory)
                ->with('error', 'Instruments are only available for Melody Mixer.');
        }

        return null;
    }

    private function validated(Request $request, ?MelodyInstrument $instrument = null): array
    {
        return $request->validate([
            'slug' => [
                'required',
                'string',
                'max:100',
                'regex:/^[a-z0-9_]+$/',
                Rule::unique('melody_instruments', 'slug')->ignore($instrument?->id)->whereNull('deleted_at'),
            ],
            'name' => ['required', 'string', 'max:255'],
            'status' => ['required', 'string', Rule::in(['active', 'inactive'])],
            'preview_image' => ['nullable', 'image', 'mimes:png,jpg,jpeg,webp', 'max:4096'],
        ], [
            'slug.regex' => 'Instrument id may only contain lowercase letters, numbers, and underscores.',
        ]);
    }

    private function storeImage(Request $request): string
    {
        $directory = public_path('assets/melody_instruments');
        File::ensureDirectoryExists($directory);

        $filename = uniqid('instrument_', true).'.'.$request->file('preview_image')->getClientOriginalExtension();
        $request->file('preview_image')->move($directory, $filename);

        return $filename;
    }

    private function deleteImageFile(?string $filename): void
    {
        if (! $filename) {
            return;
        }

        $path = public_path('assets/melody_instruments/'.$filename);
        if (File::exists($path)) {
            File::delete($path);
        }
    }
}
