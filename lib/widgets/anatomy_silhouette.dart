// VELT — Anatomy silhouette muscle-balance chart.
//
// Two side-by-side stylised body silhouettes (front + back) with major
// muscle groups colored by relative training intensity over the chosen
// period. Pure CustomPainter — no SVG assets needed.

import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../theme/app_colors.dart';
import '../models/workout.dart' show CompletedWorkout;

/// Map of muscle name → 0..1 intensity. Higher = more volume in period.
typedef MuscleIntensity = Map<String, double>;

class AnatomySilhouette extends StatelessWidget {
  const AnatomySilhouette({
    super.key,
    required this.history,
    this.height = 280,
  });
  final List<CompletedWorkout> history;
  final double height;

  static MuscleIntensity _computeIntensity(List<CompletedWorkout> history) {
    final volByMuscle = <String, double>{};
    for (final w in history) {
      for (final ex in w.exercises) {
        final v = ex.sets
            .where((s) => s.isDone && s.weight > 0)
            .fold<double>(0, (a, s) => a + s.weight * s.reps);
        if (v <= 0) continue;
        volByMuscle[ex.muscle] = (volByMuscle[ex.muscle] ?? 0) + v;
      }
    }
    final maxVol = volByMuscle.values.fold<double>(0, math.max);
    if (maxVol <= 0) return const {};
    return {
      for (final e in volByMuscle.entries) e.key: (e.value / maxVol).clamp(0.0, 1.0),
    };
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColors>()!;
    final intensity = _computeIntensity(history);
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 16, 8, 12),
      decoration: BoxDecoration(
        color: c.surfaceElevated,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.divider.withValues(alpha: .6)),
      ),
      child: Column(
        children: [
          SizedBox(
            height: height,
            child: CustomPaint(
              painter: _BodyPainter(
                intensity: intensity,
                accent: c.accentIron,
                muted: c.textTertiary.withValues(alpha: .25),
                outline: c.divider,
              ),
            ),
          ),
          const SizedBox(height: 6),
          // Legend
          _Legend(c: c, intensity: intensity),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.c, required this.intensity});
  final AppColors c;
  final MuscleIntensity intensity;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Row(
        children: [
          // Front / Back labels
          Expanded(
            child: Column(
              children: [
                Text('FRONT',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      color: c.textTertiary,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.4,
                    )),
              ],
            ),
          ),
          Expanded(
            child: Column(
              children: [
                Text('BACK',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      color: c.textTertiary,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.4,
                    )),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BodyPainter extends CustomPainter {
  const _BodyPainter({
    required this.intensity,
    required this.accent,
    required this.muted,
    required this.outline,
  });

  final MuscleIntensity intensity;
  final Color accent;
  final Color muted;
  final Color outline;

  double _i(String muscle) => intensity[muscle] ?? 0;

  /// Returns a fill color for a muscle: muted background lerped toward
  /// accent based on intensity.
  Color _fill(String muscle) {
    return Color.lerp(muted, accent, _i(muscle))!;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final half = w / 2;
    // Front body in left half, back body in right half.
    _paintFront(canvas, Rect.fromLTWH(0, 0, half, h));
    _paintBack(canvas, Rect.fromLTWH(half, 0, half, h));
  }

  // ── FRONT BODY ──────────────────────────────────────────────
  void _paintFront(Canvas canvas, Rect r) {
    canvas.save();
    canvas.translate(r.left, r.top);
    final w = r.width;
    final h = r.height;

    final outlinePaint = Paint()
      ..color = outline
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;

    // Body silhouette outline (single closed path).
    final body = Path()
      ..addOval(Rect.fromCenter(
          center: Offset(w * 0.5, h * 0.10),
          width: w * 0.18,
          height: h * 0.14)) // head
      ..moveTo(w * 0.42, h * 0.18) // neck left
      ..lineTo(w * 0.30, h * 0.24) // shoulder left
      ..lineTo(w * 0.20, h * 0.38) // bicep left outer
      ..lineTo(w * 0.18, h * 0.50) // forearm
      ..lineTo(w * 0.18, h * 0.58) // wrist
      ..lineTo(w * 0.25, h * 0.58) // wrist in
      ..lineTo(w * 0.30, h * 0.50) // forearm in
      ..lineTo(w * 0.36, h * 0.40) // bicep inner
      ..lineTo(w * 0.36, h * 0.55) // ribs
      ..lineTo(w * 0.40, h * 0.62) // waist
      ..lineTo(w * 0.40, h * 0.74) // hip
      ..lineTo(w * 0.36, h * 0.92) // thigh left
      ..lineTo(w * 0.42, h * 0.96) // ankle left
      ..lineTo(w * 0.48, h * 0.96)
      ..lineTo(w * 0.49, h * 0.78) // inner thigh
      ..lineTo(w * 0.51, h * 0.78)
      ..lineTo(w * 0.52, h * 0.96)
      ..lineTo(w * 0.58, h * 0.96)
      ..lineTo(w * 0.64, h * 0.92)
      ..lineTo(w * 0.60, h * 0.74)
      ..lineTo(w * 0.60, h * 0.62)
      ..lineTo(w * 0.64, h * 0.55)
      ..lineTo(w * 0.64, h * 0.40)
      ..lineTo(w * 0.70, h * 0.50)
      ..lineTo(w * 0.75, h * 0.58)
      ..lineTo(w * 0.82, h * 0.58)
      ..lineTo(w * 0.82, h * 0.50)
      ..lineTo(w * 0.80, h * 0.38)
      ..lineTo(w * 0.70, h * 0.24)
      ..lineTo(w * 0.58, h * 0.18)
      ..close();

    // Background body fill (subtle)
    canvas.drawPath(
      body,
      Paint()..color = muted.withValues(alpha: .35),
    );

    // Muscle group regions (overlaid on top of body)
    // Chest
    _drawRegion(canvas, _chestFront(w, h), _fill('Chest'));
    // Shoulders (front delts)
    _drawRegion(canvas, _shoulderFrontLeft(w, h), _fill('Shoulders'));
    _drawRegion(canvas, _shoulderFrontRight(w, h), _fill('Shoulders'));
    // Biceps
    _drawRegion(canvas, _bicepLeft(w, h), _fill('Biceps'));
    _drawRegion(canvas, _bicepRight(w, h), _fill('Biceps'));
    // Forearms
    _drawRegion(canvas, _forearmLeft(w, h), _fill('Forearms'));
    _drawRegion(canvas, _forearmRight(w, h), _fill('Forearms'));
    // Abs / Core
    _drawRegion(canvas, _absFront(w, h), _fill('Core'));
    // Quads
    _drawRegion(canvas, _quadLeft(w, h), _fill('Quads'));
    _drawRegion(canvas, _quadRight(w, h), _fill('Quads'));

    // Outline last (on top, crisp edge)
    canvas.drawPath(body, outlinePaint);

    canvas.restore();
  }

  // ── BACK BODY ───────────────────────────────────────────────
  void _paintBack(Canvas canvas, Rect r) {
    canvas.save();
    canvas.translate(r.left, r.top);
    final w = r.width;
    final h = r.height;

    final outlinePaint = Paint()
      ..color = outline
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;

    final body = Path()
      ..addOval(Rect.fromCenter(
          center: Offset(w * 0.5, h * 0.10),
          width: w * 0.18,
          height: h * 0.14))
      ..moveTo(w * 0.42, h * 0.18)
      ..lineTo(w * 0.30, h * 0.24)
      ..lineTo(w * 0.20, h * 0.38)
      ..lineTo(w * 0.18, h * 0.50)
      ..lineTo(w * 0.18, h * 0.58)
      ..lineTo(w * 0.25, h * 0.58)
      ..lineTo(w * 0.30, h * 0.50)
      ..lineTo(w * 0.36, h * 0.40)
      ..lineTo(w * 0.36, h * 0.55)
      ..lineTo(w * 0.40, h * 0.62)
      ..lineTo(w * 0.40, h * 0.74)
      ..lineTo(w * 0.36, h * 0.92)
      ..lineTo(w * 0.42, h * 0.96)
      ..lineTo(w * 0.48, h * 0.96)
      ..lineTo(w * 0.49, h * 0.78)
      ..lineTo(w * 0.51, h * 0.78)
      ..lineTo(w * 0.52, h * 0.96)
      ..lineTo(w * 0.58, h * 0.96)
      ..lineTo(w * 0.64, h * 0.92)
      ..lineTo(w * 0.60, h * 0.74)
      ..lineTo(w * 0.60, h * 0.62)
      ..lineTo(w * 0.64, h * 0.55)
      ..lineTo(w * 0.64, h * 0.40)
      ..lineTo(w * 0.70, h * 0.50)
      ..lineTo(w * 0.75, h * 0.58)
      ..lineTo(w * 0.82, h * 0.58)
      ..lineTo(w * 0.82, h * 0.50)
      ..lineTo(w * 0.80, h * 0.38)
      ..lineTo(w * 0.70, h * 0.24)
      ..lineTo(w * 0.58, h * 0.18)
      ..close();

    canvas.drawPath(
      body,
      Paint()..color = muted.withValues(alpha: .35),
    );

    // Back-specific regions
    // Traps
    _drawRegion(canvas, _trapsBack(w, h), _fill('Traps'));
    // Lats / Upper Back
    _drawRegion(canvas, _latsBack(w, h), _fill('Back'));
    // Rear delts (shoulders on back too)
    _drawRegion(canvas, _shoulderBackLeft(w, h), _fill('Rear Delts'));
    _drawRegion(canvas, _shoulderBackRight(w, h), _fill('Rear Delts'));
    // Triceps
    _drawRegion(canvas, _tricepLeft(w, h), _fill('Triceps'));
    _drawRegion(canvas, _tricepRight(w, h), _fill('Triceps'));
    // Glutes
    _drawRegion(canvas, _glutes(w, h), _fill('Glutes'));
    // Hamstrings
    _drawRegion(canvas, _hamLeft(w, h), _fill('Hamstrings'));
    _drawRegion(canvas, _hamRight(w, h), _fill('Hamstrings'));
    // Calves
    _drawRegion(canvas, _calfLeft(w, h), _fill('Calves'));
    _drawRegion(canvas, _calfRight(w, h), _fill('Calves'));

    canvas.drawPath(body, outlinePaint);

    canvas.restore();
  }

  void _drawRegion(Canvas canvas, Path p, Color fill) {
    canvas.drawPath(p, Paint()..color = fill);
  }

  // ── Region paths (rough but recognisable) ──────────────────
  Path _chestFront(double w, double h) {
    return Path()
      ..moveTo(w * 0.36, h * 0.26)
      ..quadraticBezierTo(w * 0.50, h * 0.32, w * 0.64, h * 0.26)
      ..lineTo(w * 0.64, h * 0.38)
      ..quadraticBezierTo(w * 0.50, h * 0.42, w * 0.36, h * 0.38)
      ..close();
  }

  Path _shoulderFrontLeft(double w, double h) {
    return Path()
      ..moveTo(w * 0.28, h * 0.22)
      ..lineTo(w * 0.36, h * 0.24)
      ..lineTo(w * 0.34, h * 0.32)
      ..lineTo(w * 0.26, h * 0.30)
      ..close();
  }

  Path _shoulderFrontRight(double w, double h) {
    return Path()
      ..moveTo(w * 0.72, h * 0.22)
      ..lineTo(w * 0.64, h * 0.24)
      ..lineTo(w * 0.66, h * 0.32)
      ..lineTo(w * 0.74, h * 0.30)
      ..close();
  }

  Path _bicepLeft(double w, double h) => Path()
    ..moveTo(w * 0.22, h * 0.34)
    ..lineTo(w * 0.30, h * 0.34)
    ..lineTo(w * 0.30, h * 0.46)
    ..lineTo(w * 0.22, h * 0.46)
    ..close();

  Path _bicepRight(double w, double h) => Path()
    ..moveTo(w * 0.70, h * 0.34)
    ..lineTo(w * 0.78, h * 0.34)
    ..lineTo(w * 0.78, h * 0.46)
    ..lineTo(w * 0.70, h * 0.46)
    ..close();

  Path _forearmLeft(double w, double h) => Path()
    ..moveTo(w * 0.20, h * 0.48)
    ..lineTo(w * 0.28, h * 0.48)
    ..lineTo(w * 0.26, h * 0.58)
    ..lineTo(w * 0.20, h * 0.58)
    ..close();

  Path _forearmRight(double w, double h) => Path()
    ..moveTo(w * 0.72, h * 0.48)
    ..lineTo(w * 0.80, h * 0.48)
    ..lineTo(w * 0.80, h * 0.58)
    ..lineTo(w * 0.74, h * 0.58)
    ..close();

  Path _absFront(double w, double h) => Path()
    ..moveTo(w * 0.44, h * 0.42)
    ..lineTo(w * 0.56, h * 0.42)
    ..lineTo(w * 0.56, h * 0.62)
    ..lineTo(w * 0.44, h * 0.62)
    ..close();

  Path _quadLeft(double w, double h) => Path()
    ..moveTo(w * 0.40, h * 0.66)
    ..lineTo(w * 0.49, h * 0.66)
    ..lineTo(w * 0.48, h * 0.82)
    ..lineTo(w * 0.40, h * 0.82)
    ..close();

  Path _quadRight(double w, double h) => Path()
    ..moveTo(w * 0.51, h * 0.66)
    ..lineTo(w * 0.60, h * 0.66)
    ..lineTo(w * 0.60, h * 0.82)
    ..lineTo(w * 0.52, h * 0.82)
    ..close();

  // BACK
  Path _trapsBack(double w, double h) => Path()
    ..moveTo(w * 0.40, h * 0.20)
    ..lineTo(w * 0.60, h * 0.20)
    ..lineTo(w * 0.58, h * 0.32)
    ..lineTo(w * 0.42, h * 0.32)
    ..close();

  Path _latsBack(double w, double h) => Path()
    ..moveTo(w * 0.36, h * 0.32)
    ..lineTo(w * 0.64, h * 0.32)
    ..lineTo(w * 0.60, h * 0.56)
    ..lineTo(w * 0.40, h * 0.56)
    ..close();

  Path _shoulderBackLeft(double w, double h) => _shoulderFrontLeft(w, h);
  Path _shoulderBackRight(double w, double h) => _shoulderFrontRight(w, h);

  Path _tricepLeft(double w, double h) => Path()
    ..moveTo(w * 0.22, h * 0.34)
    ..lineTo(w * 0.30, h * 0.34)
    ..lineTo(w * 0.28, h * 0.48)
    ..lineTo(w * 0.22, h * 0.48)
    ..close();

  Path _tricepRight(double w, double h) => Path()
    ..moveTo(w * 0.70, h * 0.34)
    ..lineTo(w * 0.78, h * 0.34)
    ..lineTo(w * 0.78, h * 0.48)
    ..lineTo(w * 0.72, h * 0.48)
    ..close();

  Path _glutes(double w, double h) => Path()
    ..moveTo(w * 0.40, h * 0.58)
    ..lineTo(w * 0.60, h * 0.58)
    ..lineTo(w * 0.60, h * 0.68)
    ..lineTo(w * 0.40, h * 0.68)
    ..close();

  Path _hamLeft(double w, double h) => Path()
    ..moveTo(w * 0.40, h * 0.70)
    ..lineTo(w * 0.49, h * 0.70)
    ..lineTo(w * 0.48, h * 0.84)
    ..lineTo(w * 0.40, h * 0.84)
    ..close();

  Path _hamRight(double w, double h) => Path()
    ..moveTo(w * 0.51, h * 0.70)
    ..lineTo(w * 0.60, h * 0.70)
    ..lineTo(w * 0.60, h * 0.84)
    ..lineTo(w * 0.52, h * 0.84)
    ..close();

  Path _calfLeft(double w, double h) => Path()
    ..moveTo(w * 0.41, h * 0.86)
    ..lineTo(w * 0.48, h * 0.86)
    ..lineTo(w * 0.47, h * 0.94)
    ..lineTo(w * 0.42, h * 0.94)
    ..close();

  Path _calfRight(double w, double h) => Path()
    ..moveTo(w * 0.52, h * 0.86)
    ..lineTo(w * 0.59, h * 0.86)
    ..lineTo(w * 0.58, h * 0.94)
    ..lineTo(w * 0.53, h * 0.94)
    ..close();

  @override
  bool shouldRepaint(covariant _BodyPainter old) =>
      old.intensity != intensity || old.accent != accent;
}
