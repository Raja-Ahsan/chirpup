import 'package:chirp_up_app/core/constants/app_colors.dart';
import 'package:chirp_up_app/core/constants/app_sizes.dart';
import 'package:chirp_up_app/core/routes/app_routes.dart';
import 'package:chirp_up_app/core/widgets/custom_text.dart';
import 'package:chirp_up_app/core/widgets/heading_text.dart';
import 'package:chirp_up_app/features/child/kingdom_workshop/presentation/views/magic_coloring/bloc/magic_coloring_bloc.dart';
import 'package:chirp_up_app/features/child/kingdom_workshop/presentation/views/magic_coloring/bloc/magic_coloring_events.dart';
import 'package:chirp_up_app/features/child/kingdom_workshop/presentation/views/magic_coloring/bloc/magic_coloring_states.dart';
import 'package:chirp_up_app/features/child/kingdom_workshop/presentation/views/magic_coloring/data/config/coloring_capability_config.dart';
import 'package:chirp_up_app/features/child/kingdom_workshop/presentation/views/magic_coloring/data/models/book_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shimmer/shimmer.dart';

class _BookUi {
  final String title;
  final String route;
  const _BookUi({required this.title, required this.route});
}

class ChooseMagicalBookView extends StatefulWidget {
  const ChooseMagicalBookView({super.key});

  @override
  State<ChooseMagicalBookView> createState() => _ChooseMagicalBookViewState();
}

