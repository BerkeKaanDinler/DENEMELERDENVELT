// VELT — Achievement system.
//
// 30+ badges across 5 categories (Consistency / Volume / PR / Variety /
// Milestone). Levels based on lifetime volume. Monthly challenges with
// progress tracking.
//
// Read-only — all data derived from WorkoutHistoryStore + PrefsService.

import 'package:flutter/material.dart';
import '../utils/weight_unit.dart';
import 'workout_history_store.dart';

class VeltAchievement {
  const VeltAchievement({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.category,
    required this.threshold,
  });
  final String id;
  final String title;
  final String description;
  final IconData icon;
  final VeltAchievementCategory category;
  /// Raw threshold — interpretation depends on category.
  final num threshold;
}

enum VeltAchievementCategory { consistency, volume, pr, variety, milestone }

class AchievementProgress {
  const AchievementProgress({
    required this.achievement,
    required this.current,
    required this.unlocked,
  });
  final VeltAchievement achievement;
  final num current;
  final bool unlocked;
  double get fraction =>
      achievement.threshold == 0 ? 1 : (current / achievement.threshold).clamp(0.0, 1.0);
}

class VeltLevel {
  const VeltLevel(this.name, this.minVolume, this.color);
  final String name;
  /// Min lifetime volume (kg) for this level.
  final num minVolume;
  final Color color;
}

class AchievementService {
  AchievementService._();

