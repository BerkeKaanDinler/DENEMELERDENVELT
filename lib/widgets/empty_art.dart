// VELT — Empty-state illustrations.
//
// Five hand-painted line illustrations that warm up the zero-data screens.
// Each is monochrome (uses accentIron) so it adapts to every theme.
//
// Usage:
//   VeltEmptyArt(kind: EmptyArtKind.dumbbell, size: 140)

import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../theme/app_colors.dart';

enum EmptyArtKind {
  dumbbell,   // Home / first workout
  chart,      // Progress / no data
  apple,      // Nutrition / no entries
  notebook,   // History / no sessions
  scroll,     // Routines / no routines
}

class VeltEmptyArt extends StatelessWidget {
  const VeltEmptyArt({
    super.key,
    required this.kind,
    this.size = 140,
  });
  final EmptyArtKind kind;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColors>()!;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _EmptyArtPainter(
          kind: kind,
          accent: c.accentIron,
          muted: c.textTertiary.withValues(alpha: .35),
        ),
      ),
    );
  }
}

class _EmptyArtPainter extends CustomPainter {
  const _EmptyArtPainter({
    required this.kind,
    required this.accent,
    required this.muted,
  });

  final EmptyArtKind kind;
  final Color accent;
  final Color muted;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final stroke = Paint()
      ..color = accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.022
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()
      ..color = accent.withValues(alpha: .14)
      ..style = PaintingStyle.fill;
    final mutedStroke = Paint()
      ..color = muted
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.016
      ..strokeCap = StrokeCap.round;

