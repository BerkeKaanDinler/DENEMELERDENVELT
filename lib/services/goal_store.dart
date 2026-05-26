// VELT — Lift goal tracking.
//
// User sets a target weight for a specific exercise (e.g. Bench 100 kg).
// Service stores the target and computes progress vs current PR.

import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'prefs_service.dart';
import 'workout_history_store.dart';

class LiftGoal {
  const LiftGoal({
    required this.exerciseName,
    required this.targetKg,
    DateTime? setAt,
  }) : setAt = setAt;
  final String exerciseName;
  final double targetKg;
  final DateTime? setAt;

  Map<String, dynamic> toJson() => {
        'exerciseName': exerciseName,
        'targetKg': targetKg,
        if (setAt != null) 'setAt': setAt!.millisecondsSinceEpoch,
      };

  factory LiftGoal.fromJson(Map<String, dynamic> j) => LiftGoal(
        exerciseName: j['exerciseName'] as String,
        targetKg: (j['targetKg'] as num).toDouble(),
        setAt: j['setAt'] is int
            ? DateTime.fromMillisecondsSinceEpoch(j['setAt'] as int)
            : null,
      );
}

class LiftGoalProgress {
  const LiftGoalProgress({
    required this.goal,
    required this.currentKg,
  });
  final LiftGoal goal;
  final double currentKg;
  double get fraction => goal.targetKg <= 0
      ? 0
      : (currentKg / goal.targetKg).clamp(0.0, 1.0);
  double get remainingKg =>
      (goal.targetKg - currentKg).clamp(0.0, double.infinity);
  bool get reached => currentKg >= goal.targetKg;
}

class GoalStore {
  GoalStore._();
  static final goals = ValueNotifier<List<LiftGoal>>([]);

  static const _kKey = 'lift_goals';

  static Future<void> init() async {
    final raw = PrefsService.getNote(_kKey);
    if (raw == null) return;
    try {
      final list = jsonDecode(raw) as List;
      goals.value = list
          .map((e) => LiftGoal.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {}
  }

  static Future<void> _persist() async {
    final json = jsonEncode(goals.value.map((g) => g.toJson()).toList());
    await PrefsService.setNote(_kKey, json);
  }

  static Future<void> upsert(LiftGoal goal) async {
    final list = [...goals.value];
    final i = list.indexWhere((g) => g.exerciseName == goal.exerciseName);
    if (i >= 0) {
      list[i] = goal;
    } else {
      list.add(goal);
    }
    goals.value = list;
    await _persist();
  }

  static Future<void> remove(String exerciseName) async {
    goals.value =
        goals.value.where((g) => g.exerciseName != exerciseName).toList();
    await _persist();
  }

  /// Returns progress for every active goal, sorted by closest-to-target first.
  static List<LiftGoalProgress> activeWithProgress() {
    final prs = WorkoutHistoryStore.allTimePRs;
    final result = <LiftGoalProgress>[];
    for (final g in goals.value) {
      final current = prs[g.exerciseName]?.weight ?? 0;
      result.add(LiftGoalProgress(goal: g, currentKg: current));
    }
    result.sort((a, b) => b.fraction.compareTo(a.fraction));
    return result;
  }
}
