import 'package:chirp_up_app/core/constants/app_colors.dart';
import 'package:chirp_up_app/core/constants/app_sizes.dart';
import 'package:chirp_up_app/core/widgets/custom_text.dart';
import 'package:chirp_up_app/core/widgets/heading_text.dart';
import 'package:chirp_up_app/features/child/kingdom_workshop/presentation/views/magic_coloring/bloc/magic_coloring_bloc.dart';
import 'package:chirp_up_app/features/child/kingdom_workshop/presentation/views/magic_coloring/bloc/magic_coloring_events.dart';
import 'package:chirp_up_app/features/child/kingdom_workshop/presentation/views/magic_coloring/bloc/magic_coloring_states.dart';
import 'package:chirp_up_app/features/child/kingdom_workshop/presentation/views/magic_coloring/data/magic_coloring_music.dart';
import 'package:chirp_up_app/features/child/kingdom_workshop/presentation/views/magic_coloring/presentation/views/sketch_coloring_view.dart';
import 'package:chirp_up_app/features/child/kingdom_workshop/presentation/views/magic_coloring/presentation/widgets/sketch_shimmer_loading_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CharacterStudioBookView extends StatefulWidget {
  const CharacterStudioBookView({super.key});

  @override
  State<CharacterStudioBookView> createState() =>
      _CharacterStudioBookViewState();
}

class _CharacterStudioBookViewState extends State<CharacterStudioBookView> {
  bool _loaded = false;
  static const double _cardAspectRatio = 0.8;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<MagicColoringBloc>().add(const SketchesRequested());
    });
  }

  void _retry() {
    setState(() => _loaded = false);
    context.read<MagicColoringBloc>().add(const SketchesRequested());
  }

  @override
  Widget build(BuildContext context) {
    return MagicColoringMusicScope(
      child: Scaffold(
        body: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(
                "assets/png/my_drawing_book_bg.png",
                fit: BoxFit.cover,
              ),
            ),
      
            SafeArea(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  vertical: AppSizes.verticalPadding,
                  horizontal: AppSizes.horizontalPadding,
                ),
                child: Column(
                  children: [
                    Stack(
                      alignment: Alignment.topCenter,
                      children: [
                        // Back button
                        Align(
                          alignment: Alignment.topLeft,
                          child: GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Image.asset(
                              'assets/png/purple_back_button.png',
                              height: 48,
                              width: 48,
                            ),
                          ),
                        ),
                        // Title
                        Column(
                          children: [
                            const SizedBox(height: 25),
                            HeadingText(
                              text: "Choose\nCharacter\nto Color",
                              fontSize: 28,
                              color: AppColors.textYellow,
                              textAlign: TextAlign.center,
                              lineSpacing: 0,
                            ),
                          ],
                        ),
                      ],
                    ),
      
                    const SizedBox(height: 25),
      
                    Expanded(
                      child: BlocConsumer<MagicColoringBloc, MagicColoringStates>(
                        listenWhen: (p, c) =>
                            p.isSketchesLoading && !c.isSketchesLoading,
                        listener: (context, state) {
                          if (!_loaded) setState(() => _loaded = true);
                        },
                        builder: (context, state) {
                          if (state.sketchesFailed && !state.isSketchesLoading) {
                            return _buildRetry();
                          }
      
                          if (state.isSketchesLoading || !_loaded) {
                            return _buildSkeletonGrid();
                          }
      
                          // API ke is book ke saare sketches (category tabs nahi
                          // dikhane, sirf sketches)
                          final characters = state.sketches;
      
                          if (characters.isEmpty) {
                            return const Center(
                              child: CustomText(
                                text: 'No characters available yet.',
                                color: Colors.black,
                                weight: FontWeight.w400,
                              ),
                            );
                          }
      
                          return GridView.builder(
                            physics: const BouncingScrollPhysics(),
                            itemCount: characters.length,
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  crossAxisSpacing: 10,
                                  mainAxisSpacing: 10,
                                  childAspectRatio: _cardAspectRatio,
                                ),
                            itemBuilder: (context, index) {
                              final character = characters[index];
                              final bool isCompleted = character.hasCompletedImage;
                              final String imageUrl = isCompleted
                                  ? character.completedImageUrl!
                                  : character.thumbnailUrl;
                              return GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          SketchColoringView(sketch: character),
                                    ),
                                  );
                                },
                                child: Container(
                                  clipBehavior: Clip.antiAlias,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(24),
                                  ),
                                  // Completed image: poore container pe (edges
                                  // tak). Warna sketch thora padding ke saath.
                                  padding: isCompleted
                                      ? EdgeInsets.zero
                                      : const EdgeInsets.symmetric(
                                          horizontal: 15,
                                          vertical: 25,
                                        ),
                                  child: SizedBox.expand(
                                    child: _thumbnail(
                                      imageUrl,
                                      isCompleted ? BoxFit.cover : BoxFit.contain,
                                    ),
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _thumbnail(String path, BoxFit fit) {
    if (path.startsWith('http')) {
      return Image.network(
        path,
        fit: fit,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return const Center(
            child: SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(strokeWidth: 3),
            ),
          );
        },
        errorBuilder: (_, __, ___) => const Center(
          child: Icon(
            Icons.broken_image_outlined,
            color: Color(0xff6B617A),
            size: 40,
          ),
        ),
      );
    }
    return Image.asset(path, fit: fit);
  }

  // API fail hui: tap to retry
  Widget _buildRetry() {
    return Center(
      child: GestureDetector(
        onTap: _retry,
        child: const CustomText(
          text: 'Could not load characters.\nTap to try again.',
          color: Colors.black,
          weight: FontWeight.w700,
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _buildSkeletonGrid() {
    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 4,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: _cardAspectRatio,
      ),
      itemBuilder: (context, index) {
        return SketchShimmerLoading(
          width: double.infinity,
          height: double.infinity,
          borderRadius: BorderRadius.circular(24),
          baseColor: const Color(0xFFD9E3FF),
          highlightColor: const Color(0xFFF4F8FF),
          decorationColor: const Color(0xFFE7F0FF),
        );
      },
    );
  }
}
