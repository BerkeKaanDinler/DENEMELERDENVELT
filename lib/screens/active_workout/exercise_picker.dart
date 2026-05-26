// Exercise Picker Sheet — extracted from active_workout_screen.dart.
// Used by Active Workout to add or swap an exercise mid-session.

part of '../active_workout_screen.dart';

class ExercisePickerSheet extends StatefulWidget {
  const ExercisePickerSheet({super.key, required this.onAdd});
  final void Function(List<WorkoutExercise>) onAdd;

  @override
  State<ExercisePickerSheet> createState() => _ExercisePickerSheetState();
}

class _ExercisePickerSheetState extends State<ExercisePickerSheet> {
  String _query = '';
  String _muscle = 'All';
  final Set<String> _picked = {};

  static const _muscleFilters = [
    'All',
    'Chest',
    'Back',
    'Shoulders',
    'Arms',
    'Legs',
    'Core',
    'Cardio',
  ];

  static const _muscleMap = {
    'Arms': ['Biceps', 'Triceps'],
    'Legs': ['Quads', 'Hamstrings', 'Glutes', 'Calves'],
    'Back': ['Back', 'Traps', 'Rear Delt'],
  };

  List<({String id, String name, String muscle, String equipment})>
      get _filtered {
    var list = kExerciseCatalogue.toList();
    if (_muscle != 'All') {
      final expanded = _muscleMap[_muscle];
      if (expanded != null) {
        list = list.where((e) => expanded.contains(e.muscle)).toList();
      } else {
        list = list.where((e) => e.muscle == _muscle).toList();
      }
    }
    if (_query.isNotEmpty) {
      final q = _query.toLowerCase();
      list = list
          .where((e) =>
              e.name.toLowerCase().contains(q) ||
              e.muscle.toLowerCase().contains(q) ||
              e.equipment.toLowerCase().contains(q))
          .toList();
    }
    return list;
  }

  void _toggle(String name) {
    setState(() {
      if (_picked.contains(name)) {
        _picked.remove(name);
      } else {
        _picked.add(name);
      }
    });
  }

  WorkoutExercise _buildExercise(
          ({String id, String name, String muscle, String equipment}) e) =>
      WorkoutExercise(
        id: '${e.id}-${DateTime.now().millisecondsSinceEpoch}',
        name: e.name,
        muscle: e.muscle,
        equipment: e.equipment,
        sets: [
          const SetRowData(index: 0, type: SetType.normal, weight: 0, reps: 0),
        ],
      );

  void _addPicked() {
    final exercises = _picked.map((name) {
      final e = kExerciseCatalogue.firstWhere((ex) => ex.name == name);
      return _buildExercise(e);
    }).toList();
    widget.onAdd(exercises);
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColors>()!;
    final filtered = _filtered;
    final safeBottom = MediaQuery.of(context).padding.bottom;

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: BoxDecoration(
        color: c.surfaceElevated,
        borderRadius:
            const BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
      ),
      child: Stack(
        children: [
          Column(
            children: [
              // Handle
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: c.divider,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
              ),
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md, 14, AppSpacing.md, 0),
                child: Row(
                  children: [
                    Text(
                      'Add Exercise',
                      style: AppTypography.titleM(c.textPrimary)
                          .copyWith(fontSize: 18, letterSpacing: -0.2),
                    ),
                    const Spacer(),
                    Text(
                      '${filtered.length} exercises',
                      style: AppTypography.caption(c.textTertiary)
                          .copyWith(fontSize: 11),
                    ),
                  ],
                ),
              ),
              // Search
              Padding(
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.sm),
                child: Container(
                  decoration: BoxDecoration(
                    color: c.surfaceHigh,
                    border: Border.all(color: c.divider, width: 0.5),
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: TextField(
                    autofocus: false,
                    style: AppTypography.bodyM(c.textPrimary)
                        .copyWith(fontSize: 13),
                    decoration: InputDecoration(
                      hintText: 'Search exercisesâ€¦',
                      hintStyle: AppTypography.bodyM(c.textTertiary)
                          .copyWith(fontSize: 13),
                      prefixIcon: Icon(Icons.search_rounded,
                          color: c.textTertiary, size: 18),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      border: InputBorder.none,
                    ),
                    onChanged: (v) => setState(() => _query = v),
                  ),
                ),
              ),
              // Muscle filter chips
              SizedBox(
                height: 32,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding:
                      const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                  itemCount: _muscleFilters.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 6),
                  itemBuilder: (_, i) {
                    final m = _muscleFilters[i];
                    final active = _muscle == m;
                    return GestureDetector(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _muscle = m);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: active ? c.accentIron : c.surfaceHigh,
                          borderRadius: BorderRadius.circular(AppRadius.full),
                          border: active
                              ? null
                              : Border.all(
                                  color: c.divider.withValues(alpha: 0.4),
                                  width: 0.5),
                        ),
                        child: Text(
                          m,
                          style: AppTypography.bodyS(
                            active ? Colors.white : c.textSecondary,
                          ).copyWith(fontSize: 11, fontWeight: FontWeight.w600),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              // List
              Expanded(
                child: filtered.isEmpty
                    ? Center(
                        child: Text(
                          'No exercises match.',
                          style: AppTypography.bodyS(c.textTertiary)
                              .copyWith(fontSize: 13),
                        ),
                      )
                    : ListView.builder(
                        padding: EdgeInsets.only(
                            bottom: _picked.isNotEmpty ? 80 : 12),
                        itemCount: filtered.length,
                        itemBuilder: (_, i) {
                          final ex = filtered[i];
                          final picked = _picked.contains(ex.name);
                          return GestureDetector(
                            onTap: () => _toggle(ex.name),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              color: picked
                                  ? c.accentIron.withValues(alpha: 0.05)
                                  : Colors.transparent,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.md, vertical: 12),
                                decoration: BoxDecoration(
                                  border: Border(
                                    bottom: BorderSide(
                                        color:
                                            c.divider.withValues(alpha: 0.5)),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            ex.name,
                                            style: AppTypography.bodyM(
                                                    c.textPrimary)
                                                .copyWith(
                                                    fontSize: 14,
                                                    fontWeight:
                                                        FontWeight.w600),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            '${ex.muscle} Â· ${ex.equipment}',
                                            style: AppTypography.bodyS(
                                                    c.textTertiary)
                                                .copyWith(fontSize: 11),
                                          ),
                                        ],
                                      ),
                                    ),
                                    AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 150),
                                      width: 30,
                                      height: 30,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: picked
                                            ? c.accentIron
                                            : c.surfaceHigh,
                                        border: picked
                                            ? null
                                            : Border.all(
                                                color: c.divider, width: 0.5),
                                      ),
                                      child: picked
                                          ? const Icon(Icons.check_rounded,
                                              size: 14, color: Colors.white)
                                          : Icon(Icons.add_rounded,
                                              size: 14, color: c.textSecondary),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),

          // Sticky "Add N exercises" bar
          if (_picked.isNotEmpty)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: EdgeInsets.fromLTRB(
                    AppSpacing.md, 12, AppSpacing.md, 12 + safeBottom),
                decoration: BoxDecoration(
                  color: c.surfaceHigh,
                  border: Border(top: BorderSide(color: c.divider, width: 0.5)),
                ),
                child: PrimaryButton(
                  label:
                      'Add ${_picked.length} exercise${_picked.length == 1 ? '' : 's'}',
                  onPressed: _addPicked,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