class _ChooseMagicalBookViewState extends State<ChooseMagicalBookView>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  late final PageController _pageController;
  int _currentPage = 0;
  bool _skippedToSketches = false;

  static const Map<String, _BookUi> _uiBySlug = {
    'magical-colouring-book': _BookUi(
      title: 'Create\nNew Magic',
      route: AppRoutes.chooseSketch,
    ),
    'my-drawing-book': _BookUi(
      title: 'My Magical\nMemories',
      route: AppRoutes.myDrawingBook,
    ),
    'character-studio-book': _BookUi(
      title: 'Colour Your\nCharacters',
      route: AppRoutes.characterStudioBook,
    ),
  };

  static const List<String> _slugOrder = [
    'magical-colouring-book',
    'my-drawing-book',
    'character-studio-book',
  ];

  _BookUi _uiFor(BookModel book) {
    return _uiBySlug[book.slug] ??
        _BookUi(title: book.name, route: AppRoutes.chooseSketch);
  }

  List<BookModel> _sorted(List<BookModel> books) {
    int rank(BookModel b) {
      final i = _slugOrder.indexOf(b.slug);
      return i == -1 ? _slugOrder.length : i;
    }

    final list = [...books];
    list.sort((a, b) => rank(a).compareTo(rank(b)));
    return list;
  }

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeIn));

    _pageController = PageController(
      viewportFraction: 0.52,
      initialPage: _currentPage,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _openBook(BookModel book) async {
    if (_controller.isAnimating || _controller.isCompleted) return;
    context.read<MagicColoringBloc>().add(BookSelected(book.id));
  await _controller.forward();
    await Future.delayed(const Duration(milliseconds: 100));
    if (mounted) {
      Navigator.pushReplacementNamed(context, _uiFor(book).route);
    }
  }

  Future<void> _onBookTap(List<BookModel> books, int index) async {
    if (index != _currentPage) {
      _pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOut,
      );
      return;
    }
    await _openBook(books[index]);
  }

  // Books nahi hain (jaise age 1-2) -> direct sketches
  void _skipToSketches() {
    if (_skippedToSketches || !mounted) return;
    _skippedToSketches = true;
    Navigator.pushReplacementNamed(context, AppRoutes.chooseSketch);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<MagicColoringBloc, MagicColoringStates>(
      listenWhen: (p, c) =>
          !c.isBooksLoading && !c.booksFailed && c.books.isEmpty,
      listener: (context, state) => _skipToSketches(),
      builder: (context, state) {
        final bool isYoungestAgeGroup =
            state.ageGroup == AgeGroup.age1to2 ||
            state.ageGroup == AgeGroup.age3to4;

        final List<BookModel> books = _sorted(state.books);

        Widget content;
        if (state.booksFailed && !state.isBooksLoading) {
          content = _buildRetry();
        } else if (state.isBooksLoading || books.isEmpty) {
          // books.isEmpty (bina fail) = direct sketches pe ja rahe hain
          content = isYoungestAgeGroup
              ? _buildSingleSkeleton()
              : _buildCarouselSkeleton();
        } else if (books.length == 1) {
          content = _buildSingleBookUI(books.first);
        } else {
          content = _buildCarouselUI(books);
        }

        return Scaffold(
          body: Stack(
            children: [
              Positioned.fill(
                child: Image.asset(
                  "assets/png/magic_coloring_onboarding_bg.png",
                  fit: BoxFit.cover,
                ),
              ),

              SizedBox(
                width: double.infinity,
                child: SafeArea(child: content),
              ),

              Positioned.fill(
                child: IgnorePointer(
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: Container(color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ═══════════════════════════════════════════════
  // ── Network image (loading/error ke sath) ──
  // ═══════════════════════════════════════════════
  Widget _bookImage(String url, {required double height}) {
    return Image.network(
      url,
      fit: BoxFit.fill,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return _SkeletonBlock(height: height, radius: 24);
      },
      errorBuilder: (_, __, ___) => const Center(
        child: Icon(Icons.broken_image_outlined, color: Colors.white, size: 48),
      ),
    );
  }

  // ═══════════════════════════════════════════════
  // ── 1 book: Single book UI ──
  // ═══════════════════════════════════════════════
  Widget _buildSingleBookUI(BookModel book) {
    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: AppSizes.verticalPadding,
        horizontal: AppSizes.horizontalPadding,
      ),
      child: Column(
        children: [
          HeadingText(
            text: "The Magical\nBook Awaits",
            fontSize: 28,
            color: AppColors.textYellow,
            textAlign: TextAlign.center,
            lineSpacing: 0,
          ),
          const SizedBox(height: 20),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: GestureDetector(
                    onTap: () => _openBook(book),
                    child: _bookImage(book.imageUrl, height: 300),
                  ),
                ),
                const SizedBox(height: 20),
                HeadingText(
                  text: 'Every Page Holds a\nmagical secret for you\nto discover', // 👈 API se
                  fontSize: 18,
                  shadowColor: Colors.transparent,
                  textAlign: TextAlign.center,
                  lineSpacing: 0,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════
  // ── 2+ books: Carousel UI ──
  // ═══════════════════════════════════════════════
  Widget _buildCarouselUI(List<BookModel> books) {
    final int safeCurrentPage = _currentPage.clamp(0, books.length - 1);
    final currentBook = books[safeCurrentPage];

    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppSizes.verticalPadding),
      child: Column(
        children: [
          HeadingText(
            text: "Choose Your\nMagical Book",
            fontSize: 28,
            color: AppColors.textYellow,
            textAlign: TextAlign.center,
            lineSpacing: 0,
          ),

          const SizedBox(height: 30),

          Expanded(
            child: PageView.builder(
              controller: _pageController,
              itemCount: books.length,
              onPageChanged: (index) {
                setState(() => _currentPage = index);
              },
              itemBuilder: (context, index) {
                return Center(
                  child: AnimatedBuilder(
                    animation: _pageController,
                    builder: (context, child) {
                      final double page = _pageController.hasClients
                          ? (_pageController.page ??
                                _pageController.initialPage.toDouble())
                          : _pageController.initialPage.toDouble();

                      final double distance = (page - index).abs();

                      double scale = (1 - (distance * 0.35)).clamp(0.58, 1.0);

                      if (index == 0) {
                        scale *= 1.08;
                      }

                      final double opacity = (1 - (distance * 0.60)).clamp(
                        0.30,
                        1.0,
                      );

                      return Opacity(
                        opacity: opacity,
                        child: Transform.scale(
                          scale: scale.clamp(0.58, 1.08),
                          child: child,
                        ),
                      );
                    },
                    child: GestureDetector(
                      onTap: () => _onBookTap(books, index),
                      child: SizedBox(
                        height: index == 0 ? 320 : 300,
                        child: _bookImage(
                          books[index].imageUrl,
                          height: index == 0 ? 320 : 300,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 20),

          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            transitionBuilder: (child, animation) =>
                FadeTransition(opacity: animation, child: child),
            child: Column(
              key: ValueKey(safeCurrentPage),
              children: [
                HeadingText(
                  text: _uiFor(currentBook).title, // 👈 local yellow title
                  fontSize: 28,
                  textAlign: TextAlign.center,
                  lineSpacing: 0,
                  color: AppColors.textYellow,
                ),
                const SizedBox(height: 2),
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppSizes.horizontalPadding,
                  ),
                  child: CustomText(
                    text: currentBook.description, // 👈 API se
                    weight: FontWeight.w700,
                    fontSize: 16,
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════
  // ── Skeletons (heading real, books/text shimmer) ──
  // ═══════════════════════════════════════════════
  Widget _buildSingleSkeleton() {
    final double w = MediaQuery.of(context).size.width;
    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: AppSizes.verticalPadding,
        horizontal: AppSizes.horizontalPadding,
      ),
      child: Column(
        children: [
          HeadingText(
            text: "The Magical\nBook Awaits",
            fontSize: 28,
            color: AppColors.textYellow,
            textAlign: TextAlign.center,
            lineSpacing: 0,
          ),
          const SizedBox(height: 20),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _SkeletonBlock(width: w * 0.62, height: 340, radius: 24),
                const SizedBox(height: 30),
                const _SkeletonBlock(width: 240, height: 18, radius: 9),
                const SizedBox(height: 10),
                const _SkeletonBlock(width: 180, height: 18, radius: 9),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCarouselSkeleton() {
    final double w = MediaQuery.of(context).size.width;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppSizes.verticalPadding),
      child: Column(
        children: [
          HeadingText(
            text: "Choose Your\nMagical Book",
            fontSize: 28,
            color: AppColors.textYellow,
            textAlign: TextAlign.center,
            lineSpacing: 0,
          ),
          const SizedBox(height: 30),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _SkeletonBlock(width: w * 0.18, height: 175, radius: 18),
                const SizedBox(width: 14),
                _SkeletonBlock(width: w * 0.46, height: 320, radius: 24),
                const SizedBox(width: 14),
                _SkeletonBlock(width: w * 0.18, height: 175, radius: 18),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const _SkeletonBlock(width: 200, height: 26, radius: 10),
          const SizedBox(height: 10),
          const _SkeletonBlock(width: 160, height: 26, radius: 10),
          const SizedBox(height: 12),
          const _SkeletonBlock(width: 250, height: 16, radius: 8),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // ── API fail hui: tap to retry ──
  Widget _buildRetry() {
    return Center(
      child: GestureDetector(
        onTap: () =>
            context.read<MagicColoringBloc>().add(const BooksRequested()),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSizes.horizontalPadding),
          child: CustomText(
            text: 'Could not load books.\nTap to try again.',
            weight: FontWeight.w700,
            fontSize: 16,
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}

class _SkeletonBlock extends StatelessWidget {
  final double? width;
  final double height;
  final double radius;
  const _SkeletonBlock({this.width, required this.height, this.radius = 12});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.white.withValues(alpha: 0.12),
      highlightColor: Colors.white.withValues(alpha: 0.32),
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
    );
  }
}