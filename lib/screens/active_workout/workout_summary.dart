// Workout Summary + Share Sheet — extracted from active_workout_screen.dart.
// Owns the post-workout finish flow: animated check ring, stats grid,
// mood selector, share sheet with image export. Uses part of so the
// underscore-private widgets stay inside the same library.

part of '../active_workout_screen.dart';
class WorkoutSummaryScreen extends StatefulWidget {
  const WorkoutSummaryScreen({
    super.key,
    required this.workout,
    required this.newPRs,
    required this.onDone,
  });
  final CompletedWorkout workout;
  final List<({String exercise, double weight, int reps})> newPRs;
  final VoidCallback onDone;

  @override
  State<WorkoutSummaryScreen> createState() => _WorkoutSummaryScreenState();
}

class _WorkoutSummaryScreenState extends State<WorkoutSummaryScreen>
    with TickerProviderStateMixin {
  late AnimationController _ringCtrl;
  late AnimationController _checkCtrl;
  late AnimationController _contentCtrl;
  late Animation<double> _ringAnim;
  late Animation<double> _checkAnim;
  late Animation<double> _contentFade;
  late Animation<Offset> _contentSlide;

  @override
  void initState() {
    super.initState();
    _ringCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700));
    _checkCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 400));
    _contentCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 500));

    _ringAnim = CurvedAnimation(parent: _ringCtrl, curve: Curves.easeOut);
    _checkAnim = CurvedAnimation(parent: _checkCtrl, curve: Curves.easeOut);
    _contentFade = CurvedAnimation(parent: _contentCtrl, curve: Curves.easeOut);
    _contentSlide = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(
        CurvedAnimation(parent: _contentCtrl, curve: Curves.easeOutCubic));

    _ringCtrl.forward();
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) _checkCtrl.forward();
    });
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) _contentCtrl.forward();
    });
  }

  @override
  void dispose() {
    _ringCtrl.dispose();
    _checkCtrl.dispose();
    _contentCtrl.dispose();
    super.dispose();
  }

  void _showShareSheet(BuildContext context, AppColors c) {
    HapticFeedback.selectionClick();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) =>
          _ShareSheet(workout: widget.workout, newPRs: widget.newPRs, c: c),
    );
  }

  String _setsSummary(WorkoutExercise ex) {
    final done = ex.sets.where((s) => s.isDone).toList();
    if (done.isEmpty) return '';
    final grouped = <double, int>{};
    for (final s in done) {
      grouped[s.weight] = (grouped[s.weight] ?? 0) + 1;
    }
    return grouped.entries
        .map((e) =>
            '${e.value} Ã— ${e.key == 0 ? 'BW' : WeightUnit.format(e.key)}')
        .join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColors>()!;
    final w = widget.workout;
    final hasPRs = widget.newPRs.isNotEmpty;
    final mins = w.elapsedSecs ~/ 60;
    final volStr = w.totalVolume >= 1000
        ? '${(w.totalVolume / 1000).toStringAsFixed(1)}k'
        : w.totalVolume.toStringAsFixed(0);

    final stats = [
      (label: 'Duration', value: '$mins', unit: 'min', accent: false),
      (label: 'Volume', value: volStr, unit: PrefsService.unit, accent: false),
      (label: 'Sets', value: '${w.doneSets}', unit: '', accent: false),
      if (hasPRs)
        (
          label: 'PRs',
          value: '${widget.newPRs.length}',
          unit: '',
          accent: true
        ),
    ];

    return _FreshWorkoutSummaryScreen(
      workout: w,
      newPRs: widget.newPRs,
      onDone: widget.onDone,
      onShare: () => _showShareSheet(context, c),
      setsSummary: _setsSummary,
    );
  }
}

