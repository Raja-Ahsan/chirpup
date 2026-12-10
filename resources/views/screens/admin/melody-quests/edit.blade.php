@extends('layouts.admin.app')

@section('title', 'Edit Quest')
@section('page_title', 'Edit Quest')
@section('page_subtitle', $category->title)

@section('content')
    <section class="cu-card cu-form-card cu-form-card--wide">
        <form method="POST" action="{{ route('admin.melody-quests.update', [$category, $quest]) }}" enctype="multipart/form-data" class="cu-form" novalidate>
            @csrf
            @method('PUT')

            <div class="cu-field">
                <label for="slug">Id <span class="cu-required">*</span></label>
                <input id="slug" type="text" name="slug" value="{{ old('slug', $quest->slug) }}">
                @error('slug') <p class="cu-field__error">{{ $message }}</p> @enderror
            </div>

            <div class="cu-form-row cu-form-row--2">
                <div class="cu-field">
                    <label for="intro_image">Intro Image</label>
                    <label class="cu-image-area" for="intro_image">
                        <img id="introPreview" class="cu-image-area__preview" src="{{ $quest->intro_image_path }}" alt="Intro" @if (! $quest->intro_image) hidden @endif>
                        <span class="cu-image-area__placeholder" id="introPlaceholder" @if ($quest->intro_image) hidden @endif>
                            <i class="fa-regular fa-image" aria-hidden="true"></i>
                            <strong>Intro</strong>
                        </span>
                        <input id="intro_image" class="cu-image-area__input" type="file" name="intro_image" accept="image/*">
                    </label>
                    <p class="cu-help">Leave empty to keep current.</p>
                    @error('intro_image') <p class="cu-field__error">{{ $message }}</p> @enderror
                </div>

                <div class="cu-field">
                    <label for="success_image">Success Image</label>
                    <label class="cu-image-area" for="success_image">
                        <img id="successPreview" class="cu-image-area__preview" src="{{ $quest->success_image_path }}" alt="Success" @if (! $quest->success_image) hidden @endif>
                        <span class="cu-image-area__placeholder" id="successPlaceholder" @if ($quest->success_image) hidden @endif>
                            <i class="fa-regular fa-image" aria-hidden="true"></i>
                            <strong>Success</strong>
                        </span>
                        <input id="success_image" class="cu-image-area__input" type="file" name="success_image" accept="image/*">
                    </label>
                    <p class="cu-help">Leave empty to keep current.</p>
                    @error('success_image') <p class="cu-field__error">{{ $message }}</p> @enderror
                </div>
            </div>

            <div class="cu-field">
                <label for="fail_image">Fail Image</label>
                <label class="cu-image-area" for="fail_image">
                    <img id="failPreview" class="cu-image-area__preview" src="{{ $quest->fail_image_path }}" alt="Fail" @if (! $quest->fail_image) hidden @endif>
                    <span class="cu-image-area__placeholder" id="failPlaceholder" @if ($quest->fail_image) hidden @endif>
                        <i class="fa-regular fa-image" aria-hidden="true"></i>
                        <strong>Fail</strong>
                    </span>
                    <input id="fail_image" class="cu-image-area__input" type="file" name="fail_image" accept="image/*">
                </label>
                <p class="cu-help">Leave empty to keep current.</p>
                @error('fail_image') <p class="cu-field__error">{{ $message }}</p> @enderror
            </div>

            <div class="cu-form-row cu-form-row--2">
                <div class="cu-field">
                    <label for="energy_label">Energy Label <span class="cu-required">*</span></label>
                    <input id="energy_label" type="text" name="energy_label" value="{{ old('energy_label', $quest->energy_label) }}">
                    @error('energy_label') <p class="cu-field__error">{{ $message }}</p> @enderror
                </div>

                <div class="cu-field">
                    <label for="max_instruments">Max Instruments <span class="cu-required">*</span></label>
                    <input id="max_instruments" type="number" name="max_instruments" min="1" max="10" value="{{ old('max_instruments', $quest->max_instruments) }}">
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
                        <p class="cu-help">No instruments available.</p>
                    @endforelse
                </div>
                @error('all_instrument_ids') <p class="cu-field__error">{{ $message }}</p> @enderror
                @error('all_instrument_ids.*') <p class="cu-field__error">{{ $message }}</p> @enderror
            </div>

            <div class="cu-field">
                <label>Main Instruments (correct answer) <span class="cu-required">*</span></label>
                <p class="cu-help">Must be a subset of All Instruments. Count must equal Max Instruments.</p>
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
                    <input id="reward_stars" type="number" name="reward_stars" min="0" value="{{ old('reward_stars', $quest->reward_stars) }}">
                    @error('reward_stars') <p class="cu-field__error">{{ $message }}</p> @enderror
                </div>

                <div class="cu-field">
                    <label for="reward_coins">Reward Coins <span class="cu-required">*</span></label>
                    <input id="reward_coins" type="number" name="reward_coins" min="0" value="{{ old('reward_coins', $quest->reward_coins) }}">
                    @error('reward_coins') <p class="cu-field__error">{{ $message }}</p> @enderror
                </div>
            </div>

            <div class="cu-field">
                <label for="status">Active <span class="cu-required">*</span></label>
                <select id="status" name="status">
                    <option value="active" @selected(old('status', $quest->status) === 'active')>Active</option>
                    <option value="inactive" @selected(old('status', $quest->status) === 'inactive')>Inactive</option>
                </select>
                @error('status') <p class="cu-field__error">{{ $message }}</p> @enderror
            </div>

            <div class="cu-form__actions">
                <a href="{{ route('admin.melody-quests.index', $category) }}" class="cu-btn cu-btn--ghost">Cancel</a>
                <button type="submit" class="cu-btn">Update Quest</button>
            </div>
        </form>
    </section>
@endsection

@include('screens.admin.melody-quests.partials.editor-assets')
