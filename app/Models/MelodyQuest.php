<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Casts\Attribute;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\SoftDeletes;

class MelodyQuest extends Model
{
    use SoftDeletes;

    protected $fillable = [
        'slug',
        'intro_image',
        'success_image',
        'fail_image',
        'energy_label',
        'max_instruments',
        'reward_stars',
        'reward_coins',
        'status',
    ];

    protected function casts(): array
    {
        return [
            'max_instruments' => 'integer',
            'reward_stars' => 'integer',
            'reward_coins' => 'integer',
        ];
    }

    public function getRouteKeyName(): string
    {
        return 'slug';
    }

    protected function introImagePath(): Attribute
    {
        return Attribute::get(fn (): ?string => $this->imageUrl($this->intro_image));
    }

    protected function successImagePath(): Attribute
    {
        return Attribute::get(fn (): ?string => $this->imageUrl($this->success_image));
    }

    protected function failImagePath(): Attribute
    {
        return Attribute::get(fn (): ?string => $this->imageUrl($this->fail_image));
    }

    public function instruments(): BelongsToMany
    {
        return $this->belongsToMany(
            MelodyInstrument::class,
            'melody_quest_instrument',
            'melody_quest_id',
            'melody_instrument_id'
        )->withPivot('is_main')->withTimestamps();
    }

    public function rewards(): HasMany
    {
        return $this->hasMany(MelodyQuestReward::class);
    }

    /**
     * @return list<string>
     */
    public function allInstrumentSlugs(): array
    {
        return $this->instruments
            ->pluck('slug')
            ->values()
            ->all();
    }

    /**
     * @return list<string>
     */
    public function mainInstrumentSlugs(): array
    {
        return $this->instruments
            ->filter(fn (MelodyInstrument $instrument) => (bool) $instrument->pivot->is_main)
            ->pluck('slug')
            ->values()
            ->all();
    }

    /**
     * @param  list<int|string>  $allInstrumentIds
     * @param  list<int|string>  $mainInstrumentIds
     */
    public function syncInstruments(array $allInstrumentIds, array $mainInstrumentIds): void
    {
        $mainLookup = collect($mainInstrumentIds)
            ->map(fn ($id) => (int) $id)
            ->unique()
            ->flip();

        $payload = collect($allInstrumentIds)
            ->map(fn ($id) => (int) $id)
            ->unique()
            ->mapWithKeys(fn (int $id) => [
                $id => ['is_main' => $mainLookup->has($id)],
            ])
            ->all();

        $this->instruments()->sync($payload);
    }

    private function imageUrl(?string $filename): ?string
    {
        if (! $filename) {
            return null;
        }

        return asset('assets/melody_quests/'.$filename);
    }
}