// â”€â”€ Workout Share Sheet â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _FreshWorkoutSummaryScreen extends StatelessWidget {
  const _FreshWorkoutSummaryScreen({
    required this.workout,
    required this.newPRs,
    required this.onDone,
    required this.onShare,
    required this.setsSummary,
  });

  final CompletedWorkout workout;
  final List<({String exercise, double weight, int reps})> newPRs;
  final VoidCallback onDone;
  final VoidCallback onShare;
  final String Function(WorkoutExercise) setsSummary;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColors>()!;
    final minutes = workout.elapsedSecs ~/ 60;

    final vc = VeltColors.of(context);
    final volStr = workout.totalVolume >= 1000
        ? '${(workout.totalVolume / 1000).toStringAsFixed(1)}'
        : workout.totalVolume.toStringAsFixed(0);
    final volUnit = workout.totalVolume >= 1000 ? 'tonnes' : 'kg';
    return VeltScreen(
      bottomPadding: 34,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Claude Design "13 Â· Workout Finish" editorial header
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'SESSION Â· COMPLETE',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    color: vc.gold,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2.4,
                  ),
                ),
                const SizedBox(height: 10),
                RichText(
                  text: TextSpan(
                    style: TextStyle(
                      fontFamily: 'Inter',
                      color: vc.ink,
                      fontSize: 48,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -2.0,
                      height: 0.94,
                    ),
                    children: [
                      const TextSpan(text: "That's a\n"),
                      TextSpan(
                        text: 'good lift.',
                        style: TextStyle(color: vc.gold),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  '${workout.routineName} Â· ${_durFmt(workout.elapsedSecs)}',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    color: vc.inkDim,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.8,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          // 2x2 stats grid
          Container(
            decoration: BoxDecoration(
              color: vc.line,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: _FinishStat(
                          value: '${workout.doneSets}',
                          label: 'Sets',
                          sub: 'completed',
                          big: true,
                        ),
                      ),
                      const SizedBox(width: 1),
                      Expanded(
                        child: _FinishStat(
                          value: volStr,
                          label: volUnit == 'tonnes' ? 'Tonnes' : 'kg',
                          sub: 'lifted',
                          big: true,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 1),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: _FinishStat(
                          value: '${newPRs.length}',
                          label: 'PR',
                          sub: newPRs.isEmpty
                              ? 'no new records'
                              : '${newPRs.first.exercise} new high',
                          gold: newPRs.isNotEmpty,
                        ),
                      ),
                      const SizedBox(width: 1),
                      Expanded(
                        child: _FinishStat(
                          value: '${workout.elapsedSecs ~/ 60}',
                          label: 'Minutes',
                          sub: 'active time',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Delta row â€” how this session compares to last week
          () {
            final delta = _weekOverWeekDelta(workout);
            if (delta == null) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(top: 10),
              child: _SummaryDeltaRow(deltaPercent: delta, c: c),
            );
          }(),
          const VeltSection(label: 'How did that feel?'),
          _MoodSelector(workout: workout, c: c),
          if (newPRs.isNotEmpty) ...[
            const VeltSection(label: 'New records'),
            for (final pr in newPRs.take(4)) ...[
              VeltRowCard(
                icon: 'PR',
                title: pr.exercise,
                subtitle: '${WeightUnit.format(pr.weight)} x ${pr.reps}',
                trailing: const VeltPill('new', success: true),
              ),
              const SizedBox(height: 8),
            ],
          ],
          const VeltSection(label: 'Logged exercises'),
          for (final ex in workout.exercises
              .where((exercise) => exercise.sets.any((set) => set.isDone))) ...[
            VeltRowCard(
              icon: ex.name.characters.first.toUpperCase(),
              title: ex.name,
              subtitle: setsSummary(ex),
              trailing: VeltPill(ex.muscle),
            ),
            const SizedBox(height: 8),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: VeltButton(
                  label: 'Share',
                  secondary: true,
                  onTap: onShare,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: VeltButton(label: 'Done', onTap: onDone),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Claude Design "13 Â· Workout Finish" 2x2 stat tile
class _FinishStat extends StatelessWidget {
  final String value;
  final String label;
  final String sub;
  final bool big;
  final bool gold;
  const _FinishStat({
    required this.value,
    required this.label,
    required this.sub,
    this.big = false,
    this.gold = false,
  });
  @override
  Widget build(BuildContext context) {
    final c = VeltColors.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
      decoration: BoxDecoration(
        color: gold ? c.gold.withValues(alpha: 0.10) : c.paper,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.8,
              color: c.inkDim,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: big ? 40 : 30,
                  fontWeight: FontWeight.w900,
                  letterSpacing: big ? -1.8 : -1.2,
                  height: 0.95,
                  color: c.ink,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            sub,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 10,
              fontWeight: gold ? FontWeight.w800 : FontWeight.w600,
              letterSpacing: 0.8,
              color: gold ? c.gold : c.inkDim,
            ),
          ),
        ],
      ),
    );
  }
}

String _durFmt(int s) {
  final h = s ~/ 3600;
  final m = (s % 3600) ~/ 60;
  final ss = s % 60;
  if (h > 0) {
    return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${ss.toString().padLeft(2, '0')}';
  }
  return '${m.toString().padLeft(2, '0')}:${ss.toString().padLeft(2, '0')}';
}

class _ShareSheet extends StatefulWidget {
  const _ShareSheet({
    required this.workout,
    required this.newPRs,
    required this.c,
  });
  final CompletedWorkout workout;
  final List<({String exercise, double weight, int reps})> newPRs;
  final AppColors c;

  @override
  State<_ShareSheet> createState() => _ShareSheetState();
}

class _ShareSheetState extends State<_ShareSheet> {
  final GlobalKey _shareKey = GlobalKey();
  bool _busy = false;

  Future<void> _captureAndShare() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final boundary = _shareKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (boundary == null) throw 'render boundary missing';
      // 3x pixel ratio = crisp on phones, ~roughly 1080w when card is ~360.
      final image = await boundary.toImage(pixelRatio: 3.0);
      final bytes =
          await image.toByteData(format: ImageByteFormat.png);
      if (bytes == null) throw 'png encode failed';

      final dir = await getTemporaryDirectory();
      final file = File(
          '${dir.path}/velt_workout_${DateTime.now().millisecondsSinceEpoch}.png');
      await file.writeAsBytes(bytes.buffer.asUint8List());

      if (!mounted) return;
      await Share.shareXFiles(
        [XFile(file.path, mimeType: 'image/png')],
        text: 'VELT — workout summary',
      );
      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Share failed: $e'),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 3),
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.c;
    return Container(
      decoration: BoxDecoration(
        color: c.surfaceElevated,
        borderRadius:
            const BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
      ),
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        20,
        AppSpacing.md,
        MediaQuery.of(context).padding.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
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
          const SizedBox(height: 20),
          Row(
            children: [
              Text(
                'Share Workout',
                style: AppTypography.titleM(c.textPrimary)
                    .copyWith(fontSize: 18, letterSpacing: -0.3),
              ),
              const Spacer(),
              Semantics(
                label: 'Close share sheet',
                button: true,
                child: GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Icon(Icons.close_rounded,
                      size: 20, color: c.textTertiary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // Wrap the card in a RepaintBoundary so we can capture just the
          // share artwork (not the surrounding sheet chrome).
          RepaintBoundary(
            key: _shareKey,
            child: _WorkoutShareCard(
              workout: widget.workout,
              newPRs: widget.newPRs,
              c: c,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _busy ? null : _captureAndShare,
              icon: _busy
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.ios_share_rounded, size: 18),
              label: Text(_busy ? 'Rendering…' : 'Share image'),
              style: FilledButton.styleFrom(
                backgroundColor: c.accentIron,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.sm)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WorkoutShareCard extends StatelessWidget {
  const _WorkoutShareCard({
    required this.workout,
    required this.newPRs,
    required this.c,
  });
  final CompletedWorkout workout;
  final List<({String exercise, double weight, int reps})> newPRs;
  final AppColors c;

  @override
  Widget build(BuildContext context) {
    final mins = workout.elapsedSecs ~/ 60;
    final volStr = WeightUnit.formatVolume(workout.totalVolume);
    final muscles =
        workout.exercises.map((e) => e.muscle).toSet().take(3).join(' Â· ');
    final now = DateTime.now();
    final dateStr = '${now.day} ${_monthName(now.month)} ${now.year}';

    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: c.divider.withValues(alpha: 0.5)),
      ),
      clipBehavior: Clip.hardEdge,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // â”€â”€ Header band â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
          Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            decoration: BoxDecoration(
              color: c.accentIron,
            ),
            child: Row(
              children: [
                Text(
                  'VELT',
                  style: AppTypography.displayL(Colors.white).copyWith(
                      fontSize: 20,
                      letterSpacing: -1,
                      fontWeight: FontWeight.w900),
                ),
                const Spacer(),
                Text(
                  dateStr,
                  style: AppTypography.caption(
                          Colors.white.withValues(alpha: 0.75))
                      .copyWith(fontSize: 11),
                ),
              ],
            ),
          ),

          // â”€â”€ Workout name â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  workout.routineName,
                  style: AppTypography.displayM(c.textPrimary).copyWith(
                      fontSize: 20,
                      letterSpacing: -0.6,
                      fontWeight: FontWeight.w800),
                ),
                if (muscles.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    muscles,
                    style: AppTypography.bodyS(c.textTertiary)
                        .copyWith(fontSize: 12),
                  ),
                ],
              ],
            ),
          ),

          // â”€â”€ Stats row â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Row(
              children: [
                _ShareStat(label: 'DURATION', value: '$mins min', c: c),
                _ShareDivider(c: c),
                _ShareStat(label: 'VOLUME', value: volStr, c: c),
                _ShareDivider(c: c),
                _ShareStat(label: 'SETS', value: '${workout.doneSets}', c: c),
                if (newPRs.isNotEmpty) ...[
                  _ShareDivider(c: c),
                  _ShareStat(
                      label: 'PRs',
                      value: '${newPRs.length}',
                      highlight: true,
                      c: c),
                ],
              ],
            ),
          ),

          // â”€â”€ Exercise list â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: workout.exercises
                  .where((e) => e.sets.any((s) => s.isDone))
                  .take(5)
                  .map((ex) {
                final done = ex.sets.where((s) => s.isDone).length;
                final best = ex.sets
                    .where((s) => s.isDone && s.weight > 0)
                    .fold(0.0, (a, s) => s.weight > a ? s.weight : a);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 5),
                  child: Row(
                    children: [
                      Text('Â· ',
                          style: AppTypography.bodyS(c.accentIron)
                              .copyWith(fontSize: 12)),
                      Expanded(
                        child: Text(
                          ex.name,
                          style: AppTypography.bodyS(c.textSecondary)
                              .copyWith(fontSize: 12),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        best > 0
                            ? '$done sets Â· ${WeightUnit.format(best)}'
                            : '$done sets',
                        style: AppTypography.caption(c.textTertiary).copyWith(
                            fontSize: 11,
                            fontFeatures: [const FontFeature.tabularFigures()]),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  String _monthName(int m) => const [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ][m - 1];
}

class _ShareStat extends StatelessWidget {
  const _ShareStat({
    required this.label,
    required this.value,
    required this.c,
    this.highlight = false,
  });
  final String label;
  final String value;
  final AppColors c;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: AppTypography.displayM(
              highlight ? c.accentIron : c.textPrimary,
            ).copyWith(
                fontSize: 16,
                letterSpacing: -0.3,
                fontWeight: FontWeight.w700,
                fontFeatures: [const FontFeature.tabularFigures()]),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: AppTypography.caption(c.textTertiary).copyWith(
                fontSize: 9, letterSpacing: 0.7, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _ShareDivider extends StatelessWidget {
  const _ShareDivider({required this.c});
  final AppColors c;

  @override
  Widget build(BuildContext context) => Container(
        width: 0.5,
        height: 28,
        margin: const EdgeInsets.symmetric(horizontal: 10),
        color: c.divider,
      );
}

// â”€â”€ Animated check ring (SVG equivalent) â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _CheckRingPainter extends CustomPainter {
  const _CheckRingPainter({
    required this.ringPct,
    required this.checkPct,
    required this.color,
  });
  final double ringPct;
  final double checkPct;
  final Color color;

  static Widget widget({
    required double ringPct,
    required double checkPct,
    required Color color,
  }) {
    return CustomPaint(
      size: const Size(120, 120),
      painter:
          _CheckRingPainter(ringPct: ringPct, checkPct: checkPct, color: color),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    const r = 50.0;

    // Background circle
    canvas.drawCircle(
        center, r, Paint()..color = color.withValues(alpha: 0.12));

    // Animated arc
    if (ringPct > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: r),
        -math.pi / 2,
        ringPct * 2 * math.pi,
        false,
        Paint()
          ..color = color
          ..strokeWidth = 3
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round,
      );
    }

    // Animated checkmark
    if (checkPct > 0) {
      final checkPath = Path()
        ..moveTo(center.dx - 17, center.dy)
        ..lineTo(center.dx - 4.5, center.dy + 13.5)
        ..lineTo(center.dx + 19, center.dy - 11);

      final metric = checkPath.computeMetrics().first;
      final drawn = metric.extractPath(0, metric.length * checkPct);
      canvas.drawPath(
        drawn,
        Paint()
          ..color = Colors.white
          ..strokeWidth = 4
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
  }

  @override
  bool shouldRepaint(_CheckRingPainter old) =>
      old.ringPct != ringPct || old.checkPct != checkPct || old.color != color;
}
