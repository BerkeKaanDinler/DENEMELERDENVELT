// Claude Design 5-step onboarding — pixel-faithful to the mockups.
// Step 1 Welcome · 2 Experience · 3 Intent · 4 Equipment · 5 Sync

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../theme/velt_tokens.dart';
import '../../theme/velt_spacing.dart';
import '../../widgets/velt/components.dart' as v;
import '../../widgets/velt/velt_aura.dart';
import '../../widgets/velt/velt_grain.dart';

import '../../services/prefs_service.dart';
import '../../services/nutrition_store.dart';
import '../../services/tracking_service.dart';
import '../auth_screen.dart';

class VeltOnboardingScreen extends StatefulWidget {
  const VeltOnboardingScreen({super.key, required this.onFinish});
  final VoidCallback onFinish;

  @override
  State<VeltOnboardingScreen> createState() => _VeltOnboardingScreenState();
}

class _VeltOnboardingScreenState extends State<VeltOnboardingScreen> {
  final _pc = PageController();
  int _step = 0; // 0 = welcome, 1..4 = data steps
  static const _total = 5;

  // Collected data
  double _yearsLifting = 3;
  double _bodyweightKg = 78;
  String _unit = 'kg';
  String? _goal; // BuildMuscle / Get stronger / Lose fat / Stay consistent
  final Set<String> _equipment = {
    'barbell','dumbbell','cable','machine','bodyweight','plate',
  };
  bool _syncWorkouts = true;
  bool _syncHeartRate = true;
  bool _syncSleep = false;
  bool _syncBodyweight = true;
  bool _reminders = true;

  String get _experienceTier => _yearsLifting < 2
      ? 'beginner'
      : (_yearsLifting < 7 ? 'intermediate' : 'advanced');

  String get _experienceLabel => switch (_experienceTier) {
        'beginner' => 'NEW',
        'advanced' => 'ADVANCED',
        _ => 'INTERMEDIATE',
      };

  bool get _canContinue => switch (_step) {
        0 => true,
        1 => true,
        2 => _goal != null,
        3 => _equipment.isNotEmpty,
        4 => true,
        _ => true,
      };

  void _next() {
    HapticFeedback.selectionClick();
    if (_step < _total - 1) {
      _pc.animateToPage(_step + 1,
          duration: const Duration(milliseconds: 380),
          curve: Curves.easeOutCubic);
    } else {
      _finish();
    }
  }

  void _back() {
    HapticFeedback.selectionClick();
    if (_step > 0) {
      _pc.animateToPage(_step - 1,
          duration: const Duration(milliseconds: 320),
          curve: Curves.easeOutCubic);
    }
  }

