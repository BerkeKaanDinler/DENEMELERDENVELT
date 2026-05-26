import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'l10n/generated/app_localizations.dart';
import 'services/health_service.dart';
import 'services/notification_service.dart';
import 'services/pro_service.dart';
import 'screens/paywall_screen.dart';
import 'screens/streak_resurrection_screen.dart';
import 'screens/founding_welcome_screen.dart';
import 'theme/app_colors.dart';
import 'theme/app_theme.dart';

import 'services/prefs_service.dart';
import 'services/routine_store.dart';
import 'services/workout_history_store.dart';
import 'screens/velt/velt_home_screen.dart';
import 'screens/velt/velt_onboarding_screen.dart';
import 'screens/train_screen.dart';
import 'screens/active_workout_screen.dart';
import 'screens/progress_screen.dart';
import 'screens/nutrition_screen.dart';
import 'screens/settings_screen.dart';

// â”€â”€ Global theme notifier â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
final ValueNotifier<String> veltThemeKey = ValueNotifier(PrefsService.theme);

ThemeData _themeForKey(String key) {
  return switch (key) {
    'iron' => AppTheme.darkIron,
    'warm' => AppTheme.warmPaper,
    'court' => AppTheme.courtGreen,
    'bone' => AppTheme.boneWhite,
    'cobalt' => AppTheme.cobaltSteel,
    // Backward-compat: old keys map to closest new theme
    'slate' => AppTheme.cobaltSteel,
    'roseGold' => AppTheme.boneWhite,
    'emerald' => AppTheme.courtGreen,
    _ => AppTheme.warmPaper,
  };
}

// â”€â”€ Root widget â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class VeltRoot extends StatelessWidget {
  const VeltRoot({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: veltThemeKey,
      builder: (_, key, __) {
        final data = _themeForKey(key);
        final isLight = data.brightness == Brightness.light;
        return MaterialApp(
          title: 'VELT',
          debugShowCheckedModeBanner: false,
          theme: data,
          themeMode: isLight ? ThemeMode.light : ThemeMode.dark,
          darkTheme: isLight ? null : data,
          themeAnimationDuration: Duration.zero,
          localizationsDelegates: const [
            AppL10n.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
          ],
          supportedLocales: const [
            Locale('en'),
            Locale('tr'),
          ],
          // Cap Dynamic Type scaling. Editorial typography breaks layout
          // above ~1.3× (large numbers overflow, sliver headers clip). We
          // honour user preference up to 1.3 and clamp beyond.
          builder: (ctx, child) {
            final mq = MediaQuery.of(ctx);
            final clamped = mq.textScaler.clamp(maxScaleFactor: 1.3);
            return MediaQuery(
              data: mq.copyWith(textScaler: clamped),
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: const VeltApp(),
        );
      },
    );
  }
}

// â”€â”€ App shell â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class VeltApp extends StatefulWidget {
  const VeltApp({super.key});

  @override
  State<VeltApp> createState() => _VeltAppState();
}

class _VeltAppState extends State<VeltApp> {
  bool _onboardingDone = PrefsService.onboardingDone;
  int _activeTab = 0;
  String? _activeWorkoutName;
  bool _showSummary = false;
  CompletedWorkout? _completedWorkout;
  CompletedWorkout? _lastCompletedWorkout;
  List<WorkoutExercise>? _pendingExercises;
  List<({String exercise, double weight, int reps})> _newPRs = [];
  int _restoredElapsedSecs = 0;

  @override
  void initState() {
    super.initState();
    // Restore an in-progress workout from previous session
    final saved = PrefsService.activeWorkout;
    if (saved != null) {
      try {
        final data = jsonDecode(saved) as Map<String, dynamic>;
        _activeWorkoutName = data['routineName'] as String;
        _pendingExercises = (data['exercises'] as List)
            .map((e) => WorkoutExercise.fromJson(e as Map<String, dynamic>))
            .toList();
        _restoredElapsedSecs = data['elapsedSecs'] as int? ?? 0;
      } catch (_) {
        PrefsService.clearActiveWorkout();
      }
    }
    // Load last completed workout for HomeScreen
    final lastJson = PrefsService.lastWorkout;
    if (lastJson != null) {
      try {
        _lastCompletedWorkout = CompletedWorkout.fromJson(
            jsonDecode(lastJson) as Map<String, dynamic>);
      } catch (_) {}
    }
    // Streak resurrection â€” if a notable streak was broken, show the
    // milestone-save screen once. Trigger after first frame so we have a
    // valid Navigator context.
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeShowStreakResurrection());
  }

  void _maybeShowStreakResurrection() {
    final best = PrefsService.bestStreak;
    final current = WorkoutHistoryStore.currentStreak;
    // Show only if (a) we have a notable best (â‰¥7d) and (b) current is
    // below it (i.e. the streak was broken) and (c) we haven't shown the
    // screen already in this break period.
    if (best >= 7 &&
        current < best &&
        !PrefsService.streakResurrectionShown) {
      PrefsService.setStreakResurrectionShown(true);
      if (mounted) {
        Navigator.of(context).push(
          MaterialPageRoute(
            fullscreenDialog: true,
            builder: (_) => StreakResurrectionScreen(
              bestStreak: best,
              onStartFresh: () =>
                  _startWorkout('Empty Workout', null),
            ),
          ),
        );
      }
    }
  }

  void _finishOnboarding() {
    PrefsService.setOnboardingDone();
    setState(() => _onboardingDone = true);
  }

  void _startWorkout(String name, List<WorkoutExercise>? exercises) {
    final enriched = exercises != null
        ? WorkoutHistoryStore.enrichWithPrev(exercises)
        : null;
    setState(() {
      _activeWorkoutName = name;
      _pendingExercises = enriched;
      _restoredElapsedSecs = 0;
      _showSummary = false;
      _completedWorkout = null;
    });
  }

  List<({String exercise, double weight, int reps})> _newPRsFor(
      CompletedWorkout w) {
    final prevPRs = WorkoutHistoryStore.allTimePRs;
    final result = <({String exercise, double weight, int reps})>[];
    for (final ex in w.exercises) {
      double bestWeight = 0;
      int bestReps = 0;
      for (final s in ex.sets) {
        if (s.isDone && s.weight > bestWeight) {
          bestWeight = s.weight;
          bestReps = s.reps;
        }
      }
      if (bestWeight <= 0) continue;
      final prevBest = prevPRs[ex.name]?.weight ?? 0;
      if (bestWeight > prevBest) {
        result.add((exercise: ex.name, weight: bestWeight, reps: bestReps));
      }
    }
    return result;
  }

  void _finishWorkout(CompletedWorkout w) {
    final newPRs = _newPRsFor(w);
    if (newPRs.isNotEmpty) {
      HapticFeedback.heavyImpact();
    } else {
      HapticFeedback.mediumImpact();
    }
    PrefsService.saveLastWorkout(jsonEncode(w.toJson()));
    WorkoutHistoryStore.add(w);
    // Write to Apple Health â€” non-blocking, failures are silent
    HealthService.logWorkout(w);
    // Reschedule smart notifications: rest day push, streak save, digest.
    NotificationService.rescheduleSmartNotifications();
    NotificationService.scheduleReengagement();
    // Track best streak & reset resurrection prompt now that user is active again.
    final streakNow = WorkoutHistoryStore.currentStreak;
    if (streakNow > PrefsService.bestStreak) {
      PrefsService.setBestStreak(streakNow);
    }
    if (PrefsService.streakResurrectionShown) {
      PrefsService.setStreakResurrectionShown(false);
    }
    // Founding Member chain â€” fire on the FIRST workout that has any
    // weight logged. Pure motivation moment; never repeated.
    final count = WorkoutHistoryStore.history.value.length;
    final hasWeightWork = w.totalVolume > 0;
    if (count == 1 && hasWeightWork && !PrefsService.foundingChainShown) {
      PrefsService.setFoundingChainShown(true);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          Navigator.of(context).push(
            MaterialPageRoute(
              fullscreenDialog: true,
              builder: (_) => const FoundingWelcomeScreen(),
            ),
          );
        }
      });
    }
    // First Pro upsell after 3rd completed workout â€” high-conversion moment.
    if (count == 3 && !ProService.isPro.value && !PrefsService.proUpsellShown) {
      PrefsService.setProUpsellShown(true);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const PaywallScreen()),
          );
        }
      });
    }
    // Mark the matching routine as done so Today's Plan updates correctly
    final match = RoutineStore.routines.value
        .where((r) => r.name == w.routineName)
        .firstOrNull;
    if (match != null) RoutineStore.markDone(match.id);
    setState(() {
      _showSummary = true;
      _completedWorkout = w;
      _lastCompletedWorkout = w;
      _pendingExercises = null;
      _newPRs = newPRs;
    });
  }

  void _discardWorkout() {
    PrefsService.clearActiveWorkout();
    setState(() {
      _activeWorkoutName = null;
      _pendingExercises = null;
      _restoredElapsedSecs = 0;
    });
  }

  void _doneWithSummary() {
    setState(() {
      _activeWorkoutName = null;
      _showSummary = false;
      _completedWorkout = null;
      _pendingExercises = null;
      _restoredElapsedSecs = 0;
      _activeTab = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_onboardingDone) {
      return VeltOnboardingScreen(onFinish: _finishOnboarding);
    }

    if (_activeWorkoutName != null) {
      if (_showSummary && _completedWorkout != null) {
        return WorkoutSummaryScreen(
          workout: _completedWorkout!,
          newPRs: _newPRs,
          onDone: _doneWithSummary,
        );
      }
      return ActiveWorkoutScreen(
        routineName: _activeWorkoutName!,
        exercises: _pendingExercises,
        initialElapsedSecs: _restoredElapsedSecs,
        onFinish: _finishWorkout,
        onDiscard: _discardWorkout,
      );
    }

    final screens = [
      VeltHomeScreen(
        onStartWorkout: _startWorkout,
        onNavigate: (tab) => setState(() => _activeTab = tab),
        lastWorkout: _lastCompletedWorkout,
      ),
      TrainScreen(onStartWorkout: _startWorkout),
      const NutritionScreen(),
      const ProgressScreen(),
      SettingsScreen(
        onThemeChange: (key) {
          veltThemeKey.value = key;
          PrefsService.setTheme(key);
        },
        currentThemeKey: veltThemeKey.value,
      ),
    ];

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      // Each screen kept alive via IndexedStack; we add a subtle fade by
      // animating opacity on the active screen index change via a key.
      body: TweenAnimationBuilder<double>(
        key: ValueKey(_activeTab),
        tween: Tween(begin: 0.85, end: 1.0),
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        builder: (_, t, child) => Opacity(opacity: t, child: child),
        child: IndexedStack(index: _activeTab, children: screens),
      ),
      bottomNavigationBar: _VeltBottomNav(
        activeIndex: _activeTab,
        onTap: (i) => setState(() => _activeTab = i),
      ),
    );
  }
}

