// VELT â€” Plate Calculator
// Shows what plates to load on each side of an Olympic barbell to hit
// a target weight. Supports kg and lb plate sets. Triggered from a long
// press on the weight cell in SetRow, or from a quick-action chip.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_colors.dart';
import '../theme/velt_tokens.dart';
import '../theme/app_typography.dart';
import '../services/prefs_service.dart';

/// Standard plate weights in kilograms (per plate, not per side).
const _kgPlates = <double>[25, 20, 15, 10, 5, 2.5, 1.25];

/// Standard plate weights in pounds.
const _lbPlates = <double>[45, 35, 25, 10, 5, 2.5];

const double _kgBar = 20.0;
const double _lbBar = 45.0;

/// Decompose [targetWeight] (TOTAL on the bar) into one side's plate list.
/// Greedy descending â€” matches what every commercial gym actually loads.
List<double> computePlatesPerSide({
  required double targetWeight,
  required bool useLb,
  double? barWeight,
}) {
  final bar = barWeight ?? (useLb ? _lbBar : _kgBar);
  final remainingTotal = targetWeight - bar;
  if (remainingTotal <= 0) return const [];

  final perSide = remainingTotal / 2;
  final available = useLb ? _lbPlates : _kgPlates;

  final result = <double>[];
  var left = perSide;
  for (final p in available) {
    while (left + 0.001 >= p) {
      result.add(p);
      left -= p;
    }
  }
  return result;
}

/// Show a modal bottom sheet that decomposes [targetWeight] into plates.
Future<void> showPlateCalculator(
  BuildContext context, {
  required double targetWeight,
}) {
  HapticFeedback.selectionClick();
  return Navigator.of(context).push(MaterialPageRoute(
    fullscreenDialog: true,
    builder: (_) => Scaffold(
      body: _PlateCalcFullScreen(initialWeight: targetWeight),
    ),
  ));
}

// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
// Claude Design "17 Â· Plate calc" full screen
// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _PlateCalcFullScreen extends StatefulWidget {
  final double initialWeight;
  const _PlateCalcFullScreen({required this.initialWeight});
  @override
  State<_PlateCalcFullScreen> createState() => _PlateCalcFullScreenState();
}

class _PlateCalcFullScreenState extends State<_PlateCalcFullScreen> {
  late double _weight;

  @override
  void initState() {
    super.initState();
    _weight = widget.initialWeight > 0 ? widget.initialWeight : 60;
  }

  void _adjust(double delta) {
    HapticFeedback.selectionClick();
    setState(() => _weight = (_weight + delta).clamp(0.0, 500.0));
  }

  // Olympic plate colors per IWF standard
  Color _plateColor(double kg) {
    if (kg == 25) return const Color(0xFFD32F2F);
    if (kg == 20) return const Color(0xFF1E40AF);
    if (kg == 15) return const Color(0xFFF59E0B);
    if (kg == 10) return const Color(0xFF1F2937);
    if (kg == 5) return const Color(0xFFFFFFFF);
    if (kg == 2.5) return const Color(0xFF1F2937);
    return const Color(0xFF9CA3AF);
  }

  double _plateH(double kg) {
    if (kg == 25) return 132;
    if (kg == 20) return 124;
    if (kg == 15) return 116;
    if (kg == 10) return 108;
    if (kg == 5) return 80;
    if (kg == 2.5) return 64;
    return 52;
  }

