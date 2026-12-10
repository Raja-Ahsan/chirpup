<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Casts\Attribute;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;
use Illuminate\Database\Eloquent\SoftDeletes;

class MelodyInstrument extends Model
{
    use SoftDeletes;

    protected $fillable = [
        'slug',
        'name',
        'preview_image',
        'status',
    ];

    public function getRouteKeyName(): string
    {
        return 'slug';
    }

    protected function previewImagePath(): Attribute
    {
        return Attribute::get(function (): ?string {
            if (! $this->preview_image) {
                return null;
            }

            return asset('assets/melody_instruments/'.$this->preview_image);
        });
    }

    public function quests(): BelongsToMany
    {
        return $this->belongsToMany(
            MelodyQuest::class,
            'melody_quest_instrument',
            'melody_instrument_id',
            'melody_quest_id'
        )->withPivot('is_main')->withTimestamps();
    }
}
