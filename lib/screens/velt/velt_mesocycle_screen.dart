// VELT — Mesocycle Calendar
//
// 4-week training block view: accumulate → intensify → peak → deload.
// Each week is a row of 7 cells, color-coded by intent (work/rest/peak/
// deload). Today is highlighted. Tap a day → routine preview + start CTA.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/routine.dart';
import '../../models/workout.dart';
import '../../services/mesocycle_service.dart';
import '../../services/prefs_service.dart';
import '../../services/routine_store.dart';
import '../../theme/velt_tokens.dart';
import '../../widgets/velt/components.dart' as v;

class VeltMesocycleScreen extends StatefulWidget {
  const VeltMesocycleScreen({super.key, this.onStartWorkout});
  final void Function(String name, List<WorkoutExercise> exercises)?
      onStartWorkout;

  @override
  State<VeltMesocycleScreen> createState() => _VeltMesocycleScreenState();
}

class _VeltMesocycleScreenState extends State<VeltMesocycleScreen> {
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
          label: 'Close mesocycle',
          button: true,
          child: IconButton(
            icon: Icon(Icons.close, color: c.ink),
            onPressed: () => Navigator.pop(context),
          ),
        ),
      ),
      body: ValueListenableBuilder<List<Routine>>(
        valueListenable: RoutineStore.routines,
        builder: (_, routines, __) {
          final plan = MesocycleService.buildPlan(
            routineIds: routines.map((r) => r.id).toList(),
          );
          return ListView(
            padding: const EdgeInsets.only(bottom: 32),
            children: [
              const v.Header(
                eyebrow: 'Block · 4 weeks',
                title: 'Mesocycle.',
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _PhaseLegend(c: c),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _FrequencyChip(
                  current: plan.weeklyFrequency,
                  onChange: (v) async {
                    await PrefsService.setWeeklyTrainingDays(v);
                    if (mounted) setState(() {});
                  },
                  c: c,
                ),
              ),
              const SizedBox(height: 18),
              for (int w = 0; w < 4; w++)
                _WeekRow(
                  weekIndex: w,
                  days: plan.days.sublist(w * 7, w * 7 + 7),
                  currentDayIndex: plan.currentDayIndex,
                  routines: routines,
                  c: c,
                  onTapDay: (d) => _showDay(context, d, routines),
                ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _BlockSummary(plan: plan, c: c),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showDay(
      BuildContext context, MesoDay day, List<Routine> routines) {
    HapticFeedback.selectionClick();
    final routine = day.routineId == null
        ? null
        : routines.cast<Routine?>().firstWhere(
              (r) => r?.id == day.routineId,
              orElse: () => null,
            );
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _DaySheet(
        day: day,
        routine: routine,
        onStart: widget.onStartWorkout == null || routine == null
            ? null
            : () {
                Navigator.pop(context);
                widget.onStartWorkout!(routine.name, routine.exercises);
              },
      ),
    );
  }
}

class _PhaseLegend extends StatelessWidget {
  final VeltColors c;
  const _PhaseLegend({required this.c});
  @override
  Widget build(BuildContext context) {
    Widget phase(String label, Color color) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color,
              ),
            ),
            const SizedBox(width: 6),
            Text(label,
                style: TextStyle(
                  fontFamily: 'IBM Plex Mono',
                  fontSize: 9.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.4,
                  color: c.inkDim,
                )),
          ],
        );
    return Wrap(
      spacing: 14,
      runSpacing: 8,
      children: [
        phase('ACCUMULATE', c.gold.withValues(alpha: 0.45)),
        phase('INTENSIFY', c.gold.withValues(alpha: 0.7)),
        phase('PEAK', c.gold),
        phase('DELOAD', c.inkDim),
      ],
    );
  }
}

class _FrequencyChip extends StatelessWidget {
  final int current;
  final void Function(int) onChange;
  final VeltColors c;
  const _FrequencyChip({
    required this.current,
    required this.onChange,
    required this.c,
  });
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text('FREQUENCY',
            style: TextStyle(
              fontFamily: 'IBM Plex Mono',
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.4,
              color: c.gold,
            )),
        const SizedBox(width: 10),
        for (int n = 3; n <= 6; n++) ...[
          InkWell(
            onTap: () => onChange(n),
            borderRadius: BorderRadius.circular(999),
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: current == n ? c.gold : Colors.transparent,
                border: Border.all(color: c.line),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '$n/wk',
                style: TextStyle(
                  fontFamily: 'IBM Plex Mono',
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: current == n ? c.goldInk : c.inkDim,
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
        ],
      ],
    );
  }
}

class _WeekRow extends StatelessWidget {
  final int weekIndex;
  final List<MesoDay> days;
  final int currentDayIndex;
  final List<Routine> routines;
  final VeltColors c;
  final void Function(MesoDay) onTapDay;
  const _WeekRow({
    required this.weekIndex,
    required this.days,
    required this.currentDayIndex,
    required this.routines,
    required this.c,
    required this.onTapDay,
  });