  // ── Badge catalogue ──────────────────────────────────────
  static const List<VeltAchievement> catalogue = [
    // Consistency — streak / sessions per week
    VeltAchievement(
      id: 'streak-3', title: 'On Fire',
      description: '3-day workout streak',
      icon: Icons.local_fire_department_rounded,
      category: VeltAchievementCategory.consistency, threshold: 3,
    ),
    VeltAchievement(
      id: 'streak-7', title: 'Iron Week',
      description: '7-day workout streak',
      icon: Icons.local_fire_department_rounded,
      category: VeltAchievementCategory.consistency, threshold: 7,
    ),
    VeltAchievement(
      id: 'streak-14', title: 'Two-Week Warrior',
      description: '14-day workout streak',
      icon: Icons.local_fire_department_rounded,
      category: VeltAchievementCategory.consistency, threshold: 14,
    ),
    VeltAchievement(
      id: 'streak-30', title: 'Iron Month',
      description: '30-day workout streak',
      icon: Icons.bolt_rounded,
      category: VeltAchievementCategory.consistency, threshold: 30,
    ),
    VeltAchievement(
      id: 'streak-100', title: 'Centurion',
      description: '100-day workout streak',
      icon: Icons.military_tech_rounded,
      category: VeltAchievementCategory.consistency, threshold: 100,
    ),
    VeltAchievement(
      id: 'sessions-10', title: 'First Ten',
      description: '10 workouts logged',
      icon: Icons.fitness_center_rounded,
      category: VeltAchievementCategory.consistency, threshold: 10,
    ),
    VeltAchievement(
      id: 'sessions-50', title: 'Half Century',
      description: '50 workouts logged',
      icon: Icons.fitness_center_rounded,
      category: VeltAchievementCategory.consistency, threshold: 50,
    ),
    VeltAchievement(
      id: 'sessions-100', title: 'Triple Digits',
      description: '100 workouts logged',
      icon: Icons.fitness_center_rounded,
      category: VeltAchievementCategory.consistency, threshold: 100,
    ),
    VeltAchievement(
      id: 'sessions-365', title: 'Year of Iron',
      description: '365 workouts logged',
      icon: Icons.shield_rounded,
      category: VeltAchievementCategory.consistency, threshold: 365,
    ),

    // Volume — lifetime kg lifted
    VeltAchievement(
      id: 'volume-5k', title: 'Lifter',
      description: 'Lift 5,000 kg total',
      icon: Icons.show_chart_rounded,
      category: VeltAchievementCategory.volume, threshold: 5000,
    ),
    VeltAchievement(
      id: 'volume-25k', title: 'Plate Mover',
      description: 'Lift 25,000 kg total',
      icon: Icons.show_chart_rounded,
      category: VeltAchievementCategory.volume, threshold: 25000,
    ),
    VeltAchievement(
      id: 'volume-100k', title: 'Iron Hauler',
      description: 'Lift 100,000 kg total',
      icon: Icons.trending_up_rounded,
      category: VeltAchievementCategory.volume, threshold: 100000,
    ),
    VeltAchievement(
      id: 'volume-500k', title: 'Beast Mode',
      description: 'Lift 500,000 kg total',
      icon: Icons.workspace_premium_rounded,
      category: VeltAchievementCategory.volume, threshold: 500000,
    ),
    VeltAchievement(
      id: 'volume-1m', title: 'Million Club',
      description: 'Lift 1,000,000 kg total',
      icon: Icons.diamond_rounded,
      category: VeltAchievementCategory.volume, threshold: 1000000,
    ),

    // PR — personal records hit
    VeltAchievement(
      id: 'pr-1', title: 'First PR',
      description: 'Hit your first personal record',
      icon: Icons.emoji_events_rounded,
      category: VeltAchievementCategory.pr, threshold: 1,
    ),
    VeltAchievement(
      id: 'pr-5', title: 'PR Hunter',
      description: '5 personal records set',
      icon: Icons.emoji_events_rounded,
      category: VeltAchievementCategory.pr, threshold: 5,
    ),
    VeltAchievement(
      id: 'pr-25', title: 'Record Smasher',
      description: '25 personal records set',
      icon: Icons.emoji_events_rounded,
      category: VeltAchievementCategory.pr, threshold: 25,
    ),
    VeltAchievement(
      id: 'pr-100', title: 'PR Machine',
      description: '100 personal records set',
      icon: Icons.emoji_events_rounded,
      category: VeltAchievementCategory.pr, threshold: 100,
    ),

    // Variety — distinct exercises
    VeltAchievement(
      id: 'variety-5', title: 'Explorer',
      description: 'Try 5 different exercises',
      icon: Icons.travel_explore_rounded,
      category: VeltAchievementCategory.variety, threshold: 5,
    ),
    VeltAchievement(
      id: 'variety-20', title: 'Well Rounded',
      description: 'Try 20 different exercises',
      icon: Icons.dataset_rounded,
      category: VeltAchievementCategory.variety, threshold: 20,
    ),
    VeltAchievement(
      id: 'variety-50', title: 'Exercise Library Master',
      description: 'Try 50 different exercises',
      icon: Icons.library_books_rounded,
      category: VeltAchievementCategory.variety, threshold: 50,
    ),
    VeltAchievement(
      id: 'variety-all', title: 'Completionist',
      description: 'Try all 90 exercises',
      icon: Icons.workspace_premium_rounded,
      category: VeltAchievementCategory.variety, threshold: 90,
    ),

    // Milestone — sets done, time in gym
    VeltAchievement(
      id: 'sets-100', title: 'Hundred Sets',
      description: '100 sets completed',
      icon: Icons.checklist_rounded,
      category: VeltAchievementCategory.milestone, threshold: 100,
    ),
    VeltAchievement(
      id: 'sets-1000', title: 'Thousand Sets',
      description: '1,000 sets completed',
      icon: Icons.checklist_rounded,
      category: VeltAchievementCategory.milestone, threshold: 1000,
    ),
    VeltAchievement(
      id: 'time-10h', title: 'Time Under Tension',
      description: '10 hours in the gym',
      icon: Icons.timer_rounded,
      category: VeltAchievementCategory.milestone, threshold: 10 * 60, // mins
    ),
    VeltAchievement(
      id: 'time-100h', title: 'Gym Rat',
      description: '100 hours in the gym',
      icon: Icons.timer_rounded,
      category: VeltAchievementCategory.milestone, threshold: 100 * 60,
    ),
    VeltAchievement(
      id: 'time-500h', title: 'Living There',
      description: '500 hours in the gym',
      icon: Icons.event_available_rounded,
      category: VeltAchievementCategory.milestone, threshold: 500 * 60,
    ),
    VeltAchievement(
      id: 'early-bird', title: 'Early Bird',
      description: 'Complete a workout before 7 AM',
      icon: Icons.wb_sunny_rounded,
      category: VeltAchievementCategory.milestone, threshold: 1,
    ),
    VeltAchievement(
      id: 'night-owl', title: 'Night Owl',
      description: 'Complete a workout after 10 PM',
      icon: Icons.nightlight_round,
      category: VeltAchievementCategory.milestone, threshold: 1,
    ),
    VeltAchievement(
      id: 'weekend-warrior', title: 'Weekend Warrior',
      description: 'Train on a Saturday and Sunday in the same week',
      icon: Icons.weekend_rounded,
      category: VeltAchievementCategory.milestone, threshold: 1,
    ),
  ];

