@extends('layouts.admin.app')

@section('title', 'Instruments')
@section('page_title', 'Instruments')
@section('page_subtitle', $category->title.' catalog')

@section('content')
    <section class="cu-card">
        <div class="cu-toolbar">
            <p class="cu-toolbar__meta">{{ $instruments->total() }} {{ $instruments->total() === 1 ? 'instrument' : 'instruments' }}</p>
            <div class="cu-toolbar__actions">
                <form method="GET" action="{{ route('admin.melody-instruments.index', $category) }}" class="cu-search">
                    <input
                        type="search"
                        name="q"
                        value="{{ $search }}"
                        placeholder="Search by id or name"
                        aria-label="Search instruments"
                    >
                    <button type="submit" class="cu-btn" aria-label="Search">
                        <i class="fa-solid fa-magnifying-glass" aria-hidden="true"></i>
                    </button>
                </form>
                <a href="{{ route('admin.melody-instruments.create', $category) }}" class="cu-btn">
                    <i class="fa-solid fa-plus" aria-hidden="true"></i>
                    Add Instrument
                </a>
            </div>
        </div>

        <div class="cu-table-wrap">
            <table class="cu-table">
                <thead>
                    <tr>
                        <th>Preview</th>
                        <th>Id</th>
                        <th>Name</th>
                        <th>Status</th>
                        <th>Action</th>
                    </tr>
                </thead>
                <tbody>
                    @forelse ($instruments as $instrument)
                        <tr>
                            <td>
                                @if ($instrument->preview_image)
                                    <img class="cu-thumb" src="{{ $instrument->preview_image_path }}" alt="{{ $instrument->name }}">
                                @else
                                    <span class="cu-muted">No image</span>
                                @endif
                            </td>
                            <td>{{ $instrument->slug }}</td>
                            <td>{{ $instrument->name }}</td>
                            <td>
                                <span class="cu-badge {{ $instrument->status === 'active' ? 'cu-badge--ok' : 'cu-badge--warn' }}">
                                    {{ $instrument->status }}
                                </span>
                            </td>
                            <td>
                                <div class="cu-actions">
                                    <a
                                        href="{{ route('admin.melody-instruments.edit', [$category, $instrument]) }}"
                                        class="cu-action-btn"
                                        title="Edit"
                                        aria-label="Edit {{ $instrument->name }}"
                                    >
                                        <i class="fa-regular fa-pen-to-square" aria-hidden="true"></i>
                                    </a>
                                    <form
                                        method="POST"
                                        action="{{ route('admin.melody-instruments.destroy', [$category, $instrument]) }}"
                                        class="cu-delete-form"
                                        data-confirm="Delete this instrument?"
                                    >
                                        @csrf
                                        @method('DELETE')
                                        <button
                                            type="submit"
                                            class="cu-action-btn cu-action-btn--danger"
                                            title="Delete"
                                            aria-label="Delete {{ $instrument->name }}"
                                        >
                                            <i class="fa-regular fa-trash-can" aria-hidden="true"></i>
                                        </button>
                                    </form>
                                </div>
                            </td>
                        </tr>
                    @empty
                        <tr>
                            <td colspan="5" class="cu-empty">No instruments found.</td>
                        </tr>
                    @endforelse
                </tbody>
            </table>
        </div>

        @if ($instruments->hasPages())
            <div class="cu-pagination">
                @if ($instruments->onFirstPage())
                    <span class="is-disabled">Previous</span>
                @else
                    <a href="{{ $instruments->previousPageUrl() }}">Previous</a>
                @endif

                <span class="cu-pagination__status">
                    Page {{ $instruments->currentPage() }} of {{ $instruments->lastPage() }}
                </span>

                @if ($instruments->hasMorePages())
                    <a href="{{ $instruments->nextPageUrl() }}">Next</a>
                @else
                    <span class="is-disabled">Next</span>
                @endif
            </div>
        @endif
    </section>
@endsection
