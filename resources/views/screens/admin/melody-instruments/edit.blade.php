@extends('layouts.admin.app')

@section('title', 'Edit Instrument')
@section('page_title', 'Edit Instrument')
@section('page_subtitle', $category->title)

@section('content')
    <section class="cu-card cu-form-card cu-form-card--wide">
        <form method="POST" action="{{ route('admin.melody-instruments.update', [$category, $instrument]) }}" enctype="multipart/form-data" class="cu-form" novalidate>
            @csrf
            @method('PUT')

            <div class="cu-field">
                <label for="slug">Id (slug) <span class="cu-required">*</span></label>
                <input id="slug" type="text" name="slug" value="{{ old('slug', $instrument->slug) }}">
                <p class="cu-help">Must match app config instrument ids exactly (lowercase, underscores).</p>
                @error('slug') <p class="cu-field__error">{{ $message }}</p> @enderror
            </div>

            <div class="cu-field">
                <label for="name">Name <span class="cu-required">*</span></label>
                <input id="name" type="text" name="name" value="{{ old('name', $instrument->name) }}">
                @error('name') <p class="cu-field__error">{{ $message }}</p> @enderror
            </div>

            <div class="cu-field">
                <label for="preview_image">Preview Image</label>
                <label class="cu-image-area" for="preview_image">
                    <img
                        id="imagePreview"
                        class="cu-image-area__preview"
                        src="{{ $instrument->preview_image_path }}"
                        alt="{{ $instrument->name }}"
                        @if (! $instrument->preview_image) hidden @endif
                    >
                    <span class="cu-image-area__placeholder" id="imagePlaceholder" @if ($instrument->preview_image) hidden @endif>
                        <i class="fa-regular fa-image" aria-hidden="true"></i>
                        <strong>Optional thumbnail</strong>
                        <small>PNG, JPG, or WEBP up to 4MB</small>
                    </span>
                    <input id="preview_image" class="cu-image-area__input" type="file" name="preview_image" accept="image/*">
                </label>
                <p class="cu-help">Leave empty to keep the current image.</p>
                @error('preview_image') <p class="cu-field__error">{{ $message }}</p> @enderror
            </div>

            <div class="cu-field">
                <label for="status">Active <span class="cu-required">*</span></label>
                <select id="status" name="status">
                    <option value="active" @selected(old('status', $instrument->status) === 'active')>Active</option>
                    <option value="inactive" @selected(old('status', $instrument->status) === 'inactive')>Inactive</option>
                </select>
                @error('status') <p class="cu-field__error">{{ $message }}</p> @enderror
            </div>

            <div class="cu-form__actions">
                <a href="{{ route('admin.melody-instruments.index', $category) }}" class="cu-btn cu-btn--ghost">Cancel</a>
                <button type="submit" class="cu-btn">Update Instrument</button>
            </div>
        </form>
    </section>
@endsection

@include('screens.admin.melody-instruments.partials.editor-assets')
