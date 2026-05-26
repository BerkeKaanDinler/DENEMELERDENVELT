import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../widgets/shared_widgets.dart';
import '../widgets/set_row.dart';
import '../models/routine.dart';
import '../services/routine_store.dart';
import '../utils/weight_unit.dart';
import '../models/workout.dart' show WorkoutExercise;
import 'active_workout_screen.dart' show ExercisePickerSheet;
import '../widgets/velt_redesign_widgets.dart';

const _palette = [
  Color(0xFFD97706),
  Color(0xFF3B82F6),
  Color(0xFF10B981),
  Color(0xFF8B5CF6),
  Color(0xFFEC4899),
  Color(0xFFEF4444),
  Color(0xFF06B6D4),
  Color(0xFF84CC16),
];

class RoutineEditorScreen extends StatefulWidget {
  const RoutineEditorScreen({super.key, this.existing});
  final Routine? existing;

  @override
  State<RoutineEditorScreen> createState() => _RoutineEditorScreenState();
}

class _RoutineEditorScreenState extends State<RoutineEditorScreen> {
  late final TextEditingController _nameCtrl;
  late int _colorValue;
  late List<WorkoutExercise> _exercises;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.existing?.name ?? '');
    _colorValue = widget.existing?.colorValue ?? _palette.first.toARGB32();
    _exercises = widget.existing != null
        ? widget.existing!.exercises
            .map((e) => WorkoutExercise(
                  id: e.id,
                  name: e.name,
                  muscle: e.muscle,
                  equipment: e.equipment,
                  sets: List<SetRowData>.from(e.sets),
                ))
            .toList()
        : [];
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Give your routine a name')),
      );
      return;
    }
    if (_exercises.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: const Text('Add at least one exercise to save'),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.sm)),
      ));
      return;
    }
    final isDuplicate = RoutineStore.routines.value.any((r) =>
        r.name.toLowerCase() == name.toLowerCase() &&
        r.id != (widget.existing?.id ?? ''));
    if (isDuplicate) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('A routine named "$name" already exists'),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.sm)),
        ),
      );
      return;
    }
    final routine = Routine(
      id: widget.existing?.id ??
          'custom-${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      colorValue: _colorValue,
      exercises: _exercises,
      lastDone: widget.existing?.lastDone,
    );
    if (_isEdit) {
      await RoutineStore.update(routine);
    } else {
      await RoutineStore.add(routine);
    }
    if (mounted) Navigator.of(context).pop();
  }

  void _addExercise() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ExercisePickerSheet(
        onAdd: (list) {
          Navigator.of(context).pop();
          setState(() => _exercises.addAll(list));
        },
      ),
    );
  }

  void _removeExercise(int idx) {
    HapticFeedback.mediumImpact();
    setState(() => _exercises.removeAt(idx));
  }

  void _editSets(int idx) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _EditSetsSheet(
        exercise: _exercises[idx],
        onChanged: (updated) {
          setState(() => _exercises[idx] = updated);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColors>()!;

    return _FreshRoutineEditorScreen(
      isEdit: _isEdit,
      nameController: _nameCtrl,
      colorValue: _colorValue,
      exercises: _exercises,
      onBack: () => Navigator.of(context).pop(),
      onSave: _save,
      onAddExercise: _addExercise,
      onColorChanged: (value) => setState(() => _colorValue = value),
      onEditExercise: _editSets,
      onRemoveExercise: _removeExercise,
      onReorder: (oldIdx, newIdx) {
        setState(() {
          if (newIdx > oldIdx) newIdx--;
          final item = _exercises.removeAt(oldIdx);
          _exercises.insert(newIdx, item);
        });
      },
    );
  }
}

