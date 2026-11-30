import 'package:flutter/material.dart';

class ColoringLoadingOverlay extends StatelessWidget {
  const ColoringLoadingOverlay({super.key});

  static const String gifPath = 'assets/gifs/loading.gif';

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 200),
      builder: (context, value, child) =>
          Opacity(opacity: value, child: child),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {}, // peeche ke touches band
        child: Container(
          color: Colors.black.withValues(alpha: 0.6),
          child: Center(
            child: Image.asset(
              gifPath,
              width: 140,
              height: 140,
              errorBuilder: (_, __, ___) =>
                  const CircularProgressIndicator(color: Colors.white),
            ),
          ),
        ),
      ),
    );
  }
}