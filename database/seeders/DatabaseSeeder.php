<?php

namespace Database\Seeders;

use App\Models\User;
use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;

class DatabaseSeeder extends Seeder
{
    use WithoutModelEvents;

    /**
     * Seed the application's database.
     */
    public function run(): void
    {
        // User::factory(10)->create();

        $this->call([
            UserSeeder::class,
            CmsModuleSeeder::class,
            CmsModulePermissionsSeeder::class,
            YearSeeder::class,
            CharacterSeeder::class,
            GameMoodSeeder::class,
            GameCategorySeeder::class,
            BookSeeder::class,
            GameSeeder::class,
            GameTypeSeeder::class,
            GameCompleteSeeder::class,
            BookMarkSeeder::class,
            MelodyInstrumentSeeder::class,
        ]);
    }
}
