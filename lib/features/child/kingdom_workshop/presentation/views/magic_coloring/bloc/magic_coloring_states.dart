import 'dart:ui' as ui;
import 'package:chirp_up_app/features/child/kingdom_workshop/presentation/views/magic_coloring/bloc/magic_coloring_events.dart';
import 'package:chirp_up_app/features/child/kingdom_workshop/presentation/views/magic_coloring/data/config/coloring_capability_config.dart';
import 'package:chirp_up_app/features/child/kingdom_workshop/presentation/views/magic_coloring/data/models/book_mark_model.dart';
import 'package:chirp_up_app/features/child/kingdom_workshop/presentation/views/magic_coloring/data/models/book_model.dart';
import 'package:chirp_up_app/features/child/kingdom_workshop/presentation/views/magic_coloring/data/models/complete_game_result_model.dart';
import 'package:chirp_up_app/features/child/kingdom_workshop/presentation/views/magic_coloring/data/models/palette_color_model.dart';
import 'package:chirp_up_app/features/child/kingdom_workshop/presentation/views/magic_coloring/data/models/sketch_category_model.dart';
import 'package:chirp_up_app/features/child/kingdom_workshop/presentation/views/magic_coloring/data/models/sketch_template_model.dart';
import 'package:chirp_up_app/features/child/kingdom_workshop/presentation/views/magic_coloring/data/region_data.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

enum ColoringCanvasStatus { initial, processingRegions, ready, saving, error }

class BrushStrokeData {
  final List<Offset> points;
  final PaletteColor? palette;
  final double strokeWidth;
  final bool isEraser;
  final int regionId;
  final ui.Image? regionMask;

  const BrushStrokeData({
    required this.points,
    required this.palette,
    required this.strokeWidth,
    required this.isEraser,
    required this.regionId,
    this.regionMask,
  });

  BrushStrokeData copyWith({List<Offset>? points}) => BrushStrokeData(
        points: points ?? this.points,
        palette: palette,
        strokeWidth: strokeWidth,
        isEraser: isEraser,
        regionId: regionId,
        regionMask: regionMask,
      );
}

class MagicColoringStates extends Equatable {
  final bool isLoading;
  final String childId;
  final String characterId;
  final String childSlug;
  final bool hasSeenOnboarding;
  final AgeGroup ageGroup;
  final String? errorMessage;

  // ── Game / books (API) ──
  final int? gameCategoryId;
  final int? gameId;
  final int? yearId;
  final List<BookModel> books;
  final bool isBooksLoading;
  final bool booksFailed;
  final int? selectedBookId; // 👈 naya: tap hui book (age 1-2 mein null)

  // ── Sketches (API) ──
  final bool isSketchesLoading;
  final bool sketchesFailed; // 👈 naya
  final List<SketchCategoryModel> sketchCategories;
  final List<SketchTemplateModel> sketches;
  final String? selectedCategoryId;

  final bool isMyDrawingsLoading;
  final List<BookmarkModel> myDrawings;

  // ── Coloring canvas state ──
  final ColoringCanvasStatus canvasStatus;
  final ColoringToolMode selectedTool;
  final PaletteColor selectedPalette;
  final double brushSize;
  final String? currentSketchId;
  final RegionData? regionData;
  final ui.Image? sketchImage;
  final ui.Image? fillableMask;
  final ui.Image? glitterTexture;
  final Map<int, PaletteColor> regionColors;
  final ui.Image? bakedLayer;
  final BrushStrokeData? activeStroke;
  final String? canvasErrorMessage;
  final bool isColorPickerActive;
  final ui.Image? backgroundMask;
  final PaletteColor? backgroundPalette;

  // ── Complete game (API) ──
  final int? apiCategoryId; // start_game ke game.category.id se
  final bool isCompleting;
  final CompleteGameResultModel? completeResult;
  final String? completeErrorMessage;

