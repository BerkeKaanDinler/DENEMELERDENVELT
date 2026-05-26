// VELT — Empty States (Claude Design "Components · empty states" showcase)
//
// Layout:
//   v.Header(eyebrow "Components · empty states", title "No data, yet.")
//   2×2 grid of empty cards (Workouts / PRs / Goals / Food)
//   1 full-width streak card below

import 'package:flutter/material.dart';
import '../../theme/velt_tokens.dart';
import '../../widgets/velt/components.dart' as v;
import '../../widgets/empty_art.dart';

class VeltEmptyStatesScreen extends StatelessWidget {
  const VeltEmptyStatesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = VeltColors.of(context);
    return Scaffold(
      backgroundColor: c.paper,
      appBar: AppBar(
        backgroundColor: c.paper,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.close, color: c.ink),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(0, 0, 0, 28),
        children: [
          const v.Header(
            eyebrow: 'Components · empty states',
            title: 'No data, yet.',
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _EmptyCard(
                        kind: EmptyArtKind.dumbbell,
                        title: 'No workouts',
                        body: 'Start your first lift and the streak begins.',
                        cta: 'START · LIFT',
                        c: c,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _EmptyCard(
                        kind: EmptyArtKind.chart,
                        title: 'No PRs',
                        body: 'Hit a heavier top set and we will mark it.',
                        cta: 'BROWSE · LIFTS',
                        c: c,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _EmptyCard(
                        kind: EmptyArtKind.scroll,
                        title: 'No goals',
                        body: 'Set a target and we will pace the build.',
                        cta: 'SET · GOAL',
                        c: c,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _EmptyCard(
                        kind: EmptyArtKind.apple,
                        title: 'No food',
                        body: 'Log a meal to see protein vs target.',
                        cta: 'LOG · MEAL',
                        c: c,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _EmptyCard(
                  kind: EmptyArtKind.notebook,
                  title: 'No streak',
                  body: 'A single set today starts the chain. We will keep it.',
                  cta: 'OPEN · TRAIN',
                  c: c,
                  wide: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  final EmptyArtKind kind;
  final String title;
  final String body;
  final String cta;
  final VeltColors c;
  final bool wide;
  const _EmptyCard({
    required this.kind,
    required this.title,
    required this.body,
    required this.cta,
    required this.c,
    this.wide = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
      decoration: BoxDecoration(
        color: c.paperHi,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Center(
            child: VeltEmptyArt(kind: kind, size: wide ? 110 : 92),
          ),
          const SizedBox(height: 14),
          Text(title,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 17,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.4,
                color: c.ink,
              )),
          const SizedBox(height: 6),
          Text(body,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                height: 1.4,
                color: c.inkDim,
              )),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              border: Border.all(color: c.gold.withValues(alpha: 0.55)),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(cta,
                style: TextStyle(
                  fontFamily: 'IBM Plex Mono',
                  fontSize: 9.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.4,
                  color: c.gold,
                )),
          ),
        ],
      ),
    );
  }
}
