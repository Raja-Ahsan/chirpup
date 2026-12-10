@extends('layouts.admin.app')

@section('title', 'Quests')
@section('page_title', 'Quests')
@section('page_subtitle', $category->title)

@section('content')
    <section class="cu-card">
        <div class="cu-toolbar">
            <p class="cu-toolbar__meta">{{ $quests->total() }} {{ $quests->total() === 1 ? 'quest' : 'quests' }}</p>
            <div class="cu-toolbar__actions">
                <form method="GET" action="{{ route('admin.melody-quests.index', $category) }}" class="cu-search">
                    <input
                        type="search"
                        name="q"
                        value="{{ $search }}"
                        placeholder="Search by id or label"
                        aria-label="Search quests"
                    >
                    <button type="submit" class="cu-btn" aria-label="Search">
                        <i class="fa-solid fa-magnifying-glass" aria-hidden="true"></i>
                    </button>
                </form>
                <a href="{{ route('admin.melody-quests.create', $category) }}" class="cu-btn">
                    <i class="fa-solid fa-plus" aria-hidden="true"></i>
                    Add Quest
                </a>
            </div>
        </div>

        <div class="cu-table-wrap">
            <table class="cu-table">
                <thead>
                    <tr>
                        <th>Intro</th>
                        <th>Id</th>
                        <th>Energy</th>
                        <th>Instruments</th>
                        <th>Reward</th>
                        <th>Status</th>
                        <th>Action</th>
                    </tr>
                </thead>
                <tbody>
                    @forelse ($quests as $quest)
                        <tr>
                            <td>
                                @if ($quest->intro_image)
                                    <img class="cu-thumb" src="{{ $quest->intro_image_path }}" alt="{{ $quest->slug }}">
                                @else
                                    <span class="cu-muted">—</span>
                                @endif
                            </td>
                            <td>{{ $quest->slug }}</td>
                            <td>{{ $quest->energy_label }}</td>
                            <td>{{ $quest->main_instruments_count }}/{{ $quest->all_instruments_count }}</td>
                            <td>{{ $quest->reward_stars }}★ / {{ $quest->reward_coins }}c</td>
                            <td>
                                <span class="cu-badge {{ $quest->status === 'active' ? 'cu-badge--ok' : 'cu-badge--warn' }}">
                                    {{ $quest->status }}
                                </span>
                            </td>
                            <td>
                                <div class="cu-actions">
                                    <a
                                        href="{{ route('admin.melody-quests.edit', [$category, $quest]) }}"
                                        class="cu-action-btn"
                                        title="Edit"
                                        aria-label="Edit {{ $quest->slug }}"
                                    >
                                        <i class="fa-regular fa-pen-to-square" aria-hidden="true"></i>
                                    </a>
                                    <form
                                        method="POST"
                                        action="{{ route('admin.melody-quests.destroy', [$category, $quest]) }}"
                                        class="cu-delete-form"
                                        data-confirm="Delete this quest?"
                                    >
                                        @csrf
                                        @method('DELETE')
                                        <button
                                            type="submit"
                                            class="cu-action-btn cu-action-btn--danger"
                                            title="Delete"
                                            aria-label="Delete {{ $quest->slug }}"
                                        >
                                            <i class="fa-regular fa-trash-can" aria-hidden="true"></i>
                                        </button>
                                    </form>
                                </div>
                            </td>
                        </tr>
                    @empty
                        <tr>
                            <td colspan="7" class="cu-empty">No quests found.</td>
                        </tr>
                    @endforelse
                </tbody>
            </table>
        </div>

        @if ($quests->hasPages())
            <div class="cu-pagination">
                @if ($quests->onFirstPage())
                    <span class="is-disabled">Previous</span>
                @else
                    <a href="{{ $quests->previousPageUrl() }}">Previous</a>
                @endif

                <span class="cu-pagination__status">
                    Page {{ $quests->currentPage() }} of {{ $quests->lastPage() }}
                </span>

                @if ($quests->hasMorePages())
                    <a href="{{ $quests->nextPageUrl() }}">Next</a>
                @else
                    <span class="is-disabled">Next</span>
                @endif
            </div>
        @endif
    </section>
@endsection
