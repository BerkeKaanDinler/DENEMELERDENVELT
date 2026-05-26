import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'prefs_service.dart';
import 'workout_history_store.dart';

abstract final class NotificationService {
  static final _plugin = FlutterLocalNotificationsPlugin();
  static const _kRestTimerId = 1;
  // Smart notification IDs — keep stable so cancel() works.
  static const _kWorkoutReminderId = 100;
  static const _kStreakSaveId = 101;
  static const _kWeeklyDigestId = 102;
  static const _kReengageId = 103;

  static const _kAndroidChannelId   = 'velt_rest_timer';
  static const _kAndroidChannelName = 'Rest Timer';
  static const _kSmartChannelId    = 'velt_smart';
  static const _kSmartChannelName  = 'Coach reminders';

  static bool _initialized = false;

  // ── Init — call once in main() after timezone is configured ──
  static Future<void> init() async {
    if (_initialized) return;

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iOS = DarwinInitializationSettings(
      requestSoundPermission: false,
      requestBadgePermission: false,
      requestAlertPermission: false,
    );
    await _plugin.initialize(
      const InitializationSettings(android: android, iOS: iOS),
    );
    _initialized = true;
  }

  // ── Request OS-level permission (iOS alert + sound; Android 13+ POST) ──
  static Future<void> requestPermission() async {
    await _plugin
        .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(alert: true, sound: true, badge: false);

    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  // ── Schedule rest timer notification at exact wall-clock time ──
  // Safe to call multiple times — cancels any existing rest timer first.
  static Future<void> scheduleRestTimer(DateTime expiresAt) async {
    // Don't schedule if already in the past (< 2s headroom)
    final remaining = expiresAt.difference(DateTime.now()).inSeconds;
    if (remaining < 2) return;

    await _plugin.cancel(_kRestTimerId);

    await _plugin.zonedSchedule(
      _kRestTimerId,
      'Rest complete',
      'Time for your next set — get after it.',
      tz.TZDateTime.from(expiresAt, tz.local),
      const NotificationDetails(
        iOS: DarwinNotificationDetails(
          sound: 'default',
          presentAlert: true,
          presentSound: true,
          presentBadge: false,
          interruptionLevel: InterruptionLevel.timeSensitive,
        ),
        android: AndroidNotificationDetails(
          _kAndroidChannelId,
          _kAndroidChannelName,
          channelDescription: 'Fires when your rest period ends',
          importance: Importance.high,
          priority: Priority.high,
          playSound: true,
          enableVibration: true,
          category: AndroidNotificationCategory.alarm,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  // ── Cancel the pending rest timer notification ──
  static Future<void> cancelRestTimer() async {
    await _plugin.cancel(_kRestTimerId);
  }

  // ══════════════════════════════════════════════════════════
  // SMART NOTIFICATIONS — workout reminders, streak save, digest
  // ══════════════════════════════════════════════════════════

  /// Re-evaluates all smart notifications based on the user's prefs and
  /// recent training history. Cheap to call after every workout finish.
  static Future<void> rescheduleSmartNotifications() async {
    await _cancelSmart();
    if (!PrefsService.notifWorkoutReminder &&
        !PrefsService.notifStreakSave &&
        !PrefsService.notifWeeklyDigest) {
      return;
    }
    if (PrefsService.notifWorkoutReminder) {
      await _scheduleWorkoutReminder();
    }
    if (PrefsService.notifStreakSave) {
      await _scheduleStreakSave();
    }
    if (PrefsService.notifWeeklyDigest) {
      await _scheduleWeeklyDigest();
    }
  }

  static Future<void> _cancelSmart() async {
    await _plugin.cancel(_kWorkoutReminderId);
    await _plugin.cancel(_kStreakSaveId);
    await _plugin.cancel(_kWeeklyDigestId);
    await _plugin.cancel(_kReengageId);
  }

  /// Workout reminder: fires at the user's typical training hour for the
  /// next workout day. Falls back to 6 PM if no history yet.
  static Future<void> _scheduleWorkoutReminder() async {
    final history = WorkoutHistoryStore.history.value;
    final typicalHour =
        history.isEmpty ? 18 : _modeHour(history.map((w) => w.completedAt.hour));

    var when = DateTime.now().add(const Duration(days: 1));
    when = DateTime(when.year, when.month, when.day, typicalHour);

    await _schedule(
      id: _kWorkoutReminderId,
      title: 'Time to train',
      body:
          'You usually lift around ${_fmtHour(typicalHour)}. Today\'s plan is queued.',
      at: when,
    );
  }

  /// Streak-save: if the user is on a 2+ day streak and hasn't trained
  /// today, fire at 8 PM "You're 1 workout away from saving your streak."
  static Future<void> _scheduleStreakSave() async {
    final streak = WorkoutHistoryStore.currentStreak;
    if (streak < 2) return;
    final today = DateTime.now();
    final trainedToday = WorkoutHistoryStore.history.value.any((w) {
      final d = w.completedAt;
      return d.year == today.year && d.month == today.month && d.day == today.day;
    });
    if (trainedToday) return;
    final when = DateTime(today.year, today.month, today.day, 20, 0);
    if (when.isBefore(today.add(const Duration(minutes: 15)))) return;
    await _schedule(
      id: _kStreakSaveId,
      title: 'Save your streak',
      body: 'You\'re 1 workout away from a $streak-day streak — even 15 minutes counts.',
      at: when,
    );
  }

  /// Weekly digest: Sunday 8 PM with this week's volume + session count.
  static Future<void> _scheduleWeeklyDigest() async {
    final now = DateTime.now();
    // Find next Sunday
    final daysUntilSunday = (7 - now.weekday) % 7; // weekday: Mon=1..Sun=7
    final target = DateTime(now.year, now.month, now.day, 20, 0)
        .add(Duration(days: daysUntilSunday == 0 ? 7 : daysUntilSunday));

    final volume = WorkoutHistoryStore.totalVolumeInPeriod('week');
    final sessions = WorkoutHistoryStore.workoutsInPeriod('week');
    final volLabel = volume >= 1000
        ? '${(volume / 1000).toStringAsFixed(1)}k'
        : volume.toStringAsFixed(0);
    await _schedule(
      id: _kWeeklyDigestId,
      title: 'Your week, in volume',
      body:
          'This week: $sessions sessions · $volLabel kg lifted. Tap to see what\'s next.',
      at: target,
    );
  }

  /// Re-engagement push: fires 7 days from now. Cancelled & rescheduled on
  /// every workout finish, so it only fires if the user truly goes silent.
  static Future<void> scheduleReengagement() async {
    if (!PrefsService.notifReengagement) return;
    await _plugin.cancel(_kReengageId);
    final when = DateTime.now().add(const Duration(days: 7));
    await _schedule(
      id: _kReengageId,
      title: 'Your iron is waiting',
      body:
          'We\'ve queued a fresh program for your next session. One tap and you\'re back.',
      at: when,
    );
  }

  // ── Internal scheduling primitive ────────────────────────
  static Future<void> _schedule({
    required int id,
    required String title,
    required String body,
    required DateTime at,
  }) async {
    if (at.isBefore(DateTime.now().add(const Duration(seconds: 5)))) return;
    await _plugin.zonedSchedule(
      id,
      title,
      body,
      tz.TZDateTime.from(at, tz.local),
      const NotificationDetails(
        iOS: DarwinNotificationDetails(
          sound: 'default',
          presentAlert: true,
          presentSound: true,
          presentBadge: false,
        ),
        android: AndroidNotificationDetails(
          _kSmartChannelId,
          _kSmartChannelName,
          channelDescription: 'Workout reminders, streak saves, and weekly digest',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  // ── Helpers ──────────────────────────────────────────────
  static int _modeHour(Iterable<int> hours) {
    if (hours.isEmpty) return 18;
    final counts = <int, int>{};
    for (final h in hours) {
      counts[h] = (counts[h] ?? 0) + 1;
    }
    var best = 18, bestN = -1;
    counts.forEach((h, n) {
      if (n > bestN) {
        best = h;
        bestN = n;
      }
    });
    return best;
  }

  static String _fmtHour(int h) {
    if (h == 0) return '12 AM';
    if (h < 12) return '$h AM';
    if (h == 12) return '12 PM';
    return '${h - 12} PM';
  }
}