// â”€â”€ Exercise item in editor â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _FreshRoutineEditorScreen extends StatelessWidget {
  const _FreshRoutineEditorScreen({
    required this.isEdit,
    required this.nameController,
    required this.colorValue,
    required this.exercises,
    required this.onBack,
    required this.onSave,
    required this.onAddExercise,
    required this.onColorChanged,
    required this.onEditExercise,
    required this.onRemoveExercise,
    required this.onReorder,
  });

  final bool isEdit;
  final TextEditingController nameController;
  final int colorValue;
  final List<WorkoutExercise> exercises;
  final VoidCallback onBack;
  final VoidCallback onSave;
  final VoidCallback onAddExercise;
  final ValueChanged<int> onColorChanged;
  final ValueChanged<int> onEditExercise;
  final ValueChanged<int> onRemoveExercise;
  final ReorderCallback onReorder;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColors>()!;
    final accent = Color(colorValue);

    return VeltStaticScreen(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          VeltTopBar(
            title: isEdit ? 'Edit routine' : 'New routine',
            subtitle: '${exercises.length} exercises',
            onBack: onBack,
            trailing: GestureDetector(
              onTap: onSave,
              child: const VeltPill('Save', accent: true),
            ),
          ),
          const SizedBox(height: 14),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  VeltPanel(
                    child: TextField(
                      controller: nameController,
                      autofocus: !isEdit,
                      style: TextStyle(
                        color: c.textPrimary,
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Routine name',
                        hintStyle: TextStyle(
                          color: c.textTertiary,
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                        border: InputBorder.none,
                        isDense: true,
                      ),
                    ),
                  ),
                  const VeltSection(label: 'Color'),
                  VeltPanel(
                    child: Row(
                      children: [
                        for (final color in _palette) ...[
                          GestureDetector(
                            onTap: () => onColorChanged(color.toARGB32()),
                            child: Container(
                              width: 30,
                              height: 30,
                              decoration: BoxDecoration(
                                color: color,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: color.toARGB32() == colorValue
                                      ? c.textPrimary
                                      : c.divider,
                                  width: color.toARGB32() == colorValue ? 2 : 1,
                                ),
                              ),
                            ),
                          ),
                          if (color != _palette.last) const SizedBox(width: 8),
                        ],
                      ],
                    ),
                  ),
                  VeltSection(
                    label: 'Exercises',
                    trailing: VeltPill('${exercises.length}', accent: true),
                  ),
                  if (exercises.isEmpty)
                    VeltPanel(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 28),
                        child: Column(
                          children: [
                            const VeltLabel('No exercises yet'),
                            const SizedBox(height: 12),
                            VeltButton(
                              label: 'Add exercise',
                              onTap: onAddExercise,
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    ReorderableListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: exercises.length,
                      onReorder: onReorder,
                      proxyDecorator: (child, index, animation) => Material(
                        color: Colors.transparent,
                        child: child,
                      ),
                      itemBuilder: (_, i) {
                        final ex = exercises[i];
                        return Padding(
                          key: ValueKey(ex.id),
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _FreshRoutineExerciseTile(
                            exercise: ex,
                            accent: accent,
                            onEdit: () => onEditExercise(i),
                            onRemove: () => onRemoveExercise(i),
                          ),
                        );
                      },
                    ),
                  if (exercises.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    VeltButton(
                      label: 'Add exercise',
                      secondary: true,
                      onTap: onAddExercise,
                    ),
                  ],
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FreshRoutineExerciseTile extends StatelessWidget {
  const _FreshRoutineExerciseTile({
    required this.exercise,
    required this.accent,
    required this.onEdit,
    required this.onRemove,
  });

  final WorkoutExercise exercise;
  final Color accent;
  final VoidCallback onEdit;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final totalSets = exercise.sets.length;
    return VeltRowCard(
      icon: exercise.name.characters.first.toUpperCase(),
      title: exercise.name,
      subtitle: '${exercise.muscle} Â· ${exercise.equipment} Â· $totalSets sets',
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: onEdit,
            child: const VeltPill('Edit', accent: true),
          ),
          const SizedBox(width: 6),
          GestureDetector(
            onTap: onRemove,
            child: const VeltPill('Remove', error: true),
          ),
        ],
      ),
    );
  }
}

class _ExerciseItem extends StatelessWidget {
  const _ExerciseItem({
    super.key,
    required this.exercise,
    required this.accentColor,
    required this.onEdit,
    required this.onDelete,
    required this.c,
  });

