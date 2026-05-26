import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../widgets/shared_widgets.dart';
import 'velt/velt_mesocycle_screen.dart';
import '../models/routine.dart';
import '../services/routine_store.dart';
import '../services/prefs_service.dart';
import '../data/program_data.dart';
import '../models/workout.dart' show WorkoutExercise;
import 'routine_editor_screen.dart';
import '../widgets/velt_redesign_widgets.dart';
import '../widgets/velt/components.dart' as v;
import '../theme/velt_tokens.dart';
import '../theme/velt_spacing.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'exercise_library_screen.dart';

// â”€â”€ Program catalogue â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _Program {
  const _Program({
    required this.id,
    required this.name,
    required this.tagline,
    required this.level,
    required this.daysPerWeek,
    required this.goal,
    required this.goalColor,
    required this.muscleGroups,
    required this.description,
    required this.bestFor,
  });
  final String id;
  final String name;
  final String tagline;
  final String level;
  final String daysPerWeek;
  final String goal;
  final Color goalColor;
  final List<String> muscleGroups;
  final String description;
  final String bestFor;
}

const _programs = [
  _Program(
    id: 'ppl',
    name: 'Push Pull Legs',
    tagline: 'The most popular muscle-building split',
    level: 'Intermediate',
    daysPerWeek: '6 days/week',
    goal: 'Build Muscle',
    goalColor: Color(0xFFD97706),
    muscleGroups: ['Chest', 'Back', 'Shoulders', 'Legs', 'Arms'],
    description:
        'Groups exercises by movement type: pushing muscles (chest/shoulders/triceps), pulling muscles (back/biceps), and legs. '
        'Each group is trained twice per week. Most popular split for building a balanced physique.',
    bestFor:
        'Someone who can train 5-6 days/week and wants to build muscle evenly.',
  ),
  _Program(
    id: '5x5',
    name: 'StrongLifts 5Ã—5',
    tagline: 'The fastest way for beginners to get strong',
    level: 'Beginner',
    daysPerWeek: '3 days/week',
    goal: 'Get Strong',
    goalColor: Color(0xFF22C55E),
    muscleGroups: ['Full Body', 'Compound', 'Squat', 'Bench', 'Row'],
    description:
        'Only 3 compound exercises per session: Squat, Bench Press/OHP, and Barbell Row/Deadlift. '
        'Add 2.5 kg every workout. Simple, proven, and very effective for beginners.',
    bestFor:
        'Absolute beginners who want to get strong fast with minimum complexity.',
  ),
  _Program(
    id: '531',
    name: '5/3/1 by Wendler',
    tagline: 'Long-term strength through wave loading',
    level: 'Intermediate',
    daysPerWeek: '4 days/week',
    goal: 'Get Strong',
    goalColor: Color(0xFF22C55E),
    muscleGroups: ['Squat', 'Bench', 'Deadlift', 'OHP'],
    description:
        '4 main lifts, each trained once per week with rotating intensity: 65/75/85%, 70/80/90%, 75/85/95%, then deload. '
        'The top set is taken to near failure (AMRAP). Works for years without burning out.',
    bestFor:
        'Someone who has been lifting 6+ months and wants to keep getting stronger long-term.',
  ),
  _Program(
    id: 'ul',
    name: 'Upper / Lower',
    tagline: 'Balanced 4-day split, great for beginners',
    level: 'Beginner',
    daysPerWeek: '4 days/week',
    goal: 'Build Muscle',
    goalColor: Color(0xFFD97706),
    muscleGroups: ['Upper Body', 'Lower Body', 'Compound'],
    description:
        'Two upper-body days and two lower-body days per week. Upper A focuses on strength (lower reps), Upper B on volume (higher reps). '
        'Each muscle gets hit twice per week, which is ideal for growth.',
    bestFor:
        'Beginners or intermediates who want a simple, proven 4-day schedule.',
  ),
  _Program(
    id: 'gzclp',
    name: 'GZCLP',
    tagline: 'Tier-based training for strength + volume',
    level: 'Intermediate',
    daysPerWeek: '3â€“4 days/week',
    goal: 'Strength + Size',
    goalColor: Color(0xFF6366F1),
    muscleGroups: ['Full Body', 'Compound', 'Accessories'],
    description:
        'Uses a tier system: T1 (5Ã—3 max strength), T2 (4Ã—6 volume), T3 (isolation/accessories). '
        'Linear progression on all tiers with different failure protocols. Very systematic.',
    bestFor:
        'Lifters who want a structured system that builds both strength and size simultaneously.',
  ),
  _Program(
    id: 'nsuns',
    name: 'nSuns 5/3/1',
    tagline: 'High volume powerlifting â€” not for beginners',
    level: 'Advanced',
    daysPerWeek: '5 days/week',
    goal: 'Powerlifting',
    goalColor: Color(0xFF6366F1),
    muscleGroups: ['Squat', 'Bench', 'Deadlift', 'OHP'],
    description:
        'Adds significant volume to the classic 5/3/1 framework through 8-9 set ladders per main lift. '
        'Weekly progression on training maxes. Very demanding â€” requires good recovery.',
    bestFor:
        'Experienced lifters who want maximum strength gains and can handle 5 hard sessions/week.',
  ),
  _Program(
    id: 'beg-full',
    name: 'Beginner Full Body',
    tagline: 'The safest way to start lifting',
    level: 'Beginner',
    daysPerWeek: '3 days/week',
    goal: 'Get Strong',
    goalColor: Color(0xFF22C55E),
    muscleGroups: ['Full Body', 'Compound', 'Squat', 'Bench', 'Deadlift'],
    description:
        'Two alternating full-body workouts, each containing a squat, a press, a pull, and a hinge. '
        'Trains every muscle three times per week with low enough volume to recover between sessions.',
    bestFor:
        'True beginners who want to build a foundation of strength and technique.',
  ),
  _Program(
    id: 'ppl-3d',
    name: 'PPL 3-Day',
    tagline: 'Push Pull Legs â€” compact 3-day version',
    level: 'Intermediate',
    daysPerWeek: '3 days/week',
    goal: 'Build Muscle',
    goalColor: Color(0xFFD97706),
    muscleGroups: ['Chest', 'Back', 'Shoulders', 'Legs', 'Arms'],
    description:
        'A condensed PPL where each muscle group is trained once per week with higher volume per session. '
        'Good for those who want the PPL split but can only train 3 days.',
    bestFor:
        'Intermediates with busy schedules who prefer full sessions over training frequency.',
  ),
  _Program(
    id: 'fb-hyper',
    name: 'Full Body Hypertrophy',
    tagline: 'High-frequency full body for muscle growth',
    level: 'Intermediate',
    daysPerWeek: '3 days/week',
    goal: 'Build Muscle',
    goalColor: Color(0xFFD97706),
    muscleGroups: ['Full Body', 'Compound', 'Isolation'],
    description:
        'Trains every muscle three times per week with moderate weight and higher rep ranges. '
        'Each of the three sessions has a different emphasis: squat, hip hinge, and deadlift patterns.',
    bestFor:
        'Intermediates who want maximum muscle growth with 3 training days.',
  ),
  _Program(
    id: 'strength-3d',
    name: 'Strength 3-Day',
    tagline: 'Pure strength, minimum fluff',
    level: 'Intermediate',
    daysPerWeek: '3 days/week',
    goal: 'Get Strong',
    goalColor: Color(0xFF22C55E),
    muscleGroups: ['Squat', 'Bench', 'Deadlift', 'OHP', 'Row'],
    description:
        'Two alternating workouts focused on the big 5 compound lifts with low reps and high intensity. '
        'No isolation work â€” just the movements that build the most strength.',
    bestFor:
        'Lifters who want to increase their squat, bench, deadlift, and overhead press.',
  ),
  _Program(
    id: 'powerbuilding',
    name: 'Powerbuilding',
    tagline: 'Strength and size â€” best of both worlds',
    level: 'Intermediate',
    daysPerWeek: '4 days/week',
    goal: 'Strength + Size',
    goalColor: Color(0xFF6366F1),
    muscleGroups: ['Squat', 'Bench', 'Deadlift', 'OHP', 'Full Body'],
    description:
        'Each session starts with a powerlifting-style strength block (low reps, high intensity) '
        'followed by bodybuilding-style accessory volume. The best approach for getting both stronger and bigger.',
    bestFor:
        'Intermediate lifters who want to get strong on the big lifts while building visible muscle.',
  ),
  _Program(
    id: 'chest-tri',
    name: 'Chest & Triceps Focus',
    tagline: 'Build a powerful pushing presence',
    level: 'Intermediate',
    daysPerWeek: '3 days/week',
    goal: 'Build Muscle',
    goalColor: Color(0xFFD97706),
    muscleGroups: ['Chest', 'Triceps', 'Shoulders'],
    description:
        'Three rotating push sessions targeting chest and triceps from multiple angles. '
        'Combines heavy compound pressing with isolation work for complete development.',
    bestFor:
        'Anyone who wants to prioritize upper body pushing strength and chest size.',
  ),
  _Program(
    id: 'back-bi',
    name: 'Back & Biceps Focus',
    tagline: 'Build width, thickness, and arm size',
    level: 'Intermediate',
    daysPerWeek: '3 days/week',
    goal: 'Build Muscle',
    goalColor: Color(0xFFD97706),
    muscleGroups: ['Back', 'Biceps', 'Rear Delt'],
    description:
        'Three rotating pull sessions targeting back width, back thickness, and biceps. '
        'Includes deadlifts, rows, pulldowns, and curls for complete posterior chain development.',
    bestFor: 'Anyone who wants to build a wider, thicker back and bigger arms.',
  ),
  _Program(
    id: 'leg-growth',
    name: 'Leg Growth Focus',
    tagline: 'Quad, hamstring, and glute development',
    level: 'Intermediate',
    daysPerWeek: '3 days/week',
    goal: 'Build Muscle',
    goalColor: Color(0xFFD97706),
    muscleGroups: ['Quads', 'Hamstrings', 'Glutes', 'Calves'],
    description:
        'Three leg sessions with different emphases: quad-dominant, posterior chain, and full leg. '
        'Combines squats, hinges, hip thrusts, lunges, and isolation work for complete leg development.',
    bestFor: 'Anyone who wants to build bigger, more defined legs.',
  ),
  _Program(
    id: 'shoulders',
    name: 'Shoulder Width Focus',
    tagline: 'Build the width that defines your physique',
    level: 'Intermediate',
    daysPerWeek: '3 days/week',
    goal: 'Build Muscle',
    goalColor: Color(0xFFD97706),
    muscleGroups: ['Shoulders', 'Traps', 'Rear Delt'],
    description:
        'Three shoulder sessions targeting front, side, and rear deltoids. '
        'High lateral raise volume for width, balanced with pressing strength and rear delt health.',
    bestFor:
        'Anyone who wants broader shoulders and a more athletic-looking upper body.',
  ),
];

