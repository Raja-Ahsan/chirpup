<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        $driver = Schema::getConnection()->getDriverName();

        if ($driver === 'mysql') {
            DB::statement('ALTER TABLE melody_songs MODIFY mood_id VARCHAR(255) NULL');
        } elseif ($driver === 'pgsql') {
            DB::statement('ALTER TABLE melody_songs ALTER COLUMN mood_id DROP NOT NULL');
        }
        // sqlite: original create migration already uses nullable mood_id for fresh installs

        if (! Schema::hasTable('melody_song_rewards')) {
            Schema::create('melody_song_rewards', function (Blueprint $table) {
                $table->id();
                $table->foreignId('child_id')->constrained('children')->cascadeOnDelete();
                $table->foreignId('melody_song_id')->constrained('melody_songs')->cascadeOnDelete();
                $table->unsignedInteger('stars')->default(0);
                $table->unsignedInteger('coins')->default(0);
                $table->timestamps();

                $table->index('child_id');
                $table->index(['child_id', 'created_at']);
            });
        }
    }

    public function down(): void
    {
        Schema::dropIfExists('melody_song_rewards');

        $driver = Schema::getConnection()->getDriverName();

        if ($driver === 'mysql') {
            DB::statement("UPDATE melody_songs SET mood_id = '' WHERE mood_id IS NULL");
            DB::statement('ALTER TABLE melody_songs MODIFY mood_id VARCHAR(255) NOT NULL');
        } elseif ($driver === 'pgsql') {
            DB::statement("UPDATE melody_songs SET mood_id = '' WHERE mood_id IS NULL");
            DB::statement('ALTER TABLE melody_songs ALTER COLUMN mood_id SET NOT NULL');
        }
    }
};
