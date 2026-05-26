import 'dart:math';
import 'package:flutter/material.dart';

/// Procedural noise overlay. Cached via RepaintBoundary so paint runs once.
/// Reduced density (400 dots) — emulator-friendly.
class VeltGrain extends StatelessWidget {
  final double opacity;
  final int seed;
  const VeltGrain({super.key, this.opacity = 0.12, this.seed = 1});

  @override
  Widget build(BuildContext ctx) {
    final dark = Theme.of(ctx).brightness == Brightness.dark;
    return ExcludeSemantics(
      child: IgnorePointer(
        child: RepaintBoundary(
          child: CustomPaint(
            painter: _GrainPainter(opacity, seed, dark),
            size: Size.infinite,
          ),
        ),
      ),
    );
  }
}

class _GrainPainter extends CustomPainter {
  final double opacity;
  final int seed;
  final bool dark;
  _GrainPainter(this.opacity, this.seed, this.dark);

  @override
  void paint(Canvas canvas, Size s) {
    final rng = Random(seed);
    final paint = Paint()
      ..blendMode = dark ? BlendMode.overlay : BlendMode.multiply;
    // 400 dots (down from 1600) — same perceived noise after blend, ~4x cheaper
    for (int i = 0; i < 400; i++) {
      final x = rng.nextDouble() * s.width;
      final y = rng.nextDouble() * s.height;
      final a = rng.nextDouble() * opacity;
      paint.color = (dark ? Colors.white : Colors.black).withValues(alpha: a);
      canvas.drawCircle(Offset(x, y), 0.9, paint);
    }
  }

  @override
  bool shouldRepaint(_GrainPainter old) =>
      old.opacity != opacity || old.seed != seed || old.dark != dark;
}
