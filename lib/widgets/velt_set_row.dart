// Claude Design "04 · Active workout" set row.
// Numbered badge · PREV · KG · REPS+RPE · done check. Active row gold-tinted.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'set_row.dart' show SetRowData, SetType;
import '../theme/velt_tokens.dart';

class VeltSetRow extends StatefulWidget {
  final SetRowData data;
  final int workingSetNumber; // 1-based; 0 for warmup
  final bool isActive;
  final void Function(bool done) onComplete;
  final void Function(double weight)? onWeightChanged;
  final void Function(int reps)? onRepsChanged;
  final void Function(double? rpe)? onRpeChanged;
  final double? prWeight;

  const VeltSetRow({
    super.key,
    required this.data,
    required this.workingSetNumber,
    required this.isActive,
    required this.onComplete,
    this.onWeightChanged,
    this.onRepsChanged,
    this.onRpeChanged,
    this.prWeight,
  });

  @override
  State<VeltSetRow> createState() => _VeltSetRowState();
}

class _VeltSetRowState extends State<VeltSetRow>
    with SingleTickerProviderStateMixin {
  late AnimationController _ac;

  @override
  void initState() {
    super.initState();
    _ac = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 480),
    );
    if (widget.data.isDone) _ac.value = 1.0;
  }

  @override
  void dispose() {
    _ac.dispose();
    super.dispose();
  }

  void _toggle() {
    final newDone = !widget.data.isDone;
    if (newDone) {
      HapticFeedback.mediumImpact();
      _ac.forward(from: 0);
    } else {
      HapticFeedback.selectionClick();
      _ac.reverse();
    }
    widget.onComplete(newDone);
  }

  Future<void> _editWeight() async {
    HapticFeedback.selectionClick();
    final v = await _numberSheet(
      context: context,
      title: 'Weight',
      initial: widget.data.weight,
      decimals: 1,
    );
    if (v != null) widget.onWeightChanged?.call(v);
  }

  Future<void> _editReps() async {
    HapticFeedback.selectionClick();
    final v = await _numberSheet(
      context: context,
      title: 'Reps',
      initial: widget.data.reps.toDouble(),
      decimals: 0,
    );
    if (v != null) widget.onRepsChanged?.call(v.round());
  }

  @override
  Widget build(BuildContext context) {
    final c = VeltColors.of(context);
    final d = widget.data;
    final done = d.isDone;
    final isWarmup = d.type == SetType.warmup;
    final pr = widget.prWeight;
    final isPR = done && pr != null && pr > 0 && d.weight >= pr;

    // Active row background tint
    final activeTint = widget.isActive && !done
        ? c.gold.withValues(alpha: 0.10)
        : Colors.transparent;

    return Container(
      color: activeTint,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      child: Row(
        children: [
          // ── Numbered / warmup badge ──────────────────────
          _BadgeCell(
            isWarmup: isWarmup,
            number: widget.workingSetNumber,
            done: done,
            type: d.type,
          ),
          const SizedBox(width: 10),

          // ── PREV ─────────────────────────────────────────
          Expanded(
            child: Text(
              d.prev == null
                  ? '—'
                  : '${_fmtNum(d.prev!.weight)} × ${d.prev!.reps}',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: c.inkMute,
                letterSpacing: 0.4,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),

          // ── KG ──────────────────────────────────────────
          SizedBox(
            width: 76,
            child: InkWell(
              onTap: _editWeight,
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 4),
                alignment: Alignment.center,
                child: Text(
                  d.weight > 0 ? _fmtNum(d.weight) : '—',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.6,
                    height: 1,
                    color: d.weight > 0 ? c.ink : c.inkMute,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
          ),

          // ── REPS (+ RPE inline) ─────────────────────────
          SizedBox(
            width: 76,
            child: InkWell(
              onTap: _editReps,
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 4),
                alignment: Alignment.center,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      d.reps > 0 ? '${d.reps}' : '—',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.6,
                        height: 1,
                        color: d.reps > 0 ? c.ink : c.inkMute,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    if (d.rpe != null) ...[
                      const SizedBox(width: 4),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 2),
                        child: Text(
                          '@${_fmtRpe(d.rpe!)}',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: c.inkDim,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(width: 6),

          // ── Done square ─────────────────────────────────
          _CheckSquare(
            done: done,
            isPR: isPR,
            onTap: _toggle,
            anim: _ac,
          ),
        ],
      ),
    );
  }

  static String _fmtNum(double v) {
    if (v == v.roundToDouble()) return v.toInt().toString();
    return v.toStringAsFixed(1);
  }

  static String _fmtRpe(double v) {
    if (v == v.roundToDouble()) return v.toInt().toString();
    return v.toStringAsFixed(1);
  }
}

// ── Number input bottom sheet ─────────────────────────────────
Future<double?> _numberSheet({
  required BuildContext context,
  required String title,
  required double initial,
  required int decimals,
}) {
  final ctrl = TextEditingController(
    text: initial > 0
        ? (decimals == 0 ? initial.toInt().toString() : initial.toString())
        : '',
  );
  return showModalBottomSheet<double>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      final c = VeltColors.of(ctx);
      return Padding(
        padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: Container(
          decoration: BoxDecoration(
            color: c.paperHi,
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(24)),
            border: Border.all(color: c.line),
          ),
          padding: EdgeInsets.fromLTRB(20, 12, 20,
              20 + MediaQuery.of(ctx).padding.bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: c.line,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                title.toUpperCase(),
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2.0,
                  color: c.inkDim,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: ctrl,
                autofocus: true,
                keyboardType: TextInputType.numberWithOptions(
                    decimal: decimals > 0),
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 44,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -1.8,
                  color: c.ink,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: '0',
                  hintStyle: TextStyle(
                    color: c.inkMute,
                    fontFamily: 'Inter',
                    fontSize: 44,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -1.8,
                  ),
                ),
                onSubmitted: (s) {
                  final v = double.tryParse(s.replaceAll(',', '.'));
                  Navigator.of(ctx).pop(v);
                },
              ),
              const SizedBox(height: 12),
              Material(
                color: c.gold,
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () {
                    final v = double.tryParse(
                        ctrl.text.replaceAll(',', '.'));
                    Navigator.of(ctx).pop(v);
                  },
                  child: Container(
                    height: 52,
                    alignment: Alignment.center,
                    child: Text(
                      'Save',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                        color: c.goldInk,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

// ── Badge cell ─────────────────────────────────────────────────
class _BadgeCell extends StatelessWidget {
  final bool isWarmup;
  final int number;
  final bool done;
  final SetType type;
  const _BadgeCell({
    required this.isWarmup,
    required this.number,
    required this.done,
    required this.type,
  });
  @override
  Widget build(BuildContext context) {
    final c = VeltColors.of(context);
    // Warmup: dashed outlined no number
    if (isWarmup) {
      return _DashedSquare(color: c.inkMute);
    }
    final filled = done;
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: filled ? c.gold : Colors.transparent,
        border:
            filled ? null : Border.all(color: c.lineHi, width: 1.4),
        borderRadius: BorderRadius.circular(8),
      ),
      alignment: Alignment.center,
      child: Text(
        '$number',
        style: TextStyle(
          fontFamily: 'Inter',
          fontSize: 13,
          fontWeight: FontWeight.w900,
          letterSpacing: -0.2,
          color: filled ? c.goldInk : c.inkDim,
        ),
      ),
    );
  }
}

class _DashedSquare extends StatelessWidget {
  final Color color;
  const _DashedSquare({required this.color});
  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(28, 28),
      painter: _DashedPainter(color: color),
    );
  }
}

class _DashedPainter extends CustomPainter {
  final Color color;
  _DashedPainter({required this.color});
  @override
  void paint(Canvas canvas, Size s) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.4
      ..style = PaintingStyle.stroke;
    final r = RRect.fromRectAndRadius(
        Rect.fromLTWH(0.7, 0.7, s.width - 1.4, s.height - 1.4),
        const Radius.circular(8));
    final path = Path()..addRRect(r);
    const dash = 3.0;
    const gap = 2.2;
    final metrics = path.computeMetrics();
    for (final m in metrics) {
      double d = 0;
      while (d < m.length) {
        final extract = m.extractPath(d, (d + dash).clamp(0, m.length));
        canvas.drawPath(extract, paint);
        d += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedPainter old) => old.color != color;
}

// ── Done check square ─────────────────────────────────────────
class _CheckSquare extends StatelessWidget {
  final bool done;
  final bool isPR;
  final VoidCallback onTap;
  final Animation<double> anim;
  const _CheckSquare({
    required this.done,
    required this.isPR,
    required this.onTap,
    required this.anim,
  });

  @override
  Widget build(BuildContext context) {
    final c = VeltColors.of(context);
    return Material(
      color: done ? c.gold : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            border: Border.all(
                color: done ? c.gold : c.lineHi, width: done ? 1 : 1.4),
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.0, end: 1.0).animate(
                CurvedAnimation(parent: anim, curve: Curves.elasticOut)),
            child: done
                ? Icon(Icons.check_rounded,
                    size: 22, color: c.goldInk)
                : const SizedBox.shrink(),
          ),
        ),
      ),
    );
  }
}
