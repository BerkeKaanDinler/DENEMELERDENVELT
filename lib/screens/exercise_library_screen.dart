// VELT â€” Exercise Library
// Browse all 80+ exercises with muscle/equipment filters, live search,
// and a detail sheet showing instructions, tips, and "Start as quick set".
//
// Used from Train â†’ Library tab.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../theme/velt_tokens.dart';
import '../theme/velt_spacing.dart';
import '../widgets/velt/components.dart' as v;
import '../widgets/velt/velt_aura.dart';
import '../widgets/velt/velt_grain.dart';
import '../data/exercise_library.dart';
import '../models/workout.dart' show WorkoutExercise;
import 'velt/velt_exercise_detail_screen.dart';
import '../widgets/set_row.dart' show SetRowData, SetType;

class ExerciseLibraryScreen extends StatefulWidget {
  const ExerciseLibraryScreen({super.key, this.onStartWorkout});

  /// Called when the user starts a single-exercise quick workout from the
  /// detail sheet. If null, the start CTA is hidden.
  final void Function(String name, List<WorkoutExercise> exercises)?
      onStartWorkout;

  @override
  State<ExerciseLibraryScreen> createState() => _ExerciseLibraryScreenState();
}

class _ExerciseLibraryScreenState extends State<ExerciseLibraryScreen> {
  String _muscle = 'All';
  String _equipment = 'All';
  String _difficulty = 'All';
  String _query = '';
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColors>()!;
    final results = filterExercises(
      muscle: _muscle,
      equipment: _equipment,
      difficulty: _difficulty,
      query: _query,
    );
    final isBrowsing = _muscle == 'All' && _query.isEmpty;

