import 'dart:async';

import 'package:chirp_up_app/core/constants/app_colors.dart';
import 'package:chirp_up_app/core/constants/app_sizes.dart';
import 'package:chirp_up_app/core/widgets/custom_text.dart';
import 'package:chirp_up_app/core/widgets/heading_text.dart';
import 'package:chirp_up_app/features/child/kingdom_workshop/presentation/views/magic_coloring/bloc/magic_coloring_bloc.dart';
import 'package:chirp_up_app/features/child/kingdom_workshop/presentation/views/magic_coloring/bloc/magic_coloring_events.dart';
import 'package:chirp_up_app/features/child/kingdom_workshop/presentation/views/magic_coloring/bloc/magic_coloring_states.dart';
import 'package:chirp_up_app/features/child/kingdom_workshop/presentation/views/magic_coloring/data/magic_coloring_music.dart';
import 'package:chirp_up_app/features/child/kingdom_workshop/presentation/views/magic_coloring/presentation/views/choose_magical_book_view.dart';
import 'package:chirp_up_app/features/child/kingdom_workshop/presentation/views/magic_coloring/presentation/views/choose_sketch_view.dart';
import 'package:chirp_up_app/features/child/kingdom_workshop/presentation/views/magic_coloring/presentation/views/magic_coloring_onboarding_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lottie/lottie.dart';

class MagicColoringEntryView extends StatefulWidget {
  final String childId;
  final String characterId;
  final String childSlug;
  final int gameCategoryId;
  final int gameId;
  final int? yearId;

  const MagicColoringEntryView({
    super.key,
    required this.childId,
    required this.characterId,
    required this.childSlug,
    required this.gameCategoryId,
    required this.gameId,
    this.yearId,
  });

  @override
  State<MagicColoringEntryView> createState() => _MagicColoringEntryViewState();
}

class _MagicColoringEntryViewState extends State<MagicColoringEntryView>
    with SingleTickerProviderStateMixin {
  // 👇 apne asset paths yahan set karo
  static const String _bgAsset = 'assets/png/magic_coloring_onboarding_bg.png';
  static const String _lottieAsset =
      'assets/lotties/magic_coloring_entring.json';

  bool _musicHeld = false;

  late final AnimationController _lottieController;

  bool _lottiePlayedOnce = false;
  bool _dataReady = false;

  static const Duration _minSplashDuration = Duration(seconds: 3);
  bool _minTimeDone = false;
  Timer? _minTimer;

  @override
  void initState() {
    super.initState();

    _lottieController = AnimationController(vsync: this)
      ..addStatusListener((status) {
        if (status != AnimationStatus.completed || !mounted) return;
        if (!_lottiePlayedOnce) setState(() => _lottiePlayedOnce = true);
        if (!_dataReady || !_minTimeDone) _lottieController.forward(from: 0);
      });

    _minTimer = Timer(_minSplashDuration, () {
      if (mounted) setState(() => _minTimeDone = true);
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MagicColoringBloc>().add(
        MagicColoringStarted(
          widget.childId,
          widget.characterId,
          childSlug: widget.childSlug,
          gameCategoryId: widget.gameCategoryId,
          gameId: widget.gameId,
          yearId: widget.yearId,
        ),
      );
    });
  }

  @override
  void dispose() {
    _minTimer?.cancel();
    _lottieController.dispose();
    if (_musicHeld) MagicColoringMusic.instance.release();
    super.dispose();
  }

  // splash ke baad pehli screen se music shuru (sirf ek baar)
  void _holdMusicOnce() {
    if (_musicHeld) return;
    _musicHeld = true;
    MagicColoringMusic.instance.acquire();
  }

  // ── Entry splash: background + lottie + text ──
  Widget _buildSplash() {
    final double width = MediaQuery.of(context).size.width;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(_bgAsset, fit: BoxFit.cover),
          Center(
            child: SizedBox(
              width: width * 0.65,
              child: Lottie.asset(
                _lottieAsset,
                controller: _lottieController,
                fit: BoxFit.contain,
                onLoaded: (composition) {
                  _lottieController
                    ..duration = composition.duration
                    ..forward(from: 0);
                },
                // asset na mile to splash atak na jaye
                errorBuilder: (context, error, stack) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted && !_lottiePlayedOnce) {
                      setState(() => _lottiePlayedOnce = true);
                    }
                  });
                  return const SizedBox.shrink();
                },
              ),
            ),
          ),
          Align(
            alignment: const Alignment(0, 0.62),
            child: HeadingText(
              text: 'Entering\nMagic\nColoring...',
              fontSize: 28,
              color: AppColors.textYellow,
              textAlign: TextAlign.center,
              lineSpacing: 0,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MagicColoringBloc, MagicColoringStates>(
      builder: (context, state) {
        final bool loading = state.isLoading || state.isBooksLoading;
        _dataReady = !loading;

        // lottie poori na ho, 10 sec na hue ho, ya response na aaya ho
        // -> splash hi rahe
        if (!_lottiePlayedOnce || !_minTimeDone || loading) {
          return _buildSplash();
        }

        // splash khatam: music shuru (sirf ek baar)
        if (!state.booksFailed) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _holdMusicOnce();
          });
        }

        if (!state.hasSeenOnboarding) {
          return const MagicColoringOnboardingView();
        }
        if (state.booksFailed) {
          return Scaffold(
            body: Center(
              child: GestureDetector(
                onTap: () => context.read<MagicColoringBloc>().add(
                  const BooksRequested(),
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppSizes.horizontalPadding,
                  ),
                  child: const CustomText(
                    text: 'Could not load books.\nTap to try again.',
                    weight: FontWeight.w700,
                    fontSize: 16,
                    textAlign: TextAlign.center,
                    color: Colors.black,
                  ),
                ),
              ),
            ),
          );
        }

        // 3) books nahi (age 1-2): seedha sketches
        if (state.books.isEmpty) {
          return const ChooseSketchView();
        }

        // 4) books hain: book selection
        return const ChooseMagicalBookView();
      },
    );
  }
}
