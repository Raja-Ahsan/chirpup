import 'dart:math' as math;
import 'dart:typed_data';
import 'package:chirp_up_app/core/constants/app_colors.dart';
import 'package:chirp_up_app/core/constants/app_sizes.dart';
import 'package:chirp_up_app/core/routes/app_routes.dart';
import 'package:chirp_up_app/core/widgets/common_button.dart';
import 'package:chirp_up_app/core/widgets/heading_text.dart';
import 'package:chirp_up_app/features/child/child_dashboard/presentation/views/child_dashboard_view.dart';
import 'package:chirp_up_app/features/child/kingdom_workshop/presentation/views/magic_coloring/bloc/magic_coloring_bloc.dart';
import 'package:chirp_up_app/features/child/mood_selection/data/models/mood_items_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ColoringCompleteView extends StatefulWidget {
  final Uint8List? coloredImageBytes;
  final String sketchImagePath;

  final int stars;
  final int coins;
  final bool isUpdate;

  const ColoringCompleteView({
    super.key,
    this.coloredImageBytes,
    this.sketchImagePath = 'assets/png/castle_sketch_1.png',
    this.stars = 1,
    this.coins = 5,
    this.isUpdate = false,
  });

  @override
  State<ColoringCompleteView> createState() => _ColoringCompleteViewState();
}

