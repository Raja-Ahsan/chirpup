import 'dart:developer' as developer;
import 'dart:ui' as ui;
import 'package:chirp_up_app/features/child/kingdom_workshop/presentation/views/magic_coloring/bloc/magic_coloring_events.dart';
import 'package:chirp_up_app/features/child/kingdom_workshop/presentation/views/magic_coloring/bloc/magic_coloring_states.dart';
import 'package:chirp_up_app/features/child/kingdom_workshop/presentation/views/magic_coloring/data/glitter_texture_factory.dart';
import 'package:chirp_up_app/features/child/kingdom_workshop/presentation/views/magic_coloring/data/image_utils.dart';
import 'package:chirp_up_app/features/child/kingdom_workshop/presentation/views/magic_coloring/data/models/book_mark_model.dart';
import 'package:chirp_up_app/features/child/kingdom_workshop/presentation/views/magic_coloring/data/models/palette_color_model.dart';
import 'package:chirp_up_app/features/child/kingdom_workshop/presentation/views/magic_coloring/data/region_processor.dart';
import 'package:chirp_up_app/features/child/kingdom_workshop/presentation/views/magic_coloring/data/repositories/coloring_book_repository.dart';
import 'package:chirp_up_app/features/child/kingdom_workshop/presentation/views/magic_coloring/data/repositories/magic_coloring_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:chirp_up_app/features/child/kingdom_workshop/presentation/views/magic_coloring/data/config/coloring_capability_config.dart';
import 'package:chirp_up_app/features/child/kingdom_workshop/presentation/views/magic_coloring/data/models/book_model.dart';
import 'package:chirp_up_app/features/child/kingdom_workshop/presentation/views/magic_coloring/data/models/complete_game_result_model.dart';
import 'package:chirp_up_app/features/child/kingdom_workshop/presentation/views/magic_coloring/data/models/coloring_progress_model.dart';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:chirp_up_app/features/child/kingdom_workshop/presentation/views/magic_coloring/data/models/sketch_category_model.dart';
import 'package:chirp_up_app/features/child/kingdom_workshop/presentation/views/magic_coloring/data/models/sketch_template_model.dart';

const double kBrushStrokeWidth = 22;
const double kEraserStrokeWidth = 34;
const int kBackgroundRegionId = -2;

class _RestoredProgress {
  final ui.Image image;
  final Map<int, PaletteColor> regionColors;
  final PaletteColor? background;
  const _RestoredProgress(this.image, this.regionColors, this.background);
}

class MagicColoringBloc extends Bloc<MagicColoringEvent, MagicColoringStates> {
  final DummyMagicColoringRepository repository = DummyMagicColoringRepository();
  final ColoringBooksRepository _booksRepository = ColoringBooksRepository();
  final Map<int, ui.Image> _regionMaskCache = {};

  MagicColoringBloc() : super(const MagicColoringStates()) {
    on<MagicColoringStarted>(_onStarted);
    on<BooksRequested>(_onBooksRequested);
    on<OnboardingCompleted>(_onOnboardingCompleted);
    on<SketchesForBookRequested>(_onSketchesForBookRequested);
    on<BookSelected>(_onBookSelected);
    on<SketchesRequested>(_onSketchesRequested);
    on<SketchCategorySelected>(_onSketchCategorySelected);

    on<ColoringImageLoaded>(_onImageLoaded);
    on<ColoringToolChanged>(_onToolChanged);
    on<ColoringColorSelected>(_onColorSelected);
    on<ColoringBrushSizeChanged>(_onBrushSizeChanged);
    on<ColoringStrokeStarted>(_onStrokeStarted);
    on<ColoringStrokeExtended>(_onStrokeExtended);
    on<ColoringStrokeEnded>(_onStrokeEnded);
    on<ColoringBucketFillRequested>(_onBucketFillRequested);
    on<ColoringBackgroundFillRequested>(_onBackgroundFillRequested);
    on<ColoringCleared>(_onColoringCleared);
    on<ColoringSaveRequested>(_onSaveRequested);
    on<ColoringCompleteRequested>(_onCompleteRequested);
    on<ColoringBookmarkRequested>(_onBookmarkRequested);
    on<ColoringBookmarkUpdateRequested>(_onBookmarkUpdateRequested);
    on<ColoringColorPickerToggled>(_onColorPickerToggled);
    on<ColoringColorPickedFromCanvas>(_onColorPickedFromCanvas);

    on<MyDrawingsRequested>(_onMyDrawingsRequested);
    on<MyDrawingDeleteRequested>(_onMyDrawingDeleteRequested);
  }

