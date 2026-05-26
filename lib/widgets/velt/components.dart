// Claude Design exact widget set. Use as: import '...components.dart' as v;
// Then: v.Header(...), v.Primary(...), v.Card(...), etc.
// Lives parallel to lib/widgets/velt_redesign_widgets.dart — does NOT collide.

import 'dart:ui';
import 'package:flutter/material.dart';
import '../../theme/velt_tokens.dart';
import '../../theme/velt_spacing.dart';
import '../../theme/velt_type.dart';

// ── Eyebrow mono label ─────────────────────────────────────
class Label extends StatelessWidget {
  final String text;
  final bool dim;
  const Label(this.text, {super.key, this.dim = false});
  @override
  Widget build(BuildContext ctx) {
    final c = VeltColors.of(ctx);
    return Text(text.toUpperCase(),
        style: VeltType.eyebrow.copyWith(color: dim ? c.inkMute : c.inkDim));
  }
}

// ── Display number with tabular figures + optional unit ────
class Num extends StatelessWidget {
  final String value;
  final String? unit;
  final double size;
  final FontWeight weight;
  final Color? color;
  const Num(this.value,
      {super.key,
      this.unit,
      this.size = 56,
      this.weight = FontWeight.w800,
      this.color});
  @override
  Widget build(BuildContext ctx) {
    final c = VeltColors.of(ctx);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(value,
            style: TextStyle(
              fontFamily: 'Inter',
              fontWeight: weight,
              fontSize: size,
              height: 0.9,
              letterSpacing: size * -0.04,
              color: color ?? c.ink,
              fontFeatures: const [FontFeature.tabularFigures()],
            )),
        if (unit != null)
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: Text(unit!,
                style: TextStyle(
                  fontSize: size * 0.30,
                  fontWeight: FontWeight.w600,
                  color: c.inkDim,
                  letterSpacing: 0.5,
                )),
          ),
      ],
    );
  }
}

// ── Editorial header (eyebrow + big title) ─────────────────
class Header extends StatelessWidget {
  final String eyebrow;
  final String title;
  final Widget? trailing;
  const Header(
      {super.key, required this.eyebrow, required this.title, this.trailing});
  @override
  Widget build(BuildContext ctx) {
    final c = VeltColors.of(ctx);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Label(eyebrow),
                const SizedBox(height: 6),
                Text(title,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w900,
                      fontSize: 38,
                      height: 0.96,
                      letterSpacing: -1.6,
                      color: c.ink,
                    )),
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

// ── Card with optional raised elevation ────────────────────
class Card extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final bool raised;
  final VoidCallback? onTap;
  const Card({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.raised = false,
    this.onTap,
  });
  @override
  Widget build(BuildContext ctx) {
    final c = VeltColors.of(ctx);
    final dark = Theme.of(ctx).brightness == Brightness.dark;
    final box = Container(
      decoration: BoxDecoration(
        color: raised ? c.paperHi : c.paper,
        border: Border.all(color: c.line),
        borderRadius: BorderRadius.circular(VeltRadius.card),
        boxShadow: raised
            ? [
                BoxShadow(
                  color: dark
                      ? Colors.black.withValues(alpha: 0.5)
                      : const Color(0xFF503700).withValues(alpha: 0.08),
                  blurRadius: 30,
                  offset: const Offset(0, 10),
                ),
              ]
            : const [],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(VeltRadius.card),
        child: Padding(padding: padding, child: child),
      ),
    );
    if (onTap == null) return box;
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(VeltRadius.card),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(VeltRadius.card),
        child: box,
      ),
    );
  }
}

// ── Gold primary CTA — heavy shadow ────────────────────────
class Primary extends StatelessWidget {
  final String label;
  final String? sub;
  final VoidCallback? onTap;
  final bool fullWidth;
  final IconData? trailingIcon;
  const Primary({
    super.key,
    required this.label,
    this.sub,
    this.onTap,
    this.fullWidth = true,
    this.trailingIcon = Icons.arrow_forward,
  });
  @override
  Widget build(BuildContext ctx) {
    final c = VeltColors.of(ctx);
    return Material(
      color: c.gold,
      borderRadius: BorderRadius.circular(VeltRadius.button),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(VeltRadius.button),
        child: Container(
          width: fullWidth ? double.infinity : null,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(VeltRadius.button),
            boxShadow: [
              BoxShadow(
                color: c.gold.withValues(alpha: 0.32),
                blurRadius: 28,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (sub != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 3),
                      child: Text(sub!.toUpperCase(),
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 2.0,
                            color: c.goldInk.withValues(alpha: 0.7),
                          )),
                    ),
                  Text(label,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                        color: c.goldInk,
                      )),
                ],
              ),
              if (trailingIcon != null)
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Icon(trailingIcon, color: c.goldInk, size: 22),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Outlined secondary button ──────────────────────────────
class Secondary extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final bool fullWidth;
  final IconData? icon;
  const Secondary({
    super.key,
    required this.label,
    this.onTap,
    this.fullWidth = false,
    this.icon,
  });
  @override
  Widget build(BuildContext ctx) {
    final c = VeltColors.of(ctx);
    return Material(
      color: c.paper,
      borderRadius: BorderRadius.circular(VeltRadius.button),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(VeltRadius.button),
        child: Container(
          width: fullWidth ? double.infinity : null,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
          decoration: BoxDecoration(
            border: Border.all(color: c.line),
            borderRadius: BorderRadius.circular(VeltRadius.button),
          ),
          child: Row(
            mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, color: c.ink, size: 18),
                const SizedBox(width: 8),
              ],
              Text(label,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: c.ink,
                  )),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Stat tile (used in Plan hero) ──────────────────────────
class StatTile extends StatelessWidget {
  final String label;
  final String value;
  final String? unit;
  const StatTile({super.key, required this.label, required this.value, this.unit});
  @override
  Widget build(BuildContext ctx) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Num(value, unit: unit, size: 32),
        const SizedBox(height: 6),
        Label(label),
      ],
    );
  }
}

// ── 7-bar sparkline (Readiness card) ───────────────────────
class Sparkline extends StatelessWidget {
  final List<bool> bars;
  final double height;
  const Sparkline({super.key, required this.bars, this.height = 32});
  @override
  Widget build(BuildContext ctx) {
    final c = VeltColors.of(ctx);
    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(bars.length, (i) {
          final on = bars[i];
          final h = on ? height : height * 0.32;
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Container(
                height: h,
                decoration: BoxDecoration(
                  color: on ? c.gold : c.line,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

// ── Mini stat row (Readiness sub-stats) ────────────────────
class SubStat extends StatelessWidget {
  final String label, value;
  const SubStat({super.key, required this.label, required this.value});
  @override
  Widget build(BuildContext ctx) {
    final c = VeltColors.of(ctx);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: TextStyle(
                fontSize: 13, color: c.inkDim, fontWeight: FontWeight.w500)),
        Text(value,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: c.ink,
              fontFeatures: const [FontFeature.tabularFigures()],
            )),
      ],
    );
  }
}