    switch (kind) {
      case EmptyArtKind.dumbbell:
        _drawDumbbell(canvas, w, h, stroke, fill, mutedStroke);
      case EmptyArtKind.chart:
        _drawChart(canvas, w, h, stroke, fill, mutedStroke);
      case EmptyArtKind.apple:
        _drawApple(canvas, w, h, stroke, fill, mutedStroke);
      case EmptyArtKind.notebook:
        _drawNotebook(canvas, w, h, stroke, fill, mutedStroke);
      case EmptyArtKind.scroll:
        _drawScroll(canvas, w, h, stroke, fill, mutedStroke);
    }
  }

  // ── Dumbbell ──
  void _drawDumbbell(
      Canvas canvas, double w, double h, Paint s, Paint f, Paint m) {
    // Sparkles
    final cx = w / 2;
    final cy = h / 2;

    // Bar
    canvas.drawLine(
      Offset(w * 0.25, cy),
      Offset(w * 0.75, cy),
      s..strokeWidth = w * 0.04,
    );
    // Reset stroke width
    s.strokeWidth = w * 0.022;

    // Left grip
    final leftGrip = RRect.fromRectAndRadius(
      Rect.fromCenter(
          center: Offset(w * 0.23, cy), width: w * 0.07, height: h * 0.22),
      Radius.circular(w * 0.015),
    );
    canvas.drawRRect(leftGrip, f);
    canvas.drawRRect(leftGrip, s);
    // Right grip
    final rightGrip = RRect.fromRectAndRadius(
      Rect.fromCenter(
          center: Offset(w * 0.77, cy), width: w * 0.07, height: h * 0.22),
      Radius.circular(w * 0.015),
    );
    canvas.drawRRect(rightGrip, f);
    canvas.drawRRect(rightGrip, s);
    // Left plate
    final leftPlate = RRect.fromRectAndRadius(
      Rect.fromCenter(
          center: Offset(w * 0.16, cy), width: w * 0.11, height: h * 0.40),
      Radius.circular(w * 0.025),
    );
    canvas.drawRRect(leftPlate, f);
    canvas.drawRRect(leftPlate, s);
    // Right plate
    final rightPlate = RRect.fromRectAndRadius(
      Rect.fromCenter(
          center: Offset(w * 0.84, cy), width: w * 0.11, height: h * 0.40),
      Radius.circular(w * 0.025),
    );
    canvas.drawRRect(rightPlate, f);
    canvas.drawRRect(rightPlate, s);

    // Sparkles
    _spark(canvas, Offset(cx, h * 0.20), w * 0.06, accent);
    _spark(canvas, Offset(w * 0.86, h * 0.18), w * 0.04, accent);
    _spark(canvas, Offset(w * 0.18, h * 0.82), w * 0.045, accent);
  }

  // ── Chart ──
  void _drawChart(
      Canvas canvas, double w, double h, Paint s, Paint f, Paint m) {
    // Axes
    final axisL = Offset(w * 0.18, h * 0.20);
    final axisO = Offset(w * 0.18, h * 0.78);
    final axisR = Offset(w * 0.86, h * 0.78);
    canvas.drawLine(axisL, axisO, m);
    canvas.drawLine(axisO, axisR, m);

    // Grid ticks
    for (int i = 1; i <= 3; i++) {
      final y = axisL.dy + (axisO.dy - axisL.dy) * (i / 4);
      canvas.drawLine(Offset(axisL.dx - w * 0.015, y),
          Offset(axisL.dx + w * 0.01, y), m);
    }

    // Curve
    final path = Path()
      ..moveTo(w * 0.22, h * 0.70)
      ..quadraticBezierTo(w * 0.35, h * 0.55, w * 0.48, h * 0.58)
      ..quadraticBezierTo(w * 0.60, h * 0.62, w * 0.70, h * 0.38)
      ..quadraticBezierTo(w * 0.78, h * 0.27, w * 0.84, h * 0.30);

    // Fill under curve
    final fillPath = Path.from(path)
      ..lineTo(w * 0.84, h * 0.78)
      ..lineTo(w * 0.22, h * 0.78)
      ..close();
    canvas.drawPath(fillPath, f);

    canvas.drawPath(path, s..strokeWidth = w * 0.028);
    s.strokeWidth = w * 0.022;

    // PR dot
    canvas.drawCircle(
        Offset(w * 0.84, h * 0.30), w * 0.04, Paint()..color = accent);
    canvas.drawCircle(Offset(w * 0.84, h * 0.30), w * 0.018,
        Paint()..color = const Color(0xFFFFFFFF));
  }

  // ── Apple ──
  void _drawApple(
      Canvas canvas, double w, double h, Paint s, Paint f, Paint m) {
    final cx = w / 2;
    final cy = h * 0.58;
    final rx = w * 0.30;
    final ry = h * 0.32;

    // Body
    final body = Path()
      ..moveTo(cx, cy - ry * 0.55)
      ..cubicTo(
        cx - rx * 1.05, cy - ry * 1.05,
        cx - rx * 1.25, cy + ry * 0.55,
        cx - rx * 0.05, cy + ry,
      )
      ..cubicTo(
        cx + rx * 0.40, cy + ry * 1.10,
        cx + rx * 1.25, cy + ry * 0.40,
        cx + rx * 1.05, cy - ry * 0.50,
      )
      ..cubicTo(
        cx + rx * 0.55, cy - ry * 1.15,
        cx + rx * 0.20, cy - ry * 0.40,
        cx, cy - ry * 0.55,
      )
      ..close();
    canvas.drawPath(body, f);
    canvas.drawPath(body, s);

    // Stem
    final stem = Path()
      ..moveTo(cx, cy - ry * 0.55)
      ..quadraticBezierTo(
        cx + w * 0.06, cy - ry * 1.0,
        cx + w * 0.12, cy - ry * 1.15,
      );
    canvas.drawPath(stem, s);

    // Leaf
    final leafCx = cx + w * 0.05;
    final leafCy = cy - ry * 0.95;
    final leaf = Path()
      ..moveTo(leafCx - w * 0.04, leafCy + w * 0.02)
      ..quadraticBezierTo(
        leafCx, leafCy - w * 0.05,
        leafCx + w * 0.06, leafCy - w * 0.01,
      )
      ..quadraticBezierTo(
        leafCx + w * 0.02, leafCy + w * 0.04,
        leafCx - w * 0.04, leafCy + w * 0.02,
      )
      ..close();
    canvas.drawPath(leaf, f);
    canvas.drawPath(leaf, s);
  }

  // ── Notebook (history) ──
  void _drawNotebook(
      Canvas canvas, double w, double h, Paint s, Paint f, Paint m) {
    // Book cover
    final book = RRect.fromRectAndRadius(
      Rect.fromCenter(
          center: Offset(w / 2, h / 2), width: w * 0.62, height: h * 0.62),
      Radius.circular(w * 0.04),
    );
    canvas.drawRRect(book, f);
    canvas.drawRRect(book, s);

    // Spine
    final spineX = w / 2 - w * 0.28;
    canvas.drawLine(
      Offset(spineX, h * 0.22),
      Offset(spineX, h * 0.78),
      s..strokeWidth = w * 0.012,
    );
    s.strokeWidth = w * 0.022;

    // Lines (entries)
    for (int i = 0; i < 4; i++) {
      final y = h * 0.32 + i * h * 0.10;
      canvas.drawLine(
        Offset(w * 0.30, y),
        Offset(w * (i.isEven ? 0.72 : 0.62), y),
        m,
      );
    }

    // Checkmark on first line
    final ck = Path()
      ..moveTo(w * 0.26, h * 0.32)
      ..lineTo(w * 0.28, h * 0.34)
      ..lineTo(w * 0.31, h * 0.30);
    canvas.drawPath(ck, s);
  }

  // ── Scroll (routine) ──
  void _drawScroll(
      Canvas canvas, double w, double h, Paint s, Paint f, Paint m) {
    final r = w * 0.06;
    // Top roll
    canvas.drawOval(
      Rect.fromCenter(
          center: Offset(w / 2, h * 0.22),
          width: w * 0.50,
          height: r * 1.4),
      f,
    );
    canvas.drawOval(
      Rect.fromCenter(
          center: Offset(w / 2, h * 0.22),
          width: w * 0.50,
          height: r * 1.4),
      s,
    );

    // Sides
    canvas.drawLine(
      Offset(w / 2 - w * 0.25, h * 0.22),
      Offset(w / 2 - w * 0.25, h * 0.74),
      s,
    );
    canvas.drawLine(
      Offset(w / 2 + w * 0.25, h * 0.22),
      Offset(w / 2 + w * 0.25, h * 0.74),
      s,
    );

    // Body fill
    final body = Rect.fromLTRB(
      w / 2 - w * 0.25,
      h * 0.22,
      w / 2 + w * 0.25,
      h * 0.74,
    );
    canvas.drawRect(body, f);

    // Bottom roll
    canvas.drawOval(
      Rect.fromCenter(
          center: Offset(w / 2, h * 0.74),
          width: w * 0.50,
          height: r * 1.4),
      f,
    );
    canvas.drawOval(
      Rect.fromCenter(
          center: Offset(w / 2, h * 0.74),
          width: w * 0.50,
          height: r * 1.4),
      s,
    );

    // Lines on scroll
    for (int i = 0; i < 3; i++) {
      final y = h * 0.36 + i * h * 0.12;
      canvas.drawLine(
        Offset(w / 2 - w * 0.18, y),
        Offset(w / 2 + w * 0.18, y),
        m,
      );
    }
  }

  void _spark(Canvas canvas, Offset center, double size, Color color) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size * 0.22
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
        Offset(center.dx - size, center.dy), Offset(center.dx + size, center.dy), p);
    canvas.drawLine(
        Offset(center.dx, center.dy - size), Offset(center.dx, center.dy + size), p);
    // Diagonals (faint)
    final pd = Paint()
      ..color = color.withValues(alpha: .5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size * 0.16
      ..strokeCap = StrokeCap.round;
    final d = size * 0.55;
    canvas.drawLine(Offset(center.dx - d, center.dy - d),
        Offset(center.dx + d, center.dy + d), pd);
    canvas.drawLine(Offset(center.dx + d, center.dy - d),
        Offset(center.dx - d, center.dy + d), pd);
    // Suppress unused warning
    final _ = math.pi;
  }

  @override
  bool shouldRepaint(covariant _EmptyArtPainter old) =>
      old.kind != kind || old.accent != accent || old.muted != muted;
}