class _ColoringCompleteViewState extends State<ColoringCompleteView>
    with SingleTickerProviderStateMixin {
  int _selectedMoodIndex = -1;

  static const int _totalMs = 3400;

  static const double _starStartMs = 0;
  static const double _starStaggerMs = 220;
  static const double _starFlightMs = 900;

  static const double _coinStartMs = 450;
  static const double _coinStaggerMs = 200;
  static const double _coinFlightMs = 900;

  static const double _flyingSize = 30;
  static const double _bumpMs = 220;

  late final AnimationController _rewardController;

  final GlobalKey _stackKey = GlobalKey();
  final GlobalKey _starIconKey = GlobalKey();
  final GlobalKey _coinIconKey = GlobalKey();

  Offset? _starTarget;
  Offset? _coinTarget;

  late final int _starParticles;
  late final int _coinParticles;

  final _moods = [
    MoodItem(
      label: 'Happy',
      imagePath: 'assets/png/happy_mood.png',
      bgColor: Color(0xffEFEAD4),
      selectedBgColor: Color(0xffF9C846),
    ),
    MoodItem(
      label: 'Calm',
      imagePath: 'assets/png/calm_mood.png',
      bgColor: Color(0xffD6E4F0),
      selectedBgColor: Color(0xff73B1F9),
    ),
    MoodItem(
      label: 'Sleepy',
      imagePath: 'assets/png/sleepy_mood.png',
      bgColor: Color(0xffD5E0F0),
      selectedBgColor: Color(0xff496DCD),
    ),
  ];

  @override
  void initState() {
    super.initState();

    _starParticles = (widget.isUpdate || widget.stars <= 0)
        ? 0
        : widget.stars.clamp(3, 8);
    _coinParticles = (widget.isUpdate || widget.coins <= 0)
        ? 0
        : widget.coins.clamp(3, 8);

    _rewardController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: _totalMs),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final star = _centerOf(_starIconKey);
      final coin = _centerOf(_coinIconKey);
      if (star == null || coin == null) return;
      setState(() {
        _starTarget = star;
        _coinTarget = coin;
      });
      _rewardController.forward();
    });
  }

  @override
  void dispose() {
    _rewardController.dispose();
    super.dispose();
  }

  Offset? _centerOf(GlobalKey key) {
    final box = key.currentContext?.findRenderObject() as RenderBox?;
    final stackBox = _stackKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || stackBox == null || !box.hasSize) return null;
    final global = box.localToGlobal(box.size.center(Offset.zero));
    return stackBox.globalToLocal(global);
  }

  double get _elapsedMs => _rewardController.value * _totalMs;

  int _countFor(
    int total,
    int particles,
    double startMs,
    double staggerMs,
    double flightMs,
  ) {
    final elapsed = _elapsedMs;
    int arrived = 0;
    for (int i = 0; i < particles; i++) {
      if (elapsed >= startMs + i * staggerMs + flightMs) arrived++;
    }
    if (arrived >= particles) return total;
    return (total * arrived / particles).floor();
  }

  // arrival par icon ka halka pop
  double _bumpFor(
    int particles,
    double startMs,
    double staggerMs,
    double flightMs,
  ) {
    final elapsed = _elapsedMs;
    double bump = 0;
    for (int i = 0; i < particles; i++) {
      final since = elapsed - (startMs + i * staggerMs + flightMs);
      if (since >= 0 && since < _bumpMs) {
        bump = math.max(bump, math.sin(since / _bumpMs * math.pi) * 0.3);
      }
    }
    return bump;
  }

  Offset _bezier(Offset a, Offset c, Offset b, double t) {
    final u = 1 - t;
    return Offset(
      u * u * a.dx + 2 * u * t * c.dx + t * t * b.dx,
      u * u * a.dy + 2 * u * t * c.dy + t * t * b.dy,
    );
  }

  Widget _flyingParticle({
    required Offset pos,
    required double t,
    required String asset,
    required bool isCoin,
  }) {
    final double fadeIn = t < 0.1 ? t / 0.1 : 1.0;
    final double shrink = t > 0.85 ? 1 - ((t - 0.85) / 0.15) * 0.4 : 1.0;
    final double scale = (0.7 + 0.5 * math.sin(t * math.pi)) * shrink;

    Widget img = Image.asset(asset, width: _flyingSize, height: _flyingSize);

    if (isCoin) {
      // coin ghoomta hua (flip)
      final double sx = math.cos(t * math.pi * 6).abs().clamp(0.25, 1.0);
      img = Transform(
        alignment: Alignment.center,
        transform: Matrix4.diagonal3Values(sx, 1.0, 1.0),
        child: img,
      );
    } else {
      // star spin
      img = Transform.rotate(angle: t * math.pi * 2, child: img);
    }

    return Positioned(
      left: pos.dx - _flyingSize / 2,
      top: pos.dy - _flyingSize / 2,
      child: Opacity(
        opacity: fadeIn,
        child: Transform.scale(scale: scale, child: img),
      ),
    );
  }

  Widget _buildFlyingLayer(double screenWidth) {
    final starTarget = _starTarget;
    final coinTarget = _coinTarget;
    if (starTarget == null || coinTarget == null) {
      return const SizedBox.shrink();
    }

    return AnimatedBuilder(
      animation: _rewardController,
      builder: (context, _) {
        final elapsed = _elapsedMs;
        final List<Widget> children = [];

        // ⭐ stars: left se, upar ko arc banate hue
        for (int i = 0; i < _starParticles; i++) {
          final t =
              ((elapsed - (_starStartMs + i * _starStaggerMs)) / _starFlightMs)
                  .clamp(0.0, 1.0);
          if (t <= 0 || t >= 1) continue;

          final start = Offset(-40, starTarget.dy + 150 + (i % 3) * 55.0);
          final control = Offset(
            (start.dx + starTarget.dx) / 2,
            starTarget.dy - 110,
          );
          final eased = Curves.easeInOutCubic.transform(t);
          children.add(
            _flyingParticle(
              pos: _bezier(start, control, starTarget, eased),
              t: t,
              asset: 'assets/png/star.png',
              isCoin: false,
            ),
          );
        }

        // 🪙 coins: right se, ek hi raste par line se (train jaisa)
        for (int i = 0; i < _coinParticles; i++) {
          final t =
              ((elapsed - (_coinStartMs + i * _coinStaggerMs)) / _coinFlightMs)
                  .clamp(0.0, 1.0);
          if (t <= 0 || t >= 1) continue;

          final start = Offset(screenWidth + 40, coinTarget.dy + 130);
          final control = Offset(
            (start.dx + coinTarget.dx) / 2,
            coinTarget.dy + 20,
          );
          final eased = Curves.easeInOut.transform(t);
          children.add(
            _flyingParticle(
              pos: _bezier(start, control, coinTarget, eased),
              t: t,
              asset: 'assets/png/coin.png',
              isCoin: true,
            ),
          );
        }

        return Stack(clipBehavior: Clip.none, children: children);
      },
    );
  }

  Widget _buildRewardPill() {
    return AnimatedBuilder(
      animation: _rewardController,
      builder: (context, _) {
        final int starCount = _countFor(
          widget.stars,
          _starParticles,
          _starStartMs,
          _starStaggerMs,
          _starFlightMs,
        );
        final int coinCount = _countFor(
          widget.coins,
          _coinParticles,
          _coinStartMs,
          _coinStaggerMs,
          _coinFlightMs,
        );
        final double starBump = _bumpFor(
          _starParticles,
          _starStartMs,
          _starStaggerMs,
          _starFlightMs,
        );
        final double coinBump = _bumpFor(
          _coinParticles,
          _coinStartMs,
          _coinStaggerMs,
          _coinFlightMs,
        );
        final double pillOpacity = (_elapsedMs / 300).clamp(0.0, 1.0);

        return Opacity(
          opacity: pillOpacity,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.10),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Transform.scale(
                  scale: 1 + starBump,
                  child: Image.asset(
                    'assets/png/star.png',
                    key: _starIconKey,
                    height: 18,
                    width: 18,
                  ),
                ),
                const SizedBox(width: 4),
                Column(
                  children: [
                    const SizedBox(height: 5),
                    HeadingText(
                      text: '$starCount',
                      fontSize: 12,
                      color: AppColors.dialogHeadingColor,
                      shadowColor: Colors.transparent,
                    ),
                  ],
                ),
                const SizedBox(width: 20),
                Transform.scale(
                  scale: 1 + coinBump,
                  child: Image.asset(
                    'assets/png/coin.png',
                    key: _coinIconKey,
                    height: 18,
                    width: 18,
                  ),
                ),
                const SizedBox(width: 4),
                Column(
                  children: [
                    const SizedBox(height: 5),
                    HeadingText(
                      text: '$coinCount',
                      fontSize: 12,
                      color: AppColors.dialogHeadingColor,
                      shadowColor: Colors.transparent,
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    // 👇 naya — bytes available ho to Image.memory, warna fallback asset
    final Widget coloredImageWidget = widget.coloredImageBytes != null
        ? Image.memory(widget.coloredImageBytes!, fit: BoxFit.contain)
        : Image.asset(widget.sketchImagePath, fit: BoxFit.contain);

    return Scaffold(
      body: Stack(
        key: _stackKey,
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
                vertical: AppSizes.verticalPadding,
              ),
              child: Column(
                children: [
                  // ── Reward pill (star + coin) — update par hide ──
                  if (!widget.isUpdate) ...[
                    _buildRewardPill(),
                    const SizedBox(height: 30),
                  ],

                  // ── Title ──
                  HeadingText(
                    text: "You Created\nSomething Magical!",
                    fontSize: 28,
                    color: AppColors.textYellow,
                    textAlign: TextAlign.center,
                    lineSpacing: 0,
                  ),

                  const SizedBox(height: 20),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          // ── Notebook / Canvas ──
                          Container(
                            height: MediaQuery.of(context).size.height * 0.25,
                            margin: const EdgeInsets.symmetric(horizontal: 40),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: Stack(
                                children: [
                                  Positioned.fill(
                                    child: Image.asset(
                                      'assets/png/coloring_complete_calendar.png',
                                      fit: BoxFit.fill,
                                    ),
                                  ),
                                  Positioned.fill(
                                    top: 10,
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 50,
                                      ),
                                      child: coloredImageWidget,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          // ── Mood Section ──
                          Container(
                            width: double.infinity,
                            margin: const EdgeInsets.only(top: 20),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 20,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.08),
                                  blurRadius: 10,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                HeadingText(
                                  text:
                                      "How Does Your Heart Feel\nAfter Coloring Today?",
                                  fontSize: 18,
                                  color: AppColors.dialogHeadingColor,
                                  shadowColor: Colors.transparent,
                                  textAlign: TextAlign.center,
                                  lineSpacing: 0,
                                ),
                                const SizedBox(height: 25),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  children: List.generate(_moods.length, (
                                    index,
                                  ) {
                                    final mood = _moods[index];
                                    final bool isSelected =
                                        _selectedMoodIndex == index;

                                    return GestureDetector(
                                      onTap: () => setState(
                                        () => _selectedMoodIndex = index,
                                      ),
                                      child: Column(
                                        children: [
                                          AnimatedContainer(
                                            duration: const Duration(
                                              milliseconds: 200,
                                            ),
                                            width: screenWidth * 0.20,
                                            height: screenWidth * 0.20,
                                            decoration: BoxDecoration(
                                              color: isSelected
                                                  ? mood.selectedBgColor
                                                  : mood.bgColor,
                                              borderRadius:
                                                  BorderRadius.circular(19),
                                            ),
                                            child: Center(
                                              child: Image.asset(
                                                mood.imagePath,
                                                height: screenWidth * 0.13,
                                                fit: BoxFit.contain,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          HeadingText(
                                            text: mood.label.toUpperCase(),
                                            fontSize: 13,
                                            color: AppColors.dialogHeadingColor,
                                            shadowColor: Colors.white,
                                          ),
                                        ],
                                      ),
                                    );
                                  }),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 20),
                  // ── Buttons ──
                  CommonButton(
                    title: 'Color Again',
                    bgColor: AppColors.blueColor,
                    shadowColor: AppColors.textShadowBlue,
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(height: 5),
                  CommonButton(
                    title: 'Return to Kingdom',
                    onPressed: () {
                      final s = context.read<MagicColoringBloc>().state;
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ChildDashboardView(
                            childId: s.childId,
                            childSlug: s.childSlug,
                          ),
                        ),
                        (route) => false, // poori history saaf
                      );
                    },
                  ),
                ],
              ),
            ),
          ),

          // ── Flying stars / coins (sabse upar, touch nahi rokta) ──
          Positioned.fill(
            child: IgnorePointer(child: _buildFlyingLayer(screenWidth)),
          ),
        ],
      ),
    );
  }
}