    final vc = VeltColors.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: vc.bg,
      body: Stack(children: [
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
                      colors: [vc.paperHi, vc.bg],
                    ),
                  ),
                ),
              ),
              const Positioned.fill(
                  child: VeltAura(x: 0.88, y: 0.12, size: 760)),
              Positioned.fill(
                  child: VeltGrain(opacity: dark ? 0.08 : 0.14, seed: 13)),
            ]),
          ),
        ),
        SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: _Header(count: results.length, c: c, muscle: _muscle),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenH, 4, AppSpacing.screenH, 0),
                child: _SearchField(
                  controller: _searchCtrl,
                  onChanged: (v) => setState(() => _query = v),
                  c: c,
                ),
              ),
            ),
            // Active filter chip(s) + persistent "Clear all" â€” visible
            // whenever any filter or query narrows the library.
            if (_muscle != 'All' ||
                _equipment != 'All' ||
                _difficulty != 'All' ||
                _query.isNotEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                      AppSpacing.screenH, 12, AppSpacing.screenH, 0),
                  child: _ActiveFilterRow(
                    muscle: _muscle,
                    equipment: _equipment,
                    difficulty: _difficulty,
                    hasQuery: _query.isNotEmpty,
                    c: c,
                    onClearMuscle: () => setState(() => _muscle = 'All'),
                    onClearEquipment: () =>
                        setState(() => _equipment = 'All'),
                    onClearDifficulty: () =>
                        setState(() => _difficulty = 'All'),
                    onClearQuery: () => setState(() {
                      _query = '';
                      _searchCtrl.clear();
                    }),
                    onClearAll: () {
                      HapticFeedback.selectionClick();
                      setState(() {
                        _muscle = 'All';
                        _equipment = 'All';
                        _difficulty = 'All';
                        _query = '';
                        _searchCtrl.clear();
                      });
                    },
                  ),
                ),
              ),
            // Muscle grid â€” only when browsing all
            if (isBrowsing)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                      AppSpacing.screenH, 18, AppSpacing.screenH, 0),
                  child: _SectionHeading('Browse by muscle', c: c),
                ),
              ),
            if (isBrowsing)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenH, 12, AppSpacing.screenH, 4),
                sliver: SliverGrid(
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 1.05,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (ctx, i) {
                      final m = _browseMuscles[i];
                      return _MuscleTile(
                        muscle: m,
                        count: filterExercises(muscle: m).length,
                        onTap: () => setState(() {
                          _muscle = m;
                          HapticFeedback.selectionClick();
                        }),
                        c: c,
                      );
                    },
                    childCount: _browseMuscles.length,
                  ),
                ),
              ),
            // Equipment chips
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                    AppSpacing.screenH, isBrowsing ? 22 : 14, 0, 0),
                child: _SectionHeading(
                  isBrowsing ? 'Filter by equipment' : 'Equipment',
                  c: c,
                  padding: const EdgeInsets.only(right: AppSpacing.screenH),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenH, 10, 0, 4),
                child: _ChipRow(
                  values: kEquipmentTypes,
                  selected: _equipment,
                  onTap: (v) => setState(() => _equipment = v),
                  dim: true,
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenH, 12, 0, 0),
                child: _SectionHeading(
                  'Difficulty',
                  c: c,
                  padding: const EdgeInsets.only(right: AppSpacing.screenH),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenH, 10, 0, 4),
                child: _ChipRow(
                  values: kDifficulties,
                  selected: _difficulty,
                  onTap: (v) => setState(() => _difficulty = v),
                  dim: true,
                ),
              ),
            ),
            // Results header
            if (!isBrowsing || _equipment != 'All')
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                      AppSpacing.screenH, 18, AppSpacing.screenH, 0),
                  child: _SectionHeading(
                    '${results.length} exercise${results.length == 1 ? '' : 's'}',
                    c: c,
                  ),
                ),
              ),
            if (results.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: _EmptyView(
                  c: c,
                  onReset: () => setState(() {
                    _muscle = 'All';
                    _equipment = 'All';
                    _query = '';
                    _searchCtrl.clear();
                  }),
                ),
              )
            else if (!isBrowsing || _equipment != 'All' || _query.isNotEmpty)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenH, 12, AppSpacing.screenH, 96),
                sliver: SliverList.separated(
                  itemCount: results.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (_, i) => _ExerciseRow(
                    exercise: results[i],
                    onTap: () => _openDetail(results[i]),
                    c: c,
                  ),
                ),
              )
            else
              const SliverToBoxAdapter(child: SizedBox(height: 96)),
          ],
        ),
      ),
      ]),
    );
  }

  static const _browseMuscles = [
    'Chest',
    'Back',
    'Shoulders',
    'Quads',
    'Hamstrings',
    'Glutes',
    'Biceps',
    'Triceps',
    'Core',
    'Calves',
    'Traps',
    'Forearms',
  ];

  void _openDetail(VeltExercise e) {
    HapticFeedback.selectionClick();
    Navigator.of(context).push(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => VeltExerciseDetailScreen(
          exercise: e,
          onAddToWorkout: widget.onStartWorkout == null
              ? null
              : () {
                  Navigator.of(context).pop();
                  _startSingleExercise(e);
                },
        ),
      ),
    );
  }

  void _startSingleExercise(VeltExercise e) {
    final exercise = WorkoutExercise(
      id: e.id,
      name: e.name,
      muscle: e.muscle,
      equipment: e.equipment,
      sets: const [
        SetRowData(index: 0, type: SetType.warmup, weight: 0, reps: 10),
        SetRowData(index: 1, type: SetType.normal, weight: 0, reps: 8),
        SetRowData(index: 2, type: SetType.normal, weight: 0, reps: 8),
        SetRowData(index: 3, type: SetType.normal, weight: 0, reps: 8),
      ],
    );
    widget.onStartWorkout!(e.name, [exercise]);
  }
}

// â”€â”€ Header (Claude Design "03 Â· Library") â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _Header extends StatelessWidget {
  const _Header({required this.count, required this.c, required this.muscle});
  final int count;
  final AppColors c;
  final String muscle;

  @override
  Widget build(BuildContext context) {
    final vc = VeltColors.of(context);
    final isAll = muscle == 'All';
    final eyebrowText = isAll
        ? 'Library Â· ${kExerciseLibrary.length} exercises Â· cued form'
        : 'Library Â· $muscle Â· $count exercises';
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            eyebrowText.toUpperCase(),
            style: TextStyle(
              fontFamily: 'IBM Plex Mono',
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.6,
              color: vc.gold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            isAll ? 'Find a lift.' : muscle,
            style: TextStyle(
              fontFamily: 'Inter',
              fontWeight: FontWeight.w900,
              fontSize: 44,
              height: 0.95,
              letterSpacing: -1.76, // -0.04em on 44px
              color: vc.ink,
            ),
          ),
        ],
      ),
    );
  }
}

