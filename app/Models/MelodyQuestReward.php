<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class MelodyQuestReward extends Model
{
    protected $fillable = [
        'child_id',
        'melody_quest_id',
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

    public function quest(): BelongsTo
    {
        return $this->belongsTo(MelodyQuest::class, 'melody_quest_id');
    }
}
