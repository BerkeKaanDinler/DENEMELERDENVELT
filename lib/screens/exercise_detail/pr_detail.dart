// PR Detail Screen — Personal Record detail view with progression chart,
// stat tiles, and PR card. Extracted from exercise_detail_screen.dart.

part of '../exercise_detail_screen.dart';
class PRDetailScreen extends StatefulWidget {
  const PRDetailScreen({super.key, required this.exerciseName});
  final String exerciseName;

  @override
  State<PRDetailScreen> createState() => _PRDetailScreenState();
}

class _PRDetailScreenState extends State<PRDetailScreen> {
  late String _note;

  @override
  void initState() {
    super.initState();
    _note = PrefsService.getNote('pr_${widget.exerciseName}') ?? '';
  }

  Future<void> _editNote(AppColors c) async {
    final ctrl = TextEditingController(text: _note);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StatefulBuilder(
        builder: (ctx, _) => Padding(
          padding:
              EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: Container(
            decoration: BoxDecoration(
              color: c.surfaceElevated,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(20)),
            ),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                    child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                      color: c.divider, borderRadius: BorderRadius.circular(2)),
                )),
                const SizedBox(height: 16),
                Text('PR NOTE',
                    style: AppTypography.caption(c.accentIron).copyWith(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.9)),
                const SizedBox(height: 12),
                TextField(
                  controller: ctrl,
                  autofocus: true,
                  maxLines: 5,
                  style: AppTypography.bodyS(c.textPrimary)
                      .copyWith(fontSize: 14, height: 1.5),
                  decoration: InputDecoration(
                    hintText: 'How did this PR feel? What made it possible?',
                    hintStyle: AppTypography.bodyS(c.textTertiary)
                        .copyWith(fontSize: 14),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                      borderSide: BorderSide(color: c.divider),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                      borderSide:
                          BorderSide(color: c.divider.withValues(alpha: 0.6)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                      borderSide: BorderSide(color: c.accentIron),
                    ),
                    contentPadding: const EdgeInsets.all(12),
                    filled: true,
                    fillColor: c.surface,
                  ),
                ),
                const SizedBox(height: 14),
                PrimaryButton(
                  label: 'Save',
                  onPressed: () async {
                    final text = ctrl.text.trim();
                    if (text.isEmpty) {
                      await PrefsService.clearNote('pr_${widget.exerciseName}');
                    } else {
                      await PrefsService.setNote(
                          'pr_${widget.exerciseName}', text);
                    }
                    setState(() => _note = text);
                    if (mounted) Navigator.pop(context);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColors>()!;
    final data = _PRHistory.compute(widget.exerciseName);

    return _FreshPRDetailScreen(
      exerciseName: widget.exerciseName,
      data: data,
    );
  }
}

class _HeroPRCard extends StatelessWidget {
  const _HeroPRCard({required this.data, required this.c});
  final _PRHistory data;
  final AppColors c;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            c.accentIron.withValues(alpha: 0.12),
            c.accentIron.withValues(alpha: 0.04),
          ],
        ),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: c.accentIron.withValues(alpha: 0.4)),
      ),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: c.accentIron.withValues(alpha: 0.18),
            ),
            child:
                Icon(Icons.emoji_events_rounded, color: c.accentIron, size: 26),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                data.currentWeight % 1 == 0
                    ? '${data.currentWeight.toInt()}'
                    : '${data.currentWeight}',
                style: AppTypography.displayL(c.accentIron).copyWith(
                  fontSize: 56,
                  letterSpacing: -2,
                  height: 1,
                  fontFeatures: [const FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(width: 4),
              Text(
                WeightUnit.suffix,
                style: AppTypography.titleM(c.textSecondary)
                    .copyWith(fontSize: 18, fontWeight: FontWeight.w500),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Ã— ${data.currentReps} reps',
            style: AppTypography.bodyS(c.textTertiary).copyWith(
                fontSize: 12,
                fontFeatures: [const FontFeature.tabularFigures()]),
          ),
        ],
      ),
    );
  }
}

// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
//  SHARED SMALL WIDGETS
// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.c,
    this.accent = false,
  });
  final String label;
  final String value;
  final AppColors c;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color:
            accent ? c.accentIron.withValues(alpha: 0.08) : c.surfaceElevated,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: accent
              ? c.accentIron.withValues(alpha: 0.4)
              : c.divider.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: AppTypography.displayM(accent ? c.accentIron : c.textPrimary)
                .copyWith(
                    fontSize: 22,
                    letterSpacing: -0.5,
                    height: 1,
                    fontFeatures: [const FontFeature.tabularFigures()]),
          ),
          const SizedBox(height: 4),
          Text(
            label.toUpperCase(),
            style: AppTypography.caption(accent ? c.accentIron : c.textTertiary)
                .copyWith(fontSize: 8, letterSpacing: 0.7),
          ),
        ],
      ),
    );
  }
}
