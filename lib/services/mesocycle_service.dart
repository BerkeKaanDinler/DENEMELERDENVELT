// VELT — Mesocycle planner.
//
// A mesocycle is a 4-week training block with progressive intensity:
//   week 1: accumulation (volume + technique)
//   week 2: intensification (heavier load, lower reps)
//   week 3: realization (peak strength)
//   week 4: deload (recovery — 60% volume)
//
// Output is a list of 28 day-cells, each tagged with intent (rest/work/peak),
// driving the Mesocycle calendar UI in `velt_mesocycle_screen.dart`.

import 'prefs_service.dart';

enum MesoIntent { rest, accumulate, intensify, peak, deload }

class MesoDay {
  const MesoDay({
    required this.dayIndex,
    required this.weekIndex,
    required this.intent,
    required this.routineId,
    required this.intensityLabel,
  });
  final int dayIndex; // 0..27
  final int weekIndex; // 0..3
  final MesoIntent intent;
  final String? routineId; // null = rest
  final String intensityLabel; // e.g. "RPE 7" / "RPE 9" / "DELOAD"

  bool get isRest => intent == MesoIntent.rest;
  bool get isPeak => intent == MesoIntent.peak;
}

class MesocyclePlan {
  const MesocyclePlan({
    required this.startDate,
    required this.weeklyFrequency,
    required this.routineIds,
    required this.days,
  });
  final DateTime startDate;
  final int weeklyFrequency; // 3-6
  final List<String> routineIds;
  final List<MesoDay> days; // length 28

  int get currentDayIndex {
    final today = DateTime.now();
    final start =
        DateTime(startDate.year, startDate.month, startDate.day);
    final delta = today.difference(start).inDays;
    return delta.clamp(0, 27);
  }

  int get currentWeekIndex => (currentDayIndex / 7).floor();
}

class MesocycleService {
  MesocycleService._();

  /// Builds a 4-week plan from the user's routines + training frequency.
  /// Pure function — no persistence. The Mesocycle screen calls this on
  /// every build (it's cheap) so frequency changes reflect immediately.
  static MesocyclePlan buildPlan({
    DateTime? startDate,
    int? weeklyFrequency,
    List<String>? routineIds,
  }) {
    final start = startDate ?? _mondayOfThisWeek();
    final freq = weeklyFrequency ??
        PrefsService.weeklyTrainingDays ??
        4;
    final ids = routineIds ?? <String>[];

    final days = <MesoDay>[];
    for (int d = 0; d < 28; d++) {
      final week = (d / 7).floor();
      final dow = d % 7; // 0=Mon
      final isTrain = _isTrainingDay(dow, freq);
      final intent = _intentForWeek(week, isTrain);
      final intensity = _intensityLabel(intent);
      final routineId = isTrain && ids.isNotEmpty
          ? ids[d % ids.length]
          : null;
      days.add(MesoDay(
        dayIndex: d,
        weekIndex: week,
        intent: intent,
        routineId: routineId,
        intensityLabel: intensity,
      ));
    }

    return MesocyclePlan(
      startDate: start,
      weeklyFrequency: freq,
      routineIds: ids,
      days: days,
    );
  }

  static DateTime _mondayOfThisWeek() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return today.subtract(Duration(days: today.weekday - 1));
  }

  /// Pick training days such that they're spread evenly across the week.
  /// 3/week → Mon, Wed, Fri.  4/week → Mon, Tue, Thu, Fri.
  /// 5/week → Mon, Tue, Wed, Fri, Sat.  6/week → all but Sun.
  static bool _isTrainingDay(int dow, int freq) {
    switch (freq.clamp(2, 6)) {
      case 2:
        return dow == 0 || dow == 3; // Mon, Thu
      case 3:
        return dow == 0 || dow == 2 || dow == 4; // Mon, Wed, Fri
      case 4:
        return dow == 0 || dow == 1 || dow == 3 || dow == 4;
      case 5:
        return dow == 0 || dow == 1 || dow == 2 || dow == 4 || dow == 5;
      case 6:
        return dow != 6; // not Sunday
      default:
        return false;
    }
  }

  static MesoIntent _intentForWeek(int week, bool isTrain) {
    if (!isTrain) return MesoIntent.rest;
    switch (week) {
      case 0:
        return MesoIntent.accumulate;
      case 1:
        return MesoIntent.intensify;
      case 2:
        return MesoIntent.peak;
      case 3:
        return MesoIntent.deload;
      default:
        return MesoIntent.accumulate;
    }
  }

  static String _intensityLabel(MesoIntent intent) {
    switch (intent) {
      case MesoIntent.rest:
        return 'REST';
      case MesoIntent.accumulate:
        return 'RPE 7';
      case MesoIntent.intensify:
        return 'RPE 8';
      case MesoIntent.peak:
        return 'RPE 9-10';
      case MesoIntent.deload:
        return 'DELOAD · 60%';
    }
  }
}
