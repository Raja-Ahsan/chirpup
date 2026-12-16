<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class MelodySongReward extends Model
{
    protected $fillable = [
        'child_id',
        'melody_song_id',
        'stars',
        'coins',
    ];

    protected function casts(): array
    {
        return [
            'stars' => 'integer',
            'coins' => 'integer',
        ];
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
