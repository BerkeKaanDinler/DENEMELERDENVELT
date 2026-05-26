// VELT — Exercise Detail (Claude Design JSX-faithful)
//
// Layout:
//   Top bar: back X (left) + share icon (right)
//   Eyebrow: "LIFT · NN/68" gold mono
//   Sub-eyebrow: "{MECHANIC} · {EQUIPMENT}" gold mono
//   Display: exercise name 42px w800
//   2-col grid: Targets card (anatomy SVG + emphasis) | 2 stacked (1RM est / Best set)
//   Form cues numbered card (01-04)
//   History sparkline card (12 weeks)
//   Gold "Add to workout" CTA

import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../data/exercise_library.dart';
import '../../services/workout_history_store.dart';
import '../../theme/velt_tokens.dart';
import '../../utils/app_constants.dart';
import '../../utils/weight_unit.dart';

class VeltExerciseDetailScreen extends StatelessWidget {
  const VeltExerciseDetailScreen({
    super.key,
    required this.exercise,
    this.onAddToWorkout,
  });
  final VeltExercise exercise;
  final VoidCallback? onAddToWorkout;

  int get _libraryIndex {
    final idx = kExerciseLibrary.indexWhere((e) => e.id == exercise.id);
    return idx >= 0 ? idx + 1 : 1;
  }