  @override
  Widget build(BuildContext context) {
    final vc = VeltColors.of(context);
    final useLb = PrefsService.unit != 'kg';
    final bar = useLb ? _lbBar : _kgBar;
    final plates = computePlatesPerSide(
      targetWeight: _weight,
      useLb: useLb,
    );
    final unit = useLb ? 'lb' : 'kg';
    final loadable = bar + plates.fold<double>(0, (a, p) => a + p) * 2;
    final mismatch = (loadable - _weight).abs() > 0.01;
    final perSide = (_weight - bar) / 2;
    final inventory = useLb ? _lbPlates : _kgPlates;

    return Container(
      color: vc.bg,
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top nav: back X + gold PRO pill + spacer
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Semantics(
                      label: 'Close plate calculator',
                      button: true,
                      child: _IconCircle(
                        icon: Icons.arrow_back,
                        onTap: () => Navigator.of(context).maybePop(),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: vc.gold,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'PRO',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.6,
                          color: vc.goldInk,
                        ),
                      ),
                    ),
                    const SizedBox(width: 40),
                  ],
                ),
              ),

              // Title + hero number
              Padding(
                padding: const EdgeInsets.fromLTRB(28, 20, 28, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PLATE MATH Â· ${bar.toStringAsFixed(0)}$unit BAR',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 2.4,
                        color: vc.gold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          _weight.toStringAsFixed(useLb || _weight % 1 == 0 ? 0 : 1),
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 88,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -4.0,
                            height: 0.9,
                            color: vc.ink,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text(
                            '$unit total',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 22,
                              fontWeight: FontWeight.w600,
                              color: vc.inkDim,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${perSide.toStringAsFixed(perSide % 1 == 0 ? 0 : 1)} $unit/SIDE Â· 1RM EST ${(_weight * 1.18).round()}',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.4,
                        color: vc.inkDim,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),

              // Bar visualization card with actual colored plates
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
                  decoration: BoxDecoration(
                    color: vc.paper,
                    border: Border.all(color: vc.line),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      // Bar with mirrored plates
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Left sleeve (plates reversed)
                          ...plates.reversed.map((p) => _PlateView(
                                kg: p,
                                color: _plateColor(p),
                                height: _plateH(p),
                                lineColor: vc.line,
                              )),
                          // Collar left
                          Container(
                              width: 4, height: 20, color: vc.inkDim),
                          // Bar
                          Expanded(
                            child: Container(
                              height: 10,
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Color(0xFF888888),
                                    Color(0xFF444444),
                                    Color(0xFF222222),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          // Collar right
                          Container(
                              width: 4, height: 20, color: vc.inkDim),
                          // Right sleeve
                          ...plates.map((p) => _PlateView(
                                kg: p,
                                color: _plateColor(p),
                                height: _plateH(p),
                                lineColor: vc.line,
                              )),
                        ],
                      ),
                      // Side breakdown chips
                      if (plates.isNotEmpty) ...[
                        const SizedBox(height: 28),
                        Container(
                          padding: const EdgeInsets.only(top: 16),
                          decoration: BoxDecoration(
                            border: Border(
                                top: BorderSide(color: vc.line)),
                          ),
                          child: Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 6,
                            runSpacing: 6,
                            children: plates.map((p) {
                              return Container(
                                padding: const EdgeInsets.fromLTRB(8, 5, 12, 5),
                                decoration: BoxDecoration(
                                  color: vc.bg,
                                  border: Border.all(color: vc.line),
                                  borderRadius:
                                      BorderRadius.circular(8),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 10,
                                      height: 14,
                                      decoration: BoxDecoration(
                                        color: _plateColor(p),
                                        border: Border.all(color: vc.line),
                                        borderRadius:
                                            BorderRadius.circular(2),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      p.toStringAsFixed(p % 1 == 0 ? 0 : 1),
                                      style: TextStyle(
                                        fontFamily: 'Inter',
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 0.4,
                                        color: vc.ink,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures()
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              if (mismatch)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                  child: Text(
                    'Cannot match exactly. Closest: ${loadable.toStringAsFixed(1)} $unit',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: vc.inkDim,
                    ),
                  ),
                ),

              // 6 increment buttons
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                child: Row(
                  children: [
                    _IncBtn(label: 'âˆ’2.5', onTap: () => _adjust(useLb ? -2.5 : -2.5)),
                    const SizedBox(width: 6),
                    _IncBtn(label: 'âˆ’5', onTap: () => _adjust(useLb ? -5 : -5)),
                    const SizedBox(width: 6),
                    _IncBtn(label: 'âˆ’10', onTap: () => _adjust(useLb ? -10 : -10)),
                    const SizedBox(width: 6),
                    _IncBtn(label: '+10', onTap: () => _adjust(useLb ? 10 : 10)),
                    const SizedBox(width: 6),
                    _IncBtn(label: '+5', onTap: () => _adjust(useLb ? 5 : 5)),
                    const SizedBox(width: 6),
                    _IncBtn(label: '+2.5', onTap: () => _adjust(useLb ? 2.5 : 2.5)),
                  ],
                ),
              ),

              // Plate inventory chips
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'YOUR GYM Â· PLATE INVENTORY',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.8,
                        color: vc.inkDim,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: inventory.map((p) {
                        return Container(
                          padding: const EdgeInsets.fromLTRB(8, 6, 12, 6),
                          decoration: BoxDecoration(
                            color: vc.paper,
                            border: Border.all(color: vc.line),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 8,
                                height: 12,
                                decoration: BoxDecoration(
                                  color: _plateColor(p),
                                  border: Border.all(color: vc.line),
                                  borderRadius: BorderRadius.circular(1),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '${p.toStringAsFixed(p % 1 == 0 ? 0 : 1)}$unit',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.4,
                                  color: vc.ink,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures()
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlateView extends StatelessWidget {
  final double kg, height;
  final Color color, lineColor;
  const _PlateView({
    required this.kg,
    required this.color,
    required this.height,
    required this.lineColor,
  });
  @override
  Widget build(BuildContext context) {
    final isLight = color == const Color(0xFFFFFFFF) ||
        color == const Color(0xFFF59E0B);
    return Container(
      width: 12,
      height: height,
      margin: const EdgeInsets.symmetric(horizontal: 0.5),
      decoration: BoxDecoration(
        color: color,
        border: Border.all(color: lineColor),
        borderRadius: BorderRadius.circular(2),
      ),
      alignment: Alignment.center,
      child: RotatedBox(
        quarterTurns: 1,
        child: Text(
          kg.toStringAsFixed(kg % 1 == 0 ? 0 : 1),
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 7,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.4,
            color: isLight ? const Color(0xFF0A0A0A) : Colors.white,
          ),
        ),
      ),
    );
  }
}

class _IconCircle extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _IconCircle({required this.icon, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final c = VeltColors.of(context);
    return Material(
      color: c.paper,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Container(
          width: 40,
          height: 40,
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

class _IncBtn extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _IncBtn({required this.label, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final c = VeltColors.of(context);
    return Expanded(
      child: Material(
        color: c.paper,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            height: 44,
            decoration: BoxDecoration(
              border: Border.all(color: c.line),
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: Text(
              label,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 12,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.6,
                color: c.ink,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PlateCalculatorSheet extends StatefulWidget {
  const _PlateCalculatorSheet({required this.initialWeight});
  final double initialWeight;

  @override
  State<_PlateCalculatorSheet> createState() => _PlateCalculatorSheetState();
}

class _PlateCalculatorSheetState extends State<_PlateCalculatorSheet> {
  late double _weight;

  @override
  void initState() {
    super.initState();
    _weight = widget.initialWeight > 0 ? widget.initialWeight : 60;
  }

  void _adjust(double delta) {
    HapticFeedback.selectionClick();
    setState(() => _weight = (_weight + delta).clamp(0.0, 500.0));
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColors>()!;
    final useLb = PrefsService.unit != 'kg';
    final bar = useLb ? _lbBar : _kgBar;
    final plates = computePlatesPerSide(
      targetWeight: _weight,
      useLb: useLb,
    );
    final unit = useLb ? 'lb' : 'kg';
    final loadable = bar + plates.fold<double>(0, (a, p) => a + p) * 2;
    final mismatch = (loadable - _weight).abs() > 0.01;

    final vc = VeltColors.of(context);
    return Container(
      decoration: BoxDecoration(
        color: vc.paperHi,
        borderRadius:
            const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border.all(color: vc.line),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 12, 22, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: vc.line,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 18),
              // Eyebrow row: PLATE CALC Â· PRO
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'PLATE CALC',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 2.4,
                      color: vc.inkDim,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: vc.gold,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'PRO',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 8.5,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.4,
                        color: vc.goldInk,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              // Display headline
              Text(
                'Plate math.',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -1.2,
                  height: 1.0,
                  color: vc.ink,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Per side Â· ${bar.toStringAsFixed(0)} $unit bar',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: vc.inkDim,
                ),
              ),
              const SizedBox(height: 22),

              // Big weight number + steppers
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  _StepBtn(
                      label: 'âˆ’${useLb ? '5' : '2.5'}',
                      onTap: () => _adjust(useLb ? -5 : -2.5),
                      c: c),
                  const SizedBox(width: 18),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        _weight.toStringAsFixed(useLb || _weight % 1 == 0 ? 0 : 1),
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 56,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -2.4,
                          height: 0.9,
                          color: vc.ink,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(width: 4),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Text(
                          unit,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: vc.inkDim,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 18),
                  _StepBtn(
                      label: '+${useLb ? '5' : '2.5'}',
                      onTap: () => _adjust(useLb ? 5 : 2.5),
                      c: c),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _StepBtn(
                      label: 'âˆ’${useLb ? '10' : '5'}',
                      onTap: () => _adjust(useLb ? -10 : -5),
                      c: c, small: true),
                  const SizedBox(width: 8),
                  _StepBtn(
                      label: '+${useLb ? '10' : '5'}',
                      onTap: () => _adjust(useLb ? 10 : 5),
                      c: c, small: true),
                ],
              ),

              const SizedBox(height: 22),
              _BarVisualization(plates: plates, useLb: useLb, c: c),
              const SizedBox(height: 16),

              if (plates.isEmpty)
                Text('Just the bar',
                    style: AppTypography.bodyM(c.textTertiary)
                        .copyWith(fontSize: 13))
              else
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  alignment: WrapAlignment.center,
                  children: [
                    for (final p in plates)
                      _PlateChip(
                        weight: p,
                        unit: unit,
                        color: _colorForPlate(p, useLb),
                      ),
                  ],
                ),
              const SizedBox(height: 14),
              if (mismatch)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: c.warningAmber.withValues(alpha: .12),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                        color: c.warningAmber.withValues(alpha: .4)),
                  ),
                  child: Text(
                    'Closest: ${loadable.toStringAsFixed(loadable % 1 == 0 ? 0 : 1)} $unit',
                    style: AppTypography.bodyS(c.warningAmber)
                        .copyWith(fontWeight: FontWeight.w800, fontSize: 12),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BarVisualization extends StatelessWidget {
  const _BarVisualization({
    required this.plates,
    required this.useLb,
    required this.c,
  });
  final List<double> plates;
  final bool useLb;
  final AppColors c;

  @override
  Widget build(BuildContext context) {
    // Stagger each plate's slide-in (closest to collar fires first).
    final n = plates.length;
    return SizedBox(
      height: 80,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Left collar
          _Collar(c: c),
          // Left plates (largest closest to collar â€” gym standard)
          for (int i = 0; i < n; i++)
            _Plate(
              key: ValueKey('left_${plates[i]}_$i'),
              weight: plates[i],
              useLb: useLb,
              delayMs: i * 40,
            ),
          // Bar
          Container(
            width: 80,
            height: 8,
            decoration: BoxDecoration(
              color: c.textTertiary,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // Right plates (mirrored)
          for (int i = 0; i < n; i++)
            _Plate(
              key: ValueKey('right_${plates.reversed.toList()[i]}_$i'),
              weight: plates.reversed.toList()[i],
              useLb: useLb,
              delayMs: (n - 1 - i) * 40,
            ),
          _Collar(c: c),
        ],
      ),
    );
  }
}

class _Collar extends StatelessWidget {
  const _Collar({required this.c});
  final AppColors c;
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 8,
      height: 18,
      margin: const EdgeInsets.symmetric(horizontal: 2),
      decoration: BoxDecoration(
        color: c.textSecondary,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}

class _Plate extends StatefulWidget {
  const _Plate({
    super.key,
    required this.weight,
    required this.useLb,
    required this.delayMs,
  });
  final double weight;
  final bool useLb;
  final int delayMs;

  @override
  State<_Plate> createState() => _PlateState();
}

class _PlateState extends State<_Plate>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
    _anim = CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic);
    Future.delayed(Duration(milliseconds: widget.delayMs), () {
      if (mounted) _ctrl.forward();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = _colorForPlate(widget.weight, widget.useLb);
    final maxRef = widget.useLb ? 45.0 : 25.0;
    final h = 30 + (widget.weight / maxRef) * 40;
    final w = 8 + (widget.weight / maxRef) * 6;
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) {
        final t = _anim.value;
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, (1 - t) * 6),
            child: Container(
              width: w,
              height: h,
              margin: const EdgeInsets.symmetric(horizontal: 1),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(2),
                border: Border.all(color: Colors.black.withValues(alpha: .25)),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _PlateChip extends StatelessWidget {
  const _PlateChip({
    required this.weight,
    required this.unit,
    required this.color,
  });
  final double weight;
  final String unit;
  final Color color;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .16),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color),
      ),
      child: Text(
        '${weight.toStringAsFixed(weight % 1 == 0 ? 0 : 2)} $unit',
        style: TextStyle(
          fontFamily: 'Inter',
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

Color _colorForPlate(double w, bool useLb) {
  if (useLb) {
    return switch (w) {
      45 => const Color(0xFF1E3A8A),     // blue
      35 => const Color(0xFFEAB308),     // yellow
      25 => const Color(0xFF16A34A),     // green
      10 => const Color(0xFFFFFFFF),
      5  => const Color(0xFFD97706),     // amber
      _  => const Color(0xFFEF4444),     // red (2.5)
    };
  }
  return switch (w) {
    25 => const Color(0xFFEF4444),       // red
    20 => const Color(0xFF1E3A8A),       // blue
    15 => const Color(0xFFEAB308),       // yellow
    10 => const Color(0xFF16A34A),       // green
    5  => const Color(0xFFFFFFFF),       // white
    2.5 => const Color(0xFFD97706),      // amber
    _  => const Color(0xFFA855F7),       // purple (1.25)
  };
}

class _StepBtn extends StatelessWidget {
  const _StepBtn({
    required this.label,
    required this.onTap,
    required this.c,
    this.small = false,
  });
  final String label;
  final VoidCallback onTap;
  final AppColors c;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final vc = VeltColors.of(context);
    return Material(
      color: vc.paper,
      borderRadius: BorderRadius.circular(small ? 999 : 14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(small ? 999 : 14),
        child: Container(
          width: small ? 64 : 56,
          height: small ? 32 : 56,
          decoration: BoxDecoration(
            border: Border.all(color: vc.line),
            borderRadius: BorderRadius.circular(small ? 999 : 14),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontFamily: 'Inter',
              color: vc.ink,
              fontSize: small ? 11 : 14,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.4,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ),
    );
  }
}
