<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\SoftDeletes;
use Illuminate\Support\Str;

class MelodyReflection extends Model
{
    use SoftDeletes;

    protected $fillable = [
        'public_id',
        'child_id',
        'melody_song_id',
        'inspiration_tag',
        'note',
    ];

    public function getRouteKeyName(): string
    {
        return 'public_id';
    }

    protected static function booted(): void
    {
        static::creating(function (MelodyReflection $reflection) {
            if (blank($reflection->public_id)) {
                $reflection->public_id = (string) Str::uuid();
            }
        });
    }

    public function child(): BelongsTo
    {
        return $this->belongsTo(Child::class);
    }

    public function song(): BelongsTo
    {
        return $this->belongsTo(MelodySong::class, 'melody_song_id');
    }
}