  // ── Bookmark (API) ──
  final String? myDrawingsError; // list fetch fail
  final BookmarkOp bookmarkBusyOp; // save / update / delete chal raha hai
  final BookmarkActionResult? bookmarkResult; // aakhri action ka result

  const MagicColoringStates({
    this.isLoading = true,
    this.childId = '',
    this.characterId = '',
    this.childSlug = '',
    this.hasSeenOnboarding = false,
    this.ageGroup = AgeGroup.age5to6,
    this.errorMessage,
    this.gameCategoryId,
    this.gameId,
    this.yearId,
    this.books = const [],
    this.isBooksLoading = true,
    this.booksFailed = false,
    this.selectedBookId,
    this.isSketchesLoading = false,
    this.sketchesFailed = false,
    this.sketchCategories = const [],
    this.sketches = const [],
    this.selectedCategoryId,
    this.canvasStatus = ColoringCanvasStatus.initial,
    this.selectedTool = ColoringToolMode.brush,
    this.selectedPalette = const PaletteColor(id: 'blue', color: Color(0xff4A90D9)),
    this.brushSize = 22,
    this.currentSketchId,
    this.regionData,
    this.sketchImage,
    this.fillableMask,
    this.glitterTexture,
    this.regionColors = const {},
    this.bakedLayer,
    this.activeStroke,
    this.canvasErrorMessage,
    this.isColorPickerActive = false,
    this.backgroundMask,
    this.backgroundPalette,
    this.isMyDrawingsLoading = false,
    this.myDrawings = const [],
    this.apiCategoryId,
    this.isCompleting = false,
    this.completeResult,
    this.completeErrorMessage,
    this.myDrawingsError,
    this.bookmarkBusyOp = BookmarkOp.none,
    this.bookmarkResult,
  });

  List<SketchTemplateModel> get sketchesForSelectedCategory {
    if (selectedCategoryId == null) return sketches;
    return sketches.where((s) => s.categoryId == selectedCategoryId).toList();
  }