 Future<void> _onStarted(MagicColoringStarted event, Emitter<MagicColoringStates> emit) async {
  emit(state.copyWith(
    isLoading: true,
    childId: event.childId,
    characterId: event.characterId,
    childSlug: event.childSlug,
    gameCategoryId: event.gameCategoryId,
    gameId: event.gameId,
    yearId: event.yearId,
    books: const [],
    isBooksLoading: true,
    booksFailed: false,
    clearSelectedBook: true,
    sketches: const [],
    sketchCategories: const [],
    isSketchesLoading: true,
    sketchesFailed: false,
  ));
  try {
    final seen = await repository.hasSeenOnboarding(event.childId);
    final AgeGroup ageGroup =
        ageGroupFromYearId(event.yearId) ??
        await repository.getAgeGroup(event.childId);

    // 👇 isLoading abhi true hi rahega, books bhi isi loader mein aayengi
    emit(state.copyWith(hasSeenOnboarding: seen, ageGroup: ageGroup));
    await _loadBooks(emit);
    emit(state.copyWith(isLoading: false));
  } catch (e) {
    emit(state.copyWith(
      isLoading: false,
      isBooksLoading: false,
      booksFailed: true,
      errorMessage: e.toString(),
    ));
  }
}

Future<void> _onBooksRequested(
  BooksRequested event,
  Emitter<MagicColoringStates> emit,
) async {
  await _loadBooks(emit);
}

Future<void> _loadBooks(Emitter<MagicColoringStates> emit) async {
  final int? categoryId = state.gameCategoryId;
  final int? gameId = state.gameId;

  if (categoryId == null || gameId == null) {
    emit(state.copyWith(isBooksLoading: false, booksFailed: true));
    return;
  }

  emit(state.copyWith(isBooksLoading: true, booksFailed: false));
  try {
    final dynamic response = await _booksRepository.getBooks(
      gameCategoryId: categoryId,
      gameId: gameId,
      yearId: state.yearId,
    );

    dynamic data;
    if (response is Map && response['success'] == true) {
      data = response['data'];
    }
    if (data is! List) {
      final dynamic msg = response is Map ? response['message'] : null;
      throw Exception(msg?.toString() ?? 'Could not load books.');
    }

    Map? game;
    for (final g in data) {
      if (g is Map && '${g['id']}' == '$gameId') {
        game = g;
        break;
      }
    }
    if (game == null) {
      for (final g in data) {
        if (g is Map) {
          game = g;
          break;
        }
      }
    }

    dynamic rawBooks;
    if (game != null) {
      rawBooks = game['books'];
    }

    final List<BookModel> books = rawBooks is List
        ? rawBooks
              .whereType<Map>()
              .map((e) => BookModel.fromJson(Map<String, dynamic>.from(e)))
              .where((b) => b.status == 'active')
              .toList()
        : <BookModel>[];    

    // khaali books error nahi hain (age 1-2), seedha sketches
    emit(state.copyWith(books: books, isBooksLoading: false, booksFailed: false));
  } catch (e) {
    emit(state.copyWith(
      isBooksLoading: false,
      booksFailed: true,
      errorMessage: e.toString().replaceFirst('Exception: ', ''),
    ));
  }
}

  Future<void> _onOnboardingCompleted(OnboardingCompleted event, Emitter<MagicColoringStates> emit) async {
    await repository.markOnboardingSeen(state.childId);
    emit(state.copyWith(hasSeenOnboarding: true));
  }

  Future<void> _onSketchesForBookRequested(SketchesForBookRequested event, Emitter<MagicColoringStates> emit) async {
    emit(state.copyWith(isSketchesLoading: true));
    try {
      final categories = await repository.getSketchCategories(event.bookId);
      final sketches = await repository.getSketches(event.bookId);
      emit(state.copyWith(
        isSketchesLoading: false,
        sketchCategories: categories,
        sketches: sketches,
        selectedCategoryId: categories.isNotEmpty ? categories.first.id : null,
      ));
    } catch (e) {
      emit(state.copyWith(isSketchesLoading: false, errorMessage: e.toString()));
    }
  }

  void _onBookSelected(BookSelected event, Emitter<MagicColoringStates> emit) {
    emit(state.copyWith(selectedBookId: event.bookId));
  }

  Future<void> _onSketchesRequested(
    SketchesRequested event,
    Emitter<MagicColoringStates> emit,
  ) async {
    await _fetchSketches(emit);
  }

  // silent = true: skeleton / error nahi dikhata, bas list chup-chaap refresh
  // (save ke baad choose_sketch / character studio ko naya data dene ke liye)
  Future<void> _fetchSketches(
    Emitter<MagicColoringStates> emit, {
    bool silent = false,
  }) async {
    final int? categoryId = state.gameCategoryId;
    if (categoryId == null) {
      if (!silent) {
        emit(state.copyWith(isSketchesLoading: false, sketchesFailed: true));
      }
      return;
    }

    if (!silent) {
      emit(state.copyWith(isSketchesLoading: true, sketchesFailed: false));
    }
    try {
      final dynamic response = await _booksRepository.startGame(
        gameCategoryId: categoryId,
        yearId: state.yearId,
        bookId: state.selectedBookId, // null ho to param jata hi nahi
      );

      dynamic data;
      if (response is Map && response['success'] == true) {
        data = response['data'];
      }
      if (data is! List) {
        final dynamic msg = response is Map ? response['message'] : null;
        throw Exception(msg?.toString() ?? 'Could not load drawings.');
      }

      // hamara game dhoondo (warna pehla)
      Map? game;
      for (final g in data) {
        if (g is Map && '${g['id']}' == '${state.gameId}') {
          game = g;
          break;
        }
      }
      if (game == null) {
        for (final g in data) {
          if (g is Map) {
            game = g;
            break;
          }
        }
      }

      final List<SketchCategoryModel> categories = [];
      final List<SketchTemplateModel> sketches = [];

      // 👇 naya — complete-game API ke liye game.category.id
      int? apiCategoryId;
      if (game != null) {
        final dynamic cat = game['category'];
        if (cat is Map) apiCategoryId = int.tryParse('${cat['id']}');
      }

      dynamic rawTypes;
      if (game != null) {
        rawTypes = game['sketches']; // ye asal mein categories hain
      }

      if (rawTypes is List) {
        for (final t in rawTypes) {
          if (t is! Map) continue;
          final Map<String, dynamic> type = Map<String, dynamic>.from(t);

          final String? typeStatus = type['status']?.toString();
          if (typeStatus != null && typeStatus != 'active') continue;

          final dynamic rawInner = type['sketches'];
          if (rawInner is! List) continue;

          final category = SketchCategoryModel.fromApi(type);
          final String bookId =
              '${type['book_id'] ?? state.selectedBookId ?? ''}';

          int added = 0;
          for (final s in rawInner) {
            if (s is! Map) continue;
            final Map<String, dynamic> sketchJson = Map<String, dynamic>.from(
              s,
            );
            final String? st = sketchJson['status']?.toString();
            if (st != null && st != 'active') continue;
            sketches.add(
              SketchTemplateModel.fromApi(
                sketchJson,
                categoryId: category.id,
                bookId: bookId,
              ),
            );
            added++;
          }

          // khaali category ka tab nahi dikhana
          if (added > 0) categories.add(category);
        }
      }

      emit(
        state.copyWith(
          isSketchesLoading: false,
          sketchesFailed: false,
          sketchCategories: categories,
          sketches: sketches,
          apiCategoryId: apiCategoryId,
          // by default pehli category; silent refresh mein user ki chuni hui
          // category wahi rehti hai (agar ab bhi maujood ho)
          selectedCategoryId:
              (silent &&
                  categories.any((c) => c.id == state.selectedCategoryId))
              ? state.selectedCategoryId
              : (categories.isNotEmpty ? categories.first.id : null),
        ),
      );
    } catch (e) {
      if (silent) return; // refresh fail ho to purani list wahi rahe
      emit(
        state.copyWith(
          isSketchesLoading: false,
          sketchesFailed: true,
          errorMessage: e.toString().replaceFirst('Exception: ', ''),
        ),
      );
    }
  }

