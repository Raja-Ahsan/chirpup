import 'dart:async';
import 'package:chirp_up_app/core/constants/app_colors.dart';
import 'package:chirp_up_app/core/constants/app_sizes.dart';
import 'package:chirp_up_app/core/utils/show_common_dialog.dart';
import 'package:chirp_up_app/core/widgets/error_dialog.dart';
import 'package:chirp_up_app/core/widgets/heading_text.dart';
import 'package:chirp_up_app/features/child/kingdom_workshop/presentation/views/magic_coloring/bloc/magic_coloring_bloc.dart';
import 'package:chirp_up_app/features/child/kingdom_workshop/presentation/views/magic_coloring/bloc/magic_coloring_events.dart';
import 'package:chirp_up_app/features/child/kingdom_workshop/presentation/views/magic_coloring/bloc/magic_coloring_states.dart';
import 'package:chirp_up_app/features/child/kingdom_workshop/presentation/views/magic_coloring/data/config/coloring_capability_config.dart';
import 'package:chirp_up_app/features/child/kingdom_workshop/presentation/views/magic_coloring/data/image_utils.dart';
import 'package:chirp_up_app/features/child/kingdom_workshop/presentation/views/magic_coloring/data/models/book_mark_model.dart';
import 'package:chirp_up_app/features/child/kingdom_workshop/presentation/views/magic_coloring/data/models/palette_color_model.dart';
import 'package:chirp_up_app/features/child/kingdom_workshop/presentation/views/magic_coloring/presentation/widgets/coloring_loading_overlay.dart';
import 'package:chirp_up_app/features/child/kingdom_workshop/presentation/views/magic_coloring/data/models/sketch_template_model.dart';
import 'package:chirp_up_app/features/child/kingdom_workshop/presentation/views/magic_coloring/presentation/views/coloring_complete_view.dart';
import 'package:chirp_up_app/features/child/kingdom_workshop/presentation/views/magic_coloring/presentation/widgets/coloring_canvas_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gal/gal.dart';
import 'dart:ui' as ui;

class SketchColoringView extends StatefulWidget {
  final SketchTemplateModel sketch;

  final BookmarkModel? bookmark;

  const SketchColoringView({super.key, required this.sketch, this.bookmark});

  @override
  State<SketchColoringView> createState() => _SketchColoringViewState();
}

