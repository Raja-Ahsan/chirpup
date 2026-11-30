import 'dart:typed_data';
import 'package:chirp_up_app/features/child/kingdom_workshop/presentation/views/magic_coloring/data/models/palette_color_model.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

abstract class MagicColoringEvent extends Equatable {
  const MagicColoringEvent();
  @override
  List<Object?> get props => [];
}

class MagicColoringStarted extends MagicColoringEvent {
  final String childId;
  final String characterId;
  final String childSlug;
  final int gameCategoryId;
  final int gameId;
  final int? yearId;
  const MagicColoringStarted(
    this.childId,
    this.characterId, {
    this.childSlug = '',
    required this.gameCategoryId,
    required this.gameId,
    this.yearId,
  });
  @override
  List<Object?> get props => [
    childId,
    characterId,
    childSlug,
    gameCategoryId,
    gameId,
    yearId,
  ];
}

class BooksRequested extends MagicColoringEvent {
  const BooksRequested();
}

class OnboardingCompleted extends MagicColoringEvent {
  const OnboardingCompleted();
}

class SketchesForBookRequested extends MagicColoringEvent {
  final String bookId;
  const SketchesForBookRequested(this.bookId);
  @override
  List<Object?> get props => [bookId];
}

class SketchCategorySelected extends MagicColoringEvent {
  final String categoryId;
  const SketchCategorySelected(this.categoryId);
  @override
  List<Object?> get props => [categoryId];
}

class MyDrawingsRequested extends MagicColoringEvent {
  final String childId;
  const MyDrawingsRequested(this.childId);
  @override
  List<Object?> get props => [childId];
}

class MyDrawingDeleteRequested extends MagicColoringEvent {
  final String drawingId;
  const MyDrawingDeleteRequested(this.drawingId);
  @override
  List<Object?> get props => [drawingId];
}

class BookSelected extends MagicColoringEvent {
  final int bookId;
  const BookSelected(this.bookId);
  @override
  List<Object?> get props => [bookId];
}

class SketchesRequested extends MagicColoringEvent {
  const SketchesRequested();
}

// ═══════════════════════════════════════════════
// ── Coloring canvas events ──
// ═══════════════════════════════════════════════

enum ColoringToolMode { brush, bucket, glitterPen, eraser }

class ColoringImageLoaded extends MagicColoringEvent {
  final String sketchId; // sketch image id (jaise 98)
  final String assetPath;

  // 👇 naya — sketch type id (jaise 20), progress GET ke liye
  final String? sketchTypeId;

  // 👇 naya — bookmark se edit: server ki coloured image + css_style_json
  final String? initialImageUrl;
  final Map<String, dynamic>? initialCssStyle;

  const ColoringImageLoaded({
    required this.sketchId,
    required this.assetPath,
    this.sketchTypeId,
    this.initialImageUrl,
    this.initialCssStyle,
  });
  @override
  List<Object?> get props => [
    sketchId,
    assetPath,
    sketchTypeId,
    initialImageUrl,
    initialCssStyle,
  ];
}

class ColoringToolChanged extends MagicColoringEvent {
  final ColoringToolMode tool;
  const ColoringToolChanged(this.tool);
  @override
  List<Object?> get props => [tool];
}

class ColoringColorSelected extends MagicColoringEvent {
  final PaletteColor palette;
  const ColoringColorSelected(this.palette);
  @override
  List<Object?> get props => [palette];
}

class ColoringBrushSizeChanged extends MagicColoringEvent {
  final double size;
  const ColoringBrushSizeChanged(this.size);
  @override
  List<Object?> get props => [size];
}

class ColoringStrokeStarted extends MagicColoringEvent {
  final Offset point;
  const ColoringStrokeStarted(this.point);
  @override
  List<Object?> get props => [point];
}

class ColoringStrokeExtended extends MagicColoringEvent {
  final Offset point;
  const ColoringStrokeExtended(this.point);
  @override
  List<Object?> get props => [point];
}

class ColoringStrokeEnded extends MagicColoringEvent {
  const ColoringStrokeEnded();
}

class ColoringBucketFillRequested extends MagicColoringEvent {
  final Offset point;
  const ColoringBucketFillRequested(this.point);
  @override
  List<Object?> get props => [point];
}

class ColoringCleared extends MagicColoringEvent {
  const ColoringCleared();
}

class ColoringSaveRequested extends MagicColoringEvent {
  const ColoringSaveRequested();
}

class ColoringColorPickerToggled extends MagicColoringEvent {
  const ColoringColorPickerToggled();
}

class ColoringColorPickedFromCanvas extends MagicColoringEvent {
  final Offset point;
  const ColoringColorPickedFromCanvas(this.point);
  @override
  List<Object?> get props => [point];
}

class ColoringBackgroundFillRequested extends MagicColoringEvent {
  const ColoringBackgroundFillRequested();
}

class ColoringCompleteRequested extends MagicColoringEvent {
  final Uint8List pngBytes;
  final int sketchId;
  final int sketchImageId;
  const ColoringCompleteRequested({
    required this.pngBytes,
    required this.sketchId,
    required this.sketchImageId,
  });
  @override
  List<Object?> get props => [sketchId, sketchImageId, pngBytes.length];
}

class ColoringBookmarkRequested extends MagicColoringEvent {
  final Uint8List pngBytes;
  final int sketchId;
  final int sketchImageId;
  const ColoringBookmarkRequested({
    required this.pngBytes,
    required this.sketchId,
    required this.sketchImageId,
  });
  @override
  List<Object?> get props => [sketchId, sketchImageId, pngBytes.length];
}

class ColoringBookmarkUpdateRequested extends MagicColoringEvent {
  final int bookmarkId;
  final Uint8List pngBytes;
  final int sketchId;
  final int sketchImageId;
  const ColoringBookmarkUpdateRequested({
    required this.bookmarkId,
    required this.pngBytes,
    required this.sketchId,
    required this.sketchImageId,
  });
  @override
  List<Object?> get props => [
    bookmarkId,
    sketchId,
    sketchImageId,
    pngBytes.length,
  ];
}