// â”€â”€ Search â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.onChanged,
    required this.c,
  });
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final AppColors c;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: c.surfaceElevated,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: c.divider),
      ),
      child: Row(
        children: [
          Icon(Icons.search_rounded, color: c.textTertiary, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              cursorColor: c.accentIron,
              style: AppTypography.bodyM(c.textPrimary).copyWith(fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Search exercisesâ€¦',
                hintStyle: AppTypography.bodyM(c.textTertiary)
                    .copyWith(fontSize: 14),
                isCollapsed: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                border: InputBorder.none,
              ),
            ),
          ),
          if (controller.text.isNotEmpty)
            GestureDetector(
              onTap: () {
                controller.clear();
                onChanged('');
                HapticFeedback.selectionClick();
              },
              child: Icon(Icons.close_rounded, color: c.textTertiary, size: 18),
            ),
        ],
      ),
    );
  }
}

// â”€â”€ Section heading â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _SectionHeading extends StatelessWidget {
  const _SectionHeading(this.text, {required this.c, this.padding});
  final String text;
  final AppColors c;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding ?? EdgeInsets.zero,
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          fontFamily: 'Inter',
          color: c.textSecondary,
          fontSize: 10,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.4,
        ),
      ),
    );
  }
}

// Shared: 11 muscle SVG IDs (5 are non-svg fallback like 'Traps','Rear Delts')
const Set<String> kMuscleSvgIds = {
  'chest','back','shoulders','biceps','triceps','forearms',
  'core','quads','hamstrings','glutes','calves',
};

// â”€â”€ Muscle tile (browse grid) â€” Whoop-style data card â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _MuscleTile extends StatelessWidget {
  const _MuscleTile({
    required this.muscle,
    required this.count,
    required this.onTap,
    required this.c,
  });
  final String muscle;
  final int count;
  final VoidCallback onTap;
  final AppColors c;

  @override
  Widget build(BuildContext context) {
    final vc = VeltColors.of(context);
    final id = kMuscleSvgIds.contains(muscle.toLowerCase())
        ? muscle.toLowerCase()
        : null;
    return Material(
      color: vc.paper,
      borderRadius: BorderRadius.circular(VeltRadius.card),
      child: InkWell(
        borderRadius: BorderRadius.circular(VeltRadius.card),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(color: vc.line),
            borderRadius: BorderRadius.circular(VeltRadius.card),
          ),
          child: Stack(
            children: [
              // Watermark SVG monogram top-right (subtle, decorative)
              if (id != null)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Opacity(
                    opacity: 0.32,
                    child: SizedBox(
                      width: 26,
                      height: 26,
                      child: SvgPicture.asset(
                        'assets/muscles/$id.svg',
                        colorFilter: ColorFilter.mode(
                            vc.inkDim, BlendMode.srcIn),
                      ),
                    ),
                  ),
                ),
              // Content
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Spacer(),
                    Text(
                      muscle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        color: vc.ink,
                        fontSize: 15,
                        height: 1.0,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.4,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          '$count',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            color: vc.ink,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            height: 1,
                            letterSpacing: -0.6,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        const SizedBox(width: 4),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 2),
                          child: Text(
                            'moves',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              color: vc.inkDim,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// â”€â”€ Active filter row â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _ActiveFilterRow extends StatelessWidget {
  const _ActiveFilterRow({
    required this.muscle,
    required this.equipment,
    required this.difficulty,
    required this.hasQuery,
    required this.c,
    required this.onClearMuscle,
    required this.onClearEquipment,
    required this.onClearDifficulty,
    required this.onClearQuery,
    required this.onClearAll,
  });
  final String muscle;
  final String equipment;
  final String difficulty;
  final bool hasQuery;
  final AppColors c;
  final VoidCallback onClearMuscle;
  final VoidCallback onClearEquipment;
  final VoidCallback onClearDifficulty;
  final VoidCallback onClearQuery;
  final VoidCallback onClearAll;

  @override
  Widget build(BuildContext context) {
    final activeCount = (muscle != 'All' ? 1 : 0) +
        (equipment != 'All' ? 1 : 0) +
        (difficulty != 'All' ? 1 : 0) +
        (hasQuery ? 1 : 0);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              if (hasQuery) _Tag('Search', onClear: onClearQuery, c: c),
              if (muscle != 'All') _Tag(muscle, onClear: onClearMuscle, c: c),
              if (equipment != 'All')
                _Tag(equipment, onClear: onClearEquipment, c: c),
              if (difficulty != 'All')
                _Tag(difficulty, onClear: onClearDifficulty, c: c),
            ],
          ),
        ),
        if (activeCount > 0) ...[
          const SizedBox(width: 10),
          InkWell(
            onTap: onClearAll,
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: Text(
                'Clear all',
                style: TextStyle(
                  fontFamily: 'IBM Plex Mono',
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.4,
                  color: c.textSecondary,
                  decoration: TextDecoration.underline,
                  decorationColor: c.textSecondary.withValues(alpha: 0.5),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag(this.label, {required this.onClear, required this.c});
  final String label;
  final VoidCallback onClear;
  final AppColors c;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onClear,
      child: Container(
        padding: const EdgeInsets.fromLTRB(10, 6, 6, 6),
        decoration: BoxDecoration(
          color: c.accentIron.withValues(alpha: .12),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: c.accentIron.withValues(alpha: .3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Inter',
                color: c.accentIron,
                fontSize: 11,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(width: 4),
            Icon(Icons.close_rounded, color: c.accentIron, size: 14),
          ],
        ),
      ),
    );
  }
}

// â”€â”€ Chip row â€” Claude Design pill style â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _ChipRow extends StatelessWidget {
  const _ChipRow({
    required this.values,
    required this.selected,
    required this.onTap,
    this.dim = false,
  });
  final List<String> values;
  final String selected;
  final ValueChanged<String> onTap;
  final bool dim;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.only(right: 20),
        itemCount: values.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) => _VPill(
          label: values[i],
          active: values[i] == selected,
          onTap: () => onTap(values[i]),
        ),
      ),
    );
  }
}