  void _finish() {
    TrackingService.requestIfNeeded();
    PrefsService.setExperienceLevel(_experienceTier);
    final restSecs = switch (_experienceTier) {
      'beginner' => 75,
      'advanced' => 120,
      _ => 90,
    };
    PrefsService.setRestSecs(restSecs);
    PrefsService.setBodyweightKg(_bodyweightKg);
    PrefsService.setUnit(_unit == 'lb' ? 'lbs' : 'kg');
    if (_goal != null) PrefsService.setFitnessGoal(_goal!);
    if (_goal != null && PrefsService.nutritionTargets == null) {
      final t = switch (_goal) {
        'Lose Fat' => const NutritionTargets(
            calories: 1800, protein: 165, carbs: 150, fat: 60),
        'Strength' => const NutritionTargets(
            calories: 2800, protein: 200, carbs: 300, fat: 90),
        _ => const NutritionTargets(
            calories: 2600, protein: 190, carbs: 280, fat: 80),
      };
      NutritionStore.updateTargets(t);
    }
    widget.onFinish();
  }

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = VeltColors.of(context);
    return Scaffold(
      backgroundColor: c.bg,
      body: Stack(
        children: [
          // Cached backdrop
          Positioned.fill(
            child: RepaintBoundary(
              child: Stack(children: [
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [c.paperHi, c.bg],
                      ),
                    ),
                  ),
                ),
                const Positioned.fill(
                    child: VeltAura(x: 0.88, y: 0.12, size: 780)),
                const Positioned.fill(
                    child: VeltGrain(opacity: 0.14, seed: 5)),
              ]),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // Top bar: BACK + progress + step counter
                if (_step > 0) _TopBar(
                  step: _step,
                  total: _total,
                  onBack: _back,
                ),

                // Pages
                Expanded(
                  child: PageView(
                    controller: _pc,
                    physics: const NeverScrollableScrollPhysics(),
                    onPageChanged: (i) => setState(() => _step = i),
                    children: [
                      _WelcomeStep(onBegin: _next),
                      _ExperienceStep(
                        years: _yearsLifting,
                        onYearsChange: (v) =>
                            setState(() => _yearsLifting = v),
                        bodyweight: _bodyweightKg,
                        onBodyweightChange: (v) =>
                            setState(() => _bodyweightKg = v),
                        unit: _unit,
                        onUnitChange: (u) => setState(() => _unit = u),
                        experienceLabel: _experienceLabel,
                      ),
                      _IntentStep(
                        selected: _goal,
                        onSelect: (g) => setState(() => _goal = g),
                      ),
                      _EquipmentStep(
                        selected: _equipment,
                        onToggle: (id) {
                          setState(() {
                            if (_equipment.contains(id)) {
                              _equipment.remove(id);
                            } else {
                              _equipment.add(id);
                            }
                          });
                        },
                      ),
                      _SyncStep(
                        workouts: _syncWorkouts,
                        heartRate: _syncHeartRate,
                        sleep: _syncSleep,
                        bodyweight: _syncBodyweight,
                        reminders: _reminders,
                        onChange: (k, val) => setState(() {
                          switch (k) {
                            case 'workouts': _syncWorkouts = val;
                            case 'hr': _syncHeartRate = val;
                            case 'sleep': _syncSleep = val;
                            case 'bw': _syncBodyweight = val;
                            case 'rem': _reminders = val;
                          }
                        }),
                      ),
                    ],
                  ),
                ),

                // Bottom CTA
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                  child: Column(
                    children: [
                      Opacity(
                        opacity: _canContinue ? 1.0 : 0.4,
                        child: v.Primary(
                          label: _step == 0
                              ? 'Begin'
                              : (_step == _total - 1
                                  ? 'Start lifting'
                                  : 'Continue'),
                          sub: _step == 0 ? 'Step 1' : null,
                          onTap: _canContinue ? _next : null,
                        ),
                      ),
                      if (_step == 0) ...[
                        const SizedBox(height: 14),
                        InkWell(
                          onTap: () {
                            HapticFeedback.selectionClick();
                            Navigator.of(context).push(MaterialPageRoute(
                              builder: (_) => AuthScreen(
                                onSignedIn: () {
                                  if (mounted) Navigator.of(context).pop();
                                },
                              ),
                            ));
                          },
                          borderRadius: BorderRadius.circular(8),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            child: Text(
                              'I already have an account',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: c.inkDim,
                                decoration: TextDecoration.underline,
                                decorationColor: c.inkDim.withValues(alpha: 0.4),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ────────────────────────────────────────────────────────────
//  TOP BAR (back + progress bars + step counter)
// ────────────────────────────────────────────────────────────

class _TopBar extends StatelessWidget {
  final int step;
  final int total;
  final VoidCallback onBack;
  const _TopBar({required this.step, required this.total, required this.onBack});

  @override
  Widget build(BuildContext context) {
    final c = VeltColors.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // ← BACK
          InkWell(
            onTap: onBack,
            borderRadius: BorderRadius.circular(999),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              child: Row(
                children: [
                  Icon(Icons.arrow_back, size: 14, color: c.inkDim),
                  const SizedBox(width: 4),
                  Text(
                    'BACK',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 2.0,
                      color: c.inkDim,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 16),
          // Progress bars (filled = done)
          Expanded(
            child: Row(
              children: List.generate(total, (i) {
                final filled = i <= step;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Container(
                      height: 3,
                      decoration: BoxDecoration(
                        color: filled ? c.gold : c.line,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(width: 16),
          // Step counter
          Text(
            '${step + 1} / $total',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.4,
              color: c.inkDim,
            ),
          ),
        ],
      ),
    );
  }
}

// ────────────────────────────────────────────────────────────
//  STEP 1 — WELCOME
// ────────────────────────────────────────────────────────────

class _WelcomeStep extends StatelessWidget {
  final VoidCallback onBegin;
  const _WelcomeStep({required this.onBegin});

  @override
  Widget build(BuildContext context) {
    final c = VeltColors.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 24, 28, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 32),
          // Gold V monogram — JSX spec: 64×64
          Center(
            child: Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: c.gold,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: c.gold.withValues(alpha: 0.4),
                    blurRadius: 30,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: Text(
                'V',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w900,
                  fontSize: 36,
                  letterSpacing: -2,
                  color: c.goldInk,
                  height: 1,
                ),
              ),
            ),
          ),
          const Spacer(),
          // Headline — JSX spec: 72px Inter Tight
          RichText(
            text: TextSpan(
              style: TextStyle(
                fontFamily: 'Inter Tight',
                fontFamilyFallback: const ['Inter'],
                fontWeight: FontWeight.w900,
                fontSize: 72,
                height: 0.92,
                letterSpacing: -4.0,
                color: c.ink,
              ),
              children: [
                const TextSpan(text: 'Welcome\nto '),
                TextSpan(
                  text: 'VELT.',
                  style: TextStyle(color: c.gold),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'A premium lifting tracker for people who take it seriously. Plate math, PR detection, AI coach — all of it.',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              height: 1.55,
              fontWeight: FontWeight.w500,
              color: c.inkDim,
            ),
          ),
          const Spacer(),
          // Trust grid — 3 stat tiles
          _TrustTiles(),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

class _TrustTiles extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final c = VeltColors.of(context);
    return Container(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: c.line),
          bottom: BorderSide(color: c.line),
        ),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Expanded(child: _TrustTile(value: '12k+', label: 'LIFTERS', divider: true)),
            const Expanded(child: _TrustTile(value: '4.9', label: 'RATING', divider: true)),
            const Expanded(child: _TrustTile(value: 'iOS+', label: 'ANDROID', divider: false)),
          ],
        ),
      ),
    );
  }
}

class _TrustTile extends StatelessWidget {
  final String value;
  final String label;
  final bool divider;
  const _TrustTile({required this.value, required this.label, required this.divider});
  @override
  Widget build(BuildContext context) {
    final c = VeltColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        border: Border(
          right: divider ? BorderSide(color: c.line) : BorderSide.none,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Inter',
              fontWeight: FontWeight.w900,
              fontSize: 22,
              letterSpacing: -0.8,
              color: c.ink,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 9,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.8,
              color: c.inkDim,
            ),
          ),
        ],
      ),
    );
  }
}

// ────────────────────────────────────────────────────────────
//  STEP 2 — EXPERIENCE (years slider + bodyweight + unit)
// ────────────────────────────────────────────────────────────

class _ExperienceStep extends StatelessWidget {
  final double years;
  final ValueChanged<double> onYearsChange;
  final double bodyweight;
  final ValueChanged<double> onBodyweightChange;
  final String unit;
  final ValueChanged<String> onUnitChange;
  final String experienceLabel;

  const _ExperienceStep({
    required this.years,
    required this.onYearsChange,
    required this.bodyweight,
    required this.onBodyweightChange,
    required this.unit,
    required this.onUnitChange,
    required this.experienceLabel,
  });

  @override
  Widget build(BuildContext context) {
    final c = VeltColors.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _StepEyebrow(step: 'Step 02', name: 'Experience'),
          const SizedBox(height: 12),
          Text(
            'How long\nhave you\nbeen lifting?',
            style: TextStyle(
              fontFamily: 'Inter',
              fontWeight: FontWeight.w900,
              fontSize: 44,
              height: 0.96,
              letterSpacing: -2.0,
              color: c.ink,
            ),
          ),
          const SizedBox(height: 24),

          // Years lifting card
          _OnbCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                v.Label('Years lifting'),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          years.round().toString(),
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w900,
                            fontSize: 72,
                            height: 0.85,
                            letterSpacing: -3.5,
                            color: c.ink,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Text(
                            'years',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: c.inkDim,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: c.gold,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        experienceLabel,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.6,
                          color: c.goldInk,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 4,
                    activeTrackColor: c.gold,
                    inactiveTrackColor: c.line,
                    thumbColor: c.gold,
                    overlayColor: c.gold.withValues(alpha: 0.16),
                    thumbShape: const RoundSliderThumbShape(
                        enabledThumbRadius: 9),
                  ),
                  child: Slider(
                    value: years.clamp(0, 12),
                    min: 0,
                    max: 12,
                    onChanged: onYearsChange,
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('0 · NEW',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.4,
                          color: c.inkMute,
                        )),
                    Text('10+ · ADVANCED',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.4,
                          color: c.inkMute,
                        )),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Bodyweight card
          _OnbCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                v.Label('Body weight'),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          bodyweight.round().toString(),
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w900,
                            fontSize: 48,
                            height: 0.85,
                            letterSpacing: -2.4,
                            color: c.ink,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text(
                            unit,
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: c.inkDim,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    _UnitToggle(unit: unit, onChange: onUnitChange),
                  ],
                ),
                const SizedBox(height: 8),
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 3,
                    activeTrackColor: c.gold.withValues(alpha: 0.6),
                    inactiveTrackColor: c.line,
                    thumbColor: c.gold,
                    overlayColor: c.gold.withValues(alpha: 0.16),
                    thumbShape:
                        const RoundSliderThumbShape(enabledThumbRadius: 7),
                  ),
                  child: Slider(
                    value: bodyweight.clamp(40, 160),
                    min: 40,
                    max: 160,
                    onChanged: onBodyweightChange,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _UnitToggle extends StatelessWidget {
  final String unit; // 'kg' or 'lb'
  final ValueChanged<String> onChange;
  const _UnitToggle({required this.unit, required this.onChange});
  @override
  Widget build(BuildContext context) {
    final c = VeltColors.of(context);
    Widget chip(String label, bool active) {
      return GestureDetector(
        onTap: () => onChange(label.toLowerCase()),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: active ? c.gold : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.4,
              color: active ? c.goldInk : c.inkDim,
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: c.bg,
        border: Border.all(color: c.line),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          chip('KG', unit == 'kg'),
          chip('LB', unit == 'lb'),
        ],
      ),
    );
  }
}

// ────────────────────────────────────────────────────────────
//  STEP 3 — INTENT (goal cards)
// ────────────────────────────────────────────────────────────

class _IntentStep extends StatelessWidget {
  final String? selected;
  final ValueChanged<String> onSelect;
  const _IntentStep({required this.selected, required this.onSelect});