  // ── Levels (based on lifetime volume in kg) ──────────────
  static const List<VeltLevel> levels = [
    VeltLevel('Rookie',     0,        Color(0xFF94A3B8)),
    VeltLevel('Trainee',    1000,     Color(0xFF22C55E)),
    VeltLevel('Lifter',     10000,    Color(0xFF38BDF8)),
    VeltLevel('Athlete',    50000,    Color(0xFFD97706)),
    VeltLevel('Beast',      250000,   Color(0xFFEF4444)),
    VeltLevel('Legend',     1000000,  Color(0xFFA855F7)),
    VeltLevel('Mythic',     5000000,  Color(0xFFF59E0B)),
  ];

  static VeltLevel levelForVolume(num volume) {
    var current = levels.first;
    for (final l in levels) {
      if (volume >= l.minVolume) current = l;
    }
    return current;
  }

  /// Returns the *next* level (or current if at max).
  static VeltLevel nextLevel(num volume) {
    final i = levels.indexWhere((l) => volume < l.minVolume);
    if (i < 0) return levels.last;
    return levels[i];
  }

  /// 0..1 fraction toward the next level.
  static double levelProgress(num volume) {
    final cur = levelForVolume(volume);
    final nxt = nextLevel(volume);
    if (cur == nxt) return 1.0;
    final span = nxt.minVolume - cur.minVolume;
    if (span <= 0) return 1.0;
    return ((volume - cur.minVolume) / span).clamp(0.0, 1.0);
  }

  /// String helper for "Volume to next level" UI.
  static String volumeToNext(num volume) {
    final nxt = nextLevel(volume);
    final cur = levelForVolume(volume);
    if (nxt == cur) return 'Max level reached';
    final remaining = nxt.minVolume - volume;
    return '${WeightUnit.formatVolume(remaining.toDouble())} to ${nxt.name}';
  }

  // ── Live progress computation ────────────────────────────
  static List<AchievementProgress> computeAll() {
    final history = WorkoutHistoryStore.history.value;
    final totalSets = history.fold<int>(0, (a, w) => a + w.doneSets);
    final totalMinutes =
        history.fold<int>(0, (a, w) => a + w.elapsedSecs ~/ 60);
    final totalVolume =
        history.fold<double>(0, (a, w) => a + w.totalVolume);
    final streak = WorkoutHistoryStore.currentStreak;
    final prCount = WorkoutHistoryStore.allTimePRs.length;

    final distinctExercises = <String>{};
    bool hasEarly = false;
    bool hasLate = false;
    final weekendDays = <int, Set<int>>{}; // week-of-year → {6=Sat, 7=Sun}

    for (final w in history) {
      for (final ex in w.exercises) {
        distinctExercises.add(ex.name);
      }
      final h = w.completedAt.hour;
      if (h < 7) hasEarly = true;
      if (h >= 22) hasLate = true;
      final weekday = w.completedAt.weekday; // 6=Sat, 7=Sun
      if (weekday == 6 || weekday == 7) {
        final wk = _weekOfYear(w.completedAt);
        weekendDays.putIfAbsent(wk, () => <int>{}).add(weekday);
      }
    }
    final hasWeekendDouble =
        weekendDays.values.any((days) => days.contains(6) && days.contains(7));

    final result = <AchievementProgress>[];
    for (final a in catalogue) {
      final current = switch (a.id) {
        // Consistency
        'streak-3' || 'streak-7' || 'streak-14' || 'streak-30' || 'streak-100'
            => streak,
        'sessions-10' || 'sessions-50' || 'sessions-100' || 'sessions-365'
            => history.length,
        // Volume
        'volume-5k' || 'volume-25k' || 'volume-100k' || 'volume-500k' ||
                'volume-1m'
            => totalVolume,
        // PR
        'pr-1' || 'pr-5' || 'pr-25' || 'pr-100' => prCount,
        // Variety
        'variety-5' || 'variety-20' || 'variety-50' || 'variety-all'
            => distinctExercises.length,
        // Milestone
        'sets-100' || 'sets-1000' => totalSets,
        'time-10h' || 'time-100h' || 'time-500h' => totalMinutes,
        'early-bird' => hasEarly ? 1 : 0,
        'night-owl' => hasLate ? 1 : 0,
        'weekend-warrior' => hasWeekendDouble ? 1 : 0,
        _ => 0,
      };
      result.add(AchievementProgress(
        achievement: a,
        current: current,
        unlocked: current >= a.threshold,
      ));
    }
    return result;
  }

  static int unlockedCount() =>
      computeAll().where((p) => p.unlocked).length;

  static int _weekOfYear(DateTime d) {
    final start = DateTime(d.year, 1, 1);
    return ((d.difference(start).inDays + start.weekday) / 7).floor();
  }

