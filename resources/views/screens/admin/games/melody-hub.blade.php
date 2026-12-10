@extends('layouts.admin.app')

@section('title', $category->title)
@section('page_title', $category->title)
@section('page_subtitle', 'Choose a section')

@section('content')
    <section class="cu-card">
        <div class="cu-category-grid">
            <a href="{{ route('admin.melody-instruments.index', $category) }}" class="cu-category-card">
                <div class="cu-category-card__media">
                    <span class="cu-category-card__placeholder">
                        <i class="fa-solid fa-guitar" aria-hidden="true"></i>
                    </span>
                </div>
                <div class="cu-category-card__body">
                    <h3>Instruments</h3>
                    <p>{{ $instrumentsCount }} {{ $instrumentsCount === 1 ? 'instrument' : 'instruments' }}</p>
                </div>
            </a>

            <a href="{{ route('admin.melody-quests.index', $category) }}" class="cu-category-card">
                <div class="cu-category-card__media">
                    <span class="cu-category-card__placeholder">
                        <i class="fa-solid fa-dragon" aria-hidden="true"></i>
                    </span>
                </div>
                <div class="cu-category-card__body">
                    <h3>Quests</h3>
                    <p>{{ $questsCount }} {{ $questsCount === 1 ? 'quest' : 'quests' }}</p>
                </div>
            </a>
        </div>
    </section>
@endsection
