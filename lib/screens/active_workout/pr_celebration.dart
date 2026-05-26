// PR Celebration Overlay — extracted from active_workout_screen.dart so
// the surrounding 5000-line file stays navigable. Uses part of so all
// underscore-private members remain library-private without re-export.

part of '../active_workout_screen.dart';
class _PRCelebrationOverlay extends StatefulWidget {
  const _PRCelebrationOverlay({
    required this.exerciseName,
    required this.weight,
    required this.reps,
    required this.onDismiss,
    required this.c,
  });
  final String exerciseName;
  final double weight;
  final int reps;
  final VoidCallback onDismiss;
  final AppColors c;

  @override
  State<_PRCelebrationOverlay> createState() => _PRCelebrationOverlayState();
}

class _PRCelebrationOverlayState extends State<_PRCelebrationOverlay>
    with TickerProviderStateMixin {
  late AnimationController _fadeCtrl;
  late AnimationController _scaleCtrl;
  late AnimationController _glowCtrl;
  late Animation<double> _fade;
  late Animation<double> _scale;
  late Animation<double> _glow;

  late ConfettiController _confettiCtrl;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 300));
    _scaleCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 550));
    _glowCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1600))
      ..repeat(reverse: true);

    _fade = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
    _scale = Tween(begin: 0.82, end: 1.0)
        .animate(CurvedAnimation(parent: _scaleCtrl, curve: Curves.elasticOut));
    _glow = CurvedAnimation(parent: _glowCtrl, curve: Curves.easeInOut);

    _confettiCtrl = ConfettiController(duration: const Duration(seconds: 3));

    _fadeCtrl.forward();
    _scaleCtrl.forward();
    // Slight delay so confetti fires after the overlay scales in
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) _confettiCtrl.play();
    });
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    _scaleCtrl.dispose();
    _glowCtrl.dispose();
    _confettiCtrl.dispose();
    super.dispose();
  }

  static const _gold = Color(0xFFD97706);

  static Path _starPath(Size size) {
    final path = Path();
    final cx = size.width / 2;
    final cy = size.height / 2;
    final outerR = size.width / 2;
    final innerR = outerR * 0.4;
    const points = 5;
    for (var i = 0; i < points * 2; i++) {
      final r = i.isEven ? outerR : innerR;
      final angle = (i * math.pi / points) - math.pi / 2;
      final x = cx + r * math.cos(angle);
      final y = cy + r * math.sin(angle);
      i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
    }
    return path..close();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.c;
    return _buildClaudeDesignPR(context);
  }

  // Claude Design PRMomentScreen JSX â€” full screen replacement
  Widget _buildClaudeDesignPR(BuildContext context) {
    const dockInk = Color(0xFFF2EAD9);
    const dockInkDim = Color(0xFFA39A88);
    const dockBg = Color(0xFF0A0908);
    // Real PR stats (allTimePRs reflects pre-finish state, so prev = old PR)
    final prevPR = WorkoutHistoryStore.allTimePRs[widget.exerciseName];
    final prevW = prevPR?.weight ?? 0;
    final delta = widget.weight - prevW;
    final est1RM = AppConstants.epley1RM(widget.weight, widget.reps);
    final streak = WorkoutHistoryStore.currentStreak;
    final unit = WeightUnit.suffix.toUpperCase();
    String fmtNum(double v) =>
        v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(1);
    final deltaStr = prevW > 0 && delta > 0
        ? '+${fmtNum(delta)}$unit'
        : 'FIRST LIFT';
    final subEyebrow =
        '$deltaStr Â· ${fmtNum(est1RM)}$unit 1RM EST Â· â†‘ NEW HIGH';
    final prevStat = prevPR != null
        ? WeightUnit.format(prevW)
        : 'â€”';
    final prevSub = prevPR != null ? prevPR.dateLabel : 'first lift';
    final streakStr = streak > 0 ? '${streak}d' : '0d';
    final streakSub = streak > 0 ? 'on track' : 'start now';
    return FadeTransition(
      opacity: _fade,
      child: GestureDetector(
        onTap: widget.onDismiss,
        behavior: HitTestBehavior.opaque,
        child: Container(
          color: dockBg,
          child: Stack(
            children: [
              // Radial gold backdrop (600Ã—600 at 50%/35%)
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: const Alignment(0.0, -0.3),
                      radius: 0.75,
                      colors: [
                        _gold.withValues(alpha: 0.4),
                        Colors.transparent,
                      ],
                      stops: const [0.0, 0.65],
                    ),
                  ),
                ),
              ),
              // 6 concentric rings — isolated in their own RepaintBoundary
              // so the 1.6s glow + confetti tick don't force a re-rasterize.
              Positioned.fill(
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: _PRRingsPainter(gold: _gold),
                  ),
                ),
              ),

              // Top row: NEW PERSONAL RECORD pill + close X
              Positioned(
                top: 60,
                left: 28,
                right: 20,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        border: Border.all(color: _gold),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'NEW PERSONAL RECORD',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 2.0,
                          color: _gold,
                        ),
                      ),
                    ),
                    Semantics(
                      label: 'Close PR celebration',
                      button: true,
                      child: GestureDetector(
                        onTap: widget.onDismiss,
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withValues(alpha: 0.06),
                          ),
                          alignment: Alignment.center,
                          child: const Icon(Icons.close_rounded,
                              size: 14, color: dockInk),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Hero: exercise name + 160px number + kg Ã— reps + sub
              Positioned(
                top: 180,
                left: 28,
                right: 28,
                child: ScaleTransition(
                  scale: _scale,
                  child: Column(
                    children: [
                      Text(
                        widget.exerciseName.toUpperCase(),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 4.0,
                          color: _gold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        WeightUnit.format(widget.weight)
                            .replaceAll(' kg', '')
                            .replaceAll(' lb', '')
                            .replaceAll(' lbs', ''),
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 144,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -7.0,
                          height: 0.9,
                          color: dockInk,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${WeightUnit.suffix} Ã— ${widget.reps} reps',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.5,
                          color: _gold,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        subEyebrow,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 2.0,
                          color: dockInkDim,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // 3-up bottom stats
              Positioned(
                left: 28,
                right: 28,
                bottom: 140,
                child: Container(
                  padding: const EdgeInsets.only(top: 18),
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(
                          color: _gold.withValues(alpha: 0.3), width: 1),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _PRBottomStat(
                          label: 'PREVIOUS', value: prevStat, sub: prevSub),
                      _PRBottomStat(
                          label: 'STREAK', value: streakStr, sub: streakSub),
                      _PRBottomStat(
                          label: '1RM EST',
                          value: '${fmtNum(est1RM)}$unit',
                          sub: 'Epley'),
                    ],
                  ),
                ),
              ),

              // Bottom 2 buttons
              Positioned(
                left: 20,
                right: 20,
                bottom: 24,
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: widget.onDismiss,
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            border: Border.all(
                                color: Colors.white.withValues(alpha: 0.15)),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          alignment: Alignment.center,
                          child: const Text(
                            'Continue lift',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: dockInk,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          HapticFeedback.lightImpact();
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            color: _gold,
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                color: _gold.withValues(alpha: 0.5),
                                blurRadius: 28,
                                offset: const Offset(0, 12),
                              ),
                            ],
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'Share PR',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF0A0A0A),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Confetti — own RepaintBoundary so particles don't
              // invalidate the rings/hero layer.
              Align(
                alignment: Alignment.topCenter,
                child: RepaintBoundary(
                  child: ConfettiWidget(
                  confettiController: _confettiCtrl,
                  blastDirectionality: BlastDirectionality.explosive,
                  blastDirection: math.pi / 2,
                  emissionFrequency: 0.04,
                  numberOfParticles: 12,
                  gravity: 0.22,
                  maxBlastForce: 16,
                  minBlastForce: 7,
                  colors: const [
                    Color(0xFFD97706),
                    Color(0xFFFBBF24),
                    Color(0xFFF59E0B),
                    Color(0xFFFCD34D),
                  ],
                  createParticlePath: _starPath,
                ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

}

class _PRBottomStat extends StatelessWidget {
  final String label, value, sub;
  const _PRBottomStat({required this.label, required this.value, required this.sub});
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 9,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.8,
            color: Color(0xFFA39A88),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 18,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.4,
            color: Color(0xFFF2EAD9),
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: 2),
        Text(
          sub,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 9,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
            color: Color(0xFFD97706),
          ),
        ),
      ],
    );
  }
}

class _PRRingsPainter extends CustomPainter {
  final Color gold;
  _PRRingsPainter({required this.gold});
  @override
  void paint(Canvas canvas, Size s) {
    final cx = s.width / 2;
    final cy = s.height * 0.38; // matches hero center
    for (int i = 1; i <= 6; i++) {
      final paint = Paint()
        ..color = gold.withValues(alpha: (0.28 - i * 0.035).clamp(0.0, 1.0))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.6;
      canvas.drawCircle(Offset(cx, cy), 60.0 + i * 60.0, paint);
    }
  }
  @override
  bool shouldRepaint(_PRRingsPainter old) => old.gold != gold;
}

