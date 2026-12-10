<?php

use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\BookmarkController;
use App\Http\Controllers\Api\CharacterController;
use App\Http\Controllers\Api\ChildController;
use App\Http\Controllers\Api\CompleteGameController;
use App\Http\Controllers\Api\GameCategoryController;
use App\Http\Controllers\Api\GameController;
use App\Http\Controllers\Api\GameMoodController;
use App\Http\Controllers\Api\GameTypeController;
use App\Http\Controllers\Api\MelodyQuestController;
use App\Http\Controllers\Api\MelodyReflectionController;
use App\Http\Controllers\Api\MelodySongController;
use App\Http\Controllers\Api\OtpController;
use App\Http\Controllers\Api\StartGameController;
use App\Http\Controllers\Api\YearController;
use Illuminate\Support\Facades\Route;

Route::post('/auth/register', [AuthController::class, 'register']);
Route::post('/login', [AuthController::class, 'login']);
Route::post('/auth/verify-email', [OtpController::class, 'verify']);
Route::post('/auth/resend-otp', [OtpController::class, 'resend']);
Route::post('/forgot-password', [AuthController::class, 'forgotPassword']);
Route::post('/reset-password', [AuthController::class, 'resetPassword']);

Route::get('/years', [YearController::class, 'index']);
Route::get('/years/{year}', [YearController::class, 'show']);

Route::get('/characters', [CharacterController::class, 'index']);
Route::get('/characters/{character:slug}', [CharacterController::class, 'show']);

Route::get('/moods', [GameMoodController::class, 'index']);
Route::get('/moods/{mood:slug}/categories', [GameMoodController::class, 'categories']);
Route::get('/moods/{mood:slug}', [GameMoodController::class, 'show']);

Route::get('/game-categories', [GameCategoryController::class, 'index']);
Route::get('/game-categories/{gameCategory:slug}', [GameCategoryController::class, 'show']);

Route::get('/games', [GameController::class, 'index']);
Route::get('/games/{game:slug}', [GameController::class, 'show']);

Route::get('/game-types', [GameTypeController::class, 'index']);
Route::get('/game-types/{gameType:slug}', [GameTypeController::class, 'show']);

Route::get('/start_game', StartGameController::class);

Route::middleware('auth:sanctum')->group(function () {
    Route::post('/logout', [AuthController::class, 'logout']);
    Route::get('/user', [AuthController::class, 'user']);
    Route::post('/change-password', [AuthController::class, 'changePassword']);
    Route::post('/update-profile', [AuthController::class, 'updateProfile']);
    Route::post('/parent-pin', [AuthController::class, 'parentPin']);
    Route::post('/parent-pin/verify', [AuthController::class, 'verifyParentPin']);

    Route::get('/children', [ChildController::class, 'index']);
    Route::post('/children', [ChildController::class, 'store']);
    Route::get('/children/{child:slug}', [ChildController::class, 'show']);
    Route::put('/children/{child:slug}', [ChildController::class, 'update']);
    Route::patch('/children/{child:slug}', [ChildController::class, 'update']);
    Route::post('/children/{child:slug}/mood', [ChildController::class, 'updateMood']);
    Route::delete('/children/{child:slug}', [ChildController::class, 'destroy']);

    Route::get('/complete-game', [CompleteGameController::class, 'index']);
    Route::get('/complete-game/view', [CompleteGameController::class, 'view']);
    Route::get('/complete-game/{gameComplete}', [CompleteGameController::class, 'show']);
    Route::post('/complete-game', [CompleteGameController::class, 'store']);

    Route::get('/bookmark', [BookmarkController::class, 'index']);
    Route::post('/bookmark', [BookmarkController::class, 'store']);
    Route::put('/bookmark/{bookmark}', [BookmarkController::class, 'update']);
    Route::patch('/bookmark/{bookmark}', [BookmarkController::class, 'update']);
    Route::delete('/bookmark/{bookmark}', [BookmarkController::class, 'destroy']);

    // Melody Mixer (child-scoped; :child = child slug, same as other /children routes)
    Route::post('/children/{child:slug}/melody/songs', [MelodySongController::class, 'store']);
    Route::get('/children/{child:slug}/melody/songs', [MelodySongController::class, 'index']);
    Route::get('/children/{child:slug}/melody/songs/{song:public_id}', [MelodySongController::class, 'show']);
    Route::patch('/children/{child:slug}/melody/songs/{song:public_id}', [MelodySongController::class, 'update']);
    Route::delete('/children/{child:slug}/melody/songs/{song:public_id}', [MelodySongController::class, 'destroy']);

    Route::get('/children/{child:slug}/melody/quest', [MelodyQuestController::class, 'current']);
    // Quests are a global pool (not Child-owned). Disable scoped binding so Laravel
    // does not call Child::quests() for {quest}.
    Route::post('/children/{child:slug}/melody/quest/{quest:slug}/complete', [MelodyQuestController::class, 'complete'])
        ->withoutScopedBindings();

    Route::post('/children/{child:slug}/melody/reflections', [MelodyReflectionController::class, 'store']);
    Route::get('/children/{child:slug}/melody/reflections', [MelodyReflectionController::class, 'index']);
    Route::delete('/children/{child:slug}/melody/reflections/{reflection:public_id}', [MelodyReflectionController::class, 'destroy']);
});
