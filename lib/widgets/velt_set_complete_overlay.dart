// Claude Design "15 · Set complete" overlay — shown briefly when user
// marks a set done. 120×120 gold check + eyebrow + weight×reps + rest countdown.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/scheduler.dart' show Ticker;
import '../theme/velt_tokens.dart';

class VeltSetCompleteOverlay extends StatefulWidget {
  final String exerciseName;
  final int setNumber; // working set number (1-based)
  final double weight;
  final int reps;
  final int restSeconds;
  final VoidCallback onDismiss;
  const VeltSetCompleteOverlay({
    super.key,
    required this.exerciseName,
    required this.setNumber,
    required this.weight,
    required this.reps,
    required this.restSeconds,
    required this.onDismiss,
  });

  @override
  State<VeltSetCompleteOverlay> createState() => _VeltSetCompleteOverlayState();
}

class _VeltSetCompleteOverlayState extends State<VeltSetCompleteOverlay>
    with TickerProviderStateMixin {
  late final AnimationController _scale;
  late final AnimationController _fade;
  late final Ticker _ticker;
  late DateTime _startTime;
  int _displaySecs = 0;

  @override
  void initState() {
    super.initState();
    _startTime = DateTime.now();
    _displaySecs = widget.restSeconds;
    _scale = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 560));
    _fade = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 280));
    _scale.forward();
    _fade.forward();
    _ticker = createTicker(_tick)..start();
    HapticFeedback.mediumImpact();
  }

  void _tick(Duration _) {
    final elapsed = DateTime.now().difference(_startTime).inMilliseconds / 1000.0;
    final remaining =
        (widget.restSeconds - elapsed).clamp(0.0, widget.restSeconds.toDouble());
    final disp = remaining.ceil().toInt();
    if (disp != _displaySecs && mounted) {
      setState(() => _displaySecs = disp);
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _scale.dispose();
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = VeltColors.of(context);
    final progress = widget.restSeconds <= 0
        ? 0.0
        : (_displaySecs / widget.restSeconds).clamp(0.0, 1.0);
    final mins = (_displaySecs ~/ 60).toString().padLeft(2, '0');
    final secs = (_displaySecs % 60).toString().padLeft(2, '0');

    return FadeTransition(
      opacity: _fade,
      child: GestureDetector(
        onTap: widget.onDismiss,
        behavior: HitTestBehavior.opaque,
        child: Container(
          color: c.bg.withValues(alpha: 0.85),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(40, 16, 40, 40),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // 120×120 gold rounded square with check
                  ScaleTransition(
                    scale: Tween<double>(begin: 0.6, end: 1.0).animate(
                        CurvedAnimation(
                            parent: _scale, curve: Curves.elasticOut)),
                    child: Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        color: c.gold,
                        borderRadius: BorderRadius.circular(32),
                        boxShadow: [
                          BoxShadow(
                            color: c.gold.withValues(alpha: 0.6),
                            blurRadius: 56,
                            offset: const Offset(0, 24),
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        Icons.check_rounded,
                        size: 56,
                        color: c.goldInk,
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  Text(
                    'SET ${widget.setNumber} · COMPLETE',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 3.0,
                      color: c.gold,
                    ),
                  ),
                  const SizedBox(height: 14),
                  // 64px tabular weight × reps
                  Text(
                    '${_fmt(widget.weight)} × ${widget.reps}',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 64,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -2.8,
                      height: 0.9,
                      color: c.ink,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.exerciseName,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: c.inkDim,
                    ),
                  ),

                  const SizedBox(height: 48),

                  // Rest countdown
                  SizedBox(
                    width: 280,
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'REST',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.8,
                                color: c.inkDim,
                              ),
                            ),
                            Text(
                              '${(widget.restSeconds ~/ 60).toString().padLeft(2, '0')}:${(widget.restSeconds % 60).toString().padLeft(2, '0')}',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.8,
                                color: c.inkDim,
                                fontFeatures: const [FontFeature.tabularFigures()],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: SizedBox(
                            height: 6,
                            child: LinearProgressIndicator(
                              value: progress,
                              backgroundColor: c.line,
                              valueColor: AlwaysStoppedAnimation<Color>(c.gold),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          '$mins:$secs',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 56,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -2.4,
                            color: c.ink,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static String _fmt(double v) {
    if (v == v.roundToDouble()) return v.toInt().toString();
    return v.toStringAsFixed(1);
  }
}
