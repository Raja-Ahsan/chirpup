<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('melody_instruments', function (Blueprint $table) {
            $table->id();
            $table->string('slug')->unique();
            $table->string('name');
            $table->string('preview_image')->nullable();
            $table->string('status')->default('active');
            $table->timestamps();
            $table->softDeletes();
        });

        Schema::create('melody_quests', function (Blueprint $table) {
            $table->id();
            $table->string('slug')->unique();
            $table->string('intro_image');
            $table->string('success_image');
            $table->string('fail_image');
            $table->string('energy_label')->default('JOY ENERGY');
            $table->unsignedTinyInteger('max_instruments')->default(3);
            $table->unsignedInteger('reward_stars')->default(0);
            $table->unsignedInteger('reward_coins')->default(0);
            $table->string('status')->default('active');
            $table->timestamps();
            $table->softDeletes();
        });

        Schema::create('melody_quest_instrument', function (Blueprint $table) {
            $table->id();
            $table->foreignId('melody_quest_id')->constrained('melody_quests')->cascadeOnDelete();
            $table->foreignId('melody_instrument_id')->constrained('melody_instruments')->cascadeOnDelete();
            $table->boolean('is_main')->default(false);
            $table->timestamps();

            $table->unique(['melody_quest_id', 'melody_instrument_id'], 'melody_quest_instrument_unique');
        });

        Schema::create('melody_songs', function (Blueprint $table) {
            $table->id();
            $table->uuid('public_id')->unique();
            $table->foreignId('child_id')->constrained('children')->cascadeOnDelete();
            $table->string('mood_id')->nullable();
            $table->string('source');
            $table->string('quest_id')->nullable();
            $table->unsignedInteger('duration_ms')->default(0);
            $table->string('title');
            $table->json('instruments')->nullable();
            $table->json('events');
            $table->timestamps();
            $table->softDeletes();

            $table->index(['child_id', 'mood_id']);
        });

        Schema::create('melody_reflections', function (Blueprint $table) {
            $table->id();
            $table->uuid('public_id')->unique();
            $table->foreignId('child_id')->constrained('children')->cascadeOnDelete();
            $table->foreignId('melody_song_id')->constrained('melody_songs')->cascadeOnDelete();
            $table->string('inspiration_tag');
            $table->text('note')->nullable();
            $table->timestamps();
            $table->softDeletes();

            $table->index('child_id');
        });

        Schema::create('melody_quest_rewards', function (Blueprint $table) {
            $table->id();
            $table->foreignId('child_id')->constrained('children')->cascadeOnDelete();
            $table->foreignId('melody_quest_id')->constrained('melody_quests')->cascadeOnDelete();
            $table->unsignedInteger('stars')->default(0);
            $table->unsignedInteger('coins')->default(0);
            $table->timestamps();

            $table->index('child_id');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('melody_quest_rewards');
        Schema::dropIfExists('melody_reflections');
        Schema::dropIfExists('melody_songs');
        Schema::dropIfExists('melody_quest_instrument');
        Schema::dropIfExists('melody_quests');
        Schema::dropIfExists('melody_instruments');
    }
};