  MagicColoringStates copyWith({
    bool? isLoading,
    String? childId,
    String? characterId,
    String? childSlug,
    bool? hasSeenOnboarding,
    AgeGroup? ageGroup,
    String? errorMessage,
    int? gameCategoryId,
    int? gameId,
    int? yearId,
    List<BookModel>? books,
    bool? isBooksLoading,
    bool? booksFailed,
    int? selectedBookId,
    bool clearSelectedBook = false,
    bool? isSketchesLoading,
    bool? sketchesFailed,
    List<SketchCategoryModel>? sketchCategories,
    List<SketchTemplateModel>? sketches,
    String? selectedCategoryId,
    ColoringCanvasStatus? canvasStatus,
    ColoringToolMode? selectedTool,
    PaletteColor? selectedPalette,
    double? brushSize,
    String? currentSketchId,
    RegionData? regionData,
    ui.Image? sketchImage,
    ui.Image? fillableMask,
    ui.Image? glitterTexture,
    Map<int, PaletteColor>? regionColors,
    ui.Image? bakedLayer,
    bool clearBakedLayer = false,
    BrushStrokeData? activeStroke,
    bool clearActiveStroke = false,
    String? canvasErrorMessage,
    bool? isColorPickerActive,
    ui.Image? backgroundMask,
    PaletteColor? backgroundPalette,
    bool clearBackgroundPalette = false,
    bool? isMyDrawingsLoading,
    List<BookmarkModel>? myDrawings,
    int? apiCategoryId,
    bool? isCompleting,
    CompleteGameResultModel? completeResult,
    bool clearCompleteResult = false,
    String? completeErrorMessage,
    bool clearCompleteError = false,
    String? myDrawingsError,
    bool clearMyDrawingsError = false,
    BookmarkOp? bookmarkBusyOp,
    BookmarkActionResult? bookmarkResult,
    bool clearBookmarkResult = false,
  }) {
    return MagicColoringStates(
      isLoading: isLoading ?? this.isLoading,
      childId: childId ?? this.childId,
      characterId: characterId ?? this.characterId,
      childSlug: childSlug ?? this.childSlug,
      hasSeenOnboarding: hasSeenOnboarding ?? this.hasSeenOnboarding,
      ageGroup: ageGroup ?? this.ageGroup,
      errorMessage: errorMessage,
      gameCategoryId: gameCategoryId ?? this.gameCategoryId,
      gameId: gameId ?? this.gameId,
      yearId: yearId ?? this.yearId,
      books: books ?? this.books,
      isBooksLoading: isBooksLoading ?? this.isBooksLoading,
      booksFailed: booksFailed ?? this.booksFailed,
      selectedBookId:
          clearSelectedBook ? null : (selectedBookId ?? this.selectedBookId),
      isSketchesLoading: isSketchesLoading ?? this.isSketchesLoading,
      sketchesFailed: sketchesFailed ?? this.sketchesFailed,
      sketchCategories: sketchCategories ?? this.sketchCategories,
      sketches: sketches ?? this.sketches,
      selectedCategoryId: selectedCategoryId ?? this.selectedCategoryId,
      canvasStatus: canvasStatus ?? this.canvasStatus,
      selectedTool: selectedTool ?? this.selectedTool,
      selectedPalette: selectedPalette ?? this.selectedPalette,
      brushSize: brushSize ?? this.brushSize,
      currentSketchId: currentSketchId ?? this.currentSketchId,
      regionData: regionData ?? this.regionData,
      sketchImage: sketchImage ?? this.sketchImage,
      fillableMask: fillableMask ?? this.fillableMask,
      glitterTexture: glitterTexture ?? this.glitterTexture,
      regionColors: regionColors ?? this.regionColors,
      bakedLayer: clearBakedLayer ? null : (bakedLayer ?? this.bakedLayer),
      activeStroke: clearActiveStroke ? null : (activeStroke ?? this.activeStroke),
      canvasErrorMessage: canvasErrorMessage,
      isColorPickerActive: isColorPickerActive ?? this.isColorPickerActive,
      backgroundMask: backgroundMask ?? this.backgroundMask,
      backgroundPalette: clearBackgroundPalette ? null : (backgroundPalette ?? this.backgroundPalette),
      isMyDrawingsLoading: isMyDrawingsLoading ?? this.isMyDrawingsLoading,
      myDrawings: myDrawings ?? this.myDrawings,
      apiCategoryId: apiCategoryId ?? this.apiCategoryId,
      isCompleting: isCompleting ?? this.isCompleting,
      completeResult:
          clearCompleteResult ? null : (completeResult ?? this.completeResult),
      completeErrorMessage: clearCompleteError
          ? null
          : (completeErrorMessage ?? this.completeErrorMessage),
      myDrawingsError: clearMyDrawingsError
          ? null
          : (myDrawingsError ?? this.myDrawingsError),
      bookmarkBusyOp: bookmarkBusyOp ?? this.bookmarkBusyOp,
      bookmarkResult:
          clearBookmarkResult ? null : (bookmarkResult ?? this.bookmarkResult),
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        childId,
        characterId,
        childSlug,
        hasSeenOnboarding,
        ageGroup,
        errorMessage,
        gameCategoryId,
        gameId,
        yearId,
        books,
        isBooksLoading,
        booksFailed,
        selectedBookId,
        isSketchesLoading,
        sketchesFailed,
        sketchCategories,
        sketches,
        selectedCategoryId,
        canvasStatus,
        selectedTool,
        selectedPalette,
        brushSize,
        currentSketchId,
        regionData,
        sketchImage,
        fillableMask,
        glitterTexture,
        regionColors,
        bakedLayer,
        activeStroke,
        canvasErrorMessage,
        isColorPickerActive,
        backgroundMask,
        backgroundPalette,
        isMyDrawingsLoading,
        myDrawings,
        apiCategoryId,
        isCompleting,
        completeResult,
        completeErrorMessage,
        myDrawingsError,
        bookmarkBusyOp,
        bookmarkResult,
      ];
}