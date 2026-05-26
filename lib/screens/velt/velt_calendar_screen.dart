// VELT — Workout Calendar
//
// Month view of training activity. Each day cell shows: trained (gold
// dot), rest (empty), PR (gold ring), missed-but-freeze (snowflake).
// Tap a day → drawer with that session's lifts + tonnage.
//
// No new packages required — built from `WorkoutHistoryStore.history`.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/workout.dart';
import '../../services/workout_history_store.dart';
import '../../theme/velt_tokens.dart';
import '../../utils/weight_unit.dart';
import '../../widgets/velt/components.dart' as v;

class VeltCalendarScreen extends StatefulWidget {
  const VeltCalendarScreen({super.key});

  @override
  State<VeltCalendarScreen> createState() => _VeltCalendarScreenState();
}

class _VeltCalendarScreenState extends State<VeltCalendarScreen> {
  late DateTime _focusedMonth;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _focusedMonth = DateTime(now.year, now.month, 1);
  }

  void _shiftMonth(int delta) {
    HapticFeedback.selectionClick();
    setState(() {
      _focusedMonth =
          DateTime(_focusedMonth.year, _focusedMonth.month + delta, 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = VeltColors.of(context);
    return Scaffold(
      backgroundColor: c.paper,
      appBar: AppBar(
        backgroundColor: c.paper,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: Semantics(
          label: 'Close calendar',
          button: true,
          child: IconButton(
            icon: Icon(Icons.close, color: c.ink),
            onPressed: () => Navigator.pop(context),
          ),
        ),
      ),
      body: ValueListenableBuilder<List<CompletedWorkout>>(
        valueListenable: WorkoutHistoryStore.history,
        builder: (_, history, __) {
          final byDay = _bucketByDay(history);
          return ListView(
            padding: const EdgeInsets.only(bottom: 32),
            children: [
              const v.Header(
                eyebrow: 'Training calendar',
                title: 'Every lift.',
              ),
              _MonthHeader(
                month: _focusedMonth,
                onPrev: () => _shiftMonth(-1),
                onNext: () => _shiftMonth(1),
                c: c,
              ),
              const SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _MonthGrid(
                  month: _focusedMonth,
                  byDay: byDay,
                  c: c,
                  onTapDay: (d, list) => _showDay(context, d, list),
                ),
              ),
              const SizedBox(height: 18),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _Legend(c: c),
              ),
            ],
          );
        },
      ),
    );
  }

  static Map<DateTime, List<CompletedWorkout>> _bucketByDay(
      List<CompletedWorkout> history) {
    final out = <DateTime, List<CompletedWorkout>>{};
    for (final w in history) {
      final d = DateTime(
          w.completedAt.year, w.completedAt.month, w.completedAt.day);
      out.putIfAbsent(d, () => []).add(w);
    }
    return out;
  }

  void _showDay(BuildContext context, DateTime day,
      List<CompletedWorkout> workouts) {
    HapticFeedback.selectionClick();
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _DayDetailSheet(day: day, workouts: workouts),
    );
  }
}

class _MonthHeader extends StatelessWidget {
  final DateTime month;
  final VoidCallback onPrev;
  final VoidCallback onNext;
  final VeltColors c;
  const _MonthHeader({
    required this.month,
    required this.onPrev,
    required this.onNext,
    required this.c,
  });

  static const _months = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December',
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Semantics(
            label: 'Previous month',
            button: true,
            child: IconButton(
              icon: Icon(Icons.chevron_left, color: c.ink),
              onPressed: onPrev,
            ),
          ),
          Expanded(
            child: Center(
              child: Text(
                '${_months[month.month - 1]} ${month.year}',
                style: TextStyle(
                  fontFamily: 'Inter Tight',
                  fontFamilyFallback: const ['Inter'],
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.6,
                  color: c.ink,
                ),
              ),
            ),
          ),
          Semantics(
            label: 'Next month',
            button: true,
            child: IconButton(
              icon: Icon(Icons.chevron_right, color: c.ink),
              onPressed: onNext,
            ),
          ),
        ],
      ),
    );
  }
}

class _MonthGrid extends StatelessWidget {
  final DateTime month;
  final Map<DateTime, List<CompletedWorkout>> byDay;
  final VeltColors c;
  final void Function(DateTime, List<CompletedWorkout>) onTapDay;
  const _MonthGrid({
    required this.month,
    required this.byDay,
    required this.c,
    required this.onTapDay,
  });

  @override
  Widget build(BuildContext context) {
    final firstWeekday = DateTime(month.year, month.month, 1).weekday; // 1=Mon
    final daysInMonth =
        DateTime(month.year, month.month + 1, 0).day;
    final cells = <Widget>[];
    // Day-of-week header
    for (final l in const ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su']) {
      cells.add(Center(
        child: Text(l,
            style: TextStyle(
              fontFamily: 'IBM Plex Mono',
              fontSize: 9,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.4,
              color: c.inkDim,
            )),
      ));
    }
    // Leading blanks
    for (int i = 1; i < firstWeekday; i++) {
      cells.add(const SizedBox.shrink());
    }
    final today = DateTime.now();
    final todayKey = DateTime(today.year, today.month, today.day);
    for (int day = 1; day <= daysInMonth; day++) {
      final d = DateTime(month.year, month.month, day);
      final workouts = byDay[d] ?? const <CompletedWorkout>[];
      final isToday = d == todayKey;
      final hasPR = workouts.any((w) => _workoutHasPR(w));
      cells.add(_DayCell(
        day: day,
        trained: workouts.isNotEmpty,
        hasPR: hasPR,
        isToday: isToday,
        isFuture: d.isAfter(todayKey),
        onTap: workouts.isEmpty ? null : () => onTapDay(d, workouts),
        c: c,
      ));
    }
    return GridView.count(
      crossAxisCount: 7,
      mainAxisSpacing: 4,
      crossAxisSpacing: 4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 1.0,
      children: cells,
    );
  }