  final WorkoutExercise exercise;
  final Color accentColor;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final AppColors c;

  String get _setsSummary {
    final sets = exercise.sets.where((s) => s.type != SetType.warmup).toList();
    if (sets.isEmpty) return '0 sets';
    final reps = sets.first.reps;
    final allSameReps = sets.every((s) => s.reps == reps);
    final weight = sets.first.weight;
    final allSameWeight = sets.every((s) => s.weight == weight);
    final weightStr = allSameWeight
        ? (weight == 0
            ? 'BW'
            : '${weight % 1 == 0 ? weight.toInt() : weight} ${WeightUnit.suffix}')
        : 'varies';
    final repsStr = allSameReps ? '$reps reps' : 'varies';
    return '${sets.length} Ã— $repsStr Â· $weightStr';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: c.surfaceElevated,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border(left: BorderSide(color: accentColor, width: 3)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(
            AppSpacing.md, AppSpacing.xs, AppSpacing.xs, AppSpacing.xs),
        title: Text(
          exercise.name,
          style: AppTypography.bodyM(c.textPrimary)
              .copyWith(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${exercise.muscle} Â· ${exercise.equipment}',
              style: AppTypography.bodyS(c.textTertiary).copyWith(fontSize: 11),
            ),
            const SizedBox(height: 2),
            GestureDetector(
              onTap: onEdit,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
                child: Text(
                  _setsSummary,
                  style: AppTypography.bodyS(accentColor)
                      .copyWith(fontSize: 11, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            GestureDetector(
              onTap: onDelete,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Icon(Icons.delete_outline_rounded,
                    color: c.errorRose, size: 20),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Icon(Icons.drag_handle_rounded,
                  color: c.textTertiary, size: 20),
            ),
          ],
        ),
      ),
    );
  }
}

// â”€â”€ Edit Sets Sheet â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _EditSetsSheet extends StatefulWidget {
  const _EditSetsSheet({
    required this.exercise,
    required this.onChanged,
  });
  final WorkoutExercise exercise;
  final void Function(WorkoutExercise) onChanged;

  @override
  State<_EditSetsSheet> createState() => _EditSetsSheetState();
}

class _EditSetsSheetState extends State<_EditSetsSheet> {
  late List<SetRowData> _sets;

  @override
  void initState() {
    super.initState();
    _sets = List.from(widget.exercise.sets);
  }

  void _notify() {
    widget.onChanged(WorkoutExercise(
      id: widget.exercise.id,
      name: widget.exercise.name,
      muscle: widget.exercise.muscle,
      equipment: widget.exercise.equipment,
      sets: _sets,
    ));
  }

  void _addSet() {
    setState(() {
      final last = _sets.isNotEmpty ? _sets.last : null;
      _sets.add(SetRowData(
        index: _sets.length,
        type: SetType.normal,
        weight: last?.weight ?? 0,
        reps: last?.reps ?? 0,
      ));
    });
    _notify();
  }

  void _removeSet(int i) {
    setState(() {
      _sets.removeAt(i);
      _sets = _sets
          .asMap()
          .entries
          .map((e) => SetRowData(
                index: e.key,
                type: e.value.type,
                weight: e.value.weight,
                reps: e.value.reps,
                prev: e.value.prev,
                isDone: false,
              ))
          .toList();
    });
    _notify();
  }

  void _updateWeight(int i, double w) {
    setState(() {
      final s = _sets[i];
      _sets[i] = SetRowData(
          index: s.index, type: s.type, weight: w, reps: s.reps, prev: s.prev);
    });
    _notify();
  }

  void _updateReps(int i, int r) {
    setState(() {
      final s = _sets[i];
      _sets[i] = SetRowData(
          index: s.index,
          type: s.type,
          weight: s.weight,
          reps: r,
          prev: s.prev);
    });
    _notify();
  }

