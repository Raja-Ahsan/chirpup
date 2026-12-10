import 'package:flutter/material.dart';
import 'package:photo_view/photo_view.dart';

// ── Garden object model ────────────────────────────────────────────
class GardenItem {
  final String id;
  final double mapX; // position on the original image (in pixels)
  final double mapY;
  int growthStage; // 0 = seed, 1 = sprout, 2 = bloom, 3 = full

  GardenItem({
    required this.id,
    required this.mapX,
    required this.mapY,
    this.growthStage = 0,
  });

  String get emoji {
    switch (growthStage) {
      case 0:
        return '🌱';
      case 1:
        return '🌿';
      case 2:
        return '🌸';
      case 3:
        return '🌺';
      default:
        return '🌺';
    }
  }

  String get label {
    switch (growthStage) {
      case 0:
        return 'Seed';
      case 1:
        return 'Sprout';
      case 2:
        return 'Blooming';
      case 3:
        return 'Full Bloom';
      default:
        return 'Full Bloom';
    }
  }

  bool get isMaxGrowth => growthStage >= 3;
}

// ── Main screen ────────────────────────────────────────────────────
class GardenMapScreen extends StatefulWidget {
  const GardenMapScreen({super.key});

  @override
  State<GardenMapScreen> createState() => _GardenMapScreenState();
}

class _GardenMapScreenState extends State<GardenMapScreen> {
  // Original image size — change to your actual image dimensions
  static const double _mapW = 1600.0;
  static const double _mapH = 1600.0;

  // Garden items placed on the map
  final List<GardenItem> _items = [
    // Left flower bed
    GardenItem(id: 'f1', mapX: 320, mapY: 1050),

    // Bottom center
    GardenItem(id: 'f2', mapX: 700, mapY: 1200),

    // Near pathway
    GardenItem(id: 'f3', mapX: 540, mapY: 760),

    // Right garden patch
    GardenItem(id: 'f4', mapX: 1180, mapY: 880),

    // Top decorative area
    GardenItem(id: 'f5', mapX: 920, mapY: 420),
  ];

  final TransformationController _controller = TransformationController();

  @override
  void initState() {
    super.initState();

    _controller.value = Matrix4.identity()..scale(0.6);
  }

  void _onItemTap(GardenItem item) {
    if (item.isMaxGrowth) {
      _showMaxDialog(item);
      return;
    }
    setState(() => item.growthStage++);
    _showGrowthSnack(item);
  }

  void _showGrowthSnack(GardenItem item) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${item.emoji} ${item.label}!'),
        duration: const Duration(seconds: 1),
        backgroundColor: const Color(0xFF388E3C),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _showMaxDialog(GardenItem item) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(item.emoji, style: const TextStyle(fontSize: 48)),
            const SizedBox(height: 8),
            const Text(
              'Full Bloom! 🎉',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1B5E20),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'This flower has reached maximum growth.',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4CAF50),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Close'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // ── Scrollable + zoomable map ────────────────────────────
          InteractiveViewer(
            transformationController: _controller,
            minScale: 0.1,
            maxScale: 0.7,
            boundaryMargin: EdgeInsets.zero,
            clipBehavior: Clip.hardEdge,
            constrained: false,

            child: SizedBox(
              width: _mapW,
              height: _mapH,
              child: Stack(
                children: [
                  // Background image
                  Positioned.fill(
                    child: Image.asset(
                      'assets/png/gratitude_garden_bg.png',
                      fit: BoxFit.cover,
                    ),
                  ),

                  // Flowers
                  ..._items.map((item) {
                    return Positioned(
                      left: item.mapX - 24,
                      top: item.mapY - 24,
                      child: GestureDetector(
                        onTap: () => _onItemTap(item),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 400),
                          switchInCurve: Curves.elasticOut,
                          transitionBuilder: (child, anim) {
                            return ScaleTransition(scale: anim, child: child);
                          },
                          child: Container(
                            key: ValueKey('${item.id}_${item.growthStage}'),
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(.9),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: item.isMaxGrowth
                                    ? const Color(0xFFFF8F00)
                                    : const Color(0xFFA5D6A7),
                                width: 2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(.15),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Center(
                              child: Text(
                                item.emoji,
                                style: const TextStyle(fontSize: 24),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),

                  // Growth dots
                  ..._items.map((item) {
                    return Positioned(
                      left: item.mapX - 12,
                      top: item.mapY + 30,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: List.generate(
                          4,
                          (i) => Container(
                            margin: const EdgeInsets.symmetric(horizontal: 2),
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: i <= item.growthStage
                                  ? const Color(0xFF4CAF50)
                                  : Colors.white.withOpacity(.5),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),

          // ── Top HUD ─────────────────────────────────────────────
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _badge(
                    const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('🌿', style: TextStyle(fontSize: 14)),
                        SizedBox(width: 6),
                        Text(
                          'Gratitude Garden',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1B5E20),
                          ),
                        ),
                      ],
                    ),
                  ),
                  _badge(
                    const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('❤️', style: TextStyle(fontSize: 14)),
                        SizedBox(width: 4),
                        Text(
                          '24',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1B5E20),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Hint ────────────────────────────────────────────────
          Positioned(
            bottom: 16,
            left: 0,
            right: 0,
            child: Center(
              child: _badge(
                const Text(
                  '🌱 Tap flowers to grow them',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF1B5E20),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _badge(Widget child) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
    decoration: BoxDecoration(
      color: Colors.white.withOpacity(0.88),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: const Color(0xFFA5D6A7), width: 0.5),
    ),
    child: child,
  );
}