class _VPill extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _VPill({required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = VeltColors.of(context);
    return Material(
      color: active ? c.gold : Colors.transparent,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            border:
                active ? null : Border.all(color: c.line),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.1,
              color: active ? c.goldInk : c.ink,
            ),
          ),
        ),
      ),
    );
  }
}

// â”€â”€ Exercise row â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _ExerciseRow extends StatelessWidget {
  const _ExerciseRow({
    required this.exercise,
    required this.onTap,
    required this.c,
  });
  final VeltExercise exercise;
  final VoidCallback onTap;
  final AppColors c;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: onTap,
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: c.surfaceElevated,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: c.divider),
          ),
          child: Row(
            children: [
              _MuscleBadge(muscle: exercise.muscle, c: c),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      exercise.name,
                      style: AppTypography.bodyL(c.textPrimary).copyWith(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          height: 1.1),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${exercise.equipment} â€¢ ${exercise.mechanic} â€¢ ${exercise.difficulty}',
                      style: AppTypography.bodyS(c.textTertiary).copyWith(
                          fontSize: 11.5, height: 1.1),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded,
                  color: c.textTertiary, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _MuscleBadge extends StatelessWidget {
  const _MuscleBadge({required this.muscle, required this.c});
  final String muscle;
  final AppColors c;

  @override
  Widget build(BuildContext context) {
    final vc = VeltColors.of(context);
    final id = muscle.toLowerCase();
    final hasSvg = kMuscleSvgIds.contains(id);
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: vc.bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: vc.line),
      ),
      alignment: Alignment.center,
      child: hasSvg
          ? SizedBox(
              width: 22,
              height: 22,
              child: SvgPicture.asset(
                'assets/muscles/$id.svg',
                colorFilter: ColorFilter.mode(vc.ink, BlendMode.srcIn),
              ),
            )
          : Text(
              muscle.substring(0, muscle.length < 2 ? 1 : 2).toLowerCase(),
              style: TextStyle(
                fontFamily: 'Inter',
                color: vc.ink,
                fontSize: 11,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.4,
              ),
            ),
    );
  }
}

// â”€â”€ Empty state â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _EmptyView extends StatelessWidget {
  const _EmptyView({required this.c, required this.onReset});
  final AppColors c;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off_rounded,
                color: c.textTertiary, size: 48),
            const SizedBox(height: 16),
            Text('No matches',
                style: AppTypography.titleL(c.textPrimary)
                    .copyWith(fontSize: 18)),
            const SizedBox(height: 6),
            Text(
              'Try a different muscle group, equipment, or search term.',
              textAlign: TextAlign.center,
              style: AppTypography.bodyM(c.textTertiary)
                  .copyWith(fontSize: 13, height: 1.4),
            ),
            const SizedBox(height: 20),
            GestureDetector(
              onTap: onReset,
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: c.surfaceElevated,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  border: Border.all(color: c.divider),
                ),
                child: Text(
                  'Clear filters',
                  style: AppTypography.bodyM(c.textPrimary).copyWith(
                      fontSize: 12.5, fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// â”€â”€ Detail sheet â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text, this.c);
  final String text;
  final AppColors c;
  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: TextStyle(
        fontFamily: 'Inter',
        color: c.textSecondary,
        fontSize: 10,
        fontWeight: FontWeight.w900,
        letterSpacing: 1.4,
      ),
    );
  }
}