  _LiftStats _computeStats() {
    final history = WorkoutHistoryStore.history.value;
    double bestW = 0;
    int bestR = 0;
    final weekly = <double>[]; // last 12 weeks best
    final now = DateTime.now();
    final buckets = List<double>.filled(12, 0);
    for (final w in history) {
      for (final ex in w.exercises) {
        if (ex.name != exercise.name) continue;
        for (final s in ex.sets) {
          if (!s.isDone || s.weight <= 0) continue;
          if (s.weight > bestW) {
            bestW = s.weight;
            bestR = s.reps;
          }
          final days = now.difference(w.completedAt).inDays;
          final wk = (days / 7).floor();
          if (wk >= 0 && wk < 12) {
            if (s.weight > buckets[wk]) buckets[wk] = s.weight;
          }
        }
      }
    }
    weekly.addAll(buckets.reversed); // oldest → newest
    final est1rm = bestW > 0 && bestR > 0
        ? AppConstants.epley1RM(bestW, bestR)
        : 0.0;
    return _LiftStats(
      bestWeight: bestW,
      bestReps: bestR,
      estimated1RM: est1rm,
      weekly: weekly,
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = VeltColors.of(context);
    final stats = _computeStats();
    final idx = _libraryIndex.toString().padLeft(2, '0');

    return Scaffold(
      backgroundColor: c.paper,
      body: SafeArea(
        child: Column(
          children: [
            // Top bar
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Row(
                children: [
                  Semantics(
                    label: 'Close exercise detail',
                    button: true,
                    child: _IconBtn(
                      icon: Icons.close,
                      onTap: () => Navigator.pop(context),
                    ),
                  ),
                  const Spacer(),
                  Text('LIFT · $idx/68',
                      style: TextStyle(
                        fontFamily: 'IBM Plex Mono',
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.6,
                        color: c.gold,
                      )),
                  const Spacer(),
                  Semantics(
                    label: 'Share exercise',
                    button: true,
                    child: _IconBtn(
                      icon: Icons.ios_share,
                      onTap: () {
                        HapticFeedback.selectionClick();
                      },
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                children: [
                  // Sub-eyebrow
                  Text(
                    '${exercise.mechanic.toUpperCase()} · ${exercise.equipment.toUpperCase()}',
                    style: TextStyle(
                      fontFamily: 'IBM Plex Mono',
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.8,
                      color: c.gold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Display name
                  Text(
                    exercise.name,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 42,
                      fontWeight: FontWeight.w800,
                      height: 1.02,
                      letterSpacing: -1.2,
                      color: c.ink,
                    ),
                  ),
                  const SizedBox(height: 24),
                  // 2-col grid
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          flex: 6,
                          child: _TargetsCard(exercise: exercise, c: c),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 5,
                          child: Column(
                            children: [
                              Expanded(
                                child: _MetricCard(
                                  label: '1RM EST',
                                  value: stats.estimated1RM > 0
                                      ? WeightUnit.format(stats.estimated1RM)
                                      : '—',
                                  sub: 'Epley',
                                  gold: true,
                                  c: c,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Expanded(
                                child: _MetricCard(
                                  label: 'BEST SET',
                                  value: stats.bestWeight > 0
                                      ? '${WeightUnit.format(stats.bestWeight)} × ${stats.bestReps}'
                                      : '—',
                                  sub: 'all-time',
                                  gold: false,
                                  c: c,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Form cues
                  _FormCuesCard(cues: exercise.instructions, c: c),
                  const SizedBox(height: 24),
                  // History sparkline
                  _HistoryCard(weekly: stats.weekly, c: c),
                  const SizedBox(height: 28),
                  // CTA
                  _GoldCta(
                    label: 'Add to workout',
                    onTap: onAddToWorkout == null
                        ? null
                        : () {
                            HapticFeedback.mediumImpact();
                            onAddToWorkout!.call();
                          },
                    c: c,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LiftStats {
  const _LiftStats({
    required this.bestWeight,
    required this.bestReps,
    required this.estimated1RM,
    required this.weekly,
  });
  final double bestWeight;
  final int bestReps;
  final double estimated1RM;
  final List<double> weekly;
}

class _IconBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _IconBtn({required this.icon, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final c = VeltColors.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: c.line),
        ),
        alignment: Alignment.center,
        child: Icon(icon, size: 18, color: c.ink),
      ),
    );
  }
}

class _TargetsCard extends StatelessWidget {
  final VeltExercise exercise;
  final VeltColors c;
  const _TargetsCard({required this.exercise, required this.c});

  static const _muscleSvgIds = {
    'chest', 'back', 'shoulders', 'biceps', 'triceps', 'forearms',
    'core', 'quads', 'hamstrings', 'glutes', 'calves',
  };

  @override
  Widget build(BuildContext context) {
    final primary = exercise.muscle.toLowerCase();
    final secondary = exercise.secondary
        .map((s) => s.toLowerCase())
        .where(_muscleSvgIds.contains)
        .take(2)
        .toList();
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: c.paperHi,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('TARGETS',
              style: TextStyle(
                fontFamily: 'IBM Plex Mono',
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.6,
                color: c.gold,
              )),
          const SizedBox(height: 10),
          Center(
            child: SizedBox(
              width: 120,
              height: 200,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Base silhouette (front)
                  SvgPicture.asset(
                    'assets/anatomy/front.svg',
                    colorFilter: ColorFilter.mode(c.line, BlendMode.srcIn),
                    fit: BoxFit.contain,
                  ),
                  // Primary muscle highlight
                  if (_muscleSvgIds.contains(primary))
                    SvgPicture.asset(
                      'assets/muscles/$primary.svg',
                      colorFilter: ColorFilter.mode(c.gold, BlendMode.srcIn),
                      fit: BoxFit.contain,
                    ),
                  // Secondary highlights
                  for (final m in secondary)
                    SvgPicture.asset(
                      'assets/muscles/$m.svg',
                      colorFilter:
                          ColorFilter.mode(c.inkDim, BlendMode.srcIn),
                      fit: BoxFit.contain,
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          // Emphasis list
          _EmphasisRow(label: exercise.muscle, level: 'PRIMARY', gold: true, c: c),
          for (final s in exercise.secondary.take(2))
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: _EmphasisRow(label: s, level: 'SECONDARY', gold: false, c: c),
            ),
        ],
      ),
    );
  }
}

class _EmphasisRow extends StatelessWidget {
  final String label;
  final String level;
  final bool gold;
  final VeltColors c;
  const _EmphasisRow({
    required this.label,
    required this.level,
    required this.gold,
    required this.c,
  });
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: gold ? c.gold : c.inkMute,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(label,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: c.ink,
              )),
        ),
        Text(level,
            style: TextStyle(
              fontFamily: 'IBM Plex Mono',
              fontSize: 8.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
              color: gold ? c.gold : c.inkMute,
            )),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String label;
  final String value;
  final String sub;
  final bool gold;
  final VeltColors c;
  const _MetricCard({
    required this.label,
    required this.value,
    required this.sub,
    required this.gold,
    required this.c,
  });
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: c.paperHi,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(
                fontFamily: 'IBM Plex Mono',
                fontSize: 9.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.6,
                color: gold ? c.gold : c.inkDim,
              )),
          Text(value,
              style: TextStyle(
                fontFamily: 'Inter',
                fontFeatures: const [FontFeature.tabularFigures()],
                fontSize: 24,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.8,
                color: c.ink,
              )),
          Text(sub,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: c.inkDim,
              )),
        ],
      ),
    );
  }
}

class _FormCuesCard extends StatelessWidget {
  final List<String> cues;
  final VeltColors c;
  const _FormCuesCard({required this.cues, required this.c});
  @override
  Widget build(BuildContext context) {
    final list = cues.take(4).toList();
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      decoration: BoxDecoration(
        color: c.paperHi,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('FORM CUES',
                  style: TextStyle(
                    fontFamily: 'IBM Plex Mono',
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.6,
                    color: c.gold,
                  )),
              Text('${list.length} CUES',
                  style: TextStyle(
                    fontFamily: 'IBM Plex Mono',
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.4,
                    color: c.inkDim,
                  )),
            ],
          ),
          const SizedBox(height: 14),
          for (int i = 0; i < list.length; i++) ...[
            if (i > 0)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Container(height: 1, color: c.line),
              ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 28,
                  child: Text((i + 1).toString().padLeft(2, '0'),
                      style: TextStyle(
                        fontFamily: 'IBM Plex Mono',
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: c.gold,
                      )),
                ),
                Expanded(
                  child: Text(list[i],
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                        height: 1.4,
                        color: c.ink,
                      )),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  final List<double> weekly;
  final VeltColors c;
  const _HistoryCard({required this.weekly, required this.c});
  @override
  Widget build(BuildContext context) {
    final hasData = weekly.any((w) => w > 0);
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
      decoration: BoxDecoration(
        color: c.paperHi,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('HISTORY · 12 WK',
                  style: TextStyle(
                    fontFamily: 'IBM Plex Mono',
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.6,
                    color: c.gold,
                  )),
              Text(
                  hasData
                      ? '${WeightUnit.format(weekly.reduce(math.max))} peak'
                      : 'no data',
                  style: TextStyle(
                    fontFamily: 'IBM Plex Mono',
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                    color: c.inkDim,
                  )),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 64,
            child: CustomPaint(
              size: const Size.fromHeight(64),
              painter: _SparklinePainter(
                points: weekly,
                line: c.gold,
                dim: c.line,
              ),
              child: const SizedBox.expand(),
            ),
          ),
        ],
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  final List<double> points;
  final Color line, dim;
  _SparklinePainter({
    required this.points,
    required this.line,
    required this.dim,
  });
  @override
  void paint(Canvas canvas, Size size) {
    final baseline = Paint()
      ..color = dim
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(0, size.height - 0.5),
      Offset(size.width, size.height - 0.5),
      baseline,
    );
    if (points.isEmpty) return;
    final maxV = points.reduce(math.max);
    if (maxV <= 0) return;
    final stepX = size.width / (points.length - 1).clamp(1, 999);
    final path = Path();
    bool started = false;
    for (int i = 0; i < points.length; i++) {
      final v = points[i];
      final x = i * stepX;
      final y = size.height - (v / maxV) * (size.height - 6) - 3;
      if (!started) {
        path.moveTo(x, y);
        started = true;
      } else {
        path.lineTo(x, y);
      }
    }
    final stroke = Paint()
      ..color = line
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    canvas.drawPath(path, stroke);
    // Trailing dot
    for (int i = points.length - 1; i >= 0; i--) {
      if (points[i] > 0) {
        final x = i * stepX;
        final y = size.height - (points[i] / maxV) * (size.height - 6) - 3;
        final dot = Paint()..color = line;
        canvas.drawCircle(Offset(x, y), 3.5, dot);
        break;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter old) =>
      old.points != points || old.line != line || old.dim != dim;
}

class _GoldCta extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final VeltColors c;
  const _GoldCta({required this.label, required this.onTap, required this.c});
  @override
  Widget build(BuildContext context) {
    return Material(
      color: c.gold,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          height: 56,
          alignment: Alignment.center,
          child: Text(label,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 15,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.2,
                color: c.goldInk,
              )),
        ),
      ),
    );
  }
}
