<?php

namespace Database\Seeders;

use App\Models\MelodyInstrument;
use Illuminate\Database\Seeder;

class MelodyInstrumentSeeder extends Seeder
{
    public function run(): void
    {
        $instruments = [
            ['slug' => 'piano', 'name' => 'Piano'],
            ['slug' => 'drum', 'name' => 'Drum'],
            ['slug' => 'trumpet', 'name' => 'Trumpet'],
            ['slug' => 'xylophone', 'name' => 'Xylophone'],
            ['slug' => 'chimebars', 'name' => 'Chime Bars'],
            ['slug' => 'hand_bells', 'name' => 'Hand Bells'],
            ['slug' => 'violin', 'name' => 'Violin'],
            ['slug' => 'flute', 'name' => 'Flute'],
            ['slug' => 'maracas', 'name' => 'Maracas'],
            ['slug' => 'bongo', 'name' => 'Bongo'],
        ];

        foreach ($instruments as $instrument) {
            MelodyInstrument::query()->updateOrCreate(
                ['slug' => $instrument['slug']],
                [
                    'name' => $instrument['name'],
                    'status' => 'active',
                ]
            );
        }
    }
}