  // ── Monthly challenge ────────────────────────────────────
  /// Returns the current month's challenge with live progress.
  static MonthlyChallenge currentChallenge() {
    final now = DateTime.now();
    // Static cycle: month-of-year → challenge spec
    final spec = _monthlyChallenges[now.month - 1];
    final monthStart = DateTime(now.year, now.month, 1);
    final history = WorkoutHistoryStore.history.value
        .where((w) => w.completedAt.isAfter(monthStart))
        .toList();
    num current = 0;
    switch (spec.kind) {
      case MonthlyChallengeKind.workouts:
        current = history.length;
      case MonthlyChallengeKind.volume:
        current = history.fold<double>(0, (a, w) => a + w.totalVolume);
      case MonthlyChallengeKind.sets:
        current = history.fold<int>(0, (a, w) => a + w.doneSets);
    }
    return MonthlyChallenge(
      title: spec.title,
      description: spec.description,
      icon: spec.icon,
      kind: spec.kind,
      target: spec.target,
      current: current,
      monthLabel: _monthNames[now.month - 1],
    );
  }
}

enum MonthlyChallengeKind { workouts, volume, sets }

class _MonthlyChallengeSpec {
  const _MonthlyChallengeSpec({
    required this.title,
    required this.description,
    required this.icon,
    required this.kind,
    required this.target,
  });
  final String title;
  final String description;
  final IconData icon;
  final MonthlyChallengeKind kind;
  final num target;
}

class MonthlyChallenge {
  const MonthlyChallenge({
    required this.title,
    required this.description,
    required this.icon,
    required this.kind,
    required this.target,
    required this.current,
    required this.monthLabel,
  });
  final String title;
  final String description;
  final IconData icon;
  final MonthlyChallengeKind kind;
  final num target;
  final num current;
  final String monthLabel;

  double get fraction => target == 0 ? 1 : (current / target).clamp(0.0, 1.0);
  bool get completed => current >= target;
}

const _monthlyChallenges = <_MonthlyChallengeSpec>[
  _MonthlyChallengeSpec(
    title: 'January Reset',
    description: 'Complete 12 workouts this month',
    icon: Icons.refresh_rounded,
    kind: MonthlyChallengeKind.workouts, target: 12,
  ),
  _MonthlyChallengeSpec(
    title: 'February Volume',
    description: 'Lift 20,000 kg total',
    icon: Icons.show_chart_rounded,
    kind: MonthlyChallengeKind.volume, target: 20000,
  ),
  _MonthlyChallengeSpec(
    title: 'March Madness',
    description: '500 sets completed',
    icon: Icons.checklist_rounded,
    kind: MonthlyChallengeKind.sets, target: 500,
  ),
  _MonthlyChallengeSpec(
    title: 'Spring Build',
    description: 'Complete 16 workouts',
    icon: Icons.eco_rounded,
    kind: MonthlyChallengeKind.workouts, target: 16,
  ),
  _MonthlyChallengeSpec(
    title: 'May Mass',
    description: 'Lift 30,000 kg total',
    icon: Icons.trending_up_rounded,
    kind: MonthlyChallengeKind.volume, target: 30000,
  ),
  _MonthlyChallengeSpec(
    title: 'June Push',
    description: '700 sets completed',
    icon: Icons.bolt_rounded,
    kind: MonthlyChallengeKind.sets, target: 700,
  ),
  _MonthlyChallengeSpec(
    title: 'July Heat',
    description: 'Complete 20 workouts',
    icon: Icons.wb_sunny_rounded,
    kind: MonthlyChallengeKind.workouts, target: 20,
  ),
  _MonthlyChallengeSpec(
    title: 'August Grind',
    description: 'Lift 40,000 kg total',
    icon: Icons.fitness_center_rounded,
    kind: MonthlyChallengeKind.volume, target: 40000,
  ),
  _MonthlyChallengeSpec(
    title: 'September Strength',
    description: '800 sets completed',
    icon: Icons.shield_rounded,
    kind: MonthlyChallengeKind.sets, target: 800,
  ),
  _MonthlyChallengeSpec(
    title: 'October Iron',
    description: 'Complete 18 workouts',
    icon: Icons.local_fire_department_rounded,
    kind: MonthlyChallengeKind.workouts, target: 18,
  ),
  _MonthlyChallengeSpec(
    title: 'November Power',
    description: 'Lift 35,000 kg total',
    icon: Icons.bolt_rounded,
    kind: MonthlyChallengeKind.volume, target: 35000,
  ),
  _MonthlyChallengeSpec(
    title: 'December Finish',
    description: 'Complete 15 workouts',
    icon: Icons.emoji_events_rounded,
    kind: MonthlyChallengeKind.workouts, target: 15,
  ),
];

const _monthNames = [
  'JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN',
  'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC',
];
