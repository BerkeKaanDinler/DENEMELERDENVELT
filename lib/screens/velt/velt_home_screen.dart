// Claude Design "01 · Home" mockup — pixel-faithful.
// Layout: VeltHeader → PlanHero (gold full-bleed CTA bottom) → Readiness card
// → Quick access row → Today's lifts list.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../theme/velt_tokens.dart';
import '../../theme/velt_spacing.dart';
import '../../widgets/velt/components.dart' as v;
import '../../widgets/velt/velt_aura.dart';
import '../../widgets/velt/velt_grain.dart';

import '../../velt_tabs.dart';
import '../../services/routine_store.dart';
import '../../services/workout_history_store.dart';
import '../../models/routine.dart';
import '../../models/workout.dart' show WorkoutExercise, CompletedWorkout;
import '../../utils/weight_unit.dart';
import '../../utils/home_helpers.dart';
import '../../services/smart_suggest.dart';
import '../../services/prefs_service.dart';

class VeltHomeScreen extends StatelessWidget {
  const VeltHomeScreen({
    super.key,
    required this.onStartWorkout,
    required this.onNavigate,
    this.lastWorkout,
  });

  final void Function(String, List<WorkoutExercise>?) onStartWorkout;
  final void Function(int tab) onNavigate;
  final CompletedWorkout? lastWorkout;

  String _dateLabel() {
    const months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    const days = ['Monday','Tuesday','Wednesday','Thursday','Friday','Saturday','Sunday'];
    final n = DateTime.now();
    return '${days[n.weekday - 1]} · ${months[n.month - 1]} ${n.day}';
  }

  int _sessionsThisWeek(List<CompletedWorkout> hist) {
    final now = DateTime.now();
    return hist.where((w) => now.difference(w.completedAt).inDays < 7).length;
  }