// â”€â”€ TrainScreen â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class TrainScreen extends StatefulWidget {
  const TrainScreen({super.key, required this.onStartWorkout});
  final void Function(String, List<WorkoutExercise>?) onStartWorkout;

  @override
  State<TrainScreen> createState() => _TrainScreenState();
}

class _TrainScreenState extends State<TrainScreen> {
  String _levelFilter = 'All';
  _Program? _selectedProgram;

  void _openNewRoutine() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const RoutineEditorScreen()),
    );
  }

  void _showRoutineOptions(BuildContext context, Routine r) {
    final c = Theme.of(context).extension<AppColors>()!;
    HapticFeedback.selectionClick();
    showModalBottomSheet(
      context: context,
      backgroundColor: c.surfaceElevated,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 36,
              height: 4,
              margin: const EdgeInsets.only(top: 12, bottom: 16),
              decoration: BoxDecoration(
                color: c.divider,
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Text(
                r.name,
                style:
                    AppTypography.titleM(c.textPrimary).copyWith(fontSize: 16),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            ListTile(
              leading:
                  Icon(Icons.play_circle_outline_rounded, color: c.accentIron),
              title: Text('Start Workout',
                  style: AppTypography.bodyM(c.textPrimary)),
              onTap: () {
                Navigator.pop(context);
                _startRoutine(r);
              },
            ),
            ListTile(
              leading: Icon(Icons.edit_outlined, color: c.textSecondary),
              title: Text('Edit Routine',
                  style: AppTypography.bodyM(c.textPrimary)),
              onTap: () {
                Navigator.pop(context);
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => RoutineEditorScreen(existing: r),
                  ),
                );
              },
            ),
            ListTile(
              leading: Icon(Icons.delete_outline_rounded, color: c.errorRose),
              title: Text('Delete Routine',
                  style: AppTypography.bodyM(c.errorRose)),
              onTap: () {
                Navigator.pop(context);
                _confirmDelete(r);
              },
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ),
      ),
    );
  }

  void _startRoutine(Routine r) {
    widget.onStartWorkout(r.name, r.exercises.isNotEmpty ? r.exercises : null);
  }

  void _openExerciseLibrary() {
    HapticFeedback.selectionClick();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ExerciseLibraryScreen(
          onStartWorkout: (name, exercises) {
            Navigator.of(context).pop();
            widget.onStartWorkout(name, exercises);
          },
        ),
      ),
    );
  }

  void _confirmDelete(Routine r) {
    RoutineStore.delete(r.id);
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(
        content: Text('"${r.name}" deleted'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => RoutineStore.add(r),
        ),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 4),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.sm)),
      ));
  }

  @override
  Widget build(BuildContext context) {
    if (_selectedProgram != null) {
      return _ProgramDetailScreen(
        program: _selectedProgram!,
        onBack: () => setState(() => _selectedProgram = null),
        onStartWorkout: widget.onStartWorkout,
        onProgramAdded: () => setState(() => _selectedProgram = null),
      );
    }

    final c = Theme.of(context).extension<AppColors>()!;
    final experienceLevel = PrefsService.experienceLevel;
    final fitnessGoal = PrefsService.fitnessGoal;
    final filtered = _levelFilter == 'All'
        ? _programs
        : _programs.where((p) => p.level == _levelFilter).toList();

    return _FreshTrainScreen(
      onStartWorkout: widget.onStartWorkout,
      onOpenNewRoutine: _openNewRoutine,
      onStartRoutine: _startRoutine,
      onRoutineOptions: (r) => _showRoutineOptions(context, r),
      onProgramSelected: (p) => setState(() => _selectedProgram = p),
      onOpenLibrary: _openExerciseLibrary,
      filteredPrograms: filtered,
    );
  }
}