  void _toggleType(int i) {
    setState(() {
      final s = _sets[i];
      final next = s.type == SetType.warmup
          ? SetType.normal
          : s.type == SetType.normal
              ? SetType.drop
              : SetType.warmup;
      _sets[i] = SetRowData(
          index: s.index,
          type: next,
          weight: s.weight,
          reps: s.reps,
          prev: s.prev);
    });
    _notify();
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColors>()!;

    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      decoration: BoxDecoration(
        color: c.surfaceElevated,
        borderRadius:
            const BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
      ),
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: c.divider,
              borderRadius: BorderRadius.circular(AppRadius.full),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.md, 16, AppSpacing.md, AppSpacing.xs),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.exercise.name,
                          style: AppTypography.titleM(c.textPrimary)
                              .copyWith(fontSize: 16, letterSpacing: -0.1)),
                      Text(
                          '${widget.exercise.muscle} Â· ${widget.exercise.equipment}',
                          style: AppTypography.bodyS(c.textTertiary)
                              .copyWith(fontSize: 11)),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    child: Text('Done',
                        style: AppTypography.bodyM(c.accentIron)
                            .copyWith(fontWeight: FontWeight.w700)),
                  ),
                ),
              ],
            ),
          ),
          // Column headers
          Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.md, 0, AppSpacing.md, AppSpacing.xs),
            child: Row(
              children: ['Type', 'Weight (${WeightUnit.suffix})', 'Reps', '']
                  .map((h) => Expanded(
                        child: Text(h,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: Colors.grey,
                                letterSpacing: 0.5)),
                      ))
                  .toList(),
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.zero,
              itemCount: _sets.length,
              itemBuilder: (_, i) {
                final s = _sets[i];
                final typeLabel = switch (s.type) {
                  SetType.warmup => 'W',
                  SetType.drop => 'D',
                  SetType.failure => 'F',
                  SetType.normal => '${i + 1}',
                };
                final typeColor = switch (s.type) {
                  SetType.warmup => c.accentIron,
                  SetType.drop => c.textTertiary,
                  SetType.failure => c.errorRose,
                  SetType.normal => c.textTertiary,
                };
                return Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md, vertical: 8),
                  decoration: BoxDecoration(
                    border: Border(
                        bottom: BorderSide(
                            color: c.divider.withValues(alpha: 0.27))),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => _toggleType(i),
                          child: Center(
                            child: Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: typeColor.withValues(alpha: 0.15),
                                borderRadius:
                                    BorderRadius.circular(AppRadius.xs),
                              ),
                              child: Center(
                                child: Text(typeLabel,
                                    style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: typeColor)),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                          child: _MiniStepper(
                        value: s.weight,
                        step: 2.5,
                        onChanged: (v) => _updateWeight(i, v),
                        c: c,
                      )),
                      Expanded(
                          child: _MiniStepper(
                        value: s.reps.toDouble(),
                        step: 1,
                        onChanged: (v) => _updateReps(i, v.toInt()),
                        c: c,
                      )),
                      Expanded(
                        child: Center(
                          child: GestureDetector(
                            onTap: () => _removeSet(i),
                            child: Icon(Icons.remove_circle_outline_rounded,
                                color: c.errorRose, size: 20),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.md),
            child: SafeArea(
              top: false,
              child: GhostButton(
                label: '+ Add Set',
                onPressed: _addSet,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniStepper extends StatelessWidget {
  const _MiniStepper({
    required this.value,
    required this.step,
    required this.onChanged,
    required this.c,
  });
  final double value;
  final double step;
  final void Function(double) onChanged;
  final AppColors c;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: () => onChanged((value - step).clamp(0, double.infinity)),
          child: Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: c.surfaceHigh,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Center(
              child: Text('âˆ’',
                  style: TextStyle(fontSize: 16, color: c.textSecondary)),
            ),
          ),
        ),
        SizedBox(
          width: 36,
          child: Text(
            value % 1 == 0 ? '${value.toInt()}' : '$value',
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: c.textPrimary),
          ),
        ),
        GestureDetector(
          onTap: () => onChanged(value + step),
          child: Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: c.surfaceHigh,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Center(
              child: Text('+',
                  style: TextStyle(fontSize: 16, color: c.textSecondary)),
            ),
          ),
        ),
      ],
    );
  }
}
