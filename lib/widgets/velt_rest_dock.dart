// Claude Design "04 · Active workout" bottom rest dock — always-dark
// floating pill with progress ring, big tabular timer, ±15 / pause controls.

import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/scheduler.dart' show Ticker;
import '../theme/velt_tokens.dart';
import '../utils/app_constants.dart';

class VeltRestDock extends StatefulWidget {
  final int initialSeconds;
  final VoidCallback onSkip;
  final VoidCallback? onAdd;
  const VeltRestDock({
    super.key,
    required this.initialSeconds,
    required this.onSkip,
    this.onAdd,
  });

  @override
  State<VeltRestDock> createState() => _VeltRestDockState();
}

class _VeltRestDockState extends State<VeltRestDock>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late DateTime _startTime;
  int _addedSeconds = 0;
  bool _finished = false;
  bool _paused = false;
  int _pauseRemaining = 0;

  late Ticker _ticker;
  double _pct = 1.0;
  int _displaySecs = 0;
  int _prevDisplay = -1;
  bool _urgent = false;

  int get _total => widget.initialSeconds + _addedSeconds;

  @override
  void initState() {
    super.initState();
    _startTime = DateTime.now();
    _displaySecs = widget.initialSeconds;
    _ticker = createTicker(_tick)..start();
  }

  void _tick(Duration _) {
    if (_finished || _paused) return;
    final elapsed =
        DateTime.now().difference(_startTime).inMilliseconds / 1000.0;
    final remaining =
        (_total - elapsed).clamp(0.0, _total.toDouble());
    final disp = remaining.ceil().toInt();
    final pct = _total > 0 ? remaining / _total : 0.0;

    if (disp != _prevDisplay) {
      _prevDisplay = disp;
      if (disp > 0 && disp <= AppConstants.restTimerUrgentSecs) {
        HapticFeedback.lightImpact();
      }
      if (disp == 0 && !_finished) HapticFeedback.heavyImpact();
    }

    if (mounted) {
      setState(() {
        _pct = pct;
        _displaySecs = disp;
        _urgent = disp <= AppConstants.restTimerUrgentSecs && disp > 0;
      });
    }

    if (remaining <= 0 && !_finished) {
      _finished = true;
      _ticker.stop();
      Future.delayed(const Duration(milliseconds: 600), () {
        if (mounted) widget.onSkip();
      });
    }
  }

  void _addTime() {
    HapticFeedback.selectionClick();
    setState(() => _addedSeconds += 15);
  }

  void _subTime() {
    HapticFeedback.selectionClick();
    final elapsed =
        DateTime.now().difference(_startTime).inMilliseconds / 1000.0;
    final remaining = _total - elapsed;
    if (remaining > 15) {
      setState(() => _addedSeconds -= 15);
    }
  }

  void _togglePause() {
    HapticFeedback.selectionClick();
    if (_paused) {
      // Resume — shift start time by paused duration
      final elapsedBeforePause = (_total - _pauseRemaining).toDouble();
      _startTime = DateTime.now()
          .subtract(Duration(milliseconds: (elapsedBeforePause * 1000).round()));
      setState(() => _paused = false);
    } else {
      _pauseRemaining = _displaySecs;
      setState(() => _paused = true);
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Always-dark dock regardless of app theme
    const dockBg = Color(0xFF08080A);
    const dockLine = Color(0xFF221F26);
    const dockInk = Color(0xFFF2EAD9);
    const dockInkDim = Color(0xFFA39A88);
    final vc = VeltColors.of(context);

    final mins = (_displaySecs ~/ 60).toString().padLeft(2, '0');
    final secs = (_displaySecs % 60).toString().padLeft(2, '0');

    return Container(
      decoration: BoxDecoration(
        color: dockBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: dockLine),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.4),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
      child: Row(
        children: [
          // Eyebrow + big tabular timer
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _urgent
                      ? 'GET READY · SET'
                      : 'REST · ${(_total ~/ 60).toString().padLeft(2, '0')}:${(_total % 60).toString().padLeft(2, '0')} SET',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.8,
                    color: dockInkDim,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$mins:$secs',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 34,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -1.4,
                    height: 0.9,
                    color: dockInk,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),

          // -15 chip
          _DockChip(
            label: '-15',
            onTap: _subTime,
            bg: dockBg,
            border: dockLine,
            text: dockInk,
          ),
          const SizedBox(width: 6),

          // Pause / Play — gold center
          Material(
            color: vc.gold,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: _togglePause,
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: vc.gold.withValues(alpha: 0.4),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: Icon(
                  _paused ? Icons.play_arrow_rounded : Icons.pause_rounded,
                  color: vc.goldInk,
                  size: 22,
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),

          // +15 chip
          _DockChip(
            label: '+15',
            onTap: _addTime,
            bg: dockBg,
            border: dockLine,
            text: dockInk,
          ),
        ],
      ),
    );
  }
}

class _DockChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final Color bg, border, text;
  const _DockChip({
    required this.label,
    required this.onTap,
    required this.bg,
    required this.border,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 42,
        height: 44,
        decoration: BoxDecoration(
          color: bg,
          border: Border.all(color: border),
          borderRadius: BorderRadius.circular(10),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 12,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.2,
            color: text,
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double pct;
  final Color color;
  final Color bg;
  _RingPainter({required this.pct, required this.color, required this.bg});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 2;
    const sw = 2.6;

    final bgPaint = Paint()
      ..color = bg
      ..style = PaintingStyle.stroke
      ..strokeWidth = sw;
    canvas.drawCircle(center, radius, bgPaint);

    if (pct > 0) {
      final fg = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = sw;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        2 * math.pi * pct,
        false,
        fg,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.pct != pct || old.color != color || old.bg != bg;
}
