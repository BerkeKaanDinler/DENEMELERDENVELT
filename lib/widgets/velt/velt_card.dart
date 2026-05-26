import 'package:flutter/material.dart';
import '../../theme/velt_tokens.dart';
import '../../theme/velt_spacing.dart';

class VeltCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final bool raised;
  const VeltCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.raised = false,
  });

  @override
  Widget build(BuildContext ctx) {
    final c = VeltColors.of(ctx);
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: raised ? c.paperHi : c.paper,
        border: Border.all(color: c.line),
        borderRadius: BorderRadius.circular(VeltRadius.card),
        boxShadow: raised
            ? [
                BoxShadow(
                  color: Theme.of(ctx).brightness == Brightness.dark
                      ? Colors.black.withOpacity(0.5)
                      : const Color(0xFF503700).withOpacity(0.08),
                  blurRadius: 30,
                  offset: const Offset(0, 10),
                ),
              ]
            : const [],
      ),
      child: child,
    );
  }
}
