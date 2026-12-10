<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\SoftDeletes;
use Illuminate\Support\Str;

class MelodySong extends Model
{
    use SoftDeletes;

    protected $fillable = [
        'public_id',
        'child_id',
        'mood_id',
        'source',
        'quest_id',
        'duration_ms',
        'title',
        'instruments',
        'events',
    ];

    protected function casts(): array
    {
        return [
            'duration_ms' => 'integer',
            'instruments' => 'array',
            'events' => 'array',
        ];
    }

    public function getRouteKeyName(): string
    {
        return 'public_id';
    }

    protected static function booted(): void
    {
        static::creating(function (MelodySong $song) {
            if (blank($song->public_id)) {
                $song->public_id = (string) Str::uuid();
            }
        });

        static::deleting(function (MelodySong $song) {
            $song->reflections()->each(fn (MelodyReflection $reflection) => $reflection->delete());
        });
    }

    public function child(): BelongsTo
    {
        return $this->belongsTo(Child::class);
    }

    public function reflections(): HasMany
    {
        return $this->hasMany(MelodyReflection::class);
    }
}