// â”€â”€ Quick Start Bar (compact) â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _FreshTrainScreen extends StatelessWidget {
  const _FreshTrainScreen({
    required this.onStartWorkout,
    required this.onOpenNewRoutine,
    required this.onStartRoutine,
    required this.onRoutineOptions,
    required this.onProgramSelected,
    required this.onOpenLibrary,
    required this.filteredPrograms,
  });

  final void Function(String, List<WorkoutExercise>?) onStartWorkout;
  final VoidCallback onOpenNewRoutine;
  final ValueChanged<Routine> onStartRoutine;
  final ValueChanged<Routine> onRoutineOptions;
  final ValueChanged<_Program> onProgramSelected;
  final VoidCallback onOpenLibrary;
  final List<_Program> filteredPrograms;

  @override
  Widget build(BuildContext context) {
    // Claude Design "02 Â· Train" mockup â€” pixel-faithful.
    // Layout: Header â†’ 2-up gold/neutral actions â†’ routines list â†’ programs grid.
    final vc = VeltColors.of(context);
    return VeltScreen(
      padding: const EdgeInsets.fromLTRB(0, 8, 0, 0),
      child: ValueListenableBuilder<List<Routine>>(
        valueListenable: RoutineStore.routines,
        builder: (context, routines, _) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              v.Header(
                eyebrow: 'Workout hub',
                title: 'Train.',
                trailing: _LibraryPill(onTap: onOpenLibrary),
              ),

              // Two-up actions â€” equal-height card tiles, icon-top + label-bottom
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                    Expanded(
                      child: _TrainActionTile(
                        label: 'Empty workout',
                        sub: 'Start blank',
                        icon: Icons.add_rounded,
                        gold: true,
                        onTap: () => onStartWorkout('Empty Workout', null),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _TrainActionTile(
                        label: 'Build routine',
                        sub: 'Compose',
                        icon: Icons.tune_rounded,
                        gold: false,
                        onTap: onOpenNewRoutine,
                      ),
                    ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Your routines Â· N    View all â†’
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    v.Label(routines.isEmpty
                        ? 'Your routines'
                        : 'Your routines Â· ${routines.length}'),
                    Text(
                      'View all â†’',
                      style: TextStyle(
                        fontFamily: 'IBM Plex Mono',
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.4,
                        color: vc.inkDim,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: routines.isEmpty
                    ? _EmptyRoutinesCard(onTap: onOpenNewRoutine)
                    : Column(
                        children: [
                          for (int i = 0; i < routines.length.clamp(0, 4); i++) ...[
                            _RoutineRow(
                              routine: routines[i],
                              onStart: () => onStartRoutine(routines[i]),
                              onMore: () => onRoutineOptions(routines[i]),
                            ),
                            if (i < routines.length.clamp(0, 4) - 1)
                              const SizedBox(height: 8),
                          ],
                        ],
                      ),
              ),
              const SizedBox(height: 24),

              // Mesocycle entry point
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _MesocycleCta(onStartWorkout: onStartWorkout),
              ),

              const SizedBox(height: 24),

              // All programs grid Â· Programs Â· 10+    BROWSE
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    v.Label(filteredPrograms.length >= 10
                        ? 'Programs Â· 10+'
                        : 'Programs Â· ${filteredPrograms.length}'),
                    Text(
                      'BROWSE',
                      style: TextStyle(
                        fontFamily: 'IBM Plex Mono',
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.6,
                        color: vc.gold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  'Pick a structured plan. Every program is editable after enrolment.',
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.45,
                    color: vc.inkDim,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _ProgramGrid(
                  programs: filteredPrograms,
                  onSelect: onProgramSelected,
                ),
              ),
              const SizedBox(height: 24),
            ],
          );
        },
      ),
    );
  }
}

/// Equal-height action tile (Empty workout / Build routine)
class _TrainActionTile extends StatelessWidget {
  final String label, sub;
  final IconData icon;
  final bool gold;
  final VoidCallback onTap;
  const _TrainActionTile({
    required this.label,
    required this.sub,
    required this.icon,
    required this.gold,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = VeltColors.of(context);
    final bgColor = gold ? c.gold : c.paper;
    final fgInk = gold ? c.goldInk : c.ink;
    final fgDim = gold ? c.goldInk.withValues(alpha: 0.7) : c.inkDim;
    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(VeltRadius.card),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(VeltRadius.card),
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
          decoration: BoxDecoration(
            border: Border.all(color: gold ? c.gold : c.line),
            borderRadius: BorderRadius.circular(VeltRadius.card),
            boxShadow: gold
                ? [
                    BoxShadow(
                      color: c.gold.withValues(alpha: 0.30),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ]
                : const [],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: gold
                          ? Colors.black.withValues(alpha: 0.16)
                          : c.bg,
                      borderRadius: BorderRadius.circular(10),
                      border: gold
                          ? null
                          : Border.all(color: c.lineHi),
                    ),
                    child: Icon(icon, color: fgInk, size: 18),
                  ),
                  Icon(Icons.arrow_forward, color: fgInk, size: 18),
                ],
              ),
              const SizedBox(height: 22),
              Text(sub.toUpperCase(),
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.6,
                    color: fgDim,
                  )),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.35,
                  height: 1.08,
                  color: fgInk,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// VELT Â· LIBRARY pill â€” trailing on header
class _LibraryPill extends StatelessWidget {
  final VoidCallback onTap;
  const _LibraryPill({required this.onTap});
  @override
  Widget build(BuildContext context) {
    final c = VeltColors.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          border: Border.all(color: c.line),
          borderRadius: BorderRadius.circular(999),
        ),
        child: const v.Label('Library â†’'),
      ),
    );
  }
}