  static const _goals = [
    ('Build Muscle', 'Build muscle', 'Hypertrophy · progressive overload'),
    ('Strength', 'Get stronger', 'Compound lifts · low reps · heavy'),
    ('Lose Fat', 'Lose fat', 'Volume + calorie deficit guidance'),
    ('Stay Consistent', 'Stay consistent', 'Habit-first · minimum effective dose'),
  ];

  @override
  Widget build(BuildContext context) {
    final c = VeltColors.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _StepEyebrow(step: 'Step 03', name: 'Intent'),
          const SizedBox(height: 12),
          Text(
            'What are\nyou here for?',
            style: TextStyle(
              fontFamily: 'Inter',
              fontWeight: FontWeight.w900,
              fontSize: 44,
              height: 0.96,
              letterSpacing: -2.0,
              color: c.ink,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Pick a primary goal. VELT will tune program suggestions and macro targets.',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 13,
              height: 1.5,
              fontWeight: FontWeight.w500,
              color: c.inkDim,
            ),
          ),
          const SizedBox(height: 20),

          for (int i = 0; i < _goals.length; i++) ...[
            _GoalCard(
              index: i + 1,
              title: _goals[i].$2,
              sub: _goals[i].$3,
              selected: selected == _goals[i].$1,
              onTap: () => onSelect(_goals[i].$1),
            ),
            if (i < _goals.length - 1) const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

class _GoalCard extends StatelessWidget {
  final int index;
  final String title, sub;
  final bool selected;
  final VoidCallback onTap;
  const _GoalCard({
    required this.index,
    required this.title,
    required this.sub,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = VeltColors.of(context);
    return Material(
      color: selected ? c.gold : c.paper,
      borderRadius: BorderRadius.circular(VeltRadius.card),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(VeltRadius.card),
        child: Container(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
          decoration: BoxDecoration(
            border: Border.all(
                color: selected ? c.gold : c.line, width: selected ? 1.5 : 1),
            borderRadius: BorderRadius.circular(VeltRadius.card),
          ),
          child: Row(
            children: [
              Text(
                index.toString().padLeft(2, '0'),
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.6,
                  color: selected
                      ? c.goldInk.withValues(alpha: 0.7)
                      : c.inkMute,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.4,
                        color: selected ? c.goldInk : c.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      sub,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        height: 1.4,
                        fontWeight: FontWeight.w500,
                        color: selected
                            ? c.goldInk.withValues(alpha: 0.75)
                            : c.inkDim,
                      ),
                    ),
                  ],
                ),
              ),
              if (selected)
                Icon(Icons.check_circle, color: c.goldInk, size: 20)
              else
                Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: c.line, width: 1.5),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ────────────────────────────────────────────────────────────
//  STEP 4 — EQUIPMENT (2-col grid of SVG chips)
// ────────────────────────────────────────────────────────────

class _EquipmentStep extends StatelessWidget {
  final Set<String> selected;
  final ValueChanged<String> onToggle;
  const _EquipmentStep({required this.selected, required this.onToggle});

  static const _items = [
    ('barbell', 'Barbell'),
    ('dumbbell', 'Dumbbells'),
    ('cable', 'Cable'),
    ('machine', 'Machines'),
    ('bodyweight', 'Bodyweight'),
    ('kettlebell', 'Kettlebell'),
    ('band', 'Bands'),
    ('plate', 'Plates'),
  ];

  @override
  Widget build(BuildContext context) {
    final c = VeltColors.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _StepEyebrow(step: 'Step 04', name: 'Gym setup'),
          const SizedBox(height: 12),
          Text(
            'What gear\ndo you have?',
            style: TextStyle(
              fontFamily: 'Inter',
              fontWeight: FontWeight.w900,
              fontSize: 44,
              height: 0.96,
              letterSpacing: -2.0,
              color: c.ink,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'VELT will only suggest lifts you can actually do.',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 13,
              height: 1.5,
              fontWeight: FontWeight.w500,
              color: c.inkDim,
            ),
          ),
          const SizedBox(height: 20),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _items.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              mainAxisExtent: 64,
            ),
            itemBuilder: (_, i) {
              final id = _items[i].$1;
              final label = _items[i].$2;
              final on = selected.contains(id);
              return _EquipChip(
                id: id,
                label: label,
                selected: on,
                onTap: () => onToggle(id),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _EquipChip extends StatelessWidget {
  final String id, label;
  final bool selected;
  final VoidCallback onTap;
  const _EquipChip({
    required this.id,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = VeltColors.of(context);
    return Material(
      color: c.paper,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 0, 12, 0),
          decoration: BoxDecoration(
            border: Border.all(
              color: selected ? c.gold : c.line,
              width: selected ? 1.5 : 1,
            ),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 24,
                height: 24,
                child: SvgPicture.asset(
                  'assets/equipment/$id.svg',
                  colorFilter: ColorFilter.mode(
                      selected ? c.gold : c.ink, BlendMode.srcIn),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                    color: selected ? c.gold : c.ink,
                  ),
                ),
              ),
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: selected ? c.gold : Colors.transparent,
                  border: Border.all(
                      color: selected ? c.gold : c.line, width: 1.4),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: selected
                    ? Icon(Icons.check, size: 14, color: c.goldInk)
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ────────────────────────────────────────────────────────────
//  STEP 5 — SYNC
// ────────────────────────────────────────────────────────────

class _SyncStep extends StatelessWidget {
  final bool workouts, heartRate, sleep, bodyweight, reminders;
  final void Function(String key, bool val) onChange;
  const _SyncStep({
    required this.workouts,
    required this.heartRate,
    required this.sleep,
    required this.bodyweight,
    required this.reminders,
    required this.onChange,
  });

  @override
  Widget build(BuildContext context) {
    final c = VeltColors.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _StepEyebrow(step: 'Step 05', name: 'Sync'),
          const SizedBox(height: 12),
          Text(
            'One more\nthing.',
            style: TextStyle(
              fontFamily: 'Inter',
              fontWeight: FontWeight.w900,
              fontSize: 44,
              height: 0.96,
              letterSpacing: -2.0,
              color: c.ink,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Connect Apple Health to sync workouts + sleep + heart rate.',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 13,
              height: 1.5,
              fontWeight: FontWeight.w500,
              color: c.inkDim,
            ),
          ),
          const SizedBox(height: 20),

          // Health sync card
          _OnbCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        v.Label('Health sync'),
                        const SizedBox(height: 6),
                        Text(
                          'Apple Health',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.6,
                            color: c.ink,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: c.gold.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      alignment: Alignment.center,
                      child: Icon(Icons.favorite,
                          size: 18, color: c.gold),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _SyncRow(
                  label: 'Workouts',
                  value: workouts,
                  onChange: (v) => onChange('workouts', v),
                ),
                _SyncRow(
                  label: 'Heart rate',
                  value: heartRate,
                  onChange: (v) => onChange('hr', v),
                ),
                _SyncRow(
                  label: 'Sleep',
                  value: sleep,
                  onChange: (v) => onChange('sleep', v),
                ),
                _SyncRow(
                  label: 'Body weight',
                  value: bodyweight,
                  onChange: (v) => onChange('bw', v),
                  isLast: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Reminders card
          _OnbCard(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Reminders',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: c.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Streak save · weekly digest',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12,
                          color: c.inkDim,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch.adaptive(
                  value: reminders,
                  onChanged: (v) => onChange('rem', v),
                  activeColor: c.gold,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SyncRow extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool> onChange;
  final bool isLast;
  const _SyncRow({
    required this.label,
    required this.value,
    required this.onChange,
    this.isLast = false,
  });
  @override
  Widget build(BuildContext context) {
    final c = VeltColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: isLast ? Colors.transparent : c.line,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: c.ink,
              ),
            ),
          ),
          Switch.adaptive(
            value: value,
            onChanged: onChange,
            activeColor: c.gold,
          ),
        ],
      ),
    );
  }
}

// ────────────────────────────────────────────────────────────
//  SHARED
// ────────────────────────────────────────────────────────────

class _StepEyebrow extends StatelessWidget {
  final String step, name;
  const _StepEyebrow({required this.step, required this.name});
  @override
  Widget build(BuildContext context) {
    final c = VeltColors.of(context);
    return Text(
      '$step · $name',
      style: TextStyle(
        fontFamily: 'Inter',
        fontSize: 10.5,
        fontWeight: FontWeight.w800,
        letterSpacing: 3.0,
        color: c.gold,
      ),
    );
  }
}

class _OnbCard extends StatelessWidget {
  final Widget child;
  const _OnbCard({required this.child});
  @override
  Widget build(BuildContext context) {
    final c = VeltColors.of(context);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: c.paper,
        border: Border.all(color: c.line),
        borderRadius: BorderRadius.circular(VeltRadius.card),
      ),
      child: child,
    );
  }
}
