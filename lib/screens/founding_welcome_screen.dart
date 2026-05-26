// VELT — Founding Member welcome chain.
//
// Shown ONCE after the user finishes their first workout. Reframes the
// moment as a permanent milestone — "rep one of a million" — and awards
// the founding member badge.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:confetti/confetti.dart';
import 'dart:math' as math;
import '../services/prefs_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../widgets/velt_redesign_widgets.dart';

class FoundingWelcomeScreen extends StatefulWidget {
  const FoundingWelcomeScreen({super.key});

  @override
  State<FoundingWelcomeScreen> createState() =>
      _FoundingWelcomeScreenState();
}

class _FoundingWelcomeScreenState extends State<FoundingWelcomeScreen>
    with TickerProviderStateMixin {
  late final AnimationController _badgePulse;
  late final ConfettiController _confetti;

  @override
  void initState() {
    super.initState();
    _badgePulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);
    _confetti = ConfettiController(duration: const Duration(seconds: 3));
    HapticFeedback.heavyImpact();
    Future.delayed(const Duration(milliseconds: 250), () {
      if (mounted) _confetti.play();
    });
  }

  @override
  void dispose() {
    _badgePulse.dispose();
    _confetti.dispose();
    super.dispose();
  }

  static Path _starPath(Size size) {
    final path = Path();
    final cx = size.width / 2;
    final cy = size.height / 2;
    final outerR = size.width / 2;
    final innerR = outerR * 0.4;
    const points = 5;
    for (var i = 0; i < points * 2; i++) {
      final r = i.isEven ? outerR : innerR;
      final angle = (i * math.pi / points) - math.pi / 2;
      final x = cx + r * math.cos(angle);
      final y = cy + r * math.sin(angle);
      i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
    }
    return path..close();
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColors>()!;
    final name = PrefsService.displayName;
    return Scaffold(
      backgroundColor: c.surface,
      body: Stack(
        children: [
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenH, 24, AppSpacing.screenH, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Spacer(flex: 2),
                  Center(
                    child: AnimatedBuilder(
                      animation: _badgePulse,
                      builder: (_, __) {
                        final t = _badgePulse.value;
                        return Container(
                          width: 144,
                          height: 144,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                c.accentIron,
                                c.accentIronSoft,
                              ],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: c.accentIron
                                    .withValues(alpha: .35 + t * .25),
                                blurRadius: 40 + t * 20,
                                spreadRadius: 4 + t * 6,
                              ),
                            ],
                          ),
                          alignment: Alignment.center,
                          child: Icon(
                            Icons.workspace_premium_rounded,
                            color: c.accentIron.computeLuminance() > .55
                                ? c.ink
                                : Colors.white,
                            size: 78,
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 28),
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 5),
                      decoration: BoxDecoration(
                        color: c.accentIron,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'FOUNDING MEMBER',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          color: c.accentIron.computeLuminance() > .55
                              ? c.ink
                              : Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.8,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Welcome to VELT, $name.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      color: c.textPrimary,
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.8,
                      height: 1.05,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: Text(
                      'You just logged rep one of a million. '
                      'Your record book starts now.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        color: c.textSecondary,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        height: 1.5,
                      ),
                    ),
                  ),
                  const Spacer(flex: 3),
                  VeltButton(
                    label: 'Carry on',
                    onTap: () {
                      HapticFeedback.selectionClick();
                      Navigator.of(context).maybePop();
                    },
                  ),
                ],
              ),
            ),
          ),
          // Confetti from top center
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confetti,
              blastDirectionality: BlastDirectionality.explosive,
              blastDirection: math.pi / 2,
              emissionFrequency: 0.04,
              numberOfParticles: 14,
              gravity: 0.22,
              maxBlastForce: 16,
              minBlastForce: 7,
              colors: const [
                Color(0xFFD97706),
                Color(0xFFFBBF24),
                Color(0xFFF59E0B),
                Color(0xFFFCD34D),
              ],
              createParticlePath: _starPath,
            ),
          ),
        ],
      ),
    );
  }
}