  static const _phaseLabels = ['ACCUMULATE', 'INTENSIFY', 'PEAK', 'DELOAD'];
  static const _dowLabels = ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('WK ${weekIndex + 1}',
                  style: TextStyle(
                    fontFamily: 'IBM Plex Mono',
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.4,
                    color: c.gold,
                  )),
              const SizedBox(width: 8),
              Text(_phaseLabels[weekIndex],
                  style: TextStyle(
                    fontFamily: 'IBM Plex Mono',
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.4,
                    color: c.inkDim,
                  )),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (int i = 0; i < 7; i++) ...[
                Expanded(
                  child: _DayCell(
                    day: days[i],
                    dowLabel: _dowLabels[i],
                    isToday: days[i].dayIndex == currentDayIndex,
                    c: c,
                    onTap: () => onTapDay(days[i]),
                  ),
                ),
                if (i < 6) const SizedBox(width: 4),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  final MesoDay day;
  final String dowLabel;
  final bool isToday;
  final VeltColors c;
  final VoidCallback onTap;
  const _DayCell({
    required this.day,
    required this.dowLabel,
    required this.isToday,
    required this.c,
    required this.onTap,
  });

  Color _intentColor() {
    switch (day.intent) {
      case MesoIntent.rest:
        return c.paperHi;
      case MesoIntent.accumulate:
        return c.gold.withValues(alpha: 0.18);
      case MesoIntent.intensify:
        return c.gold.withValues(alpha: 0.35);
      case MesoIntent.peak:
        return c.gold;
      case MesoIntent.deload:
        return c.inkDim.withValues(alpha: 0.2);
    }
  }

  @override
  Widget build(BuildContext context) {
    final fill = _intentColor();
    final isPeak = day.intent == MesoIntent.peak;
    return Semantics(
      label: '$dowLabel, ${day.intensityLabel}',
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          height: 56,
          decoration: BoxDecoration(
            color: fill,
            border: Border.all(
              color: isToday ? c.gold : c.line,
              width: isToday ? 1.5 : 1,
            ),
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(dowLabel,
                  style: TextStyle(
                    fontFamily: 'IBM Plex Mono',
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                    color: isPeak ? c.goldInk : c.inkDim,
                  )),
              const SizedBox(height: 2),
              Text(
                day.isRest ? '—' : day.intensityLabel.split(' ').first,
                style: TextStyle(
                  fontFamily: 'IBM Plex Mono',
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: isPeak ? c.goldInk : c.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BlockSummary extends StatelessWidget {
  final MesocyclePlan plan;
  final VeltColors c;
  const _BlockSummary({required this.plan, required this.c});

  @override
  Widget build(BuildContext context) {
    final trainingDays = plan.days.where((d) => !d.isRest).length;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: c.paperHi,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.line),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('BLOCK · 4 WEEKS',
                    style: TextStyle(
                      fontFamily: 'IBM Plex Mono',
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.4,
                      color: c.gold,
                    )),
                const SizedBox(height: 4),
                Text('$trainingDays training days · 1 deload week',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: c.ink,
                    )),
              ],
            ),
          ),
          Text('${plan.currentWeekIndex + 1}/4',
              style: TextStyle(
                fontFamily: 'IBM Plex Mono',
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: c.gold,
                fontFeatures: const [FontFeature.tabularFigures()],
              )),
        ],
      ),
    );
  }
}

class _DaySheet extends StatelessWidget {
  final MesoDay day;
  final Routine? routine;
  final VoidCallback? onStart;
  const _DaySheet({
    required this.day,
    required this.routine,
    required this.onStart,
  });

  @override
  Widget build(BuildContext context) {
    final c = VeltColors.of(context);
    return Container(
      decoration: BoxDecoration(
        color: c.paperHi,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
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
          const SizedBox(height: 16),
          Text('WK ${day.weekIndex + 1} · DAY ${day.dayIndex % 7 + 1}',
              style: TextStyle(
                fontFamily: 'IBM Plex Mono',
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.6,
                color: c.gold,
              )),
          const SizedBox(height: 8),
          Text(
            day.isRest ? 'Rest day.' : (routine?.name ?? day.intensityLabel),
            style: TextStyle(
              fontFamily: 'Inter Tight',
              fontFamilyFallback: const ['Inter'],
              fontSize: 28,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.6,
              color: c.ink,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            day.isRest
                ? 'Recovery is built into the block. Walk, mobilise, eat to maintenance.'
                : '${day.intensityLabel} · ${routine?.exercises.length ?? 0} lifts',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 13,
              fontWeight: FontWeight.w500,
              height: 1.4,
              color: c.inkDim,
            ),
          ),
          if (!day.isRest && routine != null) ...[
            const SizedBox(height: 18),
            for (final ex in routine!.exercises.take(5))
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: c.gold,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(ex.name,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: c.ink,
                          )),
                    ),
                    Text('${ex.sets.length} sets',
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
            const SizedBox(height: 16),
            if (onStart != null)
              SizedBox(
                width: double.infinity,
                child: Material(
                  color: c.gold,
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    onTap: onStart,
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      height: 50,
                      alignment: Alignment.center,
                      child: Text(
                        'Start session',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          color: c.goldInk,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
