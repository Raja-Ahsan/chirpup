<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('melody_reflection_rewards', function (Blueprint $table) {
            $table->id();
            $table->foreignId('child_id')->constrained('children')->cascadeOnDelete();
            $table->foreignId('melody_reflection_id')->constrained('melody_reflections')->cascadeOnDelete();
            $table->unsignedInteger('stars')->default(0);
            $table->unsignedInteger('coins')->default(0);
            $table->timestamps();

            $table->index('child_id');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('melody_reflection_rewards');
    }
};
