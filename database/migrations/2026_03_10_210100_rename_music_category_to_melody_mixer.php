<?php

use App\Models\GameCategory;
use App\Services\GameCategorySidebarSync;
use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        // Keep slug = "music" (Flutter/API category slug). Only rename the display title.
        $updated = DB::table('game_categories')
            ->where('slug', 'music')
            ->whereNull('deleted_at')
            ->update([
                'title' => 'Melody Mixer',
                'description' => 'Create melodies, play music quests, and reflect through sound.',
                'updated_at' => now(),
            ]);

        if ($updated === 0) {
            return;
        }

        $category = GameCategory::query()->where('slug', 'music')->first();
        if ($category) {
            GameCategorySidebarSync::sync($category);
        }
    }

    public function down(): void
    {
        DB::table('game_categories')
            ->where('slug', 'music')
            ->whereNull('deleted_at')
            ->update([
                'title' => 'Music',
                'description' => 'Feel better through musical play and rhythm.',
                'updated_at' => now(),
            ]);

        $category = GameCategory::query()->where('slug', 'music')->first();
        if ($category) {
            GameCategorySidebarSync::sync($category);
        }
    }
};
