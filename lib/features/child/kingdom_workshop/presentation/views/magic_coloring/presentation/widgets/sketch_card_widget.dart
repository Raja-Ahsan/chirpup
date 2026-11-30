import 'package:chirp_up_app/core/constants/app_colors.dart';
import 'package:chirp_up_app/features/child/kingdom_workshop/presentation/views/magic_coloring/data/models/sketch_template_model.dart';
import 'package:chirp_up_app/features/child/kingdom_workshop/presentation/views/magic_coloring/presentation/views/sketch_coloring_view.dart';
import 'package:flutter/material.dart';

class SketchCard extends StatelessWidget {
  final SketchTemplateModel sketch;

  const SketchCard({super.key, required this.sketch});

  @override
  Widget build(BuildContext context) {
    // sketch_complete_image_url ho to wo, warna image_url
    final bool isCompleted = sketch.hasCompletedImage;
    final String imageUrl = isCompleted
        ? sketch.completedImageUrl!
        : sketch.thumbnailUrl;

    return InkWell(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => SketchColoringView(sketch: sketch),
        ),
      ),
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              color: const Color(0xffECF3F6),
              borderRadius: BorderRadius.circular(24),
            ),
            // coloured (complete) image poore card par, baaki sketch padding ke sath
            clipBehavior: Clip.antiAlias,
            padding: isCompleted
                ? EdgeInsets.zero
                : const EdgeInsets.symmetric(horizontal: 15, vertical: 25),
            child: SizedBox.expand(
              child: Image.network(
                imageUrl,
                fit: isCompleted ? BoxFit.cover : BoxFit.contain,
                cacheWidth: 500, // 1200px image grid mein poori decode na ho
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;
                  return const Center(
                    child: SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  );
                },
                errorBuilder: (_, __, ___) => const Center(
                  child: Icon(Icons.broken_image_outlined, color: Colors.grey),
                ),
              ),
            ),
          ),

          if (sketch.isLocked)
            Positioned(
              top: 10,
              right: 10,
              child: Container(
                width: 27,
                height: 27,
                decoration: BoxDecoration(
                  color: AppColors.textYellow,
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: Icon(Icons.lock, color: Colors.white, size: 14),
                ),
              ),
            ),
        ],
      ),
    );
  }
}