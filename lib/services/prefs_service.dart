import 'package:shared_preferences/shared_preferences.dart';

class PrefsService {
  PrefsService._();
  static late SharedPreferences _p;

  static Future<void> init() async {
    _p = await SharedPreferences.getInstance();
  }

  static String get theme => _p.getString('theme') ?? 'warm';
  static Future<void> setTheme(String v) => _p.setString('theme', v);

  static String get unit => _p.getString('unit') ?? 'kg';
  static Future<void> setUnit(String v) => _p.setString('unit', v);

  static int get restSecs => _p.getInt('rest_secs') ?? 90;
  static Future<void> setRestSecs(int v) => _p.setInt('rest_secs', v);

  static String? get activeWorkout => _p.getString('active_workout');
  static Future<void> saveActiveWorkout(String jsonStr) =>
      _p.setString('active_workout', jsonStr);
  static Future<void> clearActiveWorkout() => _p.remove('active_workout');
  static Future<void> clearLastWorkout() => _p.remove('last_workout');
  static Future<void> clearBodyweightHistory() => _p.remove('bodyweight_history');

  static String? get lastWorkout => _p.getString('last_workout');
  static Future<void> saveLastWorkout(String jsonStr) =>
      _p.setString('last_workout', jsonStr);

  static String? get routines => _p.getString('routines');
  static Future<void> saveRoutines(String jsonStr) =>
      _p.setString('routines', jsonStr);

  static String? get workoutHistory => _p.getString('workout_history');
  static Future<void> saveWorkoutHistory(String jsonStr) =>
      _p.setString('workout_history', jsonStr);

  static bool get onboardingDone => _p.getBool('onboarding_done') ?? false;
  static Future<void> setOnboardingDone() => _p.setBool('onboarding_done', true);

  static String get experienceLevel => _p.getString('experience_level') ?? 'intermediate';
  static Future<void> setExperienceLevel(String v) => _p.setString('experience_level', v);

  static String? get nutritionTargets => _p.getString('nutrition_targets');
  static Future<void> saveNutritionTargets(String jsonStr) =>
      _p.setString('nutrition_targets', jsonStr);

  // User profile stats
  static double? get bodyweightKg {
    final v = _p.getDouble('bodyweight_kg');
    return v;
  }
  static Future<void> setBodyweightKg(double v) => _p.setDouble('bodyweight_kg', v);

  static double? get heightCm {
    final v = _p.getDouble('height_cm');
    return v;
  }
  static Future<void> setHeightCm(double v) => _p.setDouble('height_cm', v);

  static String get fitnessGoal => _p.getString('fitness_goal') ?? 'Build Muscle';
  static Future<void> setFitnessGoal(String v) => _p.setString('fitness_goal', v);

  static String get displayName => _p.getString('display_name') ?? 'Lifter';
  static Future<void> setDisplayName(String v) => _p.setString('display_name', v);

  static bool get showRpe => _p.getBool('show_rpe') ?? false;
  static Future<void> setShowRpe(bool v) => _p.setBool('show_rpe', v);

  /// Target training days per week (2-6). Drives mesocycle planner and
  /// readiness suggestions. Null = not asked yet (onboarding default).
  static int? get weeklyTrainingDays {
    final v = _p.getInt('weekly_training_days');
    return v == 0 ? null : v;
  }
  static Future<void> setWeeklyTrainingDays(int v) =>
      _p.setInt('weekly_training_days', v);

  // Smart notification preferences (all default-on)
  static bool get notifWorkoutReminder =>
      _p.getBool('notif_workout_reminder') ?? true;
  static Future<void> setNotifWorkoutReminder(bool v) =>
      _p.setBool('notif_workout_reminder', v);

  static bool get notifStreakSave => _p.getBool('notif_streak_save') ?? true;
  static Future<void> setNotifStreakSave(bool v) =>
      _p.setBool('notif_streak_save', v);

  static bool get notifWeeklyDigest =>
      _p.getBool('notif_weekly_digest') ?? true;
  static Future<void> setNotifWeeklyDigest(bool v) =>
      _p.setBool('notif_weekly_digest', v);

  static bool get notifReengagement =>
      _p.getBool('notif_reengagement') ?? true;
  static Future<void> setNotifReengagement(bool v) =>
      _p.setBool('notif_reengagement', v);

  /// True once we've shown the post-3rd-workout Pro upsell. We never show
  /// the same upsell twice — users hate it.
  static bool get proUpsellShown =>
      _p.getBool('pro_upsell_shown') ?? false;
  static Future<void> setProUpsellShown(bool v) =>
      _p.setBool('pro_upsell_shown', v);

  /// Best workout streak ever achieved. Used by the streak resurrection
  /// flow — when the user breaks a notable streak we surface it as a
  /// "comeback" milestone instead of letting it silently disappear.
  static int get bestStreak => _p.getInt('best_streak') ?? 0;
  static Future<void> setBestStreak(int v) => _p.setInt('best_streak', v);

  /// True once we've shown the resurrection screen for the current
  /// post-break period. Reset when a new workout is logged.
  static bool get streakResurrectionShown =>
      _p.getBool('streak_resurrection_shown') ?? false;
  static Future<void> setStreakResurrectionShown(bool v) =>
      _p.setBool('streak_resurrection_shown', v);

  /// Streak-freeze tokens (Duolingo-style). Each freeze covers one missed
  /// day so an otherwise-perfect streak survives a slip. Refilled once per
  /// week (lazy refill on first access of a new ISO week — handled inside
  /// `WorkoutHistoryStore.currentStreak`).
  static int get streakFreezes => _p.getInt('streak_freezes') ?? 1;
  static Future<void> setStreakFreezes(int v) =>
      _p.setInt('streak_freezes', v);

  /// Last ISO week we refilled freezes (year * 100 + week).
  static int get streakFreezesLastRefillWeek =>
      _p.getInt('streak_freezes_last_refill') ?? 0;
  static Future<void> setStreakFreezesLastRefillWeek(int v) =>
      _p.setInt('streak_freezes_last_refill', v);

  /// True when a freeze was auto-applied for yesterday — drives the
  /// "Streak saved · come back today" home banner. Cleared on next workout.
  static bool get streakFreezeActive =>
      _p.getBool('streak_freeze_active') ?? false;
  static Future<void> setStreakFreezeActive(bool v) =>
      _p.setBool('streak_freeze_active', v);

  /// True after the founding "Welcome to VELT" celebration has been shown.
  /// Triggers once per account on the first successful workout finish.
  static bool get foundingChainShown =>
      _p.getBool('founding_chain_shown') ?? false;
  static Future<void> setFoundingChainShown(bool v) =>
      _p.setBool('founding_chain_shown', v);

  static String? nutritionDay(String key) => _p.getString(key);
  static Future<void> saveNutritionDay(String key, String jsonStr) =>
      _p.setString(key, jsonStr);

  // Bodyweight history: list of {date: ms, kg: double}
  static String? get bodyweightHistory => _p.getString('bodyweight_history');
  static Future<void> saveBodyweightHistory(String jsonStr) =>
      _p.setString('bodyweight_history', jsonStr);

  // Generic per-key notes (exercise form notes, PR notes, etc.)
  static String? getNote(String key) => _p.getString('note_$key');
  static Future<void> setNote(String key, String value) =>
      _p.setString('note_$key', value);
  static Future<void> clearNote(String key) => _p.remove('note_$key');
}