class _SketchColoringViewState extends State<SketchColoringView>
    with SingleTickerProviderStateMixin {
  bool _toolInitialized = false;
  bool _showColorPickerHint = false;

  // ── Screenshot ──
  late final AnimationController _shotController;
  late final Animation<double> _flashOpacity;
  late final Animation<double> _cardScale;
  late final Animation<double> _iconScale;
  late final Animation<double> _iconOpacity;
  late final Animation<double> _buttonScale;
  bool _isCapturing = false;

  // ── Zoom (sirf view — drawing data / PNG / API par koi asar nahi) ──
  static const List<double> _zoomSteps = [1.0, 1.5, 2.0, 3.0, 4.0];
  int _zoomIndex = 0;
  Offset _zoomOffset = Offset.zero; // card ke andar content ka shift (<= 0)
  bool _panMode = false; // true: drag se view hilta hai, coloring band
  Size _cardSize = Size.zero;

  double get _zoom => _zoomSteps[_zoomIndex];

  // ── Tick / complete-game ──
  bool _isPreparing = false;
  Uint8List? _pendingPng;

  bool get _isEditMode => widget.bookmark != null;
  int get _sketchTypeId => _isEditMode
      ? widget.bookmark!.sketchId
      : (int.tryParse('${widget.sketch.categoryId}') ?? 0);
  int get _sketchImageId => _isEditMode
      ? widget.bookmark!.sketchImageId
      : (int.tryParse('${widget.sketch.id}') ?? 0);

  bool _isBusy(MagicColoringStates s) =>
      _isPreparing ||
      s.isCompleting ||
      s.bookmarkBusyOp == BookmarkOp.saving ||
      s.bookmarkBusyOp == BookmarkOp.updating;

  // saved / error pill (card ke andar niche dikhta hai)
  bool _toastVisible = false;
  bool _toastSuccess = true;
  String _toastText = '';
  Timer? _toastTimer;

  List<double> _brushSizeDotsFor(double imageWidth) => [
    imageWidth * 0.025,
    imageWidth * 0.040,
    imageWidth * 0.055,
  ];

  List<double> _eraserSizeDotsFor(double imageWidth) => [
    imageWidth * 0.040,
    imageWidth * 0.055,
    imageWidth * 0.070,
  ];

  List<double> _glitterSizeDotsFor(double imageWidth) => [
    imageWidth * 0.028,
    imageWidth * 0.045,
    imageWidth * 0.060,
  ];

  static const Map<ColoringToolMode, Color> _sizeAccentColors = {
    ColoringToolMode.brush: Color(0xff3688E8),
    ColoringToolMode.eraser: Color(0xffFF710B),
    ColoringToolMode.glitterPen: Color(0xff7B6CF4),
  };

  static const List<ColoringToolMode> _toolDisplayOrder = [
    ColoringToolMode.brush,
    ColoringToolMode.bucket,
    ColoringToolMode.glitterPen,
    ColoringToolMode.eraser,
  ];

  static const Map<ColoringToolMode, String> _toolIcons = {
    ColoringToolMode.brush: 'assets/png/paint_brush.png',
    ColoringToolMode.bucket: 'assets/png/paint_bucket.png',
    ColoringToolMode.glitterPen: 'assets/png/glitter_pen.png',
    ColoringToolMode.eraser: 'assets/png/eraser.png',
  };

  static const Map<ColoringToolMode, Color> _toolColors = {
    ColoringToolMode.brush: Color(0xff3688E8),
    ColoringToolMode.bucket: Color(0xff96B85E),
    ColoringToolMode.glitterPen: Color(0xff7B6CF4),
    ColoringToolMode.eraser: Color(0xffFF710B),
  };

  static const Map<ColoringToolMode, Color> _toolBorderColors = {
    ColoringToolMode.brush: Color(0xff0C5FBF),
    ColoringToolMode.bucket: Color(0xff7FAB32),
    ColoringToolMode.glitterPen: Color(0xff5B4EC7),
    ColoringToolMode.eraser: Color(0xffA85920),
  };

  // ══════════════════════════════════════════════
  // ── Zoom (display only) ──
  // ══════════════════════════════════════════════

  // offset aisa ho ke zoomed content card ke kinaron se bahar khali na dikhe
  Offset _clampZoomOffset(Offset o, Size size, double zoom) {
    final double minX = size.width * (1 - zoom);
    final double minY = size.height * (1 - zoom);
    return Offset(o.dx.clamp(minX, 0.0), o.dy.clamp(minY, 0.0));
  }

  // card ke beech wala hissa jahan tha wahin rahe, bas bada/chhota ho
  void _changeZoom(int delta) {
    final int next = (_zoomIndex + delta).clamp(0, _zoomSteps.length - 1);
    if (next == _zoomIndex) return;

    final double oldZoom = _zoom;
    final double newZoom = _zoomSteps[next];
    final Size size = _cardSize;

    setState(() {
      _zoomIndex = next;
      if (next == 0 || size.isEmpty) {
        _zoomOffset = Offset.zero;
        _panMode = false;
      } else {
        final Offset center = Offset(size.width / 2, size.height / 2);
        final Offset contentPoint = (center - _zoomOffset) / oldZoom;
        _zoomOffset = _clampZoomOffset(
          center - contentPoint * newZoom,
          size,
          newZoom,
        );
      }
    });
  }

  // Canvas ko Transform se bada dikhate hain. Transform hit-test ko khud
  // inverse karta hai, isliye canvas ko touch ki image-space position pehle
  // jaisi hi milti hai — drawing / bake / PNG mein kuch nahi badalta.
  Widget _buildZoomable(Widget canvas) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final Size size = Size(constraints.maxWidth, constraints.maxHeight);
        _cardSize = size;

        final bool zoomed = _zoomIndex > 0;
        final bool panActive = zoomed && _panMode;

        // point' = zoom * point + offset (column-major)
        final Matrix4 matrix = Matrix4(
          _zoom, 0, 0, 0, //
          0, _zoom, 0, 0, //
          0, 0, 1, 0, //
          _zoomOffset.dx, _zoomOffset.dy, 0, 1, //
        );

        return Stack(
          fit: StackFit.expand,
          children: [
            IgnorePointer(
              ignoring: panActive,
              child: Transform(
                transform: matrix,
                child: canvas,
              ),
            ),
            if (panActive)
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onPanUpdate: (d) => setState(() {
                    _zoomOffset = _clampZoomOffset(
                      _zoomOffset + d.delta,
                      size,
                      _zoom,
                    );
                  }),
                ),
              ),
          ],
        );
      },
    );
  }

  // zoom buttons ke assets (enable / disable alag image)
  static const String _handOn = 'assets/png/zoom_hand_enabled.png';
  static const String _handOff = 'assets/png/zoom_hand_disabled.png';
  static const String _plusOn = 'assets/png/zoom_in_enabled.png';
  static const String _plusOff = 'assets/png/zoom_in_disabled.png';
  static const String _minusOn = 'assets/png/zoom_out_enabled.png';
  static const String _minusOff = 'assets/png/zoom_out_disabled.png';
  static const double _zoomBtnSize = 40;

  // onTap == null -> disabled image, warna enabled image
  Widget _zoomButton({
    required String enabledAsset,
    required String disabledAsset,
    required VoidCallback? onTap,
    bool active = false, // hand button: move mode on hai
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: _zoomBtnSize,
        height: _zoomBtnSize,
        decoration: active
            ? BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xff3688E8).withValues(alpha: 0.75),
                    blurRadius: 8,
                    spreadRadius: 2,
                  ),
                ],
              )
            : null,
        child: Image.asset(
          onTap == null ? disabledAsset : enabledAsset,
          fit: BoxFit.contain,
        ),
      ),
    );
  }

  // card ke andar, neeche right: [hand] [+] [-]  (upar se neeche)
  Widget _buildZoomControls() {
    final bool zoomed = _zoomIndex > 0;
    return Positioned(
      right: 10,
      bottom: 10,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _zoomButton(
            enabledAsset: _handOn,
            disabledAsset: _handOff,
            active: zoomed && _panMode,
            onTap: zoomed ? () => setState(() => _panMode = !_panMode) : null,
          ),
          const SizedBox(height: 8),
          _zoomButton(
            enabledAsset: _plusOn,
            disabledAsset: _plusOff,
            onTap: _zoomIndex < _zoomSteps.length - 1
                ? () => _changeZoom(1)
                : null,
          ),
          const SizedBox(height: 8),
          _zoomButton(
            enabledAsset: _minusOn,
            disabledAsset: _minusOff,
            onTap: zoomed ? () => _changeZoom(-1) : null,
          ),
        ],
      ),
    );
  }

  // ══════════════════════════════════════════════
  // ── Screenshot ──
  // ══════════════════════════════════════════════
  Future<ui.Image> _composeScreenshot(ui.Image? baked, ui.Image sketch) async {
    final int width = sketch.width;
    final int height = sketch.height;
    final Rect rect = Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble());

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, rect);

    canvas.drawRect(rect, Paint()..color = Colors.white);
    if (baked != null) {
      canvas.drawImage(
        baked,
        Offset.zero,
        Paint()..filterQuality = FilterQuality.none,
      );
    }
    canvas.drawImage(
      sketch,
      Offset.zero,
      Paint()..filterQuality = FilterQuality.none,
    );

    return recorder.endRecording().toImage(width, height);
  }

  Future<void> _onScreenshotPressed(BuildContext context) async {
    if (_isCapturing) return;

    final s = context.read<MagicColoringBloc>().state;
    final ui.Image? sketch = s.sketchImage;
    if (sketch == null || s.canvasStatus != ColoringCanvasStatus.ready) return;

    _isCapturing = true;
    try {
      // 1) gallery permission (pehli baar dialog aata hai)
      bool granted = await Gal.hasPermission();
      if (!granted) granted = await Gal.requestPermission();
      if (!mounted) return;
      if (!granted) {
        _showToast('Allow Photos access\nto save pictures', false);
        return;
      }

      // 2) image banao
      final ui.Image composed = await _composeScreenshot(s.bakedLayer, sketch);
      final Uint8List bytes = await ImageUtils.encodePng(composed);
      composed.dispose();
      if (!mounted) return;

      // 3) "snap" effect + save, phir pill
      HapticFeedback.mediumImpact();
      _shotController.forward(from: 0);

      await Future.wait([
        Gal.putImageBytes(bytes),
        Future.delayed(const Duration(milliseconds: 450)),
      ]);
      if (!mounted) return;
      _showToast('Saved to your gallery!', true);
    } on GalException catch (e) {
      if (!mounted) return;
      if (e.type == GalExceptionType.permissionDenied) {
        _showToast('Allow Photos access\nto save pictures', false);
      } else {
        _showToast('Could not save.\nPlease try again.', false);
      }
    } catch (_) {
      if (!mounted) return;
      _showToast('Could not save.\nPlease try again.', false);
    } finally {
      _isCapturing = false;
    }
  }

  void _showToast(String text, bool success) {
    _toastTimer?.cancel();
    setState(() {
      _toastText = text;
      _toastSuccess = success;
      _toastVisible = true;
    });
    _toastTimer = Timer(const Duration(milliseconds: 2400), () {
      if (mounted) setState(() => _toastVisible = false);
    });
  }

  Widget _buildToastPill() {
    final Color accent = _toastSuccess
        ? const Color(0xff7FAB32)
        : const Color(0xffFF710B);

    return Positioned(
      left: 0,
      right: 0,
      bottom: 14,
      child: IgnorePointer(
        child: AnimatedSlide(
          offset: _toastVisible ? Offset.zero : const Offset(0, 1.4),
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutBack,
          child: AnimatedOpacity(
            opacity: _toastVisible ? 1 : 0,
            duration: const Duration(milliseconds: 220),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: accent, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.15),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _toastSuccess
                          ? Icons.check_circle_rounded
                          : Icons.error_rounded,
                      color: accent,
                      size: 22,
                    ),
                    const SizedBox(width: 8),
                    HeadingText(
                      text: _toastText,
                      fontSize: 13,
                      color: AppColors.dialogHeadingColor,
                      shadowColor: Colors.transparent,
                      lineSpacing: 0,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════
  // ── Tick ──
  // ═══════════════════════════════════════════════
  void _showErrorMsg(BuildContext context, String message) {
    showCommonDialog(
      context: context,
      child: errorDialog(context, message),
      barrierDismissible: true,
    );
  }

  // colours + outline compose karke PNG (tick aur bookmark dono ke liye)
  Future<Uint8List?> _buildResultPng(MagicColoringStates state) async {
    final baked = state.bakedLayer;
    final sketch = state.sketchImage;
    if (baked != null && sketch != null) {
      final composedImage = await _composeColoredImage(baked, sketch);
      return ImageUtils.encodePng(composedImage);
    } else if (baked != null) {
      return ImageUtils.encodePng(baked);
    }
    return null;
  }

  Future<void> _onTickPressed(
    BuildContext context,
    MagicColoringStates state,
  ) async {
    final bloc = context.read<MagicColoringBloc>();
    if (_isBusy(state)) return;

    setState(() => _isPreparing = true);

    try {
      final Uint8List? pngBytes = await _buildResultPng(state);

      if (!mounted) return;

      if (pngBytes == null) {
        setState(() => _isPreparing = false);
        _showErrorMsg(
          context,
          'Could not prepare your drawing.\nPlease try again.',
        );
        return;
      }

      _pendingPng = pngBytes;

      if (_isEditMode) {
        // ✏️ bookmark edit -> PUT bookmark/{id}
        bloc.add(
          ColoringBookmarkUpdateRequested(
            bookmarkId: int.tryParse(widget.bookmark!.id) ?? 0,
            pngBytes: pngBytes,
            sketchId: _sketchTypeId,
            sketchImageId: _sketchImageId,
          ),
        );
      } else {
        // ✅ normal -> POST complete-game
        bloc.add(
          ColoringCompleteRequested(
            pngBytes: pngBytes,
            sketchId: _sketchTypeId,
            sketchImageId: _sketchImageId,
          ),
        );
      }
      setState(() => _isPreparing = false);
    } catch (_) {
      if (!mounted) return;
      setState(() => _isPreparing = false);
      _showErrorMsg(
        context,
        'Could not prepare your drawing.\nPlease try again.',
      );
    }
  }

  // 🔖 bookmark button -> POST bookmark
  Future<void> _onBookmarkPressed(
    BuildContext context,
    MagicColoringStates state,
  ) async {
    final bloc = context.read<MagicColoringBloc>();
    if (_isBusy(state)) return;

    if (state.bakedLayer == null) {
      _showErrorMsg(context, 'Colour your drawing first,\nthen bookmark it!');
      return;
    }

    setState(() => _isPreparing = true);

    try {
      final Uint8List? pngBytes = await _buildResultPng(state);
      if (!mounted) return;

      if (pngBytes == null) {
        setState(() => _isPreparing = false);
        _showErrorMsg(
          context,
          'Could not prepare your drawing.\nPlease try again.',
        );
        return;
      }

      bloc.add(
        ColoringBookmarkRequested(
          pngBytes: pngBytes,
          sketchId: _sketchTypeId,
          sketchImageId: _sketchImageId,
        ),
      );
      setState(() => _isPreparing = false);
    } catch (_) {
      if (!mounted) return;
      setState(() => _isPreparing = false);
      _showErrorMsg(
        context,
        'Could not prepare your drawing.\nPlease try again.',
      );
    }
  }

  Future<ui.Image> _composeColoredImage(ui.Image baked, ui.Image sketch) async {
    final int width = baked.width;
    final int height = baked.height;

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(
      recorder,
      Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
    );

    canvas.drawImage(
      baked,
      Offset.zero,
      Paint()..filterQuality = FilterQuality.none,
    );
    canvas.drawImage(
      sketch,
      Offset.zero,
      Paint()..filterQuality = FilterQuality.none,
    );

    final picture = recorder.endRecording();
    return picture.toImage(width, height);
  }

  @override
  void initState() {
    super.initState();

    _shotController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    // white flash: jaldi upar, phir fade, baaki waqt 0
    _flashOpacity = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 0.0, end: 0.85).chain(CurveTween(curve: Curves.easeOut)),
        weight: 8,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 0.85, end: 0.0).chain(CurveTween(curve: Curves.easeIn)),
        weight: 32,
      ),
      TweenSequenceItem(tween: ConstantTween<double>(0.0), weight: 60),
    ]).animate(_shotController);

    // card ka halka shutter-press pulse
    _cardScale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 0.965).chain(CurveTween(curve: Curves.easeOut)),
        weight: 25,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 0.965, end: 1.0).chain(CurveTween(curve: Curves.elasticOut)),
        weight: 75,
      ),
    ]).animate(_shotController);

    // card ke beech camera icon pop
    _iconScale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 0.5, end: 1.1).chain(CurveTween(curve: Curves.easeOutBack)),
        weight: 40,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.1, end: 1.3).chain(CurveTween(curve: Curves.easeIn)),
        weight: 60,
      ),
    ]).animate(_shotController);

    _iconOpacity = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 0.0, end: 1.0).chain(CurveTween(curve: Curves.easeOut)),
        weight: 20,
      ),
      TweenSequenceItem(tween: ConstantTween<double>(1.0), weight: 30),
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 0.0).chain(CurveTween(curve: Curves.easeIn)),
        weight: 50,
      ),
    ]).animate(_shotController);

    // header ke screenshot button ka pop
    _buttonScale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 1.3).chain(CurveTween(curve: Curves.easeOut)),
        weight: 20,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.3, end: 1.0).chain(CurveTween(curve: Curves.elasticOut)),
        weight: 80,
      ),
    ]).animate(_shotController);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MagicColoringBloc>().add(
        ColoringImageLoaded(
          sketchId: widget.sketch.id,
          assetPath: widget.sketch.assetUrl,
          sketchTypeId: widget.sketch.categoryId,
          initialImageUrl: widget.bookmark?.imageUrl,
          initialCssStyle: widget.bookmark?.cssStyleJson,
        ),
      );
    });
  }

  @override
  void dispose() {
    _toastTimer?.cancel();
    _shotController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ageGroup = context.select<MagicColoringBloc, AgeGroup>(
      (bloc) => bloc.state.ageGroup,
    );
    final capabilities = ColoringCapabilityConfig.byAgeGroup[ageGroup]!;

    final allowedTools = _toolDisplayOrder
        .where(
          (tool) => capabilities.allowedTools.contains(_mapToConfigTool(tool)),
        )
        .toList();

    final bool showColorPicker = capabilities.allowedTools.contains(
      ColoringToolType.colorPicker,
    );
    // bookmark se aaye (edit) to bookmark button hide
    final bool showBookmark = capabilities.bookmarkEnabled && !_isEditMode;

    // 👇 naya — sirf ek tool allowed ho to "single tool mode" (age 1-2 jaisa)
    final bool isSingleToolMode = allowedTools.length <= 1;

    return BlocListener<MagicColoringBloc, MagicColoringStates>(
      // 🔖 bookmark save / edit ka result
      listenWhen: (p, c) => p.bookmarkResult != c.bookmarkResult,
      listener: (context, state) {
        final r = state.bookmarkResult;
        if (r == null) return;

        if (r.op == BookmarkOp.saving) {
          if (r.success) {
            _showToast(r.message, true); // coloring jaari, koi navigation nahi
          } else {
            _showErrorMsg(context, r.message);
          }
        } else if (r.op == BookmarkOp.updating) {
          if (r.success) {
            Navigator.pop(context); // My Drawing list par wapas (refetch ho chuka)
          } else {
            _showErrorMsg(context, r.message);
          }
        }
      },
      child: BlocListener<MagicColoringBloc, MagicColoringStates>(
      listenWhen: (p, c) =>
          p.completeResult != c.completeResult ||
          p.completeErrorMessage != c.completeErrorMessage,
      listener: (context, state) {
        final result = state.completeResult;
        final error = state.completeErrorMessage;

        if (result != null) {
          // ✅ success -> reward screen (API ke stars / coins ke sath)
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => ColoringCompleteView(
                coloredImageBytes: _pendingPng,
                stars: result.stars,
                coins: result.coins,
                isUpdate: result.isUpdate,
              ),
            ),
          );
        } else if (error != null) {
          // ❌ error -> dialog, user isi screen par rehta hai
          showCommonDialog(
            context: context,
            child: errorDialog(context, error),
            barrierDismissible: true,
          );
        }
      },
      child: BlocConsumer<MagicColoringBloc, MagicColoringStates>(
      listenWhen: (p, c) => p.selectedTool != c.selectedTool,
      listener: (context, state) {
        if (!allowedTools.contains(state.selectedTool) &&
            allowedTools.isNotEmpty) {
          context.read<MagicColoringBloc>().add(
            ColoringToolChanged(allowedTools.first),
          );
        }
      },
      builder: (context, state) {
        if (!_toolInitialized &&
            allowedTools.isNotEmpty &&
            !allowedTools.contains(state.selectedTool)) {
          _toolInitialized = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            context.read<MagicColoringBloc>().add(
              ColoringToolChanged(allowedTools.first),
            );
          });
        }

        final palette = state.selectedTool == ColoringToolMode.glitterPen
            ? ColoringPalettes.glitter
            : ColoringPalettes.normal;

        final int totalRegions = state.regionData?.regionCount ?? 0;
        final int coloredRegions = state.regionColors.length;

        final bool isFullyColored =
            totalRegions > 0 && (coloredRegions / totalRegions) >= 0.1;
        debugPrint(
          'regionCount: ${state.regionData?.regionCount}, coloredRegions: ${state.regionColors.length}',
        );

        return PopScope(
          // loading ke dauran back band
          canPop: false,
          child: Scaffold(
          body: Stack(
            children: [
              Positioned.fill(
                child: Image.asset(
                  "assets/png/magic_coloring_bg.png",
                  fit: BoxFit.cover,
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppSizes.horizontalPadding,
                    vertical: AppSizes.horizontalPadding,
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Image.asset(
                              'assets/png/back_button.png',
                              height: 48,
                              width: 48,
                            ),
                          ),
                          const Spacer(),
                          if (showBookmark) ...[
                            GestureDetector(
                              onTap: () => _onBookmarkPressed(context, state),
                              child: Image.asset(
                                'assets/png/bookmark_button.png',
                                width: 46,
                                height: 46,
                              ),
                            ),
                            const SizedBox(width: 10),
                          ],
                          GestureDetector(
                            onTap: () => context.read<MagicColoringBloc>().add(
                              const ColoringCleared(),
                            ),
                            child: Image.asset(
                              'assets/png/delete_button.png',
                              width: 46,
                              height: 46,
                            ),
                          ),
                          const SizedBox(width: 10),
                          // 👇 screenshot button: tap + pop animation
                          GestureDetector(
                            onTap: () => _onScreenshotPressed(context),
                            child: AnimatedBuilder(
                              animation: _shotController,
                              builder: (context, child) => Transform.scale(
                                scale: _buttonScale.value,
                                child: child,
                              ),
                              child: Image.asset(
                                'assets/png/screenshot_button.png',
                                width: 46,
                                height: 46,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          (isFullyColored || _isEditMode)
                              ? InkWell(
                                  onTap: () => _onTickPressed(context, state),
                                  child: Image.asset(
                                    'assets/png/check_button.png',
                                    width: 46,
                                    height: 46,
                                  ),
                                )
                              : Image.asset(
                                  'assets/png/grey_check_button.png',
                                  width: 46,
                                  height: 46,
                                ),
                        ],
                      ),

                      const SizedBox(height: 30),

                      // ── Drawing canvas (real, region-based) ──
                      Expanded(
                        child: Column(
                          children: [
                            Expanded(
                              child: LayoutBuilder(
                          builder: (context, constraints) {
                            final regionData = context
                                .watch<MagicColoringBloc>()
                                .state
                                .regionData;
                            if (regionData == null) {
                              return Container(
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(24),
                                ),
                                child: const Center(
                                  child: CircularProgressIndicator(),
                                ),
                              );
                            }

                            final imageAspectRatio =
                                regionData.width / regionData.height;

                            return Center(
                              child: AspectRatio(
                                aspectRatio: imageAspectRatio,
                                child: AnimatedBuilder(
                                  animation: _shotController,
                                  builder: (context, child) =>
                                      Transform.scale(
                                        scale: _cardScale.value,
                                        child: child,
                                      ),
                                  child: Container(
                                    width: double.infinity,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(24),
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(24),
                                      child: Stack(
                                        fit: StackFit.expand,
                                        children: [
                                          state.canvasStatus ==
                                                      ColoringCanvasStatus
                                                          .ready ||
                                                  state.canvasStatus ==
                                                      ColoringCanvasStatus
                                                          .saving
                                              ? _buildZoomable(
                                                  const ColoringCanvasWidget(),
                                                )
                                              : state.canvasStatus ==
                                                    ColoringCanvasStatus.error
                                              ? Center(
                                                  child: Text(
                                                    textAlign: TextAlign.center,
                                                    state.canvasErrorMessage ??
                                                        'Error',
                                                  ),
                                                )
                                              : const Center(
                                                  child:
                                                      CircularProgressIndicator(),
                                                ),

                                          // ── flash ──
                                          IgnorePointer(
                                            child: AnimatedBuilder(
                                              animation: _shotController,
                                              builder: (context, _) =>
                                                  Container(
                                                    color: Colors.white
                                                        .withValues(
                                                          alpha: _flashOpacity
                                                              .value,
                                                        ),
                                                  ),
                                            ),
                                          ),

                                          // ── camera icon pop ──
                                          IgnorePointer(
                                            child: Center(
                                              child: AnimatedBuilder(
                                                animation: _shotController,
                                                builder: (context, _) =>
                                                    Opacity(
                                                      opacity:
                                                          _iconOpacity.value,
                                                      child: Transform.scale(
                                                        scale:
                                                            _iconScale.value,
                                                        child: Image.asset(
                                                          'assets/png/screenshot_button.png',
                                                          width: 84,
                                                          height: 84,
                                                        ),
                                                      ),
                                                    ),
                                              ),
                                            ),
                                          ),

                                          // ➕➖✋ zoom buttons (card ke andar, neeche right)
                                          if (state.canvasStatus ==
                                              ColoringCanvasStatus.ready)
                                            _buildZoomControls(),

                                          // ── saved / error pill ──
                                          _buildToastPill(),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        transitionBuilder: (child, animation) =>
                            FadeTransition(opacity: animation, child: child),
                        child: _buildSizeSelectorFor(
                          state.selectedTool,
                          state.brushSize,
                          state.regionData?.width.toDouble() ?? 400,
                        ),
                      ),

                      if (allowedTools.length > 1) const SizedBox(height: 20),

                      if (allowedTools.length > 1)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Center(
                              child: Container(
                                height: 47,
                                width: 46.0 * allowedTools.length,
                                decoration: BoxDecoration(
                                  color: AppColors.textYellow,
                                  borderRadius: BorderRadius.circular(60),
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 4,
                                  ),
                                ),
                                child: LayoutBuilder(
                                  builder: (context, constraints) {
                                    final slotWidth =
                                        constraints.maxWidth /
                                        allowedTools.length;
                                    final selectedIndex = allowedTools.indexOf(
                                      state.selectedTool,
                                    );

                                    return Stack(
                                      clipBehavior: Clip.none,
                                      children: [
                                        AnimatedPositioned(
                                          duration: const Duration(
                                            milliseconds: 400,
                                          ),
                                          curve: Curves.easeInOut,
                                          left: selectedIndex == -1
                                              ? 0
                                              : (slotWidth * selectedIndex) +
                                                    (slotWidth / 2) -
                                                    23,
                                          top: 0,
                                          bottom: 0,
                                          child: Center(
                                            child: Container(
                                              width: 46,
                                              height: 46,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                border: Border.all(
                                                  color:
                                                      _toolBorderColors[state
                                                          .selectedTool]!,
                                                  width: 2,
                                                ),
                                                color:
                                                    _toolColors[state
                                                        .selectedTool],
                                              ),
                                              child: Center(
                                                child: Image.asset(
                                                  _toolIcons[state
                                                      .selectedTool]!,
                                                  height: 20,
                                                  width: 18,
                                                  fit: BoxFit.contain,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                        Row(
                                          children: List.generate(
                                            allowedTools.length,
                                            (index) {
                                              final tool = allowedTools[index];
                                              final bool isSelected =
                                                  tool == state.selectedTool;
                                              return SizedBox(
                                                width: slotWidth,
                                                child: GestureDetector(
                                                  onTap: () {
                                                    context
                                                        .read<
                                                          MagicColoringBloc
                                                        >()
                                                        .add(
                                                          ColoringToolChanged(
                                                            tool,
                                                          ),
                                                        );
                                                    final imgWidth =
                                                        state.regionData?.width
                                                            .toDouble() ??
                                                        400;
                                                    double defaultSize;
                                                    switch (tool) {
                                                      case ColoringToolMode
                                                          .brush:
                                                        defaultSize =
                                                            imgWidth * 0.025;
                                                        break;
                                                      case ColoringToolMode
                                                          .eraser:
                                                        defaultSize =
                                                            imgWidth * 0.035;
                                                        break;
                                                      case ColoringToolMode
                                                          .glitterPen:
                                                        defaultSize =
                                                            imgWidth * 0.028;
                                                        break;
                                                      case ColoringToolMode
                                                          .bucket:
                                                        return;
                                                    }
                                                    context
                                                        .read<
                                                          MagicColoringBloc
                                                        >()
                                                        .add(
                                                          ColoringBrushSizeChanged(
                                                            defaultSize,
                                                          ),
                                                        );
                                                  },
                                                  child: Center(
                                                    child: AnimatedOpacity(
                                                      duration: const Duration(
                                                        milliseconds: 250,
                                                      ),
                                                      opacity: isSelected
                                                          ? 0
                                                          : 1,
                                                      child: Image.asset(
                                                        _toolIcons[tool]!,
                                                        height: 20,
                                                        width: 18,
                                                        fit: BoxFit.contain,
                                                        color: const Color(
                                                          0xff4D4A51,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              );
                                            },
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                                ),
                              ),
                            ),
                            const SizedBox(width: 5),
                            if (showColorPicker)
                              GestureDetector(
                                onTap: () {
                                  context.read<MagicColoringBloc>().add(
                                    const ColoringColorPickerToggled(),
                                  );
                                  if (!state.isColorPickerActive) {
                                    setState(() => _showColorPickerHint = true);
                                    Future.delayed(
                                      const Duration(seconds: 2),
                                      () {
                                        if (mounted) {
                                          setState(
                                            () => _showColorPickerHint = false,
                                          );
                                        }
                                      },
                                    );
                                  }
                                },
                                child: Image.asset(
                                  state.isColorPickerActive
                                      ? 'assets/png/color_picker_enable_button.png'
                                      : 'assets/png/color_picker_disable_button.png',
                                  width: 43,
                                  height: 43,
                                ),
                              ),
                          ],
                        ),

                      SizedBox(height: isSingleToolMode ? 15 : 25),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        child: Row(
                          children: palette.map((p) {
                            final bool isSelected = state.selectedPalette == p;

                            final double circleWidth = isSingleToolMode
                                ? 55.0
                                : 47.73;
                            final double circleHeight = isSingleToolMode
                                ? 57.0
                                : 57.73;

                            return GestureDetector(
                              onTap: () => context
                                  .read<MagicColoringBloc>()
                                  .add(ColoringColorSelected(p)),
                              child: Container(
                                margin: EdgeInsets.symmetric(
                                  horizontal: isSingleToolMode ? 8 : 4,
                                ),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 150),
                                  width: circleWidth,
                                  height: circleHeight,
                                  decoration: BoxDecoration(
                                    color: p.isGlitter ? null : p.color,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white,
                                      width: isSingleToolMode ? 3 : 2,
                                    ),
                                    boxShadow: isSelected
                                        ? [
                                            BoxShadow(
                                              color: p.color.withValues(
                                                alpha: 0.5,
                                              ),
                                              blurRadius: 8,
                                              spreadRadius: 2,
                                            ),
                                          ]
                                        : [],
                                  ),
                                  child: Builder(
                                    builder: (context) {
                                      if (!p.isGlitter ||
                                          state.glitterTexture == null) {
                                        return const SizedBox.shrink();
                                      }
                                      return Center(
                                        child: SizedBox(
                                          width: circleWidth,
                                          height: 43,
                                          child: ClipOval(
                                            child: CustomPaint(
                                              size: Size(
                                                circleWidth,
                                                circleWidth,
                                              ),
                                              painter: _GlitterSwatchPainter(
                                                color: p.color,
                                                glitterTexture:
                                                    state.glitterTexture!,
                                              ),
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (_showColorPickerHint)
                Positioned(
                  right: 10,
                  bottom: 210,
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 200),
                    opacity: _showColorPickerHint ? 1.0 : 0.0,
                    child: Image.asset(
                      'assets/png/coloring_instruction_dialog.png',
                      width: 130,
                    ),
                  ),
                ),

              if (_isBusy(state))
                const Positioned.fill(child: ColoringLoadingOverlay()),
            ],
          ),
          ),
        );
      },
    ),
    ),
    );
  }

  ColoringToolType _mapToConfigTool(ColoringToolMode mode) {
    switch (mode) {
      case ColoringToolMode.brush:
        return ColoringToolType.brush;
      case ColoringToolMode.bucket:
        return ColoringToolType.bucket;
      case ColoringToolMode.glitterPen:
        return ColoringToolType.glitterPen;
      case ColoringToolMode.eraser:
        return ColoringToolType.eraser;
    }
  }

  Widget _buildSizeSelectorFor(
    ColoringToolMode tool,
    double currentSize,
    double imageWidth,
  ) {
    List<double> actualSizes;
    switch (tool) {
      case ColoringToolMode.brush:
        actualSizes = _brushSizeDotsFor(imageWidth);
        break;
      case ColoringToolMode.eraser:
        actualSizes = _eraserSizeDotsFor(imageWidth);
        break;
      case ColoringToolMode.glitterPen:
        actualSizes = _glitterSizeDotsFor(imageWidth);
        break;
      case ColoringToolMode.bucket:
        return const SizedBox(key: ValueKey('size_empty'), height: 0);
    }

    final Color accent = _sizeAccentColors[tool] ?? const Color(0xff7B6CF4);

    const List<double> previewDotSizes = [14, 20, 26];

    return Container(
      key: ValueKey('size_row_$tool'),
      decoration: BoxDecoration(
        color: const Color(0xffD9F4FF),
        borderRadius: BorderRadius.circular(39),
      ),
      width: 140,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(actualSizes.length, (index) {
          final double actualSize = actualSizes[index];
          final double previewSize = previewDotSizes[index];
          final bool isSelected = currentSize == actualSize;

          return GestureDetector(
            onTap: () => context.read<MagicColoringBloc>().add(
              ColoringBrushSizeChanged(actualSize),
            ),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 6),
              width: previewSize,
              height: previewSize,
              decoration: BoxDecoration(
                border: Border.all(
                  color: isSelected ? Colors.white : Colors.transparent,
                  width: 1,
                ),
                shape: BoxShape.circle,
                color: isSelected ? accent : accent.withValues(alpha: 0.4),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _GlitterSwatchPainter extends CustomPainter {
  final Color color;
  final ui.Image glitterTexture;

  _GlitterSwatchPainter({required this.color, required this.glitterTexture});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    canvas.drawRect(rect, Paint()..color = color);

    final shader = ui.ImageShader(
      glitterTexture,
      TileMode.repeated,
      TileMode.repeated,
      Matrix4.identity().storage,
    );
    canvas.drawRect(
      rect,
      Paint()
        ..shader = shader
        ..blendMode = BlendMode.screen,
    );
  }

  @override
  bool shouldRepaint(covariant _GlitterSwatchPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.glitterTexture != glitterTexture;
  }
}
