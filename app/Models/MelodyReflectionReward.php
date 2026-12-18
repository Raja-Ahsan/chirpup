<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class MelodyReflectionReward extends Model
{
    protected $fillable = [
        'child_id',
        'melody_reflection_id',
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

    public function reflection(): BelongsTo
    {
        return $this->belongsTo(MelodyReflection::class, 'melody_reflection_id');
    }
}
