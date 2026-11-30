import 'package:chirp_up_app/core/constants/app_colors.dart';
import 'package:chirp_up_app/core/constants/app_sizes.dart';
import 'package:chirp_up_app/core/widgets/custom_text.dart';
import 'package:chirp_up_app/core/widgets/heading_text.dart';
import 'package:chirp_up_app/features/child/kingdom_workshop/presentation/views/magic_coloring/bloc/magic_coloring_bloc.dart';
import 'package:chirp_up_app/features/child/kingdom_workshop/presentation/views/magic_coloring/bloc/magic_coloring_events.dart';
import 'package:chirp_up_app/features/child/kingdom_workshop/presentation/views/magic_coloring/bloc/magic_coloring_states.dart';
import 'package:chirp_up_app/features/child/kingdom_workshop/presentation/views/magic_coloring/data/magic_coloring_music.dart';
import 'package:chirp_up_app/features/child/kingdom_workshop/presentation/views/magic_coloring/presentation/widgets/sketch_card_widget.dart';
import 'package:chirp_up_app/features/child/kingdom_workshop/presentation/views/magic_coloring/presentation/widgets/sketch_shimmer_loading_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ChooseSketchView extends StatefulWidget {
  const ChooseSketchView({super.key});

  @override
  State<ChooseSketchView> createState() => _ChooseSketchViewState();
}

class _ChooseSketchViewState extends State<ChooseSketchView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MagicColoringBloc>().add(const SketchesRequested());
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return MagicColoringMusicScope(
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
                  vertical: AppSizes.verticalPadding,
                  horizontal: AppSizes.horizontalPadding,
                ),
                child: Column(
                  children: [
                    Stack(
                      alignment: Alignment.topCenter,
                      children: [
                        Align(
                          alignment: Alignment.topLeft,
                          child: GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Image.asset(
                              'assets/png/back_button.png',
                              height: 48,
                              width: 48,
                            ),
                          ),
                        ),
                        Column(
                          children: [
                            const SizedBox(height: 25),
                            HeadingText(
                              text: "Choose a\nMagical\nDrawing",
                              fontSize: 26,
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
                      child: BlocBuilder<MagicColoringBloc, MagicColoringStates>(
                        builder: (context, state) {
                          if (state.isSketchesLoading) {
                            return _buildSkeleton(screenWidth);
                          }
                          if (state.sketchesFailed) {
                            return _buildMessage(
                              'Could not load drawings.\nTap to try again.',
                              onTap: () => context.read<MagicColoringBloc>().add(
                                const SketchesRequested(),
                              ),
                            );
                          }
      
                          final categories = state.sketchCategories;
                          final double gridTop = screenWidth * 0.14 + 2;
                          final currentSketches =
                              state.sketchesForSelectedCategory;
      
                          // API chali par kuch nahi mila
                          if (state.sketches.isEmpty) {
                            return _buildMessage('No drawings available yet.');
                          }
      
                          return Stack(
                            clipBehavior: Clip.none,
                            children: [
                              // ── White container ──
                              Positioned(
                                top: 40,
                                left: 0,
                                right: 0,
                                bottom: 0,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: const Color(0xffF8FDFF),
                                    borderRadius: BorderRadius.circular(24),
                                  ),
                                  height: 453,
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(24),
                                    child: Padding(
                                      padding: EdgeInsets.only(top: gridTop),
                                      child: GridView.builder(
                                        padding: const EdgeInsets.only(
                                          left: 15,
                                          right: 15,
                                          bottom: 15,
                                        ),
                                        gridDelegate:
                                            const SliverGridDelegateWithFixedCrossAxisCount(
                                              crossAxisCount: 2,
                                              crossAxisSpacing: 12,
                                              mainAxisSpacing: 12,
                                              childAspectRatio: 0.9,
                                            ),
                                        itemCount: currentSketches.length,
                                        itemBuilder: (context, index) {
                                          final sketch = currentSketches[index];
                                          return SketchCard(sketch: sketch);
                                        },
                                      ),
                                    ),
                                  ),
                                ),
                              ),
      
                              // ── Category tabs (icon API se) ──
                              Positioned(
                                top: 0,
                                left: 20,
                                child: Row(
                                  children: List.generate(categories.length, (
                                    index,
                                  ) {
                                    final category = categories[index];
                                    final bool isSelected =
                                        state.selectedCategoryId == category.id;
      
                                    return GestureDetector(
                                      onTap: () =>
                                          context.read<MagicColoringBloc>().add(
                                            SketchCategorySelected(category.id),
                                          ),
                                      child: AnimatedContainer(
                                        duration: const Duration(
                                          milliseconds: 200,
                                        ),
                                        margin: const EdgeInsets.only(right: 5),
                                        padding: const EdgeInsets.all(14),
                                        decoration: BoxDecoration(
                                          color: isSelected
                                              ? const Color(0xff97C335)
                                              : const Color(0xffECF3F6),
                                          borderRadius: BorderRadius.circular(24),
                                        ),
                                        child: Image.network(
                                          isSelected
                                              ? category.activeIconPath
                                              : category.iconPath,
                                          height: screenWidth * 0.14,
                                          width: screenWidth * 0.14,
                                          fit: BoxFit.contain,
                                          cacheWidth: 300,
                                          loadingBuilder:
                                              (context, child, progress) {
                                                if (progress == null) {
                                                  return child;
                                                }
                                                return SizedBox(
                                                  height: screenWidth * 0.14,
                                                  width: screenWidth * 0.14,
                                                  child: const Center(
                                                    child: SizedBox(
                                                      width: 18,
                                                      height: 18,
                                                      child:
                                                          CircularProgressIndicator(
                                                            strokeWidth: 2,
                                                          ),
                                                    ),
                                                  ),
                                                );
                                              },
                                          errorBuilder: (_, __, ___) => SizedBox(
                                            height: screenWidth * 0.14,
                                            width: screenWidth * 0.14,
                                            child: const Icon(
                                              Icons.broken_image_outlined,
                                              color: Colors.grey,
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  }),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // White card ke andar message (retry / khaali)
  Widget _buildMessage(String text, {VoidCallback? onTap}) {
    return Padding(
      padding: const EdgeInsets.only(top: 40),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: const Color(0xffF8FDFF),
            borderRadius: BorderRadius.circular(24),
          ),
          alignment: Alignment.center,
          child: CustomText(
            text: text,
            fontSize: 16,
            weight: FontWeight.w700,
            color: Colors.black,
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }

  Widget _buildSkeleton(double screenWidth) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          top: 40,
          left: 0,
          right: 0,
          bottom: 0,
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xffF8FDFF),
              borderRadius: BorderRadius.circular(24),
            ),
            height: 453,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: GridView.builder(
                padding: const EdgeInsets.only(
                  left: 15,
                  right: 15,
                  bottom: 15,
                  top: 70,
                ),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.9,
                ),
                itemCount: 4,
                itemBuilder: (context, index) {
                  return SketchShimmerLoading(
                    width: double.infinity,
                    height: double.infinity,
                    borderRadius: BorderRadius.circular(24),
                  );
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}
