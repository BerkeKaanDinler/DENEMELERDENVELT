// Exercise Detail — chart widgets (line/sparkline + tooltips + section label).
// Extracted from exercise_detail_screen.dart.

part of '../exercise_detail_screen.dart';
class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColors>()!;
    return Text(
      label,
      style: AppTypography.caption(c.textTertiary).copyWith(
          fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.8),
    );
  }
}

// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
//  CHARTS
// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

class _ProgressionChart extends StatefulWidget {
  const _ProgressionChart({required this.data, required this.c});
  final List<({String label, double weight})> data;
  final AppColors c;

  @override
  State<_ProgressionChart> createState() => _ProgressionChartState();
}

class _ProgressionChartState extends State<_ProgressionChart> {
  int? _hoveredIndex;

  void _onTouch(double localX, double chartWidth) {
    if (widget.data.length < 2) return;
    final idx = (localX / chartWidth * (widget.data.length - 1))
        .round()
        .clamp(0, widget.data.length - 1);
    setState(() => _hoveredIndex = idx);
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.c;
    const chartH = 100.0;
    return Column(
      children: [
        LayoutBuilder(builder: (_, constraints) {
          final w = constraints.maxWidth;
          return GestureDetector(
            onTapDown: (d) => _onTouch(d.localPosition.dx, w),
            onPanUpdate: (d) => _onTouch(d.localPosition.dx, w),
            onPanEnd: (_) => setState(() => _hoveredIndex = null),
            onTapUp: (_) => setState(() => _hoveredIndex = null),
            child: Stack(
              children: [
                CustomPaint(
                  painter: _LinePainter(
                    data: widget.data.map((d) => d.weight).toList(),
                    color: c.accentIron,
                    bgColor: c.surfaceElevated,
                    fillColor: c.accentIron,
                    highlightIndex: _hoveredIndex,
                  ),
                  size: Size(w, chartH),
                ),
                if (_hoveredIndex != null)
                  _ChartTooltip(
                    index: _hoveredIndex!,
                    data: widget.data,
                    chartWidth: w,
                    chartHeight: chartH,
                    c: c,
                  ),
              ],
            ),
          );
        }),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: widget.data.asMap().entries.map((e) {
            final isLast = e.key == widget.data.length - 1;
            final isHovered = e.key == _hoveredIndex;
            return Text(
              e.value.label,
              style: AppTypography.caption(
                isHovered
                    ? c.accentIron
                    : isLast
                        ? c.accentIron
                        : c.textTertiary,
              ).copyWith(
                  fontSize: 9,
                  fontWeight: (isLast || isHovered)
                      ? FontWeight.w700
                      : FontWeight.w500),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _BigProgressionChart extends StatefulWidget {
  const _BigProgressionChart({
    required this.data,
    required this.gainedKg,
    required this.c,
  });
  final List<({String label, double weight})> data;
  final double gainedKg;
  final AppColors c;

  @override
  State<_BigProgressionChart> createState() => _BigProgressionChartState();
}

class _BigProgressionChartState extends State<_BigProgressionChart> {
  int? _hoveredIndex;

  void _onTouch(double localX, double chartWidth) {
    if (widget.data.length < 2) return;
    final idx = (localX / chartWidth * (widget.data.length - 1))
        .round()
        .clamp(0, widget.data.length - 1);
    setState(() => _hoveredIndex = idx);
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.c;
    const chartH = 130.0;
    return Column(
      children: [
        LayoutBuilder(builder: (_, constraints) {
          final w = constraints.maxWidth;
          return GestureDetector(
            onTapDown: (d) => _onTouch(d.localPosition.dx, w),
            onPanUpdate: (d) => _onTouch(d.localPosition.dx, w),
            onPanEnd: (_) => setState(() => _hoveredIndex = null),
            onTapUp: (_) => setState(() => _hoveredIndex = null),
            child: Stack(
              children: [
                CustomPaint(
                  painter: _LinePainter(
                    data: widget.data.map((d) => d.weight).toList(),
                    color: c.accentIron,
                    bgColor: c.surfaceElevated,
                    fillColor: c.accentIron,
                    strokeWidth: 2.5,
                    highlightLast: _hoveredIndex == null,
                    highlightIndex: _hoveredIndex,
                  ),
                  size: Size(w, chartH),
                ),
                if (_hoveredIndex != null)
                  _ChartTooltip(
                    index: _hoveredIndex!,
                    data: widget.data,
                    chartWidth: w,
                    chartHeight: chartH,
                    c: c,
                  ),
              ],
            ),
          );
        }),
        Container(
          margin: const EdgeInsets.only(top: 10),
          padding: const EdgeInsets.only(top: 10),
          decoration: BoxDecoration(
              border: Border(top: BorderSide(color: c.divider, width: 0.5))),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _ChartStat(
                label: 'Started',
                value: '${widget.data.first.weight} ${WeightUnit.suffix}',
                color: c.textSecondary,
              ),
              _ChartStat(
                label: 'Gained',
                value:
                    '+${widget.gainedKg.toStringAsFixed(1)} ${WeightUnit.suffix}',
                color: c.successLime,
              ),
              _ChartStat(
                label: 'Current',
                value: '${widget.data.last.weight} ${WeightUnit.suffix}',
                color: c.accentIron,
                alignEnd: true,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ChartStat extends StatelessWidget {
  const _ChartStat({
    required this.label,
    required this.value,
    required this.color,
    this.alignEnd = false,
  });
  final String label;
  final String value;
  final Color color;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColors>()!;
    return Column(
      crossAxisAlignment:
          alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: AppTypography.caption(c.textTertiary).copyWith(
              fontSize: 9, fontWeight: FontWeight.w600, letterSpacing: 0.5),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: AppTypography.bodyS(color).copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              fontFeatures: [const FontFeature.tabularFigures()]),
        ),
      ],
    );
  }
}

// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
//  CHART TOOLTIP
// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

class _ChartTooltip extends StatelessWidget {
  const _ChartTooltip({
    required this.index,
    required this.data,
    required this.chartWidth,
    required this.chartHeight,
    required this.c,
  });
  final int index;
  final List<({String label, double weight})> data;
  final double chartWidth;
  final double chartHeight;
  final AppColors c;

  @override
  Widget build(BuildContext context) {
    if (index < 0 || index >= data.length) return const SizedBox.shrink();
    final item = data[index];

    // Compute x position of the touched point
    final xFraction = data.length > 1 ? index / (data.length - 1) : 0.5;
    final xPos = xFraction * chartWidth;

    // Tooltip width
    const tipW = 76.0;
    const tipH = 40.0;
    const margin = 6.0;

    double left = xPos - tipW / 2;
    left = left.clamp(0.0, chartWidth - tipW);

    return Positioned(
      top: margin,
      left: left,
      child: Container(
        width: tipW,
        height: tipH,
        decoration: BoxDecoration(
          color: c.surfaceElevated,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          border: Border.all(
              color: c.accentIron.withValues(alpha: 0.4), width: 0.5),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: 0.3),
                blurRadius: 8,
                offset: const Offset(0, 2)),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              WeightUnit.format(item.weight),
              style: AppTypography.bodyS(c.accentIron).copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                  fontFeatures: [const FontFeature.tabularFigures()]),
            ),
            Text(
              item.label,
              style:
                  AppTypography.caption(c.textTertiary).copyWith(fontSize: 9),
            ),
          ],
        ),
      ),
    );
  }
}

// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
//  LINE PAINTER
// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

class _LinePainter extends CustomPainter {
  const _LinePainter({
    required this.data,
    required this.color,
    required this.bgColor,
    required this.fillColor,
    this.strokeWidth = 2.0,
    this.highlightLast = false,
    this.highlightIndex,
  });

  final List<double> data;
  final Color color;
  final Color bgColor;
  final Color fillColor;
  final double strokeWidth;
  final bool highlightLast;
  final int? highlightIndex;

  /// Returns indices where data[i] is a running maximum (i.e., a PR).
  Set<int> _prIndices() {
    final out = <int>{};
    double best = -double.infinity;
    for (int i = 0; i < data.length; i++) {
      if (data[i] > best) {
        out.add(i);
        best = data[i];
      }
    }
    return out;
  }

  static const _prGold = Color(0xFFD97706);

  @override
  void paint(Canvas canvas, Size size) {
    if (data.length < 2) return;

    final minY = data.reduce(math.min);
    final maxY = data.reduce(math.max);
    final range = (maxY - minY).clamp(1.0, double.infinity);
    final pad = range * 0.15;
    final lo = minY - pad;
    final hi = maxY + pad;

    List<Offset> pts = List.generate(
        data.length,
        (i) => Offset(
              (i / (data.length - 1)) * size.width,
              size.height - ((data[i] - lo) / (hi - lo)) * size.height,
            ));

    // Fill area
    final fillPath = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (final p in pts.skip(1)) {
      fillPath.lineTo(p.dx, p.dy);
    }
    fillPath
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(
      fillPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            fillColor.withValues(alpha: 0.3),
            fillColor.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
    );

    // Line
    final linePath = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (final p in pts.skip(1)) {
      linePath.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(
      linePath,
      Paint()
        ..color = color
        ..strokeWidth = strokeWidth
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // Dots â€” PR points get gold ring + halo
    final prSet = _prIndices();
    for (int i = 0; i < pts.length; i++) {
      final p = pts[i];
      final isLast = i == pts.length - 1;
      final isTouched = i == highlightIndex;
      final isPR = prSet.contains(i);
      if (isTouched) {
        canvas.drawCircle(p, 7, Paint()..color = color.withAlpha(40));
        canvas.drawCircle(p, 5, Paint()..color = color);
        canvas.drawCircle(p, 3, Paint()..color = bgColor);
        canvas.drawCircle(p, 2, Paint()..color = color);
      } else if (isPR) {
        // Gold halo + filled gold center to mark personal records.
        canvas.drawCircle(p, 8, Paint()..color = _prGold.withAlpha(38));
        canvas.drawCircle(p, 5.5, Paint()..color = _prGold);
        canvas.drawCircle(p, 3, Paint()..color = bgColor);
        canvas.drawCircle(p, 1.8, Paint()..color = _prGold);
      } else if (isLast && highlightLast) {
        canvas.drawCircle(p, 6, Paint()..color = color);
        canvas.drawCircle(p, 4, Paint()..color = bgColor);
        canvas.drawCircle(p, 2.5, Paint()..color = color);
      } else {
        canvas.drawCircle(p, 2.5, Paint()..color = bgColor);
        canvas.drawCircle(
            p,
            2,
            Paint()
              ..color = color
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.5);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