  // Sketch asset (local) ya network URL, dono se bytes
  Future<Uint8List> _loadSketchBytes(String path) async {
    if (path.startsWith('http')) {
      final response = await http
          .get(Uri.parse(path))
          .timeout(const Duration(seconds: 30));
      if (response.statusCode != 200) {
        throw Exception('Could not load the drawing.');
      }
      return response.bodyBytes;
    }
    return (await rootBundle.load(path)).buffer.asUint8List();
  }

  void _onSketchCategorySelected(SketchCategorySelected event, Emitter<MagicColoringStates> emit) {
    emit(state.copyWith(selectedCategoryId: event.categoryId));
  }

  // ══════════ My Drawings = Bookmarks (API) ══════════

  Future<void> _onMyDrawingsRequested(
    MyDrawingsRequested event,
    Emitter<MagicColoringStates> emit,
  ) async {
    await _fetchBookmarks(emit);
  }

  // child / year / category / game_category — bookmark APIs ke common ids
  List<int>? _drawingIds() {
    final int? childId = int.tryParse(state.childId);
    final int? yearId = state.yearId;
    final int? gameCategoryId = state.gameCategoryId;
    final int? categoryId = state.apiCategoryId ?? gameCategoryId;
    if (childId == null ||
        yearId == null ||
        gameCategoryId == null ||
        categoryId == null) {
      return null;
    }
    return [childId, yearId, categoryId, gameCategoryId];
  }

