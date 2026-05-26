// VELT — Goal tracking widgets: row + add sheet.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/exercise_library.dart';
import '../services/goal_store.dart';
import '../services/prefs_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../utils/weight_unit.dart';

void openGoalSheet(BuildContext context) {
  final c = Theme.of(context).extension<AppColors>()!;
  HapticFeedback.selectionClick();
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (_) => _GoalAddSheet(c: c),
  );
}

class GoalRow extends StatelessWidget {
  const GoalRow({super.key, required this.progress, required this.c});
  final LiftGoalProgress progress;
  final AppColors c;

  @override
  Widget build(BuildContext context) {
    final g = progress.goal;
    final reached = progress.reached;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: BoxDecoration(
        color: c.surfaceElevated,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: reached
              ? c.successLime.withValues(alpha: .4)
              : c.divider,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: (reached ? c.successLime : c.accentIron)
                      .withValues(alpha: .15),
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: Icon(
                  reached
                      ? Icons.emoji_events_rounded
                      : Icons.flag_rounded,
                  color: reached ? c.successLime : c.accentIron,
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(g.exerciseName,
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
                      reached
                          ? 'GOAL REACHED'
                          : '${WeightUnit.format(progress.currentKg)} of ${WeightUnit.format(g.targetKg)} · '
                              '${WeightUnit.format(progress.remainingKg)} to go',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        color: reached ? c.successLime : c.textSecondary,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: reached ? 1.4 : 0,
                      ),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () async {
                  HapticFeedback.selectionClick();
                  await GoalStore.remove(g.exerciseName);
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Icon(Icons.close_rounded,
                      color: c.textTertiary, size: 18),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: SizedBox(
              height: 6,
              child: LinearProgressIndicator(
                value: progress.fraction,
                backgroundColor: c.surfaceHigh,
                valueColor: AlwaysStoppedAnimation<Color>(
                  reached ? c.successLime : c.accentIron,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GoalAddSheet extends StatefulWidget {
  const _GoalAddSheet({required this.c});
  final AppColors c;
  @override
  State<_GoalAddSheet> createState() => _GoalAddSheetState();
}

class _GoalAddSheetState extends State<_GoalAddSheet> {
  String? _exercise;
  final _targetCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _targetCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.c;
    final filtered = _query.trim().isEmpty
        ? kExerciseLibrary.take(12).toList()
        : kExerciseLibrary
            .where((e) => e.name
                .toLowerCase()
                .contains(_query.trim().toLowerCase()))
            .take(20)
            .toList();
    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      maxChildSize: 0.95,
      minChildSize: 0.5,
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
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Set a lift goal',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        color: c.textPrimary,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.4,
                      )),
                  const SizedBox(height: 4),
                  Text(
                    'Pick an exercise + target weight. Your future PRs close the gap.',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      color: c.textSecondary,
                      fontSize: 12.5,
                      height: 1.4,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
              child: Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: c.surfaceElevated,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  border: Border.all(color: c.divider),
                ),
                child: Row(
                  children: [
                    Icon(Icons.search_rounded,
                        color: c.textTertiary, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        onChanged: (v) => setState(() => _query = v),
                        cursorColor: c.accentIron,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          color: c.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Search exercises…',
                          hintStyle: TextStyle(
                            color: c.textTertiary,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                          border: InputBorder.none,
                          isCollapsed: true,
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: ListView.separated(
                controller: scroll,
                padding:
                    const EdgeInsets.fromLTRB(20, 4, 20, 16),
                itemCount: filtered.length,
                separatorBuilder: (_, __) => const SizedBox(height: 6),
                itemBuilder: (_, i) {
                  final e = filtered[i];
                  final selected = _exercise == e.name;
                  return GestureDetector(
                    onTap: () => setState(() => _exercise = e.name),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: selected
                            ? c.accentIron.withValues(alpha: .14)
                            : c.surfaceElevated,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        border: Border.all(
                          color: selected ? c.accentIron : c.divider,
                          width: selected ? 1.5 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(e.name,
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      color: c.textPrimary,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w900,
                                    )),
                                const SizedBox(height: 2),
                                Text('${e.muscle} · ${e.equipment}',
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      color: c.textTertiary,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    )),
                              ],
                            ),
                          ),
                          if (selected)
                            Icon(Icons.check_circle_rounded,
                                color: c.accentIron, size: 20),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            if (_exercise != null) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: Container(
                  height: 56,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: c.surfaceElevated,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    border: Border.all(color: c.divider),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _targetCtrl,
                          keyboardType:
                              const TextInputType.numberWithOptions(
                                  decimal: true),
                          cursorColor: c.accentIron,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            color: c.textPrimary,
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            fontFeatures: const [
                              FontFeature.tabularFigures()
                            ],
                          ),
                          decoration: InputDecoration(
                            hintText: 'Target weight',
                            hintStyle: TextStyle(
                              fontFamily: 'Inter',
                              color: c.textTertiary,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                            border: InputBorder.none,
                            isCollapsed: true,
                            contentPadding:
                                const EdgeInsets.symmetric(vertical: 18),
                          ),
                        ),
                      ),
                      Text(
                        PrefsService.unit,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          color: c.textTertiary,
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                  child: GestureDetector(
                    onTap: () async {
                      final t =
                          double.tryParse(_targetCtrl.text.trim());
                      if (t == null || t <= 0) return;
                      HapticFeedback.selectionClick();
                      await GoalStore.upsert(LiftGoal(
                        exerciseName: _exercise!,
                        targetKg: t,
                        setAt: DateTime.now(),
                      ));
                      if (context.mounted) Navigator.pop(context);
                    },
                    child: Container(
                      height: 52,
                      decoration: BoxDecoration(
                        color: c.accentIron,
                        borderRadius:
                            BorderRadius.circular(AppRadius.sm),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'Save goal',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          color: c.accentIron.computeLuminance() > .55
                              ? c.ink
                              : Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
