import 'package:flutter/material.dart';
import '../../theme/velt_tokens.dart';

/// Radial gold bloom — hero glow on most screens. Place inside a Stack.
/// On warm paper theme uses ~3x the opacity since light backgrounds need
/// more saturation for the same perceived warmth.
class VeltAura extends StatelessWidget {
  final double x, y, size;
  final double? opacity;
  const VeltAura({
    super.key,
    this.x = 0.5,
    this.y = 0.3,
    this.size = 600,
    this.opacity,
  });

  @override
  Widget build(BuildContext ctx) {
    final c = VeltColors.of(ctx);
    final dark = Theme.of(ctx).brightness == Brightness.dark;
    final op = opacity ?? (dark ? 0.18 : 0.42);
    return ExcludeSemantics(
      child: IgnorePointer(
        child: CustomPaint(
          painter: _AuraPainter(c.gold.withValues(alpha: op), x, y, size),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class _AuraPainter extends CustomPainter {
  final Color color;
  final double x, y, size;
  _AuraPainter(this.color, this.x, this.y, this.size);

  @override
  void paint(Canvas canvas, Size s) {
    final cx = s.width * x;
    final cy = s.height * y;
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [color, color.withValues(alpha: 0)],
        stops: const [0, 0.75],
      ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: size));
    canvas.drawRect(Offset.zero & s, paint);
  }

  @override
  bool shouldRepaint(_AuraPainter old) =>
      old.color != color || old.x != x || old.y != y || old.size != size;
}
