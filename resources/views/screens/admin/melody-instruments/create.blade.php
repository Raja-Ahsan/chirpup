@extends('layouts.admin.app')

@section('title', 'Add Instrument')
@section('page_title', 'Add Instrument')
@section('page_subtitle', $category->title)

@section('content')
    <section class="cu-card cu-form-card cu-form-card--wide">
        <form method="POST" action="{{ route('admin.melody-instruments.store', $category) }}" enctype="multipart/form-data" class="cu-form" novalidate>
            @csrf

            <div class="cu-field">
                <label for="slug">Id (slug) <span class="cu-required">*</span></label>
                <input id="slug" type="text" name="slug" value="{{ old('slug') }}" placeholder="e.g. piano, hand_bells">
                <p class="cu-help">Must match app config instrument ids exactly (lowercase, underscores).</p>
                @error('slug') <p class="cu-field__error">{{ $message }}</p> @enderror
            </div>

            <div class="cu-field">
                <label for="name">Name <span class="cu-required">*</span></label>
                <input id="name" type="text" name="name" value="{{ old('name') }}">
                @error('name') <p class="cu-field__error">{{ $message }}</p> @enderror
            </div>

            <div class="cu-field">
                <label for="preview_image">Preview Image</label>
                <label class="cu-image-area" for="preview_image">
                    <img id="imagePreview" class="cu-image-area__preview" alt="Preview" hidden>
                    <span class="cu-image-area__placeholder" id="imagePlaceholder">
                        <i class="fa-regular fa-image" aria-hidden="true"></i>
                        <strong>Optional thumbnail</strong>
                        <small>PNG, JPG, or WEBP up to 4MB</small>
                    </span>
                    <input id="preview_image" class="cu-image-area__input" type="file" name="preview_image" accept="image/*">
                </label>
                @error('preview_image') <p class="cu-field__error">{{ $message }}</p> @enderror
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
                <a href="{{ route('admin.melody-instruments.index', $category) }}" class="cu-btn cu-btn--ghost">Cancel</a>
                <button type="submit" class="cu-btn">Save Instrument</button>
            </div>
        </form>
    </section>
@endsection

@include('screens.admin.melody-instruments.partials.editor-assets')