  static bool _workoutHasPR(CompletedWorkout w) {
    // Approximate: a workout "has a PR" if any set weight equals the
    // exercise's all-time max from history (within this workout's set list).
    final prs = WorkoutHistoryStore.allTimePRs;
    for (final ex in w.exercises) {
      final pr = prs[ex.name];
      if (pr == null) continue;
      final maxThisWorkout = ex.sets
          .where((s) => s.isDone && s.weight > 0)
          .fold<double>(0, (a, s) => a > s.weight ? a : s.weight);
      if (maxThisWorkout >= pr.weight && maxThisWorkout > 0) return true;
    }
    return false;
  }
}

class _DayCell extends StatelessWidget {
  final int day;
  final bool trained;
  final bool hasPR;
  final bool isToday;
  final bool isFuture;
  final VoidCallback? onTap;
  final VeltColors c;
  const _DayCell({
    required this.day,
    required this.trained,
    required this.hasPR,
    required this.isToday,
    required this.isFuture,
    required this.onTap,
    required this.c,
  });

  @override
  Widget build(BuildContext context) {
    final base = isFuture
        ? c.line
        : trained
            ? c.gold.withValues(alpha: 0.18)
            : c.paperHi;
    final border = isToday
        ? c.gold
        : trained
            ? c.gold.withValues(alpha: 0.55)
            : c.line;
    return Semantics(
      label: trained
          ? 'Day $day, trained${hasPR ? ', personal record' : ''}'
          : 'Day $day, rest',
      button: onTap != null,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          decoration: BoxDecoration(
            color: base,
            border: Border.all(color: border, width: isToday ? 1.5 : 1),
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Text(
                '$day',
                style: TextStyle(
                  fontFamily: 'IBM Plex Mono',
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: isFuture
                      ? c.inkMute
                      : trained
                          ? c.ink
                          : c.inkDim,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              if (hasPR)
                Positioned(
                  bottom: 4,
                  child: Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: c.gold,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  final VeltColors c;
  const _Legend({required this.c});
  @override
  Widget build(BuildContext context) {
    Widget chip(Color fill, Color border, String label) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: fill,
                border: Border.all(color: border),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(width: 8),
            Text(label,
                style: TextStyle(
                  fontFamily: 'IBM Plex Mono',
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                  color: c.inkDim,
                )),
          ],
        );
    return Wrap(
      spacing: 16,
      runSpacing: 10,
      children: [
        chip(c.gold.withValues(alpha: 0.18), c.gold.withValues(alpha: 0.55),
            'TRAINED'),
        chip(c.paperHi, c.line, 'REST'),
        Row(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(shape: BoxShape.circle, color: c.gold),
          ),
          const SizedBox(width: 8),
          Text('PR',
              style: TextStyle(
                fontFamily: 'IBM Plex Mono',
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
                color: c.inkDim,
              )),
        ]),
      ],
    );
  }
}

class _DayDetailSheet extends StatelessWidget {
  final DateTime day;
  final List<CompletedWorkout> workouts;
  const _DayDetailSheet({required this.day, required this.workouts});

  @override
  Widget build(BuildContext context) {
    final c = VeltColors.of(context);
    final totalVol = workouts.fold<double>(0, (a, w) => a + w.totalVolume);
    final totalSets = workouts.fold<int>(
        0,
        (a, w) =>
            a +
            w.exercises.fold<int>(
                0, (b, e) => b + e.sets.where((s) => s.isDone).length));
    return Container(
      decoration: BoxDecoration(
        color: c.paperHi,
        borderRadius:
            const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.fromLTRB(
          20, 14, 20, MediaQuery.of(context).padding.bottom + 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: c.line,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            _fmtDay(day),
            style: TextStyle(
              fontFamily: 'Inter Tight',
              fontFamilyFallback: const ['Inter'],
              fontSize: 22,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.6,
              color: c.ink,
            ),
          ),
          const SizedBox(height: 4),
          Text('${workouts.length} session${workouts.length == 1 ? '' : 's'} · '
              '$totalSets sets · ${WeightUnit.formatVolume(totalVol)}',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: c.inkDim,
              )),
          const SizedBox(height: 16),
          for (final w in workouts) ...[
            _SessionRow(workout: w, c: c),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }

  static String _fmtDay(DateTime d) {
    const m = ['Jan','Feb','Mar','Apr','May','Jun',
               'Jul','Aug','Sep','Oct','Nov','Dec'];
    return '${m[d.month - 1]} ${d.day}, ${d.year}';
  }
}

class _SessionRow extends StatelessWidget {
  final CompletedWorkout workout;
  final VeltColors c;
  const _SessionRow({required this.workout, required this.c});

  @override
  Widget build(BuildContext context) {
    final volStr = WeightUnit.formatVolume(workout.totalVolume);
    final mins = workout.elapsedSecs ~/ 60;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: c.paper,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.line),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(workout.routineName,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.2,
                      color: c.ink,
                    )),
                const SizedBox(height: 2),
                Text(
                    '${workout.exercises.length} lifts · $mins min · $volStr',
                    style: TextStyle(
                      fontFamily: 'IBM Plex Mono',
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                      color: c.inkDim,
                    )),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
