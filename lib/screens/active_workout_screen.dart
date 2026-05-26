import 'dart:async';
import 'dart:convert';
import 'dart:io' show File;
import 'dart:math' as math;
import 'dart:ui' show ImageByteFormat;
import 'package:confetti/confetti.dart';
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../widgets/shared_widgets.dart';
import '../widgets/set_row.dart';
import '../widgets/velt_set_row.dart';
import '../widgets/velt_rest_dock.dart';
import '../widgets/velt_set_complete_overlay.dart';
import '../widgets/velt_redesign_widgets.dart';
import '../theme/velt_tokens.dart';
import '../theme/velt_spacing.dart';
import '../widgets/plate_calculator.dart';
import '../widgets/animated_counter.dart';
import '../data/exercise_library.dart';
import '../services/prefs_service.dart';
import '../services/workout_history_store.dart';
import '../utils/weight_unit.dart';
import '../utils/app_constants.dart';
import '../models/workout.dart';
export '../models/workout.dart';

// Split files — same library, private members stay private.
part 'active_workout/pr_celebration.dart';
part 'active_workout/workout_summary.dart';
part 'active_workout/exercise_picker.dart';

// â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•
//  ACTIVE WORKOUT SCREEN
// â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•
class ActiveWorkoutScreen extends StatefulWidget {
  const ActiveWorkoutScreen({
    super.key,
    required this.routineName,
    required this.onFinish,
    required this.onDiscard,
    this.exercises,
    this.initialElapsedSecs = 0,
  });

  final String routineName;
  final void Function(CompletedWorkout) onFinish;
  final VoidCallback onDiscard;
  final List<WorkoutExercise>? exercises;
  final int initialElapsedSecs;

  @override
  State<ActiveWorkoutScreen> createState() => _ActiveWorkoutScreenState();
}

class _ActiveWorkoutScreenState extends State<ActiveWorkoutScreen> {
  late List<WorkoutExercise> _exercises;
  late String _workoutName;
  int? _restSeconds;
  // Elapsed-time is isolated in a ValueNotifier so the 1Hz timer only
  // rebuilds the timer pill, not the entire workout subtree.
  final ValueNotifier<int> _elapsedNotifier = ValueNotifier<int>(0);
  int get _elapsedSecs => _elapsedNotifier.value;
  set _elapsedSecs(int v) => _elapsedNotifier.value = v;
  Timer? _elapsedTimer;
  int? _restKey;
  int _restCount = 0;
  int _totalRestSecs = 0;

  Timer? _autosaveTimer;
  final List<GlobalKey> _exerciseKeys = [];

  void _syncExerciseKeys() {
    while (_exerciseKeys.length < _exercises.length) {
      _exerciseKeys.add(GlobalKey());
    }
    while (_exerciseKeys.length > _exercises.length) {
      _exerciseKeys.removeLast();
    }
  }

  // PR celebration
  bool _prVisible = false;
  String _prExerciseName = '';
  // Set complete transient overlay
  bool _setCompleteVisible = false;
  String _setCompleteExName = '';
  int _setCompleteSetN = 0;
  double _setCompleteW = 0;
  int _setCompleteR = 0;
  Timer? _setCompleteTimer;
  double _prWeight = 0;
  int _prReps = 0;
  Timer? _prDismissTimer;