class _EmptyRoutinesCard extends StatelessWidget {
  final VoidCallback onTap;
  const _EmptyRoutinesCard({required this.onTap});
  @override
  Widget build(BuildContext context) {
    final c = VeltColors.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: c.paper,
        border: Border.all(color: c.line),
        borderRadius: BorderRadius.circular(VeltRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'No routines yet.',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 17,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
              color: c.ink,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Build one from scratch, or pick a program below.',
            style: TextStyle(
                fontSize: 13,
                height: 1.45,
                color: c.inkDim,
                fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}

class _RoutineRow extends StatelessWidget {
  final Routine routine;
  final VoidCallback onStart;
  final VoidCallback onMore;
  const _RoutineRow({
    required this.routine,
    required this.onStart,
    required this.onMore,
  });

  @override
  Widget build(BuildContext context) {
    final c = VeltColors.of(context);
    final initial = routine.name.characters.first.toUpperCase();
    return Container(
      decoration: BoxDecoration(
        color: c.paper,
        border: Border.all(color: c.line),
        borderRadius: BorderRadius.circular(VeltRadius.card),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(VeltRadius.card),
        child: InkWell(
          onTap: onStart,
          onLongPress: onMore,
          borderRadius: BorderRadius.circular(VeltRadius.card),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: Row(
              children: [
                // Mono avatar
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: c.bg,
                    border: Border.all(color: c.lineHi),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    initial,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.4,
                      color: c.ink,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        routine.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.2,
                          color: c.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${routine.lastDoneLabel} Â· ${routine.exercises.length} lifts',
                        style: TextStyle(
                          fontSize: 11,
                          letterSpacing: 0.4,
                          color: c.inkDim,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                // Start arrow chip
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    color: c.gold,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    children: [
                      Text(
                        'Start',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2,
                          color: c.goldInk,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(Icons.arrow_forward,
                          size: 13, color: c.goldInk),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProgramGrid extends StatelessWidget {
  final List<_Program> programs;
  final ValueChanged<_Program> onSelect;
  const _ProgramGrid({required this.programs, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: programs.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 0.78,
      ),
      itemBuilder: (_, i) => _ProgramTile(
        program: programs[i],
        onTap: () => onSelect(programs[i]),
      ),
    );
  }
}

const Set<String> _kProgramSvgIds = {
  'ppl', '5x5', '531', 'ul', 'gzclp', 'nsuns', 'phul', 'phat', 'fb3', 'bro',
};

class _ProgramTile extends StatelessWidget {
  final _Program program;
  final VoidCallback onTap;
  const _ProgramTile({required this.program, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = VeltColors.of(context);
    return Material(
      color: c.paper,
      borderRadius: BorderRadius.circular(VeltRadius.card),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(VeltRadius.card),
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
          decoration: BoxDecoration(
            border: Border.all(color: c.line),
            borderRadius: BorderRadius.circular(VeltRadius.card),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Goal dot
                  Container(
                    width: 8,
                    height: 8,
                    margin: const EdgeInsets.only(top: 4),
                    decoration: BoxDecoration(
                      color: program.goalColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  // Days-per-week chip
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: c.bg,
                      border: Border.all(color: c.line),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      program.daysPerWeek.replaceAll(' days/week', 'd/wk'),
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                        color: c.inkDim,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              // Program SVG identity (assets/programs/{id}.svg) â€” fallback to initial
              Center(
                child: SizedBox(
                  width: 72,
                  height: 72,
                  child: _kProgramSvgIds.contains(program.id)
                      ? SvgPicture.asset(
                          'assets/programs/${program.id}.svg',
                          colorFilter:
                              ColorFilter.mode(c.ink, BlendMode.srcIn),
                        )
                      : Container(
                          decoration: BoxDecoration(
                            color: c.bg,
                            border: Border.all(color: c.lineHi),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            program.name.characters.first.toUpperCase(),
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 28,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.8,
                              color: c.ink,
                            ),
                          ),
                        ),
                ),
              ),
              const Spacer(),
              Text(
                program.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14.5,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.3,
                  height: 1.12,
                  color: c.ink,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                program.tagline,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  height: 1.35,
                  color: c.inkDim,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                program.level.toUpperCase(),
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 9.5,
                  letterSpacing: 1.6,
                  color: c.inkMute,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickTrainTile extends StatelessWidget {
  const _QuickTrainTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final String icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColors>()!;
    return GestureDetector(
      onTap: onTap,
      child: VeltPanel(
        padding: const EdgeInsets.all(9),
        child: SizedBox(
          height: 51,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: Color.lerp(c.surfaceHigh, c.accentIron, .13),
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Center(
                  child: Text(
                    icon,
                    style: TextStyle(
                      color: c.accentIron,
                      fontWeight: FontWeight.w900,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Inter',
                  color: c.textPrimary,
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickStartBar extends StatelessWidget {
  const _QuickStartBar({required this.onQuickStart, required this.c});
  final VoidCallback onQuickStart;
  final AppColors c;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.mediumImpact();
        onQuickStart();
      },
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        decoration: BoxDecoration(
          color: c.surfaceElevated,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: c.divider.withValues(alpha: 0.6)),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: c.accentIron.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Icon(Icons.bolt_rounded, color: c.accentIron, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Empty Workout',
                    style: AppTypography.titleS(c.textPrimary)
                        .copyWith(fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Quick session â€” no routine needed',
                    style: AppTypography.bodyS(c.textTertiary)
                        .copyWith(fontSize: 11),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded,
                size: 13, color: c.textTertiary),
          ],
        ),
      ),
    );
  }
}

// â”€â”€ Routine Card (rich version) â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _RoutineCard extends StatelessWidget {
  const _RoutineCard({
    required this.routine,
    required this.onTap,
    required this.onLongPress,
    required this.c,
  });
  final Routine routine;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final AppColors c;

  String get _estimatedTime {
    final sets = routine.exercises.fold(0, (a, e) => a + e.sets.length);
    final mins = (sets * 2.5).round();
    return '~$mins min';
  }

  List<String> get _muscleGroups {
    final groups = routine.exercises.map((e) => e.muscle).toSet().toList();
    return groups.take(3).toList();
  }

  bool get _doneToday {
    if (routine.lastDone == null) return false;
    final now = DateTime.now();
    final d = routine.lastDone!;
    return d.year == now.year && d.month == now.month && d.day == now.day;
  }

  @override
  Widget build(BuildContext context) {
    final muscles = _muscleGroups;
    final exCount = routine.exercises.length;
    final doneToday = _doneToday;

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Opacity(
        opacity: doneToday ? 0.70 : 1.0,
        child: Container(
          decoration: BoxDecoration(
            color: c.surfaceElevated,
            border:
                Border.all(color: c.divider.withValues(alpha: 0.5), width: 0.5),
          ),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Left color bar â€” thicker accent
                Container(width: 4, color: routine.color),
                // Content
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 10, 14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                routine.name,
                                style: AppTypography.titleM(c.textPrimary)
                                    .copyWith(
                                        fontSize: 15, letterSpacing: -0.1),
                              ),
                              const SizedBox(height: 7),
                              if (muscles.isNotEmpty)
                                Wrap(
                                  spacing: 5,
                                  runSpacing: 4,
                                  children: muscles
                                      .map((m) => Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 7, vertical: 2.5),
                                            decoration: BoxDecoration(
                                              color: c.surfaceHigh,
                                              borderRadius:
                                                  BorderRadius.circular(
                                                      AppRadius.full),
                                            ),
                                            child: Text(
                                              m,
                                              style: AppTypography.caption(
                                                      c.textSecondary)
                                                  .copyWith(
                                                      fontSize: 10,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                      letterSpacing: 0.2),
                                            ),
                                          ))
                                      .toList(),
                                ),
                              const SizedBox(height: 9),
                              Row(
                                children: [
                                  Text(
                                    '$exCount ex Â· $_estimatedTime',
                                    style: AppTypography.caption(c.textTertiary)
                                        .copyWith(
                                            fontSize: 10, letterSpacing: 0.01),
                                  ),
                                  if (doneToday) ...[
                                    const SizedBox(width: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: c.successLime
                                            .withValues(alpha: 0.12),
                                        borderRadius: BorderRadius.circular(
                                            AppRadius.full),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(Icons.check_rounded,
                                              size: 9, color: c.successLime),
                                          const SizedBox(width: 3),
                                          Text('Done today',
                                              style: AppTypography.caption(
                                                      c.successLime)
                                                  .copyWith(
                                                      fontSize: 9.5,
                                                      fontWeight:
                                                          FontWeight.w600)),
                                        ],
                                      ),
                                    ),
                                  ] else if (routine.lastDone != null) ...[
                                    Text(
                                      ' Â· Done ${routine.lastDoneLabel}',
                                      style:
                                          AppTypography.caption(c.textTertiary)
                                              .copyWith(
                                                  fontSize: 10,
                                                  letterSpacing: 0.01),
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            GestureDetector(
                              onTap: onLongPress,
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Icon(Icons.more_horiz_rounded,
                                    size: 20, color: c.textSecondary),
                              ),
                            ),
                            const SizedBox(height: 8),
                            GestureDetector(
                              onTap: () {
                                HapticFeedback.mediumImpact();
                                onTap();
                              },
                              child: doneToday
                                  ? Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 11, vertical: 9),
                                      decoration: BoxDecoration(
                                        borderRadius:
                                            BorderRadius.circular(AppRadius.sm),
                                        border: Border.all(
                                          color: routine.color
                                              .withValues(alpha: 0.55),
                                          width: 1.2,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(Icons.replay_rounded,
                                              size: 11,
                                              color: routine.color
                                                  .withValues(alpha: 0.85)),
                                          const SizedBox(width: 4),
                                          Text(
                                            'Again',
                                            style: AppTypography.caption(
                                              routine.color
                                                  .withValues(alpha: 0.85),
                                            ).copyWith(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w700),
                                          ),
                                        ],
                                      ),
                                    )
                                  : Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 13, vertical: 9),
                                      decoration: BoxDecoration(
                                        color: c.accentIron,
                                        borderRadius:
                                            BorderRadius.circular(AppRadius.sm),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(Icons.play_arrow_rounded,
                                              size: 12, color: Colors.white),
                                          const SizedBox(width: 4),
                                          Text(
                                            'Start',
                                            style: AppTypography.caption(
                                                    Colors.white)
                                                .copyWith(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w700,
                                                    letterSpacing: 0.02),
                                          ),
                                        ],
                                      ),
                                    ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// â”€â”€ Empty Routines state â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _EmptyRoutines extends StatelessWidget {
  const _EmptyRoutines({
    required this.onAdd,
    required this.onBrowsePrograms,
    required this.c,
  });
  final VoidCallback onAdd;
  final VoidCallback onBrowsePrograms;
  final AppColors c;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: c.surfaceElevated,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: c.divider.withValues(alpha: 0.5)),
      ),
      child: Column(
        children: [
          Icon(Icons.fitness_center_outlined, size: 32, color: c.textTertiary),
          const SizedBox(height: 12),
          Text(
            'No routines yet',
            style: AppTypography.titleS(c.textPrimary).copyWith(fontSize: 15),
          ),
          const SizedBox(height: 6),
          Text(
            'Create your own routine or add a ready-made program below.',
            style: AppTypography.bodyS(c.textTertiary)
                .copyWith(fontSize: 12, height: 1.5),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: GhostButton(
                  label: 'Create Routine',
                  onPressed: onAdd,
                  height: 40,
                  fontSize: 12,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: PrimaryButton(
                  label: 'Browse Programs',
                  onPressed: onBrowsePrograms,
                  width: double.infinity,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// â”€â”€ Recommended banner â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _RecommendedBanner extends StatelessWidget {
  const _RecommendedBanner({required this.text, required this.c});
  final String text;
  final AppColors c;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.surfaceElevated,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: c.divider.withValues(alpha: 0.5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: c.surfaceHigh,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Icon(Icons.info_outline_rounded,
                size: 16, color: c.textSecondary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'RECOMMENDED FOR YOU',
                  style: AppTypography.caption(c.textSecondary).copyWith(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.02),
                ),
                const SizedBox(height: 4),
                Text(
                  text,
                  style: AppTypography.bodyS(c.textPrimary)
                      .copyWith(fontSize: 13, height: 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// â”€â”€ Program Card â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _ProgramCard extends StatelessWidget {
  const _ProgramCard({
    required this.program,
    required this.onTap,
    required this.c,
    this.matchesGoal = false,
    this.isTopRecommended = false,
  });
  final _Program program;
  final VoidCallback onTap;
  final AppColors c;
  final bool matchesGoal;
  final bool isTopRecommended;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: c.surfaceElevated,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: isTopRecommended
                ? c.accentIron.withValues(alpha: 0.35)
                : c.divider.withValues(alpha: 0.4),
            width: isTopRecommended ? 1.0 : 0.5,
          ),
        ),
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
                      Text(
                        program.name,
                        style: AppTypography.titleS(c.textPrimary)
                            .copyWith(fontSize: 15, letterSpacing: -0.1),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        program.tagline,
                        style: AppTypography.bodyS(c.textSecondary)
                            .copyWith(fontSize: 12, height: 1.4),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                // Level badge
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: _levelColor(program.level).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                  child: Text(
                    program.level.toUpperCase(),
                    style: AppTypography.caption(
                      _levelColor(program.level),
                    ).copyWith(
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Stats row
            Row(
              children: [
                _PillStat(
                  icon: Icons.calendar_today_rounded,
                  label: program.daysPerWeek,
                  c: c,
                ),
                const SizedBox(width: 8),
                _PillStat(
                  icon: Icons.flag_outlined,
                  label: program.goal,
                  c: c,
                ),
                const Spacer(),
                if (isTopRecommended)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.star_rounded, size: 10, color: c.accentIron),
                      const SizedBox(width: 3),
                      Text(
                        'Recommended',
                        style: AppTypography.caption(c.accentIron)
                            .copyWith(fontSize: 9, fontWeight: FontWeight.w700),
                      ),
                    ],
                  )
                else
                  Text(
                    'View details â†’',
                    style: AppTypography.caption(c.accentIron)
                        .copyWith(fontSize: 11, fontWeight: FontWeight.w600),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _levelColor(String level) => switch (level) {
        'Beginner' => const Color(0xFF22C55E),
        'Advanced' => const Color(0xFFEF4444),
        _ => const Color(0xFFD97706),
      };
}

class _PillStat extends StatelessWidget {
  const _PillStat({
    required this.icon,
    required this.label,
    required this.c,
    this.color,
  });
  final IconData icon;
  final String label;
  final AppColors c;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final col = color ?? c.textTertiary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: col.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: col),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppTypography.caption(col)
                .copyWith(fontSize: 10, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

// â”€â”€ Program Detail Screen â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _ProgramDetailScreen extends StatelessWidget {
  const _ProgramDetailScreen({
    required this.program,
    required this.onBack,
    required this.onStartWorkout,
    required this.onProgramAdded,
  });

  final _Program program;
  final VoidCallback onBack;
  final void Function(String, List<WorkoutExercise>?) onStartWorkout;
  final VoidCallback onProgramAdded;

  void _addProgram(BuildContext context) {
    final c = Theme.of(context).extension<AppColors>()!;
    final veltProgram = programById(program.id);
    if (veltProgram == null) return;

    final alreadyAdded = veltProgram.routines.isNotEmpty &&
        RoutineStore.containsId(veltProgram.routines.first.id);

    if (alreadyAdded) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${veltProgram.name} is already in My Routines'),
          backgroundColor: c.surfaceHigh,
        ),
      );
      return;
    }

    RoutineStore.addAll(veltProgram.routines);
    HapticFeedback.mediumImpact();

    // Show success dialog with option to start now
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: c.surfaceElevated,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg)),
        title: Row(
          children: [
            Icon(Icons.check_circle_rounded, color: c.successLime, size: 22),
            const SizedBox(width: 8),
            Text('Program Added!', style: AppTypography.titleM(c.textPrimary)),
          ],
        ),
        content: Text(
          '${veltProgram.routines.length} routines from ${veltProgram.name} are now in My Routines.\n\nStart your first workout?',
          style: AppTypography.bodyS(c.textSecondary).copyWith(height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              onProgramAdded();
            },
            child: Text('Later', style: AppTypography.bodyM(c.textSecondary)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              final firstRoutine = veltProgram.routines.first;
              onStartWorkout(
                firstRoutine.name,
                firstRoutine.exercises,
              );
            },
            child: Text('Start Now',
                style: AppTypography.bodyM(c.accentIron)
                    .copyWith(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColors>()!;
    final veltData = _programStaticData[program.id];

    return _FreshProgramDetailScreen(
      program: program,
      veltData: veltData,
      onBack: onBack,
      onAddProgram: () => _addProgram(context),
      onStartRoutine: (routine) {
        HapticFeedback.mediumImpact();
        onStartWorkout(routine.name, routine.exercises);
      },
    );
  }

  Color _levelColor(String level) => switch (level) {
        'Beginner' => const Color(0xFF22C55E),
        'Advanced' => const Color(0xFFEF4444),
        _ => const Color(0xFFD97706),
      };
}

class _FreshProgramDetailScreen extends StatelessWidget {
  const _FreshProgramDetailScreen({
    required this.program,
    required this.veltData,
    required this.onBack,
    required this.onAddProgram,
    this.onStartRoutine,
  });

  final _Program program;
  final _ProgramStaticData? veltData;
  final VoidCallback onBack;
  final VoidCallback onAddProgram;
  final void Function(Routine routine)? onStartRoutine;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColors>()!;
    final veltProgram = programById(program.id);

    return VeltScreen(
      bottomPadding: 34,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          VeltTopBar(
            title: program.name,
            subtitle: '${program.level} Â· ${program.daysPerWeek}',
            onBack: onBack,
            trailing: VeltPill(program.goal, accent: true),
          ),
          const SizedBox(height: 14),
          VeltPanel(
            hero: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                VeltLabel(program.goal),
                const SizedBox(height: 10),
                Text(
                  program.tagline,
                  style: TextStyle(
                    color: c.textPrimary,
                    fontSize: 31,
                    height: 1.06,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  program.description,
                  style: TextStyle(
                    color: c.textSecondary,
                    fontSize: 13,
                    height: 1.5,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0,
                  ),
                ),
              ],
            ),
          ),
          const VeltSection(label: 'Fit'),
          VeltPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const VeltLabel('Best for'),
                const SizedBox(height: 8),
                Text(
                  program.bestFor,
                  style: TextStyle(
                    color: c.textPrimary,
                    fontSize: 14,
                    height: 1.45,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final group in program.muscleGroups)
                      VeltPill(group, accent: true),
                  ],
                ),
              ],
            ),
          ),
          if (veltData != null) ...[
            const VeltSection(label: 'Weekly schedule'),
            VeltPanel(
              child: Column(
                children: [
                  for (final row in veltData!.schedule) ...[
                    _FreshProgramRow(day: row.$1, label: row.$2),
                    if (row != veltData!.schedule.last)
                      Divider(height: 14, color: c.divider),
                  ],
                ],
              ),
            ),
            VeltSection(label: 'Sample: ${veltData!.sampleDayName}'),
            for (final ex in veltData!.sampleExercises) ...[
              VeltRowCard(
                icon: 'â€¢',
                title: ex.$1,
                subtitle: ex.$2,
                trailing: const VeltPill('sample'),
              ),
              const SizedBox(height: 8),
            ],
          ],
          if (veltProgram != null && veltProgram.routines.isNotEmpty) ...[
            VeltSection(
              label: 'Routines (${veltProgram.routines.length})',
              trailing: const VeltPill('Tap to start', accent: true),
            ),
            for (int i = 0; i < veltProgram.routines.length; i++) ...[
              VeltRowCard(
                icon: '${i + 1}',
                title: veltProgram.routines[i].name,
                subtitle:
                    '${veltProgram.routines[i].exercises.length} exercises Â· ${_estimateMinutes(veltProgram.routines[i])} min',
                trailing: const VeltPill('Start', accent: true),
                onTap: onStartRoutine == null
                    ? null
                    : () => onStartRoutine!(veltProgram.routines[i]),
              ),
              if (i < veltProgram.routines.length - 1)
                const SizedBox(height: 8),
            ],
          ],
          const SizedBox(height: 14),
          ValueListenableBuilder(
            valueListenable: RoutineStore.routines,
            builder: (context, routines, _) {
              final vp = programById(program.id);
              final alreadyAdded = vp != null &&
                  vp.routines.isNotEmpty &&
                  routines.any((r) => r.id == vp.routines.first.id);
              return VeltButton(
                label: alreadyAdded
                    ? 'Program added to routines'
                    : 'Add program to my routines',
                onTap: alreadyAdded ? null : onAddProgram,
              );
            },
          ),
        ],
      ),
    );
  }
}

int _estimateMinutes(Routine r) {
  final sets = r.exercises.fold<int>(0, (a, e) => a + e.sets.length);
  return (sets * 2.5).round();
}

class _FreshProgramRow extends StatelessWidget {
  const _FreshProgramRow({required this.day, required this.label});

  final String day;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColors>()!;
    return Row(
      children: [
        SizedBox(width: 42, child: VeltLabel(day, color: c.accentIron)),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: label == 'Rest' ? c.textTertiary : c.textPrimary,
              fontSize: 13,
              height: 1.35,
              fontWeight: FontWeight.w700,
              letterSpacing: 0,
            ),
          ),
        ),
      ],
    );
  }
}

class _DetailSection extends StatelessWidget {
  const _DetailSection({required this.label, required this.c});
  final String label;
  final AppColors c;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        label.toUpperCase(),
        style: AppTypography.caption(c.textTertiary).copyWith(
            fontWeight: FontWeight.w700, letterSpacing: 0.8, fontSize: 10),
      ),
    );
  }
}

// â”€â”€ Static program content â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _ProgramStaticData {
  const _ProgramStaticData({
    required this.schedule,
    required this.sampleDayName,
    required this.sampleExercises,
  });
  final List<(String, String)> schedule;
  final String sampleDayName;
  final List<(String, String)> sampleExercises;
}

const _programStaticData = <String, _ProgramStaticData>{
  'ppl': _ProgramStaticData(
    schedule: [
      ('Mon', 'Push â€” Chest, Shoulders, Triceps'),
      ('Tue', 'Pull â€” Back, Biceps'),
      ('Wed', 'Legs â€” Quads, Hamstrings, Glutes'),
      ('Thu', 'Push â€” Shoulders focus'),
      ('Fri', 'Pull â€” Back focus'),
      ('Sat', 'Legs â€” Hip hinge focus'),
      ('Sun', 'Rest'),
    ],
    sampleDayName: 'Push A (Monday)',
    sampleExercises: [
      ('Bench Press', '4 Ã— 6-8'),
      ('Incline DB Press', '3 Ã— 10'),
      ('Cable Fly', '3 Ã— 12'),
      ('Overhead Press', '3 Ã— 8'),
      ('Lateral Raise', '3 Ã— 15'),
      ('Tricep Pushdown', '3 Ã— 12'),
    ],
  ),
  '5x5': _ProgramStaticData(
    schedule: [
      ('Mon', 'Workout A'),
      ('Tue', 'Rest'),
      ('Wed', 'Workout B'),
      ('Thu', 'Rest'),
      ('Fri', 'Workout A'),
      ('Sat', 'Rest'),
      ('Sun', 'Rest'),
    ],
    sampleDayName: 'Workout A',
    sampleExercises: [
      ('Squat', '5 Ã— 5'),
      ('Bench Press', '5 Ã— 5'),
      ('Barbell Row', '5 Ã— 5'),
    ],
  ),
  '531': _ProgramStaticData(
    schedule: [
      ('Mon', 'Press Day (OHP + assistance)'),
      ('Tue', 'Deadlift Day (DL + assistance)'),
      ('Wed', 'Rest'),
      ('Thu', 'Bench Day (Bench + assistance)'),
      ('Fri', 'Squat Day (Squat + assistance)'),
      ('Sat', 'Rest'),
      ('Sun', 'Rest'),
    ],
    sampleDayName: 'Bench Day',
    sampleExercises: [
      ('Bench Press (65%)', '5 reps'),
      ('Bench Press (75%)', '5 reps'),
      ('Bench Press (85%)', '5+ reps (AMRAP)'),
      ('Incline DB Press', '3 Ã— 10'),
      ('Tricep Pushdown', '3 Ã— 12'),
      ('Face Pull', '3 Ã— 15'),
    ],
  ),
  'ul': _ProgramStaticData(
    schedule: [
      ('Mon', 'Upper A â€” Strength focus'),
      ('Tue', 'Lower A â€” Squat dominant'),
      ('Wed', 'Rest'),
      ('Thu', 'Upper B â€” Hypertrophy focus'),
      ('Fri', 'Lower B â€” Hinge dominant'),
      ('Sat', 'Rest'),
      ('Sun', 'Rest'),
    ],
    sampleDayName: 'Upper A (Monday)',
    sampleExercises: [
      ('Bench Press', '4 Ã— 5'),
      ('Barbell Row', '4 Ã— 5'),
      ('Overhead Press', '3 Ã— 8'),
      ('Lat Pulldown', '3 Ã— 8'),
      ('Lateral Raise', '3 Ã— 12'),
    ],
  ),
  'gzclp': _ProgramStaticData(
    schedule: [
      ('Mon', 'T1 Squat + T2 Bench + T3 Lat Pull'),
      ('Wed', 'T1 OHP + T2 Deadlift + T3 Row'),
      ('Fri', 'T1 Squat + T2 Bench + T3 Lat Pull'),
      ('Sat', 'T1 OHP + T2 Deadlift + T3 Row'),
    ],
    sampleDayName: 'Day 1',
    sampleExercises: [
      ('Squat (T1)', '5 Ã— 3 â€” max strength'),
      ('Bench Press (T2)', '4 Ã— 6 â€” volume'),
      ('Lat Pulldown (T3)', '3 Ã— 10 â€” accessory'),
    ],
  ),
  'nsuns': _ProgramStaticData(
    schedule: [
      ('Mon', 'OHP + Bench accessory'),
      ('Tue', 'Deadlift + Squat accessory'),
      ('Wed', 'Bench + OHP accessory'),
      ('Thu', 'Squat + Deadlift accessory'),
      ('Fri', 'OHP + Bench accessory'),
      ('Sat', 'Rest'),
      ('Sun', 'Rest'),
    ],
    sampleDayName: 'Bench Day',
    sampleExercises: [
      ('Bench Press Ã— 9 sets', '65â€“95% ladder'),
      ('OHP (secondary) Ã— 8 sets', '55â€“90% ladder'),
      ('Dips', '3 Ã— 10'),
      ('Tricep Pushdown', '3 Ã— 12'),
    ],
  ),
  'beg-full': _ProgramStaticData(
    schedule: [
      ('Mon', 'Full Body A'),
      ('Tue', 'Rest'),
      ('Wed', 'Full Body B'),
      ('Thu', 'Rest'),
      ('Fri', 'Full Body A'),
      ('Sat', 'Rest'),
      ('Sun', 'Rest'),
    ],
    sampleDayName: 'Full Body A',
    sampleExercises: [
      ('Squat', '3 Ã— 5'),
      ('Bench Press', '3 Ã— 5'),
      ('Barbell Row', '3 Ã— 5'),
      ('Romanian Deadlift', '2 Ã— 8'),
      ('Plank', '3 Ã— 30 s'),
    ],
  ),
  'ppl-3d': _ProgramStaticData(
    schedule: [
      ('Mon', 'Push â€” Chest, Shoulders, Triceps'),
      ('Tue', 'Rest'),
      ('Wed', 'Pull â€” Back, Biceps'),
      ('Thu', 'Rest'),
      ('Fri', 'Legs â€” Quads, Hamstrings, Glutes'),
      ('Sat', 'Rest'),
      ('Sun', 'Rest'),
    ],
    sampleDayName: 'Push Day',
    sampleExercises: [
      ('Bench Press', '4 Ã— 8'),
      ('Incline DB Press', '3 Ã— 10'),
      ('Lateral Raise', '3 Ã— 15'),
      ('Overhead Press', '3 Ã— 8'),
      ('Tricep Pushdown', '3 Ã— 12'),
    ],
  ),
  'fb-hyper': _ProgramStaticData(
    schedule: [
      ('Mon', 'Full Body A â€” Squat focus'),
      ('Tue', 'Rest'),
      ('Wed', 'Full Body B â€” Hip hinge focus'),
      ('Thu', 'Rest'),
      ('Fri', 'Full Body C â€” Deadlift focus'),
      ('Sat', 'Rest'),
      ('Sun', 'Rest'),
    ],
    sampleDayName: 'Full Body A',
    sampleExercises: [
      ('Squat', '4 Ã— 8'),
      ('Bench Press', '4 Ã— 8'),
      ('Lat Pulldown', '3 Ã— 10'),
      ('Romanian Deadlift', '3 Ã— 10'),
      ('Lateral Raise', '3 Ã— 15'),
    ],
  ),
  'strength-3d': _ProgramStaticData(
    schedule: [
      ('Mon', 'Workout A'),
      ('Tue', 'Rest'),
      ('Wed', 'Workout B'),
      ('Thu', 'Rest'),
      ('Fri', 'Workout A'),
      ('Sat', 'Rest'),
      ('Sun', 'Rest'),
    ],
    sampleDayName: 'Workout A',
    sampleExercises: [
      ('Squat', '4 Ã— 5'),
      ('Bench Press', '4 Ã— 5'),
      ('Barbell Row', '4 Ã— 5'),
      ('Overhead Press', '3 Ã— 5'),
    ],
  ),
  'powerbuilding': _ProgramStaticData(
    schedule: [
      ('Mon', 'Bench â€” strength + push accessories'),
      ('Tue', 'Squat â€” legs and quads'),
      ('Wed', 'Rest'),
      ('Thu', 'Deadlift â€” pull + back accessories'),
      ('Fri', 'OHP â€” shoulders and arms'),
      ('Sat', 'Rest'),
      ('Sun', 'Rest'),
    ],
    sampleDayName: 'Bench Day',
    sampleExercises: [
      ('Bench Press', '4 Ã— 5 â€” strength'),
      ('Bench Press', '3 Ã— 8 â€” volume'),
      ('Incline DB Press', '3 Ã— 10'),
      ('Overhead Press', '3 Ã— 8'),
      ('Tricep Pushdown', '3 Ã— 12'),
    ],
  ),
  'chest-tri': _ProgramStaticData(
    schedule: [
      ('Mon', 'Chest & Triceps A'),
      ('Wed', 'Chest & Triceps B'),
      ('Fri', 'Chest & Triceps C'),
    ],
    sampleDayName: 'Session A',
    sampleExercises: [
      ('Bench Press', '4 Ã— 6'),
      ('Incline Bench Press', '3 Ã— 8'),
      ('Cable Fly', '3 Ã— 12'),
      ('Close-Grip Bench Press', '3 Ã— 8'),
      ('Tricep Pushdown', '3 Ã— 12'),
    ],
  ),
  'back-bi': _ProgramStaticData(
    schedule: [
      ('Mon', 'Back & Biceps A'),
      ('Wed', 'Back & Biceps B'),
      ('Fri', 'Back & Biceps C'),
    ],
    sampleDayName: 'Session A',
    sampleExercises: [
      ('Deadlift', '3 Ã— 5'),
      ('Barbell Row', '4 Ã— 8'),
      ('Lat Pulldown', '3 Ã— 10'),
      ('Barbell Curl', '3 Ã— 10'),
      ('Hammer Curl', '3 Ã— 10'),
    ],
  ),
  'leg-growth': _ProgramStaticData(
    schedule: [
      ('Mon', 'Legs A â€” Quad focus'),
      ('Wed', 'Legs B â€” Posterior chain'),
      ('Fri', 'Legs C â€” Full leg day'),
    ],
    sampleDayName: 'Legs A',
    sampleExercises: [
      ('Squat', '4 Ã— 6'),
      ('Leg Press', '3 Ã— 12'),
      ('Leg Extension', '3 Ã— 15'),
      ('Romanian Deadlift', '3 Ã— 10'),
      ('Leg Curl', '3 Ã— 12'),
    ],
  ),
  'shoulders': _ProgramStaticData(
    schedule: [
      ('Mon', 'Shoulders A â€” Pressing + width'),
      ('Wed', 'Shoulders B â€” Volume + isolation'),
      ('Fri', 'Shoulders C â€” Overhead strength'),
    ],
    sampleDayName: 'Session A',
    sampleExercises: [
      ('Overhead Press', '4 Ã— 6'),
      ('DB Shoulder Press', '3 Ã— 10'),
      ('Lateral Raise', '4 Ã— 15'),
      ('Face Pull', '3 Ã— 15'),
      ('Barbell Shrug', '3 Ã— 12'),
    ],
  ),
};

// Editorial CTA card for the 4-week mesocycle planner.
class _MesocycleCta extends StatelessWidget {
  final void Function(String, List<WorkoutExercise>?) onStartWorkout;
  const _MesocycleCta({required this.onStartWorkout});
  @override
  Widget build(BuildContext context) {
    final c = VeltColors.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        HapticFeedback.selectionClick();
        Navigator.push(
          context,
          MaterialPageRoute(
            fullscreenDialog: true,
            builder: (_) => VeltMesocycleScreen(onStartWorkout: onStartWorkout),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
        decoration: BoxDecoration(
          color: c.paperHi,
          border: Border.all(color: c.gold.withValues(alpha: 0.45)),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: c.gold,
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: Icon(Icons.calendar_view_week_rounded,
                  color: c.goldInk, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('MESOCYCLE · 4 WEEKS',
                      style: TextStyle(
                        fontFamily: 'IBM Plex Mono',
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.6,
                        color: c.gold,
                      )),
                  const SizedBox(height: 4),
                  Text('Plan a training block.',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                        color: c.ink,
                      )),
                  const SizedBox(height: 2),
                  Text('Accumulate · intensify · peak · deload.',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        color: c.inkDim,
                      )),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: c.inkDim, size: 22),
          ],
        ),
      ),
    );
  }
}
