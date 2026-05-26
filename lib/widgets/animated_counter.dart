// VELT — Animated counter.
//
// Counts a numeric value up from 0 → target on first mount, and tweens
// between values when the prop changes. Used for hero stats (volume,
// streak, calorie ring, lifetime numbers) to give the app constant
// subtle motion.

import 'package:flutter/material.dart';
import '../theme/app_motion.dart';

class AnimatedCounter extends StatefulWidget {
  const AnimatedCounter({
    super.key,
    required this.value,
    required this.style,
    this.duration = AppMotion.long,
    this.curve = AppMotion.decelerate,
    this.format,
    this.prefix = '',
    this.suffix = '',
  });

  /// Target numeric value. Re-animates if changed.
  final num value;
  final TextStyle style;
  final Duration duration;
  final Curve curve;
  /// Optional custom formatter (e.g. "1.2k", "1,234"). Receives the
  /// interpolated value. Default = `value.round().toString()` with
  /// thousand separators.
  final String Function(num)? format;
  final String prefix;
  final String suffix;

  @override
  State<AnimatedCounter> createState() => _AnimatedCounterState();
}

class _AnimatedCounterState extends State<AnimatedCounter>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late Animation<double> _anim;
  num _from = 0;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: widget.duration);
    _anim = Tween<double>(begin: 0, end: widget.value.toDouble()).animate(
      CurvedAnimation(parent: _ctrl, curve: widget.curve),
    );
    _ctrl.forward();
  }

  @override
  void didUpdateWidget(covariant AnimatedCounter old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value) {
      _from = old.value;
      _anim = Tween<double>(
        begin: _from.toDouble(),
        end: widget.value.toDouble(),
      ).animate(CurvedAnimation(parent: _ctrl, curve: widget.curve));
      _ctrl
        ..reset()
        ..forward();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  String _defaultFormat(num n) {
    final r = n.round();
    return r.toString().replaceAllMapped(
        RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => ',');
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) {
        final formatter = widget.format ?? _defaultFormat;
        return Text(
          '${widget.prefix}${formatter(_anim.value)}${widget.suffix}',
          style: widget.style,
        );
      },
    );
  }
}
