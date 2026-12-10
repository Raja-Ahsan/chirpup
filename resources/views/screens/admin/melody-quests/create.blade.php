@extends('layouts.admin.app')

@section('title', 'Add Quest')
@section('page_title', 'Add Quest')
@section('page_subtitle', $category->title)

@section('content')
    <section class="cu-card cu-form-card cu-form-card--wide">
        <form method="POST" action="{{ route('admin.melody-quests.store', $category) }}" enctype="multipart/form-data" class="cu-form" novalidate>
            @csrf

            <div class="cu-field">
                <label for="slug">Id <span class="cu-required">*</span></label>
                <input id="slug" type="text" name="slug" value="{{ old('slug') }}" placeholder="e.g. quest_dragon_happy">
                @error('slug') <p class="cu-field__error">{{ $message }}</p> @enderror
            </div>

            <div class="cu-form-row cu-form-row--2">
                <div class="cu-field">
                    <label for="intro_image">Intro Image <span class="cu-required">*</span></label>
                    <label class="cu-image-area" for="intro_image">
                        <img id="introPreview" class="cu-image-area__preview" alt="Intro preview" hidden>
                        <span class="cu-image-area__placeholder" id="introPlaceholder">
                            <i class="fa-regular fa-image" aria-hidden="true"></i>
                            <strong>Intro</strong>
                        </span>
                        <input id="intro_image" class="cu-image-area__input" type="file" name="intro_image" accept="image/*">
                    </label>
                    @error('intro_image') <p class="cu-field__error">{{ $message }}</p> @enderror
                </div>

                <div class="cu-field">
                    <label for="success_image">Success Image <span class="cu-required">*</span></label>
                    <label class="cu-image-area" for="success_image">
                        <img id="successPreview" class="cu-image-area__preview" alt="Success preview" hidden>
                        <span class="cu-image-area__placeholder" id="successPlaceholder">
                            <i class="fa-regular fa-image" aria-hidden="true"></i>
                            <strong>Success</strong>
                        </span>
                        <input id="success_image" class="cu-image-area__input" type="file" name="success_image" accept="image/*">
                    </label>
                    @error('success_image') <p class="cu-field__error">{{ $message }}</p> @enderror
                </div>
            </div>

            <div class="cu-field">
                <label for="fail_image">Fail Image <span class="cu-required">*</span></label>
                <label class="cu-image-area" for="fail_image">
                    <img id="failPreview" class="cu-image-area__preview" alt="Fail preview" hidden>
                    <span class="cu-image-area__placeholder" id="failPlaceholder">
                        <i class="fa-regular fa-image" aria-hidden="true"></i>
                        <strong>Fail</strong>
                    </span>
                    <input id="fail_image" class="cu-image-area__input" type="file" name="fail_image" accept="image/*">
                </label>
                @error('fail_image') <p class="cu-field__error">{{ $message }}</p> @enderror
            </div>

            <div class="cu-form-row cu-form-row--2">
                <div class="cu-field">
                    <label for="energy_label">Energy Label <span class="cu-required">*</span></label>
                    <input id="energy_label" type="text" name="energy_label" value="{{ old('energy_label', 'JOY ENERGY') }}">
                    @error('energy_label') <p class="cu-field__error">{{ $message }}</p> @enderror
                </div>

                <div class="cu-field">
                    <label for="max_instruments">Max Instruments <span class="cu-required">*</span></label>
                    <input id="max_instruments" type="number" name="max_instruments" min="1" max="10" value="{{ old('max_instruments', 3) }}">
                    @error('max_instruments') <p class="cu-field__error">{{ $message }}</p> @enderror
                </div>
            </div>

            <div class="cu-field">
                <label>All Instruments <span class="cu-required">*</span></label>
                <div class="cu-book-pick-grid">
                    @forelse ($instruments as $instrument)
                        <label class="cu-book-pick">
                            <input
                                type="checkbox"
                                name="all_instrument_ids[]"
                                value="{{ $instrument->id }}"
                                @checked(in_array((string) $instrument->id, array_map('strval', $selectedAllIds), true))
                            >
                            <span class="cu-book-pick__card">
                                @if ($instrument->preview_image)
                                    <img class="cu-book-pick__image" src="{{ $instrument->preview_image_path }}" alt="{{ $instrument->name }}">
                                @else
                                    <span class="cu-book-pick__placeholder">
                                        <i class="fa-solid fa-music" aria-hidden="true"></i>
                                    </span>
                                @endif
                                <span class="cu-book-pick__title">{{ $instrument->name }} <small>({{ $instrument->slug }})</small></span>
                            </span>
                        </label>
                    @empty
                        <p class="cu-help">No active instruments. Add instruments first.</p>
                    @endforelse
                </div>
                @error('all_instrument_ids') <p class="cu-field__error">{{ $message }}</p> @enderror
                @error('all_instrument_ids.*') <p class="cu-field__error">{{ $message }}</p> @enderror
            </div>

            <div class="cu-field">
                <label>Main Instruments (correct answer) <span class="cu-required">*</span></label>
                <p class="cu-help">Must be a subset of All Instruments. Count must equal Max Instruments (default 3).</p>
                <div class="cu-book-pick-grid">
                    @foreach ($instruments as $instrument)
                        <label class="cu-book-pick">
                            <input
                                type="checkbox"
                                name="main_instrument_ids[]"
                                value="{{ $instrument->id }}"
                                @checked(in_array((string) $instrument->id, array_map('strval', $selectedMainIds), true))
                            >
                            <span class="cu-book-pick__card">
                                <span class="cu-book-pick__placeholder">
                                    <i class="fa-solid fa-star" aria-hidden="true"></i>
                                </span>
                                <span class="cu-book-pick__title">{{ $instrument->slug }}</span>
                            </span>
                        </label>
                    @endforeach
                </div>
                @error('main_instrument_ids') <p class="cu-field__error">{{ $message }}</p> @enderror
                @error('main_instrument_ids.*') <p class="cu-field__error">{{ $message }}</p> @enderror
            </div>

            <div class="cu-form-row cu-form-row--2">
                <div class="cu-field">
                    <label for="reward_stars">Reward Stars <span class="cu-required">*</span></label>
                    <input id="reward_stars" type="number" name="reward_stars" min="0" value="{{ old('reward_stars', 0) }}">
                    @error('reward_stars') <p class="cu-field__error">{{ $message }}</p> @enderror
                </div>

                <div class="cu-field">
                    <label for="reward_coins">Reward Coins <span class="cu-required">*</span></label>
                    <input id="reward_coins" type="number" name="reward_coins" min="0" value="{{ old('reward_coins', 0) }}">
                    @error('reward_coins') <p class="cu-field__error">{{ $message }}</p> @enderror
                </div>
            </div>

            <div class="cu-field">
                <label for="status">Active <span class="cu-required">*</span></label>
                <select id="status" name="status">
                    <option value="active" @selected(old('status', 'active') === 'active')>Active</option>
                    <option value="inactive" @selected(old('status') === 'inactive')>Inactive</option>
                </select>
                @error('status') <p class="cu-field__error">{{ $message }}</p> @enderror
            </div>

            <div class="cu-form__actions">
                <a href="{{ route('admin.melody-quests.index', $category) }}" class="cu-btn cu-btn--ghost">Cancel</a>
                <button type="submit" class="cu-btn">Save Quest</button>
            </div>
        </form>
    </section>
@endsection

@include('screens.admin.melody-quests.partials.editor-assets')
