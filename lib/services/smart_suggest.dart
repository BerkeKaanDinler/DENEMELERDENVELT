// VELT — Smart workout suggestion.
//
// Scans recent history → finds which muscle groups are "due" (longest gap
// since last trained) → suggests one. Drives the Home screen "Suggested
// next" card and the post-rest-day push notification.
//
// Also seeds a starter session for new users based on onboarding answers
// (fitnessGoal + experienceLevel).

import '../data/exercise_library.dart';
import '../models/workout.dart' show WorkoutExercise;
import '../widgets/set_row.dart' show SetRowData, SetType;
import 'prefs_service.dart';
import 'workout_history_store.dart';

class SmartSuggestion {
  const SmartSuggestion({
    required this.muscle,
    required this.daysSinceLastTrained,
    required this.reason,
  });
  final String muscle;
  final int daysSinceLastTrained;
  final String reason;
}

class SmartSuggest {
  SmartSuggest._();

  // Major muscle groups we track for recovery.
  static const _majorMuscles = [
    'Chest',
    'Back',
    'Shoulders',
    'Quads',
    'Hamstrings',
    'Glutes',
    'Biceps',
    'Triceps',
  ];

  /// Returns the muscle group most due for training. Null if we have no
  /// history yet (let user pick freely).
  static SmartSuggestion? suggest() {
    final history = WorkoutHistoryStore.history.value;
    if (history.isEmpty) return null;

    final now = DateTime.now();
    final lastSeen = <String, DateTime>{};
    for (final w in history) {
      for (final ex in w.exercises) {
        final m = ex.muscle;
        if (!_majorMuscles.contains(m)) continue;
        final hasDone = ex.sets.any((s) => s.isDone);
        if (!hasDone) continue;
        final cur = lastSeen[m];
        if (cur == null || w.completedAt.isAfter(cur)) {
          lastSeen[m] = w.completedAt;
        }
      }
    }

    // Pick muscle with largest gap (or never trained = max).
    String? best;
    int bestDays = -1;
    for (final m in _majorMuscles) {
      final last = lastSeen[m];
      final days = last == null
          ? 999
          : now.difference(last).inDays;
      if (days > bestDays) {
        best = m;
        bestDays = days;
      }
    }

    if (best == null) return null;
    final reason = bestDays >= 7
        ? "$best — hasn't been trained in $bestDays days"
        : bestDays >= 4
            ? "$best — fully recovered ($bestDays days off)"
            : bestDays == 0
                ? "$best — light volume to round out the day"
                : "$best — $bestDays days since last hit";
    return SmartSuggestion(
      muscle: best,
      daysSinceLastTrained: bestDays,
      reason: reason,
    );
  }

  /// Builds a starter session for new users with no routines and no history.
  /// Picks 4-5 compound lifts ordered by primary muscle, scaled to experience.
  /// Drives Home plan-hero card before first workout exists.
  static StarterSession? starterSession() {
    if (kExerciseLibrary.isEmpty) return null;

    final goal = PrefsService.fitnessGoal.toLowerCase();
    final exp = PrefsService.experienceLevel.toLowerCase();

    // Goal → focus muscles (in pick order)
    final focus = switch (goal) {
      final g when g.contains('strength') =>
        const ['Quads', 'Back', 'Chest', 'Shoulders'],
      final g when g.contains('endurance') =>
        const ['Quads', 'Hamstrings', 'Back', 'Core', 'Calves'],
      final g when g.contains('lose') || g.contains('fat') =>
        const ['Quads', 'Back', 'Chest', 'Glutes', 'Core'],
      _ => const ['Chest', 'Back', 'Shoulders', 'Quads', 'Biceps'], // Build muscle (default)
    };

    // Pick the first compound lift per muscle.
    final picks = <VeltExercise>[];
    final seenIds = <String>{};
    for (final m in focus) {
      VeltExercise? pick;
      for (final e in kExerciseLibrary) {
        if (e.muscle != m) continue;
        if (e.mechanic.toLowerCase() != 'compound') continue;
        if (seenIds.contains(e.id)) continue;
        pick = e;
        break;
      }
      // Fallback: any exercise for muscle
      pick ??= kExerciseLibrary.firstWhere(
        (e) => e.muscle == m && !seenIds.contains(e.id),
        orElse: () => kExerciseLibrary.first,
      );
      picks.add(pick);
      seenIds.add(pick.id);
      if (picks.length >= 5) break;
    }

    // Sets scale with experience
    final setCount = exp.contains('beginner')
        ? 3
        : exp.contains('advanced')
            ? 5
            : 4;
    final repsTarget = goal.contains('strength') ? 5 : 8;

    final exercises = picks
        .map((e) => WorkoutExercise(
              id: e.id,
              name: e.name,
              muscle: e.muscle,
              equipment: e.equipment,
              sets: List.generate(setCount, (i) {
                final isWarmup = i == 0 && setCount >= 4;
                return SetRowData(
                  index: i,
                  type: isWarmup ? SetType.warmup : SetType.normal,
                  weight: 0,
                  reps: isWarmup ? 10 : repsTarget,
                );
              }),
            ))
        .toList();

    final name = switch (goal) {
      final g when g.contains('strength') => 'Strength · Starter',
      final g when g.contains('endurance') => 'Endurance · Starter',
      final g when g.contains('lose') || g.contains('fat') => 'Conditioning · Starter',
      _ => 'Hypertrophy · Starter',
    };

    return StarterSession(name: name, exercises: exercises, goal: goal);
  }
}

class StarterSession {
  const StarterSession({
    required this.name,
    required this.exercises,
    required this.goal,
  });
  final String name;
  final List<WorkoutExercise> exercises;
  final String goal;

  int get totalSets =>
      exercises.fold(0, (a, e) => a + e.sets.length);
}