  Future<void> _fetchBookmarks(
    Emitter<MagicColoringStates> emit, {
    bool silent = false,
  }) async {
    final ids = _drawingIds();
    if (ids == null) {
      if (silent) return;
      emit(state.copyWith(
        isMyDrawingsLoading: false,
        myDrawingsError: 'Something went wrong.\nPlease try again.',
      ));
      return;
    }

    if (!silent) {
      emit(state.copyWith(isMyDrawingsLoading: true, clearMyDrawingsError: true));
    }
    try {
      final dynamic response = await _booksRepository.getBookmarks(
        childId: ids[0],
        yearId: ids[1],
        categoryId: ids[2],
        gameCategoryId: ids[3],
      );

      dynamic data;
      if (response is Map && response['success'] == true) {
        data = response['data'];
      }
      if (data is! List) {
        throw Exception(
          _extractApiError(response, 'Could not load your creations.'),
        );
      }

      final List<BookmarkModel> list = data
          .whereType<Map>()
          .map((e) => BookmarkModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();

      emit(state.copyWith(isMyDrawingsLoading: false, myDrawings: list));
    } catch (e) {
      if (silent) return;
      emit(state.copyWith(
        isMyDrawingsLoading: false,
        myDrawingsError: e.toString().replaceFirst('Exception: ', ''),
      ));
    }
  }

  Future<void> _onMyDrawingDeleteRequested(
    MyDrawingDeleteRequested event,
    Emitter<MagicColoringStates> emit,
  ) async {
    if (state.bookmarkBusyOp != BookmarkOp.none) return;

    emit(state.copyWith(
      bookmarkBusyOp: BookmarkOp.deleting,
      clearBookmarkResult: true,
    ));

    try {
      final int? id = int.tryParse(event.drawingId);
      if (id == null) throw Exception('Something went wrong.\nPlease try again.');

      final dynamic response = await _booksRepository.deleteBookmark(id);
      if (!(response is Map && response['success'] == true)) {
        throw Exception(
          _extractApiError(response, 'Could not delete this creation.'),
        );
      }

      emit(state.copyWith(
        bookmarkBusyOp: BookmarkOp.none,
        bookmarkResult: BookmarkActionResult.of(
          BookmarkOp.deleting,
          true,
          'Deleted',
        ),
      ));

      // card band hone ke baad list dubara fetch
      await _fetchBookmarks(emit);
    } catch (e) {
      emit(state.copyWith(
        bookmarkBusyOp: BookmarkOp.none,
        bookmarkResult: BookmarkActionResult.of(
          BookmarkOp.deleting,
          false,
          e.toString().replaceFirst('Exception: ', ''),
        ),
      ));
    }
  }

  // ══════════ Coloring canvas handlers ══════════

  Future<void> _onImageLoaded(ColoringImageLoaded event, Emitter<MagicColoringStates> emit) async {
  emit(state.copyWith(
    canvasStatus: ColoringCanvasStatus.processingRegions,
    currentSketchId: event.sketchId,
    isCompleting: false,
    clearCompleteResult: true,
    clearCompleteError: true,
    clearBakedLayer: true,
    regionColors: {},
    clearBackgroundPalette: true,
  ));
  try {
    // 👇 naya — saved progress API se (bookmark edit mein nahi), sketch process
    // hone ke sath parallel mein chalta hai. Ye kabhi throw nahi karta.
    final bool isBookmarkEdit =
        event.initialImageUrl != null && event.initialImageUrl!.isNotEmpty;
    final Future<_RestoredProgress?> progressFuture =
        isBookmarkEdit ? Future.value(null) : _fetchProgress(event);

    final bytes = await _loadSketchBytes(event.assetPath);
    final regionData = await RegionProcessor.process(bytes);
    final sketchImage = await ImageUtils.decodePng(bytes);
    final fillableMask = await ImageUtils.decodeRgba(
      regionData.fillableMaskRgba,
      regionData.width,
      regionData.height,
    );
    final backgroundMask = await ImageUtils.decodeRgba(
      regionData.backgroundMaskRgba,
      regionData.width,
      regionData.height,
    );
    final glitterTexture = state.glitterTexture ?? await GlitterTextureFactory.build();

    _regionMaskCache.clear();

    // 👇 naya — bookmark se edit: server ki coloured image + colours restore
    ui.Image? bookmarkImage;
    Map<int, PaletteColor>? bookmarkRegionColors;
    PaletteColor? bookmarkBackground;
    final String? initialUrl = event.initialImageUrl;
    if (initialUrl != null && initialUrl.isNotEmpty) {
      final Uint8List coloredBytes = await _loadSketchBytes(initialUrl);
      bookmarkImage = await ImageUtils.decodePng(coloredBytes);
      bookmarkRegionColors = _regionColorsFromCss(event.initialCssStyle);
      bookmarkBackground = _backgroundFromCss(event.initialCssStyle);
    }

    final _RestoredProgress? progress = await progressFuture;

    emit(state.copyWith(
      canvasStatus: ColoringCanvasStatus.ready,
      regionData: regionData,
      sketchImage: sketchImage,
      fillableMask: fillableMask,
      backgroundMask: backgroundMask,
      glitterTexture: glitterTexture,
      bakedLayer: bookmarkImage ?? progress?.image,
      regionColors: bookmarkRegionColors ?? progress?.regionColors,
      backgroundPalette: bookmarkBackground ?? progress?.background,
    ));
  } catch (e) {
    emit(state.copyWith(canvasStatus: ColoringCanvasStatus.error, canvasErrorMessage: e.toString()));
  }
}

// css_style_json -> region_colors ({"12": {"id": "blue", "glitter": false}})
Map<int, PaletteColor> _regionColorsFromCss(Map<String, dynamic>? css) {
  final Map<int, PaletteColor> result = {};
  final dynamic raw = css?['region_colors'];
  if (raw is Map) {
    for (final e in raw.entries) {
      final int? regionId = int.tryParse('${e.key}');
      final dynamic v = e.value;
      if (regionId == null || v is! Map) continue;
      final PaletteColor? p = _paletteById('${v['id']}', v['glitter'] == true);
      if (p != null) result[regionId] = p;
    }
  } else if (raw is List) {
    // backend sequential keys (0,1,2..) ko JSON list bana deta hai -> index = regionId
    for (int i = 0; i < raw.length; i++) {
      final dynamic v = raw[i];
      if (v is! Map) continue;
      final PaletteColor? p = _paletteById('${v['id']}', v['glitter'] == true);
      if (p != null) result[i] = p;
    }
  }
  return result;
}

PaletteColor? _backgroundFromCss(Map<String, dynamic>? css) {
  final dynamic raw = css?['background_palette'];
  if (raw is Map) {
    return _paletteById('${raw['id']}', raw['glitter'] == true);
  }
  return null;
}

PaletteColor? _paletteById(String id, bool glitter) {
  final list = glitter ? ColoringPalettes.glitter : ColoringPalettes.normal;
  for (final p in list) {
    if (p.id == id) return p;
  }
  return null;
}

// GET complete-game/view -> saved image + colours. Kuch bhi na mile (pehli baar,
// error, network) to null — user khali sketch par coloring shuru karega.
Future<_RestoredProgress?> _fetchProgress(ColoringImageLoaded event) async {
  try {
    final int? typeId = int.tryParse(event.sketchTypeId ?? '');
    final int? imageId = int.tryParse(event.sketchId);
    if (typeId == null || imageId == null) return null;

    final dynamic response = await _booksRepository.getProgress(
      sketchTypeId: typeId,
      sketchImageId: imageId,
    );
    if (!(response is Map && response['success'] == true)) return null;

    final dynamic data = response['data'];
    if (data is! Map) return null;

    final progress =
        ColoringProgressModel.fromJson(Map<String, dynamic>.from(data));
    if (!progress.hasImage) return null;

    final Uint8List bytes = await _loadSketchBytes(progress.imageUrl);
    final ui.Image image = await ImageUtils.decodePng(bytes);

    return _RestoredProgress(
      image,
      _regionColorsFromCss(progress.cssStyleJson),
      _backgroundFromCss(progress.cssStyleJson),
    );
  } catch (e) {
    developer.log('Progress load failed: $e', name: 'MagicColoring');
    return null;
  }
}

  void _onToolChanged(ColoringToolChanged event, Emitter<MagicColoringStates> emit) {
    PaletteColor palette = state.selectedPalette;

    if (event.tool == ColoringToolMode.glitterPen && !state.selectedPalette.isGlitter) {
      palette = ColoringPalettes.glitter.first;
    } else if (event.tool != ColoringToolMode.glitterPen && state.selectedPalette.isGlitter) {
      palette = ColoringPalettes.normal.first;
    }

    emit(state.copyWith(selectedTool: event.tool, selectedPalette: palette));
  }

  void _onColorSelected(ColoringColorSelected event, Emitter<MagicColoringStates> emit) {
    emit(state.copyWith(selectedPalette: event.palette));
  }

  void _onBrushSizeChanged(ColoringBrushSizeChanged event, Emitter<MagicColoringStates> emit) {
    emit(state.copyWith(brushSize: event.size));
  }

  void _onColorPickerToggled(ColoringColorPickerToggled event, Emitter<MagicColoringStates> emit) {
    emit(state.copyWith(isColorPickerActive: !state.isColorPickerActive));
  }

  Future<void> _onColorPickedFromCanvas(
  ColoringColorPickedFromCanvas event,
  Emitter<MagicColoringStates> emit,
) async {
  final regionData = state.regionData;
  if (regionData == null) {
    emit(state.copyWith(isColorPickerActive: false));
    return;
  }

  final rx = event.point.dx.round();
  final ry = event.point.dy.round();
  final regionId = regionData.regionAt(rx, ry);

  if (regionId == -1) {
    emit(state.copyWith(isColorPickerActive: false));
    return;
  }

  final baked = state.bakedLayer;
  if (baked == null) {
    emit(state.copyWith(isColorPickerActive: false));
    return;
  }

  final byteData = await baked.toByteData(format: ui.ImageByteFormat.rawRgba);
  if (byteData == null) {
    emit(state.copyWith(isColorPickerActive: false));
    return;
  }

  const int radius = 3;
  final List<int> rSamples = [];
  final List<int> gSamples = [];
  final List<int> bSamples = [];
  bool anyOpaque = false;

  for (int dy = -radius; dy <= radius; dy++) {
    for (int dx = -radius; dx <= radius; dx++) {
      final int sx = (rx + dx).clamp(0, regionData.width - 1);
      final int sy = (ry + dy).clamp(0, regionData.height - 1);
      final int idx = (sy * regionData.width + sx) * 4;
      final int a = byteData.getUint8(idx + 3);
      if (a < 40) continue; 
      anyOpaque = true;
      rSamples.add(byteData.getUint8(idx));
      gSamples.add(byteData.getUint8(idx + 1));
      bSamples.add(byteData.getUint8(idx + 2));
    }
  }

  if (!anyOpaque || rSamples.isEmpty) {
    emit(state.copyWith(isColorPickerActive: false));
    return;
  }

  // average color nikaalo
  final double avgR = rSamples.reduce((a, b) => a + b) / rSamples.length;
  final double avgG = gSamples.reduce((a, b) => a + b) / gSamples.length;
  final double avgB = bSamples.reduce((a, b) => a + b) / bSamples.length;

  // variance nikaalo — glitter mein sparkle-specks ki wajah se
  double variance = 0;
  for (int i = 0; i < rSamples.length; i++) {
    final dr = rSamples[i] - avgR;
    final dg = gSamples[i] - avgG;
    final db = bSamples[i] - avgB;
    variance += (dr * dr + dg * dg + db * db);
  }
  variance /= rSamples.length;

  const double glitterVarianceThreshold = 250;
  final bool looksLikeGlitter = variance > glitterVarianceThreshold;

  debugPrint('PICKER: avg=($avgR,$avgG,$avgB) variance=$variance looksLikeGlitter=$looksLikeGlitter');

  final avgColor = Color.fromARGB(255, avgR.round(), avgG.round(), avgB.round());

  final candidateList = looksLikeGlitter ? ColoringPalettes.glitter : ColoringPalettes.normal;

  PaletteColor? closest;
  int bestDistance = 1 << 30;
  for (final p in candidateList) {
    final dr = p.color.red - avgColor.red;
    final dg = p.color.green - avgColor.green;
    final db = p.color.blue - avgColor.blue;
    final distance = dr * dr + dg * dg + db * db;
    if (distance < bestDistance) {
      bestDistance = distance;
      closest = p;
    }
  }

  debugPrint('PICKER: FINAL MATCH = ${closest?.id}, isGlitter=${closest?.isGlitter}');

  final matchedTool = looksLikeGlitter ? ColoringToolMode.glitterPen : ColoringToolMode.brush;

  emit(state.copyWith(
    isColorPickerActive: false,
    selectedPalette: closest ?? state.selectedPalette,
    selectedTool: matchedTool,
  ));
}

  Future<void> _onStrokeStarted(ColoringStrokeStarted event, Emitter<MagicColoringStates> emit) async {
  final regionData = state.regionData;
  if (regionData == null) return;

  final rx = event.point.dx.round();
  final ry = event.point.dy.round();
  final regionId = regionData.regionAt(rx, ry);
  if (regionId == -1) return;

  final isEraser = state.selectedTool == ColoringToolMode.eraser;

  ui.Image? domainMask;
  if (isEraser) {
    domainMask = regionId == kBackgroundRegionId
        ? state.backgroundMask
        : state.fillableMask;
  } else {
    domainMask = regionId == kBackgroundRegionId
        ? state.backgroundMask
        : await _getOrBuildRegionMask(regionData, regionId);
  }

  final stroke = BrushStrokeData(
    points: [event.point],
    palette: isEraser ? null : state.selectedPalette,
    strokeWidth: state.brushSize,
    isEraser: isEraser,
    regionId: regionId,
    regionMask: domainMask,
  );
  emit(state.copyWith(activeStroke: stroke));
}

  // 👇 FIX: koi bhi per-point region check nahi — path kabhi freeze nahi hoga.
  // Bleed-protection ab bake-time pe per-region mask se hoti hai (neeche dekho),
  // isliye yahan rokne ki zarurat hi nahi.
  void _onStrokeExtended(ColoringStrokeExtended event, Emitter<MagicColoringStates> emit) {
    final active = state.activeStroke;
    if (active == null) return;
    emit(state.copyWith(activeStroke: active.copyWith(points: [...active.points, event.point])));
  }

 Future<void> _onStrokeEnded(ColoringStrokeEnded event, Emitter<MagicColoringStates> emit) async {
  final active = state.activeStroke;
  final regionData = state.regionData;
  if (active == null || regionData == null) {
    emit(state.copyWith(clearActiveStroke: true));
    return;
  }

  final ui.Image? clipMask = active.regionMask; // 👈 ab eraser ke liye bhi mask hai

  if (clipMask == null) {
    emit(state.copyWith(clearActiveStroke: true));
    return;
  }

  final baked = await _bakeStroke(
    base: state.bakedLayer,
    stroke: active,
    clipMask: clipMask,
    glitterTexture: state.glitterTexture,
    width: regionData.width,
    height: regionData.height,
  );

  final bool isBackgroundPaintStroke =
      active.regionId == kBackgroundRegionId && !active.isEraser;

  Map<int, PaletteColor>? updatedRegionColors;
  if (!active.isEraser &&
      active.regionId != kBackgroundRegionId &&
      active.regionId != -1) {
    updatedRegionColors = Map<int, PaletteColor>.of(state.regionColors)
      ..[active.regionId] = active.palette!;
  }

  emit(state.copyWith(
    bakedLayer: baked,
    clearActiveStroke: true,
    backgroundPalette: isBackgroundPaintStroke ? active.palette : state.backgroundPalette,
    regionColors: updatedRegionColors ?? state.regionColors,
  ));
}

  Future<ui.Image> _getOrBuildRegionMask(dynamic regionData, int regionId) async {
    ui.Image? cached = _regionMaskCache[regionId];
    if (cached != null) return cached;

    final maskBytes = ImageUtils.buildRegionMaskRgba(
      regionData.regionMap,
      regionData.width,
      regionData.height,
      regionId,
    );
    final img = await ImageUtils.decodeRgba(maskBytes, regionData.width, regionData.height);
    _regionMaskCache[regionId] = img;
    return img;
  }

  Future<ui.Image> _bakeStroke({
  required ui.Image? base,
  required BrushStrokeData stroke,
  required ui.Image? clipMask,
  required ui.Image? glitterTexture,
  required int width,
  required int height,
}) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder, Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()));

  if (base != null) {
    canvas.drawImage(base, Offset.zero, Paint()..filterQuality = FilterQuality.none);
  }

  final clampedPoints = stroke.points.map((p) {
    return Offset(p.dx.clamp(0, width.toDouble()), p.dy.clamp(0, height.toDouble()));
  }).toList();

  final path = Path();
  if (clampedPoints.isNotEmpty) {
    path.moveTo(clampedPoints.first.dx, clampedPoints.first.dy);
    for (int i = 1; i < clampedPoints.length; i++) {
      path.lineTo(clampedPoints[i].dx, clampedPoints[i].dy);
    }
  }

  if (stroke.isEraser) {
    // 👇 masked-erase: eraser shape ek layer mein banao, domain-mask se clip
    // karo (dstIn), phir wahi clipped shape base image se dstOut blend se
    // hataao — is se erase sirf allowed domain ke andar hoga
    canvas.saveLayer(
      Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
      Paint()..blendMode = BlendMode.dstOut,
    );

    final eraseShapePaint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke.strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    if (clampedPoints.length == 1) {
      canvas.drawCircle(clampedPoints.first, stroke.strokeWidth / 2, Paint()..color = Colors.black);
    } else {
      canvas.drawPath(path, eraseShapePaint);
    }

    if (clipMask != null) {
      canvas.drawImage(
        clipMask,
        Offset.zero,
        Paint()
          ..blendMode = BlendMode.dstIn
          ..filterQuality = FilterQuality.none,
      );
    }

    canvas.restore();
  } else {
    canvas.saveLayer(Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()), Paint());

    final palette = stroke.palette!;
    final basePaint = Paint()
      ..color = palette.color
      ..blendMode = BlendMode.srcOver
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke.strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    if (clampedPoints.length == 1) {
      canvas.drawCircle(clampedPoints.first, stroke.strokeWidth / 2, Paint()..color = palette.color);
    } else {
      canvas.drawPath(path, basePaint);
    }

    if (palette.isGlitter && glitterTexture != null) {
      final shader = ui.ImageShader(glitterTexture, TileMode.repeated, TileMode.repeated, Matrix4.identity().storage);
      final glitterPaint = Paint()
        ..shader = shader
        ..blendMode = BlendMode.screen
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke.strokeWidth
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;

      if (clampedPoints.length == 1) {
        canvas.drawCircle(clampedPoints.first, stroke.strokeWidth / 2, Paint()..shader = shader..blendMode = BlendMode.screen);
      } else {
        canvas.drawPath(path, glitterPaint);
      }
    }

    if (clipMask != null) {
      canvas.drawImage(
        clipMask,
        Offset.zero,
        Paint()
          ..blendMode = BlendMode.dstIn
          ..filterQuality = FilterQuality.none,
      );
    }
    canvas.restore();
  }

  return recorder.endRecording().toImage(width, height);
}

  Future<void> _onBucketFillRequested(ColoringBucketFillRequested event, Emitter<MagicColoringStates> emit) async {
    final regionData = state.regionData;
    if (regionData == null) return;

    final rx = event.point.dx.round();
    final ry = event.point.dy.round();
    final regionId = regionData.regionAt(rx, ry);
    if (regionId == -1) return;

    if (regionId == kBackgroundRegionId) {
      await _fillWholeBackground(emit);
      return;
    }

    final regionMask = await _getOrBuildRegionMask(regionData, regionId);

    final baked = await _bakeBucketFill(
      base: state.bakedLayer,
      palette: state.selectedPalette,
      glitterTexture: state.glitterTexture,
      regionMask: regionMask,
      width: regionData.width,
      height: regionData.height,
    );

    final updatedColors = Map<int, PaletteColor>.of(state.regionColors)..[regionId] = state.selectedPalette;
    emit(state.copyWith(bakedLayer: baked, regionColors: updatedColors));
  }

  Future<void> _onBackgroundFillRequested(ColoringBackgroundFillRequested event, Emitter<MagicColoringStates> emit) async {
    await _fillWholeBackground(emit);
  }

  Future<void> _fillWholeBackground(Emitter<MagicColoringStates> emit) async {
    final regionData = state.regionData;
    final backgroundMask = state.backgroundMask;

    if (regionData == null || backgroundMask == null) return;

    final baked = await _bakeBucketFill(
      base: state.bakedLayer,
      palette: state.selectedPalette,
      glitterTexture: state.glitterTexture,
      regionMask: backgroundMask,
      width: regionData.width,
      height: regionData.height,
    );

    emit(
      state.copyWith(
        bakedLayer: baked,
        backgroundPalette: state.selectedPalette,
      ),
    );
  }

  Future<ui.Image> _bakeBucketFill({
    required ui.Image? base,
    required PaletteColor palette,
    required ui.Image? glitterTexture,
    required ui.Image regionMask,
    required int width,
    required int height,
  }) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()));

    if (base != null) {
      canvas.drawImage(base, Offset.zero, Paint()..filterQuality = FilterQuality.none);
    }

    canvas.saveLayer(Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()), Paint());

    final fillRect = Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble());
    canvas.drawRect(fillRect, Paint()..color = palette.color..blendMode = BlendMode.srcOver);

    if (palette.isGlitter && glitterTexture != null) {
      final shader = ui.ImageShader(glitterTexture, TileMode.repeated, TileMode.repeated, Matrix4.identity().storage);
      canvas.drawRect(fillRect, Paint()..shader = shader..blendMode = BlendMode.screen);
    }

    canvas.drawImage(
      regionMask,
      Offset.zero,
      Paint()
        ..blendMode = BlendMode.dstIn
        ..filterQuality = FilterQuality.none,
    );
    canvas.restore();

    return recorder.endRecording().toImage(width, height);
  }

  void _onColoringCleared(ColoringCleared event, Emitter<MagicColoringStates> emit) {
    emit(state.copyWith(
      clearBakedLayer: true,
      regionColors: {},
      clearBackgroundPalette: true,
    ));
  }

  Future<void> _onSaveRequested(ColoringSaveRequested event, Emitter<MagicColoringStates> emit) async {
  final sketchId = state.currentSketchId;
  final baked = state.bakedLayer;
  if (sketchId == null || baked == null) return;

  emit(state.copyWith(canvasStatus: ColoringCanvasStatus.saving));

  try {
    // 1. bakedLayer ko PNG bytes mein encode karo (client-side, jaisa real apps karte hain)
    final pngBytes = await ImageUtils.encodePng(baked);

    // 2. upload karo — dummy abhi local hai, API aane pe yehi function real upload karega
    final imageUrl = await repository.uploadColoredImage(
      childId: state.childId,
      sketchId: sketchId,
      pngBytes: pngBytes,
    );

    // 3. progress save karo (URL + lightweight metadata)
    await repository.saveColoringProgress(
      childId: state.childId,
      sketchId: sketchId,
      coloredImageUrl: imageUrl,
      regionColors: state.regionColors,
      backgroundPalette: state.backgroundPalette,
    );

    emit(state.copyWith(canvasStatus: ColoringCanvasStatus.ready));

    developer.log('Colouring saved successfully for sketch: $sketchId', name: 'MagicColouring');
  } catch (e) {
    emit(state.copyWith(canvasStatus: ColoringCanvasStatus.error, canvasErrorMessage: e.toString()));
  }
}

  // ══════════ Complete game (API) ══════════

  Future<void> _onCompleteRequested(
    ColoringCompleteRequested event,
    Emitter<MagicColoringStates> emit,
  ) async {
    if (state.isCompleting) return;

    emit(state.copyWith(
      isCompleting: true,
      clearCompleteResult: true,
      clearCompleteError: true,
    ));

    try {
      // character_id = child ki id (character wali nahi)
      final int? childId = int.tryParse(state.childId);
      final int? yearId = state.yearId;
      final int? gameCategoryId = state.gameCategoryId;
      final int? categoryId = state.apiCategoryId ?? gameCategoryId;

      if (childId == null ||
          yearId == null ||
          gameCategoryId == null ||
          categoryId == null ||
          event.sketchId <= 0 ||
          event.sketchImageId <= 0) {
        throw Exception('Something went wrong.\nPlease try again.');
      }

      final dynamic response = await _booksRepository.completeGame(
        childId: childId,
        yearId: yearId,
        categoryId: categoryId,
        gameCategoryId: gameCategoryId,
        sketchId: event.sketchId,
        sketchImageId: event.sketchImageId,
        pngBytes: event.pngBytes,
        moodId: 1, // static
        playDate: DateTime.now(),
        cssStyleJson: _buildCssStyleJson(),
      );

      dynamic data;
      if (response is Map && response['success'] == true) {
        data = response['data'];
      }
      if (data is! Map) {
        throw Exception(
          _extractApiError(response, 'Could not save your drawing.'),
        );
      }

      final result = CompleteGameResultModel.fromJson(
        Map<String, dynamic>.from(data),
        isUpdate: response['is_update'] == true,
      );
      emit(state.copyWith(isCompleting: false, completeResult: result));

      // 👇 naya — reward screen khulte hi peeche list (choose_sketch /
      // character studio) chup-chaap refresh, taake wapas aane par naya data ho
      await _fetchSketches(emit, silent: true);
    } catch (e) {
      emit(state.copyWith(
        isCompleting: false,
        completeErrorMessage: e.toString().replaceFirst('Exception: ', ''),
      ));
    }
  }

  // progress ke liye: background + har region ka colour
  Map<String, dynamic> _buildCssStyleJson() {
    String hex(Color c) =>
        '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

    final PaletteColor? bg = state.backgroundPalette;
    return {
      'background': bg != null ? hex(bg.color) : '#ffffff',
      if (bg != null)
        'background_palette': {'id': bg.id, 'glitter': bg.isGlitter},
      'region_colors': {
        for (final e in state.regionColors.entries)
          '${e.key}': {'id': e.value.id, 'glitter': e.value.isGlitter},
      },
    };
  }

  String _extractApiError(dynamic response, String fallback) {
    if (response is Map) {
      final dynamic errors = response['errors'];
      if (errors is Map && errors.isNotEmpty) {
        final dynamic first = errors.values.first;
        if (first is List && first.isNotEmpty) return first.first.toString();
        if (first != null) return first.toString();
      }
      final dynamic msg = response['error'] ?? response['message'];
      if (msg != null && msg.toString().trim().isNotEmpty) {
        return msg.toString();
      }
    }
    return fallback;
  }

  // ══════════ Bookmark save / update (API) ══════════

  Future<void> _onBookmarkRequested(
    ColoringBookmarkRequested event,
    Emitter<MagicColoringStates> emit,
  ) async {
    if (state.bookmarkBusyOp != BookmarkOp.none) return;

    emit(state.copyWith(
      bookmarkBusyOp: BookmarkOp.saving,
      clearBookmarkResult: true,
    ));

    try {
      final ids = _drawingIds();
      if (ids == null || event.sketchId <= 0 || event.sketchImageId <= 0) {
        throw Exception('Something went wrong.\nPlease try again.');
      }

      final dynamic response = await _booksRepository.saveBookmark(
        childId: ids[0],
        yearId: ids[1],
        categoryId: ids[2],
        gameCategoryId: ids[3],
        sketchId: event.sketchId,
        sketchImageId: event.sketchImageId,
        pngBytes: event.pngBytes,
        playDate: DateTime.now(),
        cssStyleJson: _buildCssStyleJson(),
      );

      if (!(response is Map && response['success'] == true)) {
        throw Exception(
          _extractApiError(response, 'Could not bookmark your drawing.'),
        );
      }

      emit(state.copyWith(
        bookmarkBusyOp: BookmarkOp.none,
        bookmarkResult: BookmarkActionResult.of(
          BookmarkOp.saving,
          true,
          'Bookmark saved!',
        ),
      ));

      // 👇 naya — My Drawing list mein nayi bookmark foran aaye
      await _fetchBookmarks(emit, silent: true);
    } catch (e) {
      emit(state.copyWith(
        bookmarkBusyOp: BookmarkOp.none,
        bookmarkResult: BookmarkActionResult.of(
          BookmarkOp.saving,
          false,
          e.toString().replaceFirst('Exception: ', ''),
        ),
      ));
    }
  }

  Future<void> _onBookmarkUpdateRequested(
    ColoringBookmarkUpdateRequested event,
    Emitter<MagicColoringStates> emit,
  ) async {
    if (state.bookmarkBusyOp != BookmarkOp.none) return;

    emit(state.copyWith(
      bookmarkBusyOp: BookmarkOp.updating,
      clearBookmarkResult: true,
    ));

    try {
      final ids = _drawingIds();
      if (ids == null ||
          event.bookmarkId <= 0 ||
          event.sketchId <= 0 ||
          event.sketchImageId <= 0) {
        throw Exception('Something went wrong.\nPlease try again.');
      }

      final dynamic response = await _booksRepository.updateBookmark(
        bookmarkId: event.bookmarkId,
        childId: ids[0],
        yearId: ids[1],
        categoryId: ids[2],
        gameCategoryId: ids[3],
        sketchId: event.sketchId,
        sketchImageId: event.sketchImageId,
        pngBytes: event.pngBytes,
        moodId: 1, // static
        playDate: DateTime.now(),
        cssStyleJson: _buildCssStyleJson(),
      );

      if (!(response is Map && response['success'] == true)) {
        throw Exception(
          _extractApiError(response, 'Could not update your drawing.'),
        );
      }

      emit(state.copyWith(
        bookmarkBusyOp: BookmarkOp.none,
        bookmarkResult: BookmarkActionResult.of(
          BookmarkOp.updating,
          true,
          'Updated',
        ),
      ));

      // list mein nayi image dikhe
      await _fetchBookmarks(emit);
    } catch (e) {
      emit(state.copyWith(
        bookmarkBusyOp: BookmarkOp.none,
        bookmarkResult: BookmarkActionResult.of(
          BookmarkOp.updating,
          false,
          e.toString().replaceFirst('Exception: ', ''),
        ),
      ));
    }
  }

  @override
  Future<void> close() {
    for (final img in _regionMaskCache.values) {
      img.dispose();
    }
    return super.close();
  }
}