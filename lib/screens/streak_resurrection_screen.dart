// VELT — Streak resurrection.
//
// Shown ONCE when the user opens the app after breaking a ≥7-day streak.
// Reframes the break as a saved milestone, not a failure. Reduces churn.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../widgets/velt_redesign_widgets.dart';

class StreakResurrectionScreen extends StatelessWidget {
  const StreakResurrectionScreen({
    super.key,
    required this.bestStreak,
    required this.onStartFresh,
  });

  /// The streak length that was broken (and is now archived as a milestone).
  final int bestStreak;
  final VoidCallback onStartFresh;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColors>()!;

    return Scaffold(
      backgroundColor: c.surface,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenH, 24, AppSpacing.screenH, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(flex: 2),

              // Big streak number on gradient pedestal
              Center(
                child: Container(
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        c.accentIron,
                        c.accentIronSoft,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                        color: c.accentIron.withValues(alpha: .35),
                        blurRadius: 30,
                        offset: const Offset(0, 14),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.local_fire_department_rounded,
                          color: c.accentIron.computeLuminance() > .55
                              ? c.ink
                              : Colors.white,
                          size: 56),
                      const SizedBox(height: 14),
                      Text(
                        '$bestStreak',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          color: c.accentIron.computeLuminance() > .55
                              ? c.ink
                              : Colors.white,
                          fontSize: 96,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -3,
                          height: 1.0,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      Text(
                        bestStreak == 1 ? 'day streak' : 'day streak',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          color: (c.accentIron.computeLuminance() > .55
                                  ? c.ink
                                  : Colors.white)
                              .withValues(alpha: .85),
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 32),

              Text(
                'Saved as a milestone.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Inter',
                  color: c.textPrimary,
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.6,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Your $bestStreak-day run is in your record book — your '
                  'PRs, your routines, your numbers all stay intact. '
                  'Start fresh whenever you\'re ready.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    color: c.textSecondary,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    height: 1.55,
                  ),
                ),
              ),

              const Spacer(flex: 3),

              VeltButton(
                label: 'Start a new run',
                onTap: () {
                  HapticFeedback.heavyImpact();
                  onStartFresh();
                  Navigator.of(context).maybePop();
                },
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: () => Navigator.of(context).maybePop(),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Text(
                    'Not now',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      color: c.textTertiary,
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                    ),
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
