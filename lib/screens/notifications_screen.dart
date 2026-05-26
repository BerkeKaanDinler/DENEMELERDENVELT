// VELT — Notification preferences.
//
// Per-channel toggles for the smart push engine.
// Workout reminders / Streak save / Weekly digest / Re-engagement.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/notification_service.dart';
import '../services/prefs_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../widgets/velt_redesign_widgets.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColors>()!;

    return VeltScreen(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const VeltTopBar(
            title: 'Notifications',
            subtitle: 'You control the volume',
          ),
          const SizedBox(height: 14),

          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: c.surfaceElevated,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: c.divider),
            ),
            child: Row(
              children: [
                Icon(Icons.notifications_active_rounded,
                    color: c.accentIron, size: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'VELT never sends marketing. Only the alerts below — and you can turn each one off.',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      color: c.textPrimary,
                      fontSize: 12.5,
                      height: 1.45,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const VeltSection(label: 'Channels'),
          _Toggle(
            title: 'Workout reminder',
            sub: 'Daily nudge at your usual training time',
            icon: Icons.fitness_center_rounded,
            value: PrefsService.notifWorkoutReminder,
            onChanged: (v) async {
              await PrefsService.setNotifWorkoutReminder(v);
              setState(() {});
              NotificationService.rescheduleSmartNotifications();
            },
            c: c,
          ),
          const SizedBox(height: 8),
          _Toggle(
            title: 'Streak save',
            sub: 'Reminds you to keep an active streak alive',
            icon: Icons.local_fire_department_rounded,
            value: PrefsService.notifStreakSave,
            onChanged: (v) async {
              await PrefsService.setNotifStreakSave(v);
              setState(() {});
              NotificationService.rescheduleSmartNotifications();
            },
            c: c,
          ),
          const SizedBox(height: 8),
          _Toggle(
            title: 'Weekly digest',
            sub: 'Sunday evening: your week in volume & sessions',
            icon: Icons.bar_chart_rounded,
            value: PrefsService.notifWeeklyDigest,
            onChanged: (v) async {
              await PrefsService.setNotifWeeklyDigest(v);
              setState(() {});
              NotificationService.rescheduleSmartNotifications();
            },
            c: c,
          ),
          const SizedBox(height: 8),
          _Toggle(
            title: 'Re-engagement',
            sub: 'Fires only if you go 7 days without training',
            icon: Icons.refresh_rounded,
            value: PrefsService.notifReengagement,
            onChanged: (v) async {
              await PrefsService.setNotifReengagement(v);
              setState(() {});
              if (v) {
                NotificationService.scheduleReengagement();
              }
            },
            c: c,
          ),

          const SizedBox(height: 16),
          VeltButton(
            label: 'Send a test notification',
            secondary: true,
            onTap: () async {
              HapticFeedback.selectionClick();
              // The smart engine doesn't expose a "now" path; rest timer
              // primitive does — schedule a 2-second test via scheduleRestTimer.
              await NotificationService.scheduleRestTimer(
                DateTime.now().add(const Duration(seconds: 2)),
              );
            },
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              'Test fires in 2 seconds. Make sure system notifications are enabled for VELT.',
              style: TextStyle(
                fontFamily: 'Inter',
                color: c.textTertiary,
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                height: 1.45,
              ),
            ),
          ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _Toggle extends StatelessWidget {
  const _Toggle({
    required this.title,
    required this.sub,
    required this.icon,
    required this.value,
    required this.onChanged,
    required this.c,
  });
  final String title;
  final String sub;
  final IconData icon;
  final bool value;
  final ValueChanged<bool> onChanged;
  final AppColors c;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: c.surfaceElevated,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: c.divider),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: c.accentIron.withValues(alpha: value ? .18 : .08),
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.center,
              child: Icon(icon,
                  color: value ? c.accentIron : c.textTertiary, size: 19),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(title,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        color: c.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.1,
                      )),
                  const SizedBox(height: 2),
                  Text(sub,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        color: c.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        height: 1.4,
                      )),
                ],
              ),
            ),
            Switch.adaptive(
              value: value,
              onChanged: onChanged,
              activeColor: c.accentIron,
            ),
          ],
        ),
      ),
    );
  }
}