// â”€â”€ Bottom Navigation â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _VeltBottomNav extends StatelessWidget {
  const _VeltBottomNav({required this.activeIndex, required this.onTap});
  final int activeIndex;
  final void Function(int) onTap;

  static const _tabs = [
    _NavItem(icon: _NavIcon.home, label: 'Home'),
    _NavItem(icon: _NavIcon.train, label: 'Train'),
    _NavItem(icon: _NavIcon.nutrition, label: 'Nutrition'),
    _NavItem(icon: _NavIcon.progress, label: 'Progress'),
    _NavItem(icon: _NavIcon.profile, label: 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColors>()!;

    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(top: BorderSide(color: c.divider, width: 0.7)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 72,
          child: Row(
            children: _tabs.asMap().entries.map((e) {
              final i = e.key;
              final tab = e.value;
              final active = i == activeIndex;
              final iconColor = active
                  ? (c.accentIron.computeLuminance() > .55
                      ? c.ink
                      : Colors.white)
                  : c.textTertiary;
              final labelColor = active ? c.textPrimary : c.textTertiary;

              return Expanded(
                child: Semantics(
                  label: tab.label,
                  button: true,
                  selected: active,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      onTap(i);
                    },
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: active ? c.accentIron : c.surfaceHigh,
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: Center(
                            child: Icon(
                              _materialIcon(tab.icon, active),
                              size: 18,
                              color: iconColor,
                            ),
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          tab.label,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 10,
                            fontWeight:
                                active ? FontWeight.w900 : FontWeight.w800,
                            color: labelColor,
                            letterSpacing: 0,
                          ),
                        ),
                        const SizedBox(height: 3),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          height: 2,
                          width: active ? 18 : 0,
                          decoration: BoxDecoration(
                            color: c.accentIron,
                            borderRadius: BorderRadius.circular(1),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

enum _NavIcon { home, train, nutrition, progress, profile }

/// Map our enum to Material Symbols Rounded â€” outlined when inactive,
/// filled when active. Smooth, consistent, scalable across themes.
IconData _materialIcon(_NavIcon icon, bool active) {
  switch (icon) {
    case _NavIcon.home:
      return active ? Icons.home_rounded : Icons.home_outlined;
    case _NavIcon.train:
      return active
          ? Icons.fitness_center_rounded
          : Icons.fitness_center_outlined;
    case _NavIcon.nutrition:
      return active
          ? Icons.restaurant_rounded
          : Icons.restaurant_outlined;
    case _NavIcon.progress:
      return active
          ? Icons.insights_rounded
          : Icons.insights_outlined;
    case _NavIcon.profile:
      return active
          ? Icons.person_rounded
          : Icons.person_outline_rounded;
  }
}

class _NavItem {
  const _NavItem({required this.icon, required this.label});
  final _NavIcon icon;
  final String label;
}

extension AppColorsContext on BuildContext {
  AppColors get vColors => Theme.of(this).extension<AppColors>()!;
}