  @override
  void initState() {
    super.initState();
    _workoutName = widget.routineName;
    _elapsedSecs = widget.initialElapsedSecs;
    _exercises = widget.exercises ?? [];
    _elapsedTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) _elapsedSecs++; // bumps notifier only, no full rebuild
    });
    _autosaveTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      _saveToPrefs();
    });
  }

  void _saveToPrefs() {
    final data = jsonEncode({
      'routineName': _workoutName,
      'exercises': _exercises.map((e) => e.toJson()).toList(),
      'elapsedSecs': _elapsedSecs,
    });
    PrefsService.saveActiveWorkout(data);
  }

  void _finishWorkout() {
    _elapsedTimer?.cancel();
    _autosaveTimer?.cancel();
    PrefsService.clearActiveWorkout();
    widget.onFinish(CompletedWorkout(
      routineName: _workoutName,
      exercises: _exercises,
      elapsedSecs: _elapsedSecs,
      avgRestSecs: _restCount > 0 ? _totalRestSecs ~/ _restCount : 0,
    ));
  }

  void _discardWorkout() {
    final c = Theme.of(context).extension<AppColors>()!;
    showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: c.surfaceElevated,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md)),
        title: Text('Discard this workout?',
            style: AppTypography.titleM(c.textPrimary)),
        content: Text(
            'Your logged sets won\'t be saved. This can\'t be undone.',
            style: AppTypography.bodyS(c.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Keep Going',
                style: AppTypography.bodyM(c.textPrimary)
                    .copyWith(fontWeight: FontWeight.w600)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Discard',
                style: AppTypography.bodyM(c.errorRose)
                    .copyWith(fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    ).then((confirmed) {
      if (confirmed == true) {
        _elapsedTimer?.cancel();
        _autosaveTimer?.cancel();
        widget.onDiscard();
      }
    });
  }

  @override
  void dispose() {
    _elapsedTimer?.cancel();
    _autosaveTimer?.cancel();
    _prDismissTimer?.cancel();
    _elapsedNotifier.dispose();
    super.dispose();
  }

  static String _fmtElapsed(int secs) {
    final h = (secs ~/ 3600).toString().padLeft(2, '0');
    final m = ((secs % 3600) ~/ 60).toString().padLeft(2, '0');
    final s = (secs % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  int get _totalSets => _exercises.fold(0, (a, e) => a + e.sets.length);
  int get _doneSets =>
      _exercises.fold(0, (a, e) => a + e.sets.where((s) => s.isDone).length);
  double get _liveVolume => _exercises.fold(
      0.0,
      (a, e) => a +
          e.sets
              .where((s) => s.isDone && s.weight > 0)
              .fold(0.0, (b, s) => b + s.weight * s.reps));
  bool get _allDone => _totalSets > 0 && _doneSets == _totalSets;

  void _handleSetComplete(int exIdx, int setIdx, bool done) {
    bool triggerPR = false;
    String prExName = '';
    double prW = 0;
    int prR = 0;

    setState(() {
      final ex = _exercises[exIdx];
      final old = ex.sets[setIdx];
      ex.sets[setIdx] = SetRowData(
        index: old.index,
        type: old.type,
        weight: old.weight,
        reps: old.reps,
        prev: old.prev,
        isDone: done,
        rpe: old.rpe,
      );
      if (done) {
        _restSeconds = PrefsService.restSecs;
        _restKey = (_restKey ?? 0) + 1;
        _restCount++;
        _totalRestSecs += PrefsService.restSecs;

        if (old.weight > 0) {
          final prEntry = WorkoutHistoryStore.allTimePRs[ex.name];
          if (prEntry == null || old.weight > prEntry.weight) {
            triggerPR = true;
            prExName = ex.name;
            prW = old.weight;
            prR = old.reps;
          }
        }
      } else {
        _restSeconds = null;
      }
    });

    if (triggerPR) {
      _showPRCelebration(prExName, prW, prR);
    } else if (done) {
      // Show Set Complete transient overlay (1.8s) when no PR
      final ex = _exercises[exIdx];
      final set = ex.sets[setIdx];
      if (set.weight > 0 && set.reps > 0 && set.type != SetType.warmup) {
        _setCompleteTimer?.cancel();
        setState(() {
          _setCompleteVisible = true;
          _setCompleteExName = ex.name;
          _setCompleteSetN = _workingSetNumber(ex.sets, setIdx);
          _setCompleteW = set.weight;
          _setCompleteR = set.reps;
        });
        _setCompleteTimer = Timer(const Duration(milliseconds: 1800), () {
          if (mounted) setState(() => _setCompleteVisible = false);
        });
      }
    }
    _saveToPrefs();
  }

  void _showPRCelebration(String exerciseName, double weight, int reps) {
    HapticFeedback.heavyImpact();
    _prDismissTimer?.cancel();
    setState(() {
      _prVisible = true;
      _prExerciseName = exerciseName;
      _prWeight = weight;
      _prReps = reps;
    });
    _prDismissTimer = Timer(const Duration(seconds: 4), () {
      if (mounted) setState(() => _prVisible = false);
    });
  }

  void _updateWeight(int exIdx, int setIdx, double weight) {
    setState(() {
      final old = _exercises[exIdx].sets[setIdx];
      _exercises[exIdx].sets[setIdx] = SetRowData(
        index: old.index,
        type: old.type,
        weight: weight,
        reps: old.reps,
        prev: old.prev,
        isDone: old.isDone,
        rpe: old.rpe,
      );
    });
    _saveToPrefs();
  }

  void _updateReps(int exIdx, int setIdx, int reps) {
    setState(() {
      final old = _exercises[exIdx].sets[setIdx];
      _exercises[exIdx].sets[setIdx] = SetRowData(
        index: old.index,
        type: old.type,
        weight: old.weight,
        reps: reps,
        prev: old.prev,
        isDone: old.isDone,
        rpe: old.rpe,
      );
    });
    _saveToPrefs();
  }

  void _updateSetType(int exIdx, int setIdx, SetType type) {
    setState(() {
      final old = _exercises[exIdx].sets[setIdx];
      _exercises[exIdx].sets[setIdx] = SetRowData(
        index: old.index,
        type: type,
        weight: old.weight,
        reps: old.reps,
        prev: old.prev,
        isDone: old.isDone,
        rpe: old.rpe,
      );
    });
    _saveToPrefs();
  }

  void _updateRpe(int exIdx, int setIdx, double? rpe) {
    setState(() {
      final old = _exercises[exIdx].sets[setIdx];
      _exercises[exIdx].sets[setIdx] = SetRowData(
        index: old.index,
        type: old.type,
        weight: old.weight,
        reps: old.reps,
        prev: old.prev,
        isDone: old.isDone,
        rpe: rpe,
      );
    });
    _saveToPrefs();
  }

  void _removeSet(int exIdx, int setIdx) {
    final ex = _exercises[exIdx];
    if (ex.sets.length <= 1) return;
    final removed = ex.sets[setIdx];
    setState(() {
      final newSets = List<SetRowData>.from(ex.sets)..removeAt(setIdx);
      ex.sets = newSets
          .asMap()
          .entries
          .map((e) => SetRowData(
                index: e.key,
                type: e.value.type,
                weight: e.value.weight,
                reps: e.value.reps,
                prev: e.value.prev,
                isDone: e.value.isDone,
              ))
          .toList();
    });
    _saveToPrefs();
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Set removed'),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.sm)),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            if (!mounted) return;
            final ex2 = _exercises[exIdx];
            setState(() {
              final newSets = List<SetRowData>.from(ex2.sets)
                ..insert(setIdx.clamp(0, ex2.sets.length), removed);
              ex2.sets = newSets
                  .asMap()
                  .entries
                  .map((e) => SetRowData(
                        index: e.key,
                        type: e.value.type,
                        weight: e.value.weight,
                        reps: e.value.reps,
                        prev: e.value.prev,
                        isDone: e.value.isDone,
                      ))
                  .toList();
            });
            _saveToPrefs();
          },
        ),
      ),
    );
  }

  void _reorderSet(int exIdx, int oldIndex, int newIndex) {
    HapticFeedback.mediumImpact();
    setState(() {
      if (newIndex > oldIndex) newIndex--;
      final ex = _exercises[exIdx];
      final moved = ex.sets.removeAt(oldIndex);
      ex.sets.insert(newIndex, moved);
      ex.sets = ex.sets
          .asMap()
          .entries
          .map((e) => SetRowData(
                index: e.key,
                type: e.value.type,
                weight: e.value.weight,
                reps: e.value.reps,
                prev: e.value.prev,
                isDone: e.value.isDone,
              ))
          .toList();
    });
    _saveToPrefs();
  }

  void _addExercises(List<WorkoutExercise> list) {
    setState(() => _exercises.addAll(list));
    _saveToPrefs();
  }

  void _removeExercise(int idx) {
    if (_exercises.length <= 1) return;
    setState(() => _exercises.removeAt(idx));
    _saveToPrefs();
  }

  /// Toggle superset linkage between this exercise and the next one.
  /// If already in a superset, splits them apart.
  void _toggleSuperset(int idx) {
    if (idx >= _exercises.length - 1) return;
    HapticFeedback.selectionClick();
    setState(() {
      final cur = _exercises[idx];
      final next = _exercises[idx + 1];
      if (cur.supersetId != null && cur.supersetId == next.supersetId) {
        // Break apart
        cur.supersetId = null;
        next.supersetId = null;
      } else {
        final id = 'ss_${DateTime.now().millisecondsSinceEpoch}';
        cur.supersetId = id;
        next.supersetId = id;
      }
    });
    _saveToPrefs();
  }

  /// Returns "A1", "A2"... letter+index for the given exercise based on supersets.
  String? _supersetLabel(int idx) {
    final ex = _exercises[idx];
    if (ex.supersetId == null) return null;
    // Find letter â€” A for first group, B for second, etc.
    final groupIds = <String>[];
    for (final e in _exercises) {
      if (e.supersetId != null && !groupIds.contains(e.supersetId)) {
        groupIds.add(e.supersetId!);
      }
    }
    final groupIdx = groupIds.indexOf(ex.supersetId!);
    if (groupIdx < 0) return null;
    final letter = String.fromCharCode(65 + groupIdx); // 65='A'
    // Position within group
    final inGroup = <int>[];
    for (int i = 0; i < _exercises.length; i++) {
      if (_exercises[i].supersetId == ex.supersetId) inGroup.add(i);
    }
    final pos = inGroup.indexOf(idx) + 1;
    return '$letter$pos';
  }

  void _swapExercise(int idx, VeltExercise newEx) {
    HapticFeedback.mediumImpact();
    setState(() {
      final old = _exercises[idx];
      _exercises[idx] = WorkoutExercise(
        id: newEx.id,
        name: newEx.name,
        muscle: newEx.muscle,
        equipment: newEx.equipment,
        notes: old.notes,
        // Keep the sets â€” preserve set count + weights + done state
        sets: old.sets,
      );
    });
    _saveToPrefs();
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(
        content: Text('Swapped to ${newEx.name}'),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ));
  }

  void _reorderExercise(int oldIndex, int newIndex) {
    HapticFeedback.mediumImpact();
    setState(() {
      if (newIndex > oldIndex) newIndex--;
      final ex = _exercises.removeAt(oldIndex);
      _exercises.insert(newIndex, ex);
    });
    _saveToPrefs();
  }

  void _updateNotes(int exIdx, String notes) {
    setState(() => _exercises[exIdx].notes = notes);
    _saveToPrefs();
  }

  void _showExercisePicker() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ExercisePickerSheet(
        onAdd: (list) {
          Navigator.of(context).pop();
          _addExercises(list);
        },
      ),
    );
  }

  void _addSet(int exIdx) {
    setState(() {
      final ex = _exercises[exIdx];
      final last = ex.sets.isNotEmpty ? ex.sets.last : null;
      ex.sets = [
        ...ex.sets,
        SetRowData(
          index: ex.sets.length,
          type: SetType.normal,
          weight: last?.weight ?? 0,
          reps: last?.reps ?? 0,
        ),
      ];
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColors>()!;
    _syncExerciseKeys();

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _discardWorkout();
      },
      child: VeltStaticScreen(
        padding: const EdgeInsets.fromLTRB(0, 8, 0, 0),
        child: Stack(
          children: [
            Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 4, 18, 10),
                  child: _ProActiveHeader(
                    initialName: _workoutName,
                    elapsedListenable: _elapsedNotifier,
                    doneSets: _doneSets,
                    totalSets: _totalSets,
                    liveVolume: _liveVolume,
                    allDone: _allDone,
                    onNameChanged: (v) => setState(() => _workoutName = v),
                    onDiscard: _discardWorkout,
                    onFinish: _finishWorkout,
                  ),
                ),
                // (rest timer moved to floating bottom dock)
                if (_exercises.length > 1)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(0, 0, 0, 10),
                    child: SizedBox(
                      height: 36,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        itemCount: _exercises.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 6),
                        itemBuilder: (_, i) {
                          final ex = _exercises[i];
                          final total = ex.sets.length;
                          final done =
                              ex.sets.where((s) => s.isDone).length;
                          final allDone =
                              total > 0 && done == total;
                          return GestureDetector(
                            onTap: () {
                              HapticFeedback.selectionClick();
                              final k = _exerciseKeys.length > i
                                  ? _exerciseKeys[i]
                                  : null;
                              final ctx = k?.currentContext;
                              if (ctx != null) {
                                Scrollable.ensureVisible(
                                  ctx,
                                  duration:
                                      const Duration(milliseconds: 280),
                                  curve: Curves.easeOutCubic,
                                  alignment: 0,
                                );
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 11, vertical: 6),
                              decoration: BoxDecoration(
                                color: allDone
                                    ? c.successLime.withValues(alpha: .15)
                                    : c.surfaceElevated,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: allDone
                                      ? c.successLime.withValues(alpha: .5)
                                      : c.divider,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 20,
                                    height: 20,
                                    decoration: BoxDecoration(
                                      color: allDone
                                          ? c.successLime
                                          : c.surfaceHigh,
                                      borderRadius:
                                          BorderRadius.circular(6),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      '${i + 1}',
                                      style: TextStyle(
                                        fontFamily: 'Inter',
                                        color: allDone
                                            ? (c.successLime
                                                        .computeLuminance() >
                                                    .55
                                                ? c.ink
                                                : Colors.white)
                                            : c.textSecondary,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  ConstrainedBox(
                                    constraints:
                                        const BoxConstraints(maxWidth: 110),
                                    child: Text(
                                      ex.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontFamily: 'Inter',
                                        color: c.textPrimary,
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    '$done/$total',
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      color: c.textTertiary,
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w800,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures()
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                Expanded(
                  child: _exercises.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                          child: Center(
                            child: VeltPanel(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const VeltLabel('No exercises yet'),
                                  const SizedBox(height: 14),
                                  VeltButton(
                                    label: 'Add exercise',
                                    onTap: _showExercisePicker,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                      : ReorderableListView.builder(
                          padding: const EdgeInsets.fromLTRB(0, 0, 0, 92),
                          itemCount: _exercises.length,
                          onReorder: _reorderExercise,
                          proxyDecorator: (child, index, animation) =>
                              Material(color: Colors.transparent, child: child),
                          itemBuilder: (context, i) => KeyedSubtree(
                            key: ValueKey(_exercises[i].id),
                            child: Container(
                              key: i < _exerciseKeys.length
                                  ? _exerciseKeys[i]
                                  : null,
                              child: _ExerciseCard(
                            exercise: _exercises[i],
                            onSetComplete: (setIdx, done) =>
                                _handleSetComplete(i, setIdx, done),
                            onAddSet: () => _addSet(i),
                            onWeightChanged: (setIdx, w) =>
                                _updateWeight(i, setIdx, w),
                            onRepsChanged: (setIdx, r) =>
                                _updateReps(i, setIdx, r),
                            onNotesChanged: (notes) => _updateNotes(i, notes),
                            onRemove: _exercises.length > 1
                                ? () => _removeExercise(i)
                                : null,
                            onRemoveSet: (setIdx) => _removeSet(i, setIdx),
                            onReorderSet: (old, newIdx) =>
                                _reorderSet(i, old, newIdx),
                            onTypeChanged: (setIdx, type) =>
                                _updateSetType(i, setIdx, type),
                            onRpeChanged: (setIdx, rpe) =>
                                _updateRpe(i, setIdx, rpe),
                            onSwap: (newEx) => _swapExercise(i, newEx),
                            onToggleSuperset: i < _exercises.length - 1
                                ? () => _toggleSuperset(i)
                                : null,
                            supersetLabel: _supersetLabel(i),
                            inSuperset:
                                _exercises[i].supersetId != null &&
                                    i < _exercises.length - 1 &&
                                    _exercises[i].supersetId ==
                                        _exercises[i + 1].supersetId,
                            c: c,
                          ),
                            ),
                          ),
                        ),
                ),
                Container(
                  padding: const EdgeInsets.fromLTRB(18, 10, 18, 10),
                  decoration: BoxDecoration(
                    color: c.surface,
                    border: Border(top: BorderSide(color: c.divider)),
                  ),
                  child: SafeArea(
                    top: false,
                    child: Row(
                      children: [
                        Expanded(
                          child: VeltButton(
                            label: '+ Add exercise',
                            secondary: true,
                            onTap: _showExercisePicker,
                          ),
                        ),
                        if (_allDone) ...[
                          const SizedBox(width: 10),
                          Expanded(
                            flex: 2,
                            child: VeltButton(
                              label: 'Finish workout',
                              onTap: _finishWorkout,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
            // Bottom rest dock â€” floats above safe area
            if (_restSeconds != null)
              Positioned(
                left: 16,
                right: 16,
                bottom: MediaQuery.of(context).padding.bottom + 84,
                child: VeltRestDock(
                  key: ValueKey(_restKey),
                  initialSeconds: _restSeconds!,
                  onSkip: () => setState(() => _restSeconds = null),
                ),
              ),
            if (_setCompleteVisible && !_prVisible)
              Positioned.fill(
                child: VeltSetCompleteOverlay(
                  exerciseName: _setCompleteExName,
                  setNumber: _setCompleteSetN,
                  weight: _setCompleteW,
                  reps: _setCompleteR,
                  restSeconds: PrefsService.restSecs,
                  onDismiss: () {
                    _setCompleteTimer?.cancel();
                    setState(() => _setCompleteVisible = false);
                  },
                ),
              ),
            if (_prVisible)
              Positioned.fill(
                child: _PRCelebrationOverlay(
                  exerciseName: _prExerciseName,
                  weight: _prWeight,
                  reps: _prReps,
                  onDismiss: () {
                    _prDismissTimer?.cancel();
                    setState(() => _prVisible = false);
                  },
                  c: c,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// â”€â”€ New, redesigned active workout header â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _ProActiveHeader extends StatefulWidget {
  const _ProActiveHeader({
    required this.initialName,
    required this.elapsedListenable,
    required this.doneSets,
    required this.totalSets,
    required this.liveVolume,
    required this.allDone,
    required this.onNameChanged,
    required this.onDiscard,
    required this.onFinish,
  });

  final String initialName;
  final ValueListenable<int> elapsedListenable;
  final int doneSets;
  final int totalSets;
  final double liveVolume;
  final bool allDone;
  final ValueChanged<String> onNameChanged;
  final VoidCallback onDiscard;
  final VoidCallback onFinish;

  @override
  State<_ProActiveHeader> createState() => _ProActiveHeaderState();
}

class _ProActiveHeaderState extends State<_ProActiveHeader> {
  late final TextEditingController _controller;
  bool _editing = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);
  }

  @override
  void didUpdateWidget(covariant _ProActiveHeader old) {
    super.didUpdateWidget(old);
    if (!_editing &&
        old.initialName != widget.initialName &&
        _controller.text != widget.initialName) {
      _controller.text = widget.initialName;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _commit() {
    final v = _controller.text.trim();
    widget.onNameChanged(v.isEmpty ? widget.initialName : v);
    setState(() => _editing = false);
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColors>()!;
    final progress =
        widget.totalSets > 0 ? widget.doneSets / widget.totalSets : 0.0;

    // Claude Design "04 Â· Active workout" top bar â€” minimal:
    // X stop Â· live timer pill with pulsing dot Â· gold Finish
    final vc = VeltColors.of(context);
    return Row(
      children: [
        // X stop
        Semantics(
          label: 'Discard workout',
          button: true,
          child: Material(
            color: vc.paper,
            shape: const CircleBorder(),
            child: InkWell(
              onTap: widget.onDiscard,
              customBorder: const CircleBorder(),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: vc.line),
                ),
                alignment: Alignment.center,
                child: Icon(Icons.close_rounded, size: 18, color: vc.ink),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),

        // Live timer pill (tap to edit name)
        Expanded(
          child: GestureDetector(
            onTap: () => setState(() => _editing = !_editing),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: vc.paper,
                border: Border.all(color: vc.line),
                borderRadius: BorderRadius.circular(999),
              ),
              child: _editing
                  ? TextField(
                      controller: _controller,
                      autofocus: true,
                      onSubmitted: (_) => _commit(),
                      onEditingComplete: _commit,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        color: vc.ink,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        isCollapsed: true,
                      ),
                    )
                  : Row(
                      children: [
                        _PulsingDot(color: vc.gold),
                        const SizedBox(width: 10),
                        ValueListenableBuilder<int>(
                          valueListenable: widget.elapsedListenable,
                          builder: (_, secs, __) => Text(
                            _ActiveWorkoutScreenState._fmtElapsed(secs),
                            style: TextStyle(
                              fontFamily: 'Inter',
                              color: vc.ink,
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.4,
                              fontFeatures: const [
                                FontFeature.tabularFigures()
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
        const SizedBox(width: 10),

        // Gold Finish
        Material(
          color: widget.allDone ? c.successLime : vc.gold,
          borderRadius: BorderRadius.circular(999),
          child: InkWell(
            onTap: widget.onFinish,
            borderRadius: BorderRadius.circular(999),
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                boxShadow: [
                  BoxShadow(
                    color: vc.gold.withValues(alpha: 0.32),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    widget.allDone
                        ? Icons.check_rounded
                        : Icons.flag_rounded,
                    size: 15,
                    color: vc.goldInk,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Finish',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      color: vc.goldInk,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.4,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

String _shortVolume(double v) {
  if (v <= 0) return '0';
  if (v >= 1000) return '${(v / 1000).toStringAsFixed(1)}k';
  return v.toStringAsFixed(0);
}

class _LiveTimerPill extends StatelessWidget {
  const _LiveTimerPill({required this.elapsed, required this.c});
  final String elapsed;
  final AppColors c;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 34,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: c.surfaceHigh,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: c.divider),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: c.accentIron,
              boxShadow: [
                BoxShadow(
                  color: c.accentIron.withValues(alpha: .6),
                  blurRadius: 6,
                  spreadRadius: 1,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            elapsed,
            style: TextStyle(
              fontFamily: 'Inter',
              color: c.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.5,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatBlock extends StatelessWidget {
  const _StatBlock({
    required this.label,
    required this.value,
    required this.c,
  });
  final String label;
  final String value;
  final AppColors c;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: TextStyle(
            fontFamily: 'Inter',
            color: c.textPrimary,
            fontSize: 17,
            height: 1.05,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.2,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Inter',
            color: c.textTertiary,
            fontSize: 9.5,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.2,
          ),
        ),
      ],
    );
  }
}

// â”€â”€ Top Bar (stateful â€” editable name) â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _TopBar extends StatefulWidget {
  const _TopBar({
    required this.initialName,
    required this.elapsed,
    required this.onNameChanged,
    required this.onFinish,
    required this.c,
  });
  final String initialName;
  final String elapsed;
  final ValueChanged<String> onNameChanged;
  final VoidCallback onFinish;
  final AppColors c;

  @override
  State<_TopBar> createState() => _TopBarState();
}

class _TopBarState extends State<_TopBar> {
  late final TextEditingController _ctrl;
  bool _editing = false;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _done() {
    setState(() => _editing = false);
    final v = _ctrl.text.trim();
    widget.onNameChanged(v.isNotEmpty ? v : widget.initialName);
  }

  @override
  Widget build(BuildContext context) {
    final vc = VeltColors.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      child: Row(
        children: [
          // X stop button (back)
          _CircleBtn(
            icon: Icons.close_rounded,
            onTap: () => Navigator.of(context).maybePop(),
          ),
          const SizedBox(width: 10),

          // Live timer chip with pulsing gold dot
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _editing = !_editing),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: vc.paper,
                  border: Border.all(color: vc.line),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: _editing
                    ? Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _ctrl,
                              autofocus: true,
                              onSubmitted: (_) => _done(),
                              onEditingComplete: _done,
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: vc.ink,
                              ),
                              decoration: const InputDecoration(
                                isCollapsed: true,
                                border: InputBorder.none,
                                hintText: 'Workout name',
                              ),
                            ),
                          ),
                          Icon(Icons.check, size: 18, color: vc.gold),
                        ],
                      )
                    : Row(
                        children: [
                          _PulsingDot(color: vc.gold),
                          const SizedBox(width: 10),
                          Text(
                            widget.elapsed,
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.4,
                              color: vc.ink,
                              fontFeatures: const [
                                FontFeature.tabularFigures()
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(width: 1, height: 12, color: vc.line),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _ctrl.text,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: vc.inkDim,
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
          const SizedBox(width: 10),

          // Gold Finish button
          Material(
            color: vc.gold,
            borderRadius: BorderRadius.circular(999),
            child: InkWell(
              onTap: widget.onFinish,
              borderRadius: BorderRadius.circular(999),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  boxShadow: [
                    BoxShadow(
                      color: vc.gold.withValues(alpha: 0.32),
                      blurRadius: 14,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Text(
                  'Finish',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.4,
                    color: vc.goldInk,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CircleBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _CircleBtn({required this.icon, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final c = VeltColors.of(context);
    return Material(
      color: c.paper,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: c.line),
          ),
          alignment: Alignment.center,
          child: Icon(icon, size: 17, color: c.ink),
        ),
      ),
    );
  }
}

class _PulsingDot extends StatefulWidget {
  final Color color;
  const _PulsingDot({required this.color});
  @override
  State<_PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<_PulsingDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ac;
  @override
  void initState() {
    super.initState();
    _ac = AnimationController(
        vsync: this, duration: const Duration(seconds: 1))
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ac.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ac,
      builder: (_, __) {
        final t = _ac.value; // 0..1
        return Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color:
                widget.color.withValues(alpha: 0.4 + 0.6 * (1 - t)),
            boxShadow: [
              BoxShadow(
                color: widget.color.withValues(alpha: 0.4 * (1 - t)),
                blurRadius: 6 + 6 * t,
              ),
            ],
          ),
        );
      },
    );
  }
}

// â”€â”€ Exercise Card â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _ExerciseCard extends StatefulWidget {
  const _ExerciseCard({
    super.key,
    required this.exercise,
    required this.onSetComplete,
    required this.onAddSet,
    required this.onWeightChanged,
    required this.onRepsChanged,
    required this.onNotesChanged,
    required this.c,
    this.onRemove,
    this.onRemoveSet,
    this.onReorderSet,
    this.onTypeChanged,
    this.onSwap,
    this.onToggleSuperset,
    this.onRpeChanged,
    this.supersetLabel,
    this.inSuperset = false,
  });

  final WorkoutExercise exercise;
  final void Function(int setIdx, bool done) onSetComplete;
  final VoidCallback onAddSet;
  final void Function(int setIdx, double weight) onWeightChanged;
  final void Function(int setIdx, int reps) onRepsChanged;
  final void Function(String notes) onNotesChanged;
  final VoidCallback? onRemove;
  final void Function(int setIdx)? onRemoveSet;
  final void Function(int oldIdx, int newIdx)? onReorderSet;
  final void Function(int setIdx, SetType type)? onTypeChanged;
  final void Function(VeltExercise newExercise)? onSwap;
  final void Function(int setIdx, double? rpe)? onRpeChanged;
  final VoidCallback? onToggleSuperset;
  final String? supersetLabel;
  final bool inSuperset;
  final AppColors c;

  @override
  State<_ExerciseCard> createState() => _ExerciseCardState();
}

// Compute 1-based working-set number, skipping warmups.
int _workingSetNumber(List<SetRowData> sets, int index) {
  int n = 0;
  for (int i = 0; i <= index; i++) {
    if (sets[i].type != SetType.warmup) n++;
  }
  return n;
}

class _ExerciseCardState extends State<_ExerciseCard> {
  late final TextEditingController _notesCtrl;
  bool _showNotes = false;

  @override
  void initState() {
    super.initState();
    _notesCtrl = TextEditingController(text: widget.exercise.notes);
    _showNotes = widget.exercise.notes.isNotEmpty;
  }

  @override
  void didUpdateWidget(_ExerciseCard old) {
    super.didUpdateWidget(old);
    if (old.exercise.id != widget.exercise.id) {
      _notesCtrl.text = widget.exercise.notes;
      _showNotes = widget.exercise.notes.isNotEmpty;
    }
  }

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.c;
    final exercise = widget.exercise;
    final firstActiveIdx = exercise.sets.indexWhere((s) => !s.isDone);
    final doneCount = exercise.sets.where((s) => s.isDone).length;
    final totalSets = exercise.sets.length;
    final allDone = doneCount == totalSets && totalSets > 0;

    final vc = VeltColors.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Container(
        decoration: BoxDecoration(
          color: vc.paper,
          border: Border.all(color: vc.line),
          borderRadius: BorderRadius.circular(VeltRadius.card),
        ),
        clipBehavior: Clip.hardEdge,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Exercise header
            Container(
              padding: const EdgeInsets.fromLTRB(18, 16, 14, 14),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: vc.line)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      if (widget.supersetLabel != null) ...[
                        Container(
                          width: 28,
                          height: 22,
                          decoration: BoxDecoration(
                            color: vc.gold.withValues(alpha: .18),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                                color: vc.gold.withValues(alpha: .45)),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            widget.supersetLabel!,
                            style: TextStyle(
                              fontFamily: 'Inter',
                              color: vc.gold,
                              fontSize: 11,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      Expanded(
                        child: Text(
                          exercise.name,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            color: vc.ink,
                            fontSize: 24,
                            height: 1.08,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.8,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                      // Set progress badge â€” outlined pill, gold when done
                      Container(
                        margin: const EdgeInsets.only(left: 8, right: 2),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: allDone ? vc.gold : Colors.transparent,
                          border: Border.all(
                              color: allDone ? vc.gold : vc.line),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '$doneCount/$totalSets',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.2,
                            color: allDone ? vc.goldInk : vc.inkDim,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                      // Notes toggle â€” kept visible (most-used action)
                      GestureDetector(
                        onTap: () => setState(() => _showNotes = !_showNotes),
                        child: SizedBox(
                          width: 36,
                          height: 44,
                          child: Icon(
                            _showNotes
                                ? Icons.sticky_note_2_rounded
                                : Icons.sticky_note_2_outlined,
                            size: 18,
                            color: _showNotes ? vc.gold : vc.inkDim,
                          ),
                        ),
                      ),
                      // Overflow â€” plate calc, info, swap, superset, remove
                      GestureDetector(
                        onTap: () => _showCardActions(
                          context,
                          exercise: exercise,
                          showPlates: _supportsPlates(exercise.equipment),
                          onPlates: () {
                            final lastWeight = exercise.sets
                                .map((s) => s.weight)
                                .where((w) => w > 0)
                                .lastOrNull;
                            showPlateCalculator(context,
                                targetWeight: lastWeight ?? 60);
                          },
                          onInfo: () =>
                              _showExerciseInfo(context, exercise),
                          onSwap: widget.onSwap == null
                              ? null
                              : () => _showSwapSheet(
                                  context, exercise, widget.onSwap!),
                          onToggleSuperset: widget.onToggleSuperset,
                          inSuperset: widget.inSuperset,
                          onRemove: widget.onRemove,
                        ),
                        child: SizedBox(
                          width: 36,
                          height: 44,
                          child: Icon(
                            Icons.more_horiz_rounded,
                            size: 22,
                            color: vc.inkDim,
                          ),
                        ),
                      ),
                      // (Superset toggle + Remove moved to the actions sheet
                      // opened via the overflow icon above.)
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      _ExPill(label: exercise.muscle, c: c),
                      const SizedBox(width: 4),
                      _ExPill(label: exercise.equipment, c: c),
                    ],
                  ),
                  // Notes field
                  if (_showNotes) ...[
                    const SizedBox(height: 8),
                    TextField(
                      controller: _notesCtrl,
                      onChanged: widget.onNotesChanged,
                      maxLines: 2,
                      style: AppTypography.bodyS(c.textSecondary)
                          .copyWith(fontSize: 12),
                      decoration: InputDecoration(
                        hintText: 'Add notes (form cues, tempo, RPEâ€¦)',
                        hintStyle: AppTypography.caption(c.textTertiary)
                            .copyWith(
                                fontSize: 11, fontStyle: FontStyle.italic),
                        filled: true,
                        fillColor: c.surfaceHigh,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 8),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // Column header â€” Claude Design: SET / PREV / KG / REPS / âœ“
            Container(
              padding: const EdgeInsets.fromLTRB(18, 10, 14, 10),
              decoration: BoxDecoration(
                color: vc.bg.withValues(alpha: 0.5),
                border: Border(bottom: BorderSide(color: vc.line)),
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 36,
                    child: Text('SET',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: vc.inkMute,
                            letterSpacing: 1.8)),
                  ),
                  Expanded(
                    child: Text('PREV',
                        style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: vc.inkMute,
                            letterSpacing: 1.8)),
                  ),
                  SizedBox(
                    width: 92,
                    child: Text('KG',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: vc.inkMute,
                            letterSpacing: 1.8)),
                  ),
                  SizedBox(
                    width: 92,
                    child: Text('REPS',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: vc.inkMute,
                            letterSpacing: 1.8)),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),

            // Set rows â€” swipe left to delete, long-press to reorder
            ReorderableListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              onReorder: widget.onReorderSet ?? (_, __) {},
              proxyDecorator: (child, index, animation) => Material(
                color: Colors.transparent,
                elevation: 0,
                child: child,
              ),
              itemCount: exercise.sets.length,
              itemBuilder: (context, j) {
                final set = exercise.sets[j];
                final isActive = j == firstActiveIdx;
                final prEntry = WorkoutHistoryStore.allTimePRs[exercise.name];
                final canDelete = exercise.sets.length > 1;
                return Dismissible(
                  key: ValueKey('${exercise.id}_set_${j}_${set.type.index}'),
                  direction: canDelete
                      ? DismissDirection.endToStart
                      : DismissDirection.none,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: AppSpacing.md),
                    color: c.errorRose.withValues(alpha: 0.12),
                    child: Icon(Icons.delete_outline_rounded,
                        color: c.errorRose, size: 20),
                  ),
                  onDismissed: (_) {
                    HapticFeedback.mediumImpact();
                    widget.onRemoveSet?.call(j);
                  },
                  child: VeltSetRow(
                    key: ValueKey('vrow_${exercise.id}_$j'),
                    data: set,
                    workingSetNumber: _workingSetNumber(exercise.sets, j),
                    isActive: isActive,
                    prWeight: prEntry?.weight,
                    onComplete: (done) => widget.onSetComplete(j, done),
                    onWeightChanged: (w) => widget.onWeightChanged(j, w),
                    onRepsChanged: (r) => widget.onRepsChanged(j, r),
                    onRpeChanged: (rpe) => widget.onRpeChanged?.call(j, rpe),
                  ),
                );
              },
            ),

            // Add set / Warmup â€” Claude Design two-up outlined pills
            Container(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: vc.line)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        widget.onAddSet();
                      },
                      child: Container(
                        height: 44,
                        decoration: BoxDecoration(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: vc.line, width: 1),
                        ),
                        alignment: Alignment.center,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_rounded, size: 16, color: vc.ink),
                            const SizedBox(width: 6),
                            Text(
                              'Add set',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                color: vc.ink,
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.1,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        widget.onAddSet();
                        Future.microtask(() {
                          final last = exercise.sets.length - 1;
                          widget.onTypeChanged?.call(last, SetType.warmup);
                        });
                      },
                      child: Container(
                        height: 44,
                        decoration: BoxDecoration(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: vc.line, width: 1),
                        ),
                        alignment: Alignment.center,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_rounded, size: 16, color: vc.ink),
                            const SizedBox(width: 6),
                            Text(
                              'Warmup',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                color: vc.ink,
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.1,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// â”€â”€ Inline pill for muscle/equipment labels â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
/// Returns the percent change between this workout's total volume and the
/// user's average volume over the prior 7 days (excluding this session).
/// Returns null if there isn't enough history to compare.
int? _weekOverWeekDelta(CompletedWorkout w) {
  final all = WorkoutHistoryStore.history.value;
  // Exclude the just-finished session (it's already in history.value[0]).
  final prior = all.length > 1 ? all.sublist(1) : <CompletedWorkout>[];
  if (prior.isEmpty) return null;
  final cutoff = w.completedAt.subtract(const Duration(days: 7));
  final lastWeek =
      prior.where((p) => p.completedAt.isAfter(cutoff)).toList();
  if (lastWeek.isEmpty) return null;
  final avgPrior = lastWeek.fold<double>(0, (a, p) => a + p.totalVolume) /
      lastWeek.length;
  if (avgPrior <= 0) return null;
  return ((w.totalVolume - avgPrior) / avgPrior * 100).round();
}

class _SummaryDeltaRow extends StatelessWidget {
  const _SummaryDeltaRow({required this.deltaPercent, required this.c});
  final int deltaPercent;
  final AppColors c;
  @override
  Widget build(BuildContext context) {
    final up = deltaPercent >= 0;
    final color = up ? c.successLime : c.warningAmber;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .1),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: color.withValues(alpha: .35)),
      ),
      child: Row(
        children: [
          Icon(up ? Icons.trending_up_rounded : Icons.trending_flat_rounded,
              color: color, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              up
                  ? 'Up ${deltaPercent.abs()}% on volume vs. last week'
                  : 'Down ${deltaPercent.abs()}% on volume vs. last week â€” recovery counts too',
              style: TextStyle(
                fontFamily: 'Inter',
                color: c.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w800,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Post-workout mood selector â€” three big emoji tiles. Persists via
/// WorkoutHistoryStore.setLatestMood so the value sticks in history.
class _MoodSelector extends StatefulWidget {
  const _MoodSelector({required this.workout, required this.c});
  final CompletedWorkout workout;
  final AppColors c;

  @override
  State<_MoodSelector> createState() => _MoodSelectorState();
}

class _MoodSelectorState extends State<_MoodSelector> {
  WorkoutMood? _picked;

  @override
  void initState() {
    super.initState();
    _picked = widget.workout.mood;
  }

  Future<void> _select(WorkoutMood mood) async {
    HapticFeedback.selectionClick();
    setState(() => _picked = mood);
    await WorkoutHistoryStore.setLatestMood(mood);
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.c;
    return Row(
      children: [
        Expanded(
          child: _MoodTile(
            emoji: 'ğŸ˜¤',
            label: 'Strong',
            selected: _picked == WorkoutMood.strong,
            onTap: () => _select(WorkoutMood.strong),
            accent: c.successLime,
            c: c,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _MoodTile(
            emoji: 'ğŸ™‚',
            label: 'OK',
            selected: _picked == WorkoutMood.ok,
            onTap: () => _select(WorkoutMood.ok),
            accent: c.accentIron,
            c: c,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _MoodTile(
            emoji: 'ğŸ˜©',
            label: 'Tough',
            selected: _picked == WorkoutMood.tough,
            onTap: () => _select(WorkoutMood.tough),
            accent: c.warningAmber,
            c: c,
          ),
        ),
      ],
    );
  }
}

class _MoodTile extends StatelessWidget {
  const _MoodTile({
    required this.emoji,
    required this.label,
    required this.selected,
    required this.onTap,
    required this.accent,
    required this.c,
  });
  final String emoji;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color accent;
  final AppColors c;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: selected
              ? accent.withValues(alpha: .15)
              : c.surfaceElevated,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: selected ? accent : c.divider,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 28)),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Inter',
                color: selected ? accent : c.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryStat extends StatelessWidget {
  const _SummaryStat({
    required this.value,
    required this.suffix,
    required this.label,
    required this.c,
    this.highlight = false,
  });
  final num value;
  final String suffix;
  final String label;
  final AppColors c;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedCounter(
            value: value,
            format: (n) =>
                '${n.round()}${suffix.isEmpty ? '' : suffix}',
            style: TextStyle(
              fontFamily: 'Inter',
              color: highlight ? c.successLime : c.textPrimary,
              fontSize: 24,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.5,
              height: 1.0,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Inter',
              color: highlight ? c.successLime : c.textTertiary,
              fontSize: 9.5,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

bool _supportsPlates(String equipment) =>
    equipment.toLowerCase().contains('barbell') ||
    equipment.toLowerCase().contains('dumbbell');

/// Overflow actions sheet for the exercise card header. Surfaces every
/// secondary action (plate calc, info, swap, superset toggle, remove)
/// without crowding the header row.
void _showCardActions(
  BuildContext context, {
  required WorkoutExercise exercise,
  required bool showPlates,
  required VoidCallback onPlates,
  required VoidCallback onInfo,
  VoidCallback? onSwap,
  VoidCallback? onToggleSuperset,
  bool inSuperset = false,
  VoidCallback? onRemove,
}) {
  final c = Theme.of(context).extension<AppColors>()!;
  HapticFeedback.selectionClick();
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      void closeAnd(VoidCallback action) {
        Navigator.of(ctx).pop();
        action();
      }

      Widget row({
        required IconData icon,
        required String title,
        required String sub,
        required VoidCallback onTap,
        bool destructive = false,
      }) {
        final color = destructive ? c.errorRose : c.textPrimary;
        return InkWell(
          onTap: onTap,
          child: Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: (destructive ? c.errorRose : c.accentIron)
                        .withValues(alpha: .14),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  alignment: Alignment.center,
                  child: Icon(icon,
                      color: destructive ? c.errorRose : c.accentIron,
                      size: 19),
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
                            color: color,
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                          )),
                      const SizedBox(height: 2),
                      Text(sub,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            color: c.textTertiary,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            height: 1.35,
                          )),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded,
                    color: c.textTertiary, size: 18),
              ],
            ),
          ),
        );
      }

      return Container(
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius:
              const BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
          border: Border.all(color: c.divider),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 10),
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: c.divider,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Text(exercise.name,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      color: c.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.3,
                    )),
              ),
              const SizedBox(height: 4),
              if (showPlates)
                row(
                  icon: Icons.calculate_outlined,
                  title: 'Plate calculator',
                  sub: 'Load the bar correctly',
                  onTap: () => closeAnd(onPlates),
                ),
              row(
                icon: Icons.info_outline_rounded,
                title: 'How to do it',
                sub: 'Coach cues and form tips',
                onTap: () => closeAnd(onInfo),
              ),
              if (onSwap != null)
                row(
                  icon: Icons.swap_horiz_rounded,
                  title: 'Swap exercise',
                  sub: 'Replace, keep your sets',
                  onTap: () => closeAnd(onSwap),
                ),
              if (onToggleSuperset != null)
                row(
                  icon: inSuperset
                      ? Icons.link_off_rounded
                      : Icons.link_rounded,
                  title: inSuperset
                      ? 'Break superset'
                      : 'Make superset with next',
                  sub: inSuperset
                      ? 'Un-group from the next exercise'
                      : 'Group with the next exercise (A1/A2)',
                  onTap: () => closeAnd(onToggleSuperset),
                ),
              if (onRemove != null)
                row(
                  icon: Icons.delete_outline_rounded,
                  title: 'Remove from workout',
                  sub: 'Discard this exercise',
                  destructive: true,
                  onTap: () {
                    Navigator.of(ctx).pop();
                    onRemove();
                  },
                ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      );
    },
  );
}

void _showSwapSheet(
  BuildContext context,
  WorkoutExercise current,
  void Function(VeltExercise) onSwap,
) {
  final c = Theme.of(context).extension<AppColors>()!;
  HapticFeedback.selectionClick();
  // Filter to same muscle first, fallback to all
  final sameMuscle = kExerciseLibrary
      .where((e) =>
          e.muscle.toLowerCase() == current.muscle.toLowerCase() &&
          e.name != current.name)
      .toList();
  final others = kExerciseLibrary
      .where((e) =>
          e.muscle.toLowerCase() != current.muscle.toLowerCase() &&
          e.name != current.name)
      .toList();

  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (_) => DraggableScrollableSheet(
      initialChildSize: 0.78,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (ctx, scroll) => Container(
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius:
              const BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
          border: Border.all(color: c.divider),
        ),
        child: Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: c.divider,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Swap exercise',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        color: c.textPrimary,
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.3,
                      )),
                  const SizedBox(height: 4),
                  Text(
                    'Replace ${current.name}. Logged sets and weights are preserved.',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      color: c.textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView(
                controller: scroll,
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 32),
                children: [
                  if (sameMuscle.isNotEmpty) ...[
                    Text('SAME MUSCLE (${current.muscle.toUpperCase()})',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          color: c.accentIron,
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.4,
                        )),
                    const SizedBox(height: 8),
                    for (final e in sameMuscle)
                      _SwapRow(
                          exercise: e,
                          onTap: () {
                            Navigator.of(ctx).pop();
                            onSwap(e);
                          },
                          c: c),
                  ],
                  if (others.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Text('OTHER MUSCLES',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          color: c.textTertiary,
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.4,
                        )),
                    const SizedBox(height: 8),
                    for (final e in others.take(30))
                      _SwapRow(
                          exercise: e,
                          onTap: () {
                            Navigator.of(ctx).pop();
                            onSwap(e);
                          },
                          c: c),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _SwapRow extends StatelessWidget {
  const _SwapRow({
    required this.exercise,
    required this.onTap,
    required this.c,
  });
  final VeltExercise exercise;
  final VoidCallback onTap;
  final AppColors c;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.md),
          onTap: onTap,
          child: Ink(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: c.surfaceElevated,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: c.divider),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(exercise.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            color: c.textPrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.1,
                          )),
                      const SizedBox(height: 2),
                      Text(
                          '${exercise.muscle} â€¢ ${exercise.equipment} â€¢ ${exercise.mechanic}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            color: c.textTertiary,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          )),
                    ],
                  ),
                ),
                Icon(Icons.swap_horiz_rounded,
                    color: c.accentIron, size: 18),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

void _showExerciseInfo(BuildContext context, WorkoutExercise we) {
  final c = Theme.of(context).extension<AppColors>()!;
  final lib = exerciseByName(we.name);
  HapticFeedback.selectionClick();
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (_) => DraggableScrollableSheet(
      initialChildSize: 0.7,
      maxChildSize: 0.95,
      minChildSize: 0.4,
      expand: false,
      builder: (ctx, scroll) => Container(
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius:
              const BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
          border: Border.all(color: c.divider),
        ),
        child: Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: c.divider,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Expanded(
              child: ListView(
                controller: scroll,
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenH, 16, AppSpacing.screenH, 24),
                children: [
                  Text(we.name,
                      style: AppTypography.displayM(c.textPrimary)
                          .copyWith(fontSize: 24)),
                  const SizedBox(height: 8),
                  Text(
                    '${we.muscle} â€¢ ${we.equipment}',
                    style: AppTypography.bodyS(c.textTertiary)
                        .copyWith(fontSize: 13),
                  ),
                  const SizedBox(height: 16),
                  if (lib == null)
                    Text(
                      'No detailed coaching tips for this exercise yet.',
                      style: AppTypography.bodyM(c.textTertiary),
                    )
                  else ...[
                    Text('HOW TO',
                        style: AppTypography.caption(c.textSecondary)
                            .copyWith(letterSpacing: 1.4)),
                    const SizedBox(height: 8),
                    for (int i = 0; i < lib.instructions.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 22,
                              height: 22,
                              margin: const EdgeInsets.only(top: 1),
                              decoration: BoxDecoration(
                                color:
                                    c.accentIron.withValues(alpha: .14),
                                border: Border.all(
                                    color: c.accentIron
                                        .withValues(alpha: .35)),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              alignment: Alignment.center,
                              child: Text('${i + 1}',
                                  style: TextStyle(
                                      fontFamily: 'Inter',
                                      color: c.accentIron,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w900)),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                lib.instructions[i],
                                style: AppTypography.bodyM(c.textPrimary)
                                    .copyWith(fontSize: 13.5, height: 1.5),
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (lib.tips.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text('COACH TIPS',
                          style: AppTypography.caption(c.warningAmber)
                              .copyWith(letterSpacing: 1.4)),
                      const SizedBox(height: 8),
                      for (final t in lib.tips)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Container(
                                  width: 5,
                                  height: 5,
                                  decoration: BoxDecoration(
                                    color: c.warningAmber,
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(t,
                                    style: AppTypography.bodyM(c.textPrimary)
                                        .copyWith(
                                            fontSize: 13, height: 1.45)),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _ExPill extends StatelessWidget {
  const _ExPill({required this.label, required this.c});
  final String label;
  final AppColors c;

  @override
  Widget build(BuildContext context) {
    final vc = VeltColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        border: Border.all(color: vc.line),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          fontFamily: 'Inter',
          fontSize: 9.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.4,
          color: vc.inkDim,
        ),
      ),
    );
  }
}

// â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•
//  WORKOUT SUMMARY SCREEN  (matches complete.jsx)
// â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•

// â”€â”€ PR Celebration Overlay â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
// â”€â”€ Dashed line for Add Set border â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _DashedLinePainter extends CustomPainter {
  _DashedLinePainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 0.5
      ..style = PaintingStyle.stroke;
    const dashWidth = 4.0;
    const dashSpace = 4.0;
    double x = 0;
    while (x < size.width) {
      canvas.drawLine(Offset(x, 0), Offset(x + dashWidth, 0), paint);
      x += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•
//  EXERCISE PICKER SHEET
// â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•
const kExerciseCatalogue = [
  // â”€â”€ Chest â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  (id: 'bench', name: 'Bench Press', muscle: 'Chest', equipment: 'Barbell'),
  (
    id: 'incline-bb',
    name: 'Incline Bench Press',
    muscle: 'Chest',
    equipment: 'Barbell'
  ),
  (
    id: 'incline',
    name: 'Incline DB Press',
    muscle: 'Chest',
    equipment: 'Dumbbell'
  ),
  (id: 'decline', name: 'Decline Press', muscle: 'Chest', equipment: 'Barbell'),
  (id: 'db-fly', name: 'Dumbbell Fly', muscle: 'Chest', equipment: 'Dumbbell'),
  (id: 'cable-fly', name: 'Cable Fly', muscle: 'Chest', equipment: 'Cable'),
  (
    id: 'pec-deck',
    name: 'Pec Deck Machine',
    muscle: 'Chest',
    equipment: 'Machine'
  ),
  (id: 'dips', name: 'Dips', muscle: 'Chest', equipment: 'Bodyweight'),
  (id: 'pushup', name: 'Push-Up', muscle: 'Chest', equipment: 'Bodyweight'),
  (
    id: 'landmine-pp',
    name: 'Landmine Press',
    muscle: 'Chest',
    equipment: 'Barbell'
  ),
  (
    id: 'db-bench',
    name: 'Dumbbell Bench Press',
    muscle: 'Chest',
    equipment: 'Dumbbell'
  ),
  (
    id: 'machine-chest',
    name: 'Machine Chest Press',
    muscle: 'Chest',
    equipment: 'Machine'
  ),
  // â”€â”€ Back â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  (id: 'deadlift', name: 'Deadlift', muscle: 'Back', equipment: 'Barbell'),
  (id: 'row', name: 'Barbell Row', muscle: 'Back', equipment: 'Barbell'),
  (id: 'db-row', name: 'Dumbbell Row', muscle: 'Back', equipment: 'Dumbbell'),
  (id: 'tbar-row', name: 'T-Bar Row', muscle: 'Back', equipment: 'Barbell'),
  (id: 'pullup', name: 'Pull-Up', muscle: 'Back', equipment: 'Bodyweight'),
  (id: 'chinup', name: 'Chin-Up', muscle: 'Back', equipment: 'Bodyweight'),
  (id: 'lat-pull', name: 'Lat Pulldown', muscle: 'Back', equipment: 'Cable'),
  (
    id: 'cable-row',
    name: 'Seated Cable Row',
    muscle: 'Back',
    equipment: 'Cable'
  ),
  (
    id: 'straight-arm',
    name: 'Straight-Arm Pulldown',
    muscle: 'Back',
    equipment: 'Cable'
  ),
  (id: 'shrug', name: 'Barbell Shrug', muscle: 'Traps', equipment: 'Barbell'),
  (id: 'face-pull', name: 'Face Pull', muscle: 'Rear Delt', equipment: 'Cable'),
  (
    id: 'rev-fly',
    name: 'Reverse Fly',
    muscle: 'Rear Delt',
    equipment: 'Dumbbell'
  ),
  (
    id: 'chest-sup-row',
    name: 'Chest-Supported Row',
    muscle: 'Back',
    equipment: 'Machine'
  ),
  (
    id: 'rev-pec-deck',
    name: 'Reverse Pec Deck',
    muscle: 'Rear Delt',
    equipment: 'Machine'
  ),
  // â”€â”€ Shoulders â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  (
    id: 'ohp',
    name: 'Overhead Press',
    muscle: 'Shoulders',
    equipment: 'Barbell'
  ),
  (
    id: 'db-ohp',
    name: 'DB Shoulder Press',
    muscle: 'Shoulders',
    equipment: 'Dumbbell'
  ),
  (
    id: 'arnold',
    name: 'Arnold Press',
    muscle: 'Shoulders',
    equipment: 'Dumbbell'
  ),
  (
    id: 'lat-raise',
    name: 'Lateral Raise',
    muscle: 'Shoulders',
    equipment: 'Dumbbell'
  ),
  (
    id: 'cable-lat',
    name: 'Cable Lateral Raise',
    muscle: 'Shoulders',
    equipment: 'Cable'
  ),
  (
    id: 'front-raise',
    name: 'Front Raise',
    muscle: 'Shoulders',
    equipment: 'Dumbbell'
  ),
  (
    id: 'upright-row',
    name: 'Upright Row',
    muscle: 'Shoulders',
    equipment: 'Barbell'
  ),
  // â”€â”€ Biceps â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  (id: 'bb-curl', name: 'Barbell Curl', muscle: 'Biceps', equipment: 'Barbell'),
  (
    id: 'db-curl',
    name: 'Dumbbell Curl',
    muscle: 'Biceps',
    equipment: 'Dumbbell'
  ),
  (id: 'hammer', name: 'Hammer Curl', muscle: 'Biceps', equipment: 'Dumbbell'),
  (
    id: 'preacher',
    name: 'Preacher Curl',
    muscle: 'Biceps',
    equipment: 'Barbell'
  ),
  (
    id: 'incline-curl',
    name: 'Incline DB Curl',
    muscle: 'Biceps',
    equipment: 'Dumbbell'
  ),
  (id: 'cable-curl', name: 'Cable Curl', muscle: 'Biceps', equipment: 'Cable'),
  (
    id: 'conc-curl',
    name: 'Concentration Curl',
    muscle: 'Biceps',
    equipment: 'Dumbbell'
  ),
  (id: 'ez-curl', name: 'EZ-Bar Curl', muscle: 'Biceps', equipment: 'Barbell'),
  (
    id: 'rev-curl',
    name: 'Reverse Curl',
    muscle: 'Biceps',
    equipment: 'Barbell'
  ),
  // â”€â”€ Triceps â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  (
    id: 'tri-push',
    name: 'Tricep Pushdown',
    muscle: 'Triceps',
    equipment: 'Cable'
  ),
  (id: 'skull', name: 'Skullcrusher', muscle: 'Triceps', equipment: 'Barbell'),
  (
    id: 'tri-dips',
    name: 'Tricep Dips',
    muscle: 'Triceps',
    equipment: 'Bodyweight'
  ),
  (
    id: 'cg-bench',
    name: 'Close-Grip Bench Press',
    muscle: 'Triceps',
    equipment: 'Barbell'
  ),
  (
    id: 'oh-tri-ext',
    name: 'Overhead Tricep Extension',
    muscle: 'Triceps',
    equipment: 'Cable'
  ),
  (
    id: 'kickback',
    name: 'Tricep Kickback',
    muscle: 'Triceps',
    equipment: 'Dumbbell'
  ),
  (
    id: 'rope-push',
    name: 'Rope Pushdown',
    muscle: 'Triceps',
    equipment: 'Cable'
  ),
  (
    id: 'db-oh-ext',
    name: 'DB Overhead Extension',
    muscle: 'Triceps',
    equipment: 'Dumbbell'
  ),
  (
    id: 'bench-dip',
    name: 'Bench Dip',
    muscle: 'Triceps',
    equipment: 'Bodyweight'
  ),
  // â”€â”€ Quads â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  (id: 'squat', name: 'Squat', muscle: 'Quads', equipment: 'Barbell'),
  (
    id: 'front-squat',
    name: 'Front Squat',
    muscle: 'Quads',
    equipment: 'Barbell'
  ),
  (id: 'hack-squat', name: 'Hack Squat', muscle: 'Quads', equipment: 'Machine'),
  (id: 'leg-press', name: 'Leg Press', muscle: 'Quads', equipment: 'Machine'),
  (id: 'leg-ext', name: 'Leg Extension', muscle: 'Quads', equipment: 'Machine'),
  (
    id: 'bulgarian',
    name: 'Bulgarian Split Squat',
    muscle: 'Quads',
    equipment: 'Dumbbell'
  ),
  (id: 'goblet', name: 'Goblet Squat', muscle: 'Quads', equipment: 'Dumbbell'),
  // â”€â”€ Hamstrings â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  (
    id: 'rdl',
    name: 'Romanian Deadlift',
    muscle: 'Hamstrings',
    equipment: 'Barbell'
  ),
  (
    id: 'sdl',
    name: 'Stiff-Leg Deadlift',
    muscle: 'Hamstrings',
    equipment: 'Barbell'
  ),
  (
    id: 'leg-curl',
    name: 'Leg Curl',
    muscle: 'Hamstrings',
    equipment: 'Machine'
  ),
  (
    id: 'db-rdl',
    name: 'DB Romanian Deadlift',
    muscle: 'Hamstrings',
    equipment: 'Dumbbell'
  ),
  (
    id: 'nordic',
    name: 'Nordic Curl',
    muscle: 'Hamstrings',
    equipment: 'Bodyweight'
  ),
  (
    id: 'good-morning',
    name: 'Good Morning',
    muscle: 'Hamstrings',
    equipment: 'Barbell'
  ),
  (
    id: 'sl-rdl',
    name: 'Single-Leg RDL',
    muscle: 'Hamstrings',
    equipment: 'Dumbbell'
  ),
  (
    id: 'lying-curl',
    name: 'Lying Leg Curl',
    muscle: 'Hamstrings',
    equipment: 'Machine'
  ),
  // â”€â”€ Glutes â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  (
    id: 'hip-thrust',
    name: 'Hip Thrust',
    muscle: 'Glutes',
    equipment: 'Barbell'
  ),
  (id: 'lunge', name: 'Walking Lunge', muscle: 'Glutes', equipment: 'Dumbbell'),
  (
    id: 'sumo-dl',
    name: 'Sumo Deadlift',
    muscle: 'Glutes',
    equipment: 'Barbell'
  ),
  (id: 'step-up', name: 'Step-Up', muscle: 'Glutes', equipment: 'Dumbbell'),
  (
    id: 'cable-kickback',
    name: 'Cable Glute Kickback',
    muscle: 'Glutes',
    equipment: 'Cable'
  ),
  (
    id: 'glute-bridge',
    name: 'Glute Bridge',
    muscle: 'Glutes',
    equipment: 'Bodyweight'
  ),
  (
    id: 'cable-pull-through',
    name: 'Cable Pull-Through',
    muscle: 'Glutes',
    equipment: 'Cable'
  ),
  (
    id: 'kb-swing',
    name: 'Kettlebell Swing',
    muscle: 'Glutes',
    equipment: 'Other'
  ),
  // â”€â”€ Calves â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  (
    id: 'calf',
    name: 'Standing Calf Raise',
    muscle: 'Calves',
    equipment: 'Machine'
  ),
  (
    id: 'seated-calf',
    name: 'Seated Calf Raise',
    muscle: 'Calves',
    equipment: 'Machine'
  ),
  (
    id: 'donkey-calf',
    name: 'Donkey Calf Raise',
    muscle: 'Calves',
    equipment: 'Machine'
  ),
  (
    id: 'single-calf',
    name: 'Single-Leg Calf Raise',
    muscle: 'Calves',
    equipment: 'Bodyweight'
  ),
  // â”€â”€ Core â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  (id: 'plank', name: 'Plank', muscle: 'Core', equipment: 'Bodyweight'),
  (
    id: 'side-plank',
    name: 'Side Plank',
    muscle: 'Core',
    equipment: 'Bodyweight'
  ),
  (id: 'crunch', name: 'Crunch', muscle: 'Core', equipment: 'Bodyweight'),
  (id: 'leg-raise', name: 'Leg Raise', muscle: 'Core', equipment: 'Bodyweight'),
  (
    id: 'ab-wheel',
    name: 'Ab Wheel Rollout',
    muscle: 'Core',
    equipment: 'Other'
  ),
  (
    id: 'cable-crunch',
    name: 'Cable Crunch',
    muscle: 'Core',
    equipment: 'Cable'
  ),
  (
    id: 'russian-twist',
    name: 'Russian Twist',
    muscle: 'Core',
    equipment: 'Bodyweight'
  ),
  (
    id: 'hollow-hold',
    name: 'Hollow Hold',
    muscle: 'Core',
    equipment: 'Bodyweight'
  ),
  (
    id: 'hanging-raise',
    name: 'Hanging Leg Raise',
    muscle: 'Core',
    equipment: 'Bodyweight'
  ),
  (
    id: 'rev-crunch',
    name: 'Reverse Crunch',
    muscle: 'Core',
    equipment: 'Bodyweight'
  ),
  (id: 'dead-bug', name: 'Dead Bug', muscle: 'Core', equipment: 'Bodyweight'),
  (
    id: 'pallof-press',
    name: 'Pallof Press',
    muscle: 'Core',
    equipment: 'Cable'
  ),
  (
    id: 'farmers-carry',
    name: "Farmer's Carry",
    muscle: 'Core',
    equipment: 'Dumbbell'
  ),
  // â”€â”€ Cardio / Other â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  (id: 'treadmill', name: 'Treadmill', muscle: 'Cardio', equipment: 'Machine'),
  (
    id: 'rowing',
    name: 'Rowing Machine',
    muscle: 'Cardio',
    equipment: 'Machine'
  ),
  (id: 'bike', name: 'Stationary Bike', muscle: 'Cardio', equipment: 'Machine'),
  (id: 'jump-rope', name: 'Jump Rope', muscle: 'Cardio', equipment: 'Other'),
  (
    id: 'battle-rope',
    name: 'Battle Ropes',
    muscle: 'Cardio',
    equipment: 'Other'
  ),
  (id: 'burpee', name: 'Burpee', muscle: 'Cardio', equipment: 'Bodyweight'),
  (id: 'sled-push', name: 'Sled Push', muscle: 'Cardio', equipment: 'Machine'),
];