  @override
  Widget build(BuildContext context) {
    final c = VeltColors.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: c.bg,
      body: Stack(
        children: [
          // Cached backdrop — repaints never (RepaintBoundary)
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
                    child: VeltAura(x: 0.88, y: 0.10, size: 780)),
                Positioned.fill(
                    child: VeltGrain(
                        opacity: dark ? 0.08 : 0.14, seed: 7)),
              ]),
            ),
          ),

          SafeArea(
            bottom: false,
            child: ValueListenableBuilder<List<CompletedWorkout>>(
              valueListenable: WorkoutHistoryStore.history,
              builder: (context, history, _) {
                return ValueListenableBuilder<List<Routine>>(
                  valueListenable: RoutineStore.routines,
                  builder: (context, routines, _) {
                    final next = routines.isEmpty
                        ? null
                        : HomeHelpers.pickNextRoutine(routines);
                    // For brand-new users with no routines AND no history,
                    // seed a starter session from onboarding answers.
                    final starter = (next == null && history.isEmpty)
                        ? SmartSuggest.starterSession()
                        : null;
                    final streak = WorkoutHistoryStore.currentStreak;
                    final weekVolume =
                        WorkoutHistoryStore.totalVolumeInPeriod('week');
                    final readiness = (72 + (streak * 3)).clamp(72, 96);
                    final last7 = WorkoutHistoryStore.last7Days;

                    return RefreshIndicator(
                      onRefresh: () async {
                        await WorkoutHistoryStore.init();
                        HapticFeedback.lightImpact();
                      },
                      color: c.gold,
                      backgroundColor: c.paper,
                      child: ListView(
                        padding: const EdgeInsets.only(bottom: 120),
                        physics: const AlwaysScrollableScrollPhysics(
                            parent: BouncingScrollPhysics()),
                        children: [
                          // ── Header ────────────────────────────────────
                          v.Header(
                            eyebrow: _dateLabel(),
                            title: "Today's\nsession.",
                            trailing: _WordmarkPill(c: c),
                          ),

                          // ── Streak freeze banner ───────────────────────
                          if (PrefsService.streakFreezeActive)
                            Padding(
                              padding:
                                  const EdgeInsets.fromLTRB(20, 0, 20, 16),
                              child: _StreakFreezeBanner(c: c),
                            ),

                          // ── Plan hero card ─────────────────────────────
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: _PlanHeroCard(
                              routine: next,
                              starter: starter,
                              onStart: () {
                                if (next != null) {
                                  onStartWorkout(next.name, next.exercises);
                                } else if (starter != null) {
                                  onStartWorkout(
                                      starter.name, starter.exercises);
                                } else {
                                  onStartWorkout('Empty Workout', null);
                                }
                              },
                              onPickProgram: () => onNavigate(VeltTabs.train),
                            ),
                          ),

                          const SizedBox(height: 20),

                          // ── Readiness card ─────────────────────────────
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: _ReadinessCard(
                              score: readiness,
                              bars: last7,
                              weeklyVolume: weekVolume,
                              streak: streak,
                              sessionsWeek: _sessionsThisWeek(history),
                            ),
                          ),

                          const SizedBox(height: 24),

                          // ── Quick access row ───────────────────────────
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 20),
                            child: v.Label('Quick access'),
                          ),
                          const SizedBox(height: 10),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: Row(
                              children: [
                                Expanded(
                                  child: _QuickTile(
                                    label: 'Exercises',
                                    sub: '90+',
                                    icon: Icons.menu_book_outlined,
                                    onTap: () => onNavigate(VeltTabs.train),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: _QuickTile(
                                    label: 'Programs',
                                    sub: '10',
                                    icon: Icons.fitness_center_outlined,
                                    onTap: () => onNavigate(VeltTabs.train),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: _QuickTile(
                                    label: 'Progress',
                                    sub: 'PRs',
                                    icon: Icons.show_chart,
                                    onTap: () => onNavigate(VeltTabs.progress),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 24),

                          // ── Today's lifts ──────────────────────────────
                          if (next != null && next.exercises.isNotEmpty) ...[
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 20),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const v.Label("Today's lifts"),
                                  Text(
                                    'RE-ORDER ⇄',
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 1.6,
                                      color: c.inkDim,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 20),
                              child: v.Card(
                                padding: const EdgeInsets.symmetric(
                                    vertical: 6, horizontal: 4),
                                child: Column(
                                  children: next.exercises.take(5).toList().asMap().entries.map((e) {
                                    final i = e.key;
                                    final ex = e.value;
                                    return _LiftRow(
                                      idx: i + 1,
                                      name: ex.name,
                                      muscle: ex.muscle,
                                      sets: ex.sets.length,
                                      isLast: i ==
                                          (next.exercises.length - 1).clamp(0, 4),
                                    );
                                  }).toList(),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),

        ],
      ),
    );
  }
}

// ── VELT wordmark pill (top-right) ───────────────────────
class _WordmarkPill extends StatelessWidget {
  final VeltColors c;
  const _WordmarkPill({required this.c});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        border: Border.all(color: c.line),
        borderRadius: BorderRadius.circular(999),
      ),
      child: const v.Label('VELT · 09'),
    );
  }
}

// ── Plan hero card (with full-bleed gold CTA at bottom) ──
class _PlanHeroCard extends StatelessWidget {
  final Routine? routine;
  final StarterSession? starter;
  final VoidCallback onStart;
  final VoidCallback onPickProgram;
  const _PlanHeroCard({
    required this.routine,
    required this.starter,
    required this.onStart,
    required this.onPickProgram,
  });

  @override
  Widget build(BuildContext ctx) {
    final c = VeltColors.of(ctx);
    final dark = Theme.of(ctx).brightness == Brightness.dark;
    final r = routine;
    final s = starter;
    final hasPlan = r != null || s != null;
    final lifts = r?.exercises.length ?? s?.exercises.length ?? 0;
    final sets = r?.exercises.fold<int>(0, (sm, e) => sm + e.sets.length) ??
        s?.totalSets ??
        0;
    final mins = sets == 0 ? '—' : '${(sets * 2.5).round()}';
    final title = r?.name ?? s?.name ?? 'Empty workout';
    final eyebrow = r != null
        ? 'Plan · ${r.name}'
        : s != null
            ? 'Suggested for you'
            : 'Plan · empty';
    final subtitle = r != null
        ? 'A focused session with one clear progression target.'
        : s != null
            ? 'Seeded from your onboarding. Edit anytime from Train.'
            : 'No routine queued. Start blank or pick a program.';
    final pillLetter =
        r?.name.characters.first ?? s?.name.characters.first ?? 'V';

    return ClipRRect(
      borderRadius: BorderRadius.circular(VeltRadius.card),
      child: Container(
        decoration: BoxDecoration(
          color: c.paperHi,
          border: Border.all(color: c.line),
          borderRadius: BorderRadius.circular(VeltRadius.card),
          boxShadow: [
            BoxShadow(
              color: dark
                  ? Colors.black.withValues(alpha: 0.5)
                  : const Color(0xFF503700).withValues(alpha: 0.10),
              blurRadius: 30,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Body
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            v.Label(eyebrow),
                            const SizedBox(height: 10),
                            Text(
                              hasPlan ? title : 'Pick a program.',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontWeight: FontWeight.w900,
                                fontSize: 28,
                                height: 1.04,
                                letterSpacing: -0.84,
                                color: c.ink,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Routine letter pill (44×44 gold rounded 12)
                      if (hasPlan)
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: c.gold,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: c.gold.withValues(alpha: 0.35),
                                blurRadius: 14,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            pillLetter.toUpperCase(),
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.6,
                              color: c.goldInk,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(subtitle,
                      style: TextStyle(
                          fontSize: 13,
                          height: 1.45,
                          color: c.inkDim,
                          fontWeight: FontWeight.w500)),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      Expanded(
                          child: v.StatTile(
                              label: 'Lifts', value: '$lifts')),
                      Container(width: 1, height: 44, color: c.line),
                      Expanded(
                          child: Padding(
                              padding: const EdgeInsets.only(left: 16),
                              child: v.StatTile(
                                  label: 'Minutes', value: mins))),
                      Container(width: 1, height: 44, color: c.line),
                      Expanded(
                          child: Padding(
                              padding: const EdgeInsets.only(left: 16),
                              child: v.StatTile(
                                  label: 'Sets', value: '$sets'))),
                    ],
                  ),
                ],
              ),
            ),
            // Full-bleed gold CTA at bottom
            v.Primary(
              label: r != null
                  ? 'Start session'
                  : s != null
                      ? 'Start starter'
                      : 'Start blank',
              sub: 'Begin',
              onTap: onStart,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Readiness card ───────────────────────────────────────
class _ReadinessCard extends StatelessWidget {
  final int score;
  final List<bool> bars;
  final double weeklyVolume;
  final int streak, sessionsWeek;
  const _ReadinessCard({
    required this.score,
    required this.bars,
    required this.weeklyVolume,
    required this.streak,
    required this.sessionsWeek,
  });

  @override
  Widget build(BuildContext ctx) {
    final c = VeltColors.of(ctx);
    return v.Card(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const v.Label('Readiness'),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: c.gold.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text('Good load',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.4,
                      color: c.gold,
                    )),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              v.Num('$score', unit: '/100', size: 64),
              const Spacer(),
              SizedBox(
                  width: 110, child: v.Sparkline(bars: bars, height: 36)),
            ],
          ),
          const SizedBox(height: 16),
          Container(height: 1, color: c.line),
          const SizedBox(height: 14),
          v.SubStat(label: 'Weekly volume', value: WeightUnit.formatVolume(weeklyVolume)),
          const SizedBox(height: 8),
          v.SubStat(label: 'Streak', value: '$streak day${streak == 1 ? '' : 's'}'),
          const SizedBox(height: 8),
          v.SubStat(label: 'Sessions / wk', value: '$sessionsWeek / 7'),
        ],
      ),
    );
  }
}

// ── Quick tile ───────────────────────────────────────────
class _QuickTile extends StatelessWidget {
  final String label, sub;
  final IconData icon;
  final VoidCallback onTap;
  const _QuickTile({
    required this.label,
    required this.sub,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext ctx) {
    final c = VeltColors.of(ctx);
    return Material(
      color: c.paper,
      borderRadius: BorderRadius.circular(VeltRadius.card),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(VeltRadius.card),
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
          decoration: BoxDecoration(
            border: Border.all(color: c.line),
            borderRadius: BorderRadius.circular(VeltRadius.card),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: c.ink, size: 20),
              const SizedBox(height: 22),
              Text(label,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: c.ink,
                    letterSpacing: -0.3,
                  )),
              const SizedBox(height: 2),
              Text(sub,
                  style: TextStyle(
                      fontSize: 11,
                      color: c.inkDim,
                      fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }
}

// Tiny muscle SVG icon (28×28) — falls back to mono initials
class _LiftMuscleIcon extends StatelessWidget {
  final String muscle;
  final Color color;
  const _LiftMuscleIcon({required this.muscle, required this.color});
  @override
  Widget build(BuildContext context) {
    const ids = {
      'chest','back','shoulders','biceps','triceps','forearms',
      'core','quads','hamstrings','glutes','calves',
    };
    final id = muscle.toLowerCase();
    if (!ids.contains(id)) {
      return SizedBox(width: 28, height: 28);
    }
    return SizedBox(
      width: 28,
      height: 28,
      child: SvgPicture.asset(
        'assets/muscles/$id.svg',
        colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
      ),
    );
  }
}

// ── Lift row (Today's lifts list) ────────────────────────
class _LiftRow extends StatelessWidget {
  final int idx;
  final String name;
  final String muscle;
  final int sets;
  final bool isLast;
  const _LiftRow({
    required this.idx,
    required this.name,
    required this.muscle,
    required this.sets,
    required this.isLast,
  });
  @override
  Widget build(BuildContext ctx) {
    final c = VeltColors.of(ctx);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: isLast ? Colors.transparent : c.line),
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 22,
            child: Text(idx.toString().padLeft(2, '0'),
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.4,
                  color: c.inkMute,
                )),
          ),
          const SizedBox(width: 10),
          _LiftMuscleIcon(muscle: muscle, color: c.ink),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.2,
                      color: c.ink,
                    )),
                const SizedBox(height: 2),
                Text(muscle.toUpperCase(),
                    style: TextStyle(
                        fontSize: 10,
                        letterSpacing: 1.6,
                        color: c.inkDim,
                        fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          Text('$sets sets',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: c.inkDim,
              )),
        ],
      ),
    );
  }
}

// "Streak saved!" — visible once a streak-freeze was auto-consumed.
// Drives "come back today to keep it" behaviour.
class _StreakFreezeBanner extends StatelessWidget {
  final VeltColors c;
  const _StreakFreezeBanner({required this.c});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
      decoration: BoxDecoration(
        color: c.gold.withValues(alpha: 0.08),
        border: Border.all(color: c.gold.withValues(alpha: 0.5)),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: c.gold,
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: Icon(Icons.ac_unit_rounded, color: c.goldInk, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('STREAK SAVED',
                    style: TextStyle(
                      fontFamily: 'IBM Plex Mono',
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.6,
                      color: c.gold,
                    )),
                const SizedBox(height: 2),
                Text('A freeze covered yesterday. Lift today to keep it.',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      height: 1.35,
                      color: c.ink,
                    )),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
