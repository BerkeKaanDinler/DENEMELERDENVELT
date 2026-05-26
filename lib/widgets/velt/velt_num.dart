import 'dart:ui';
import 'package:flutter/material.dart';
import '../../theme/velt_tokens.dart';

/// Big tabular display number with optional unit suffix.
class VeltNum extends StatelessWidget {
  final String value;
  final String? unit;
  final double size;
  final FontWeight weight;
  final Color? color;
  const VeltNum(
    this.value, {
    super.key,
    this.unit,
    this.size = 56,
    this.weight = FontWeight.w800,
    this.color,
  });

  @override
  Widget build(BuildContext ctx) {
    final c = VeltColors.of(ctx);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: TextStyle(
            fontFamily: 'Inter',
            fontWeight: weight,
            fontSize: size,
            height: 0.9,
            letterSpacing: size * -0.04,
            color: color ?? c.ink,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        if (unit != null)
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: Text(
              unit!,
              style: TextStyle(
                fontSize: size * 0.32,
                fontWeight: FontWeight.w600,
                color: c.inkDim,
                letterSpacing: 0.5,
              ),
            ),
          ),
      ],
    );
  }
}
