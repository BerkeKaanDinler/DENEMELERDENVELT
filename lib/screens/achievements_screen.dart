// VELT â€” Achievements full screen.
//
// Lists every badge with progress bar, current level + next level, and the
// active monthly challenge. Opened from the Profile hero card.

import 'package:flutter/material.dart';
import '../services/achievement_service.dart';
import '../services/workout_history_store.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../utils/weight_unit.dart';
import '../widgets/velt_redesign_widgets.dart';
import '../theme/velt_tokens.dart';
import '../theme/velt_spacing.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../models/workout.dart' show CompletedWorkout;

// Map AchievementProgress category + index â†’ SVG asset path
String? _badgeSvgPath(VeltAchievementCategory cat, int tierIndex) {
  final tier = (tierIndex + 1).clamp(1, 6);
  final catName = switch (cat) {
    VeltAchievementCategory.consistency => 'consistency',
    VeltAchievementCategory.volume      => 'volume',
    VeltAchievementCategory.pr          => 'power',
    VeltAchievementCategory.variety     => 'variety',
    VeltAchievementCategory.milestone   => 'mastery',
  };
  return 'assets/badges/$catName-$tier.svg';
}

class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColors>()!;
    return VeltScreen(
      child: ValueListenableBuilder<List<CompletedWorkout>>(
        valueListenable: WorkoutHistoryStore.history,
        builder: (context, _, __) {
          final progress = AchievementService.computeAll();
          final unlocked = progress.where((p) => p.unlocked).length;
          final challenge = AchievementService.currentChallenge();
          final volume =
              WorkoutHistoryStore.history.value.fold<double>(
                  0, (a, w) => a + w.totalVolume);
          final level = AchievementService.levelForVolume(volume);
          final nextLevel = AchievementService.nextLevel(volume);
          final levelFraction =
              AchievementService.levelProgress(volume);

          // Group achievements by category
          final byCategory =
              <VeltAchievementCategory, List<AchievementProgress>>{};
          for (final p in progress) {
            byCategory
                .putIfAbsent(p.achievement.category, () => [])
                .add(p);
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              VeltTopBar(
                title: 'Achievements',
                subtitle: '$unlocked of ${progress.length} unlocked',
              ),
              const SizedBox(height: 14),

              // â”€â”€ Level card â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
              _LevelCard(
                level: level,
                nextLevel: nextLevel,
                fraction: levelFraction,
                toNextLabel:
                    AchievementService.volumeToNext(volume),
                totalVolume: volume,
                c: c,
              ),

              // â”€â”€ Recently unlocked (or "next up" hint for new users) â”€â”€
              () {
                final unlocked = progress
                    .where((p) => p.unlocked)
                    .toList()
                    .reversed
                    .take(5)
                    .toList();
                if (unlocked.isNotEmpty) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      VeltSection(
                        label: 'Recently unlocked',
                        trailing: VeltPill('${unlocked.length}',
                            success: true),
                      ),
                      SizedBox(
                        height: 110,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: EdgeInsets.zero,
                          itemCount: unlocked.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(width: 8),
                          itemBuilder: (_, i) =>
                              _UnlockedBadge(progress: unlocked[i], c: c),
                        ),
                      ),
                    ],
                  );
                }
                // New user â€” closest-progress badge as a "next up" carrot.
                final candidates = progress.where((p) => !p.unlocked).toList();
                if (candidates.isEmpty) return const SizedBox.shrink();
                candidates.sort((a, b) => b.fraction.compareTo(a.fraction));
                final nextUp = candidates.first;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const VeltSection(
                      label: 'First badge',
                      trailing: VeltPill('NEXT UP', accent: true),
                    ),
                    _NextUpCard(progress: nextUp, c: c),
                  ],
                );
              }(),

              // â”€â”€ Monthly challenge â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
              VeltSection(
                label: 'This month',
                trailing: VeltPill(
                  challenge.completed ? 'DONE' : challenge.monthLabel,
                  success: challenge.completed,
                  accent: !challenge.completed,
                ),
              ),
              _ChallengeCard(challenge: challenge, c: c),

              // â”€â”€ Categories â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
              for (final entry in byCategory.entries) ...[
                VeltSection(
                  label: _categoryLabel(entry.key),
                  trailing: VeltPill(
                    '${entry.value.where((p) => p.unlocked).length} / ${entry.value.length}',
                    accent: true,
                  ),
                ),
                for (int idx = 0; idx < entry.value.length; idx++) ...[
                  _BadgeCard(progress: entry.value[idx], c: c, tierIndex: idx),
                  const SizedBox(height: 8),
                ],
              ],
              const SizedBox(height: 12),
            ],
          );
        },
      ),
    );
  }

  String _categoryLabel(VeltAchievementCategory cat) => switch (cat) {
        VeltAchievementCategory.consistency => 'Consistency',
        VeltAchievementCategory.volume => 'Volume',
        VeltAchievementCategory.pr => 'Personal records',
        VeltAchievementCategory.variety => 'Variety',
        VeltAchievementCategory.milestone => 'Milestones',
      };
}

class _LevelCard extends StatelessWidget {
  const _LevelCard({
    required this.level,
    required this.nextLevel,
    required this.fraction,
    required this.toNextLabel,
    required this.totalVolume,
    required this.c,
  });
  final VeltLevel level;
  final VeltLevel nextLevel;
  final double fraction;
  final String toNextLabel;
  final double totalVolume;
  final AppColors c;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            c.surfaceElevated,
            level.color.withValues(alpha: .22),
          ],
        ),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: level.color.withValues(alpha: .35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: level.color,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: level.color.withValues(alpha: .45),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: Icon(Icons.workspace_premium_rounded,
                    color: level.color.computeLuminance() > .55
                        ? const Color(0xFF1C1309)
                        : Colors.white,
                    size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      level.name.toUpperCase(),
                      style: TextStyle(
                        fontFamily: 'Inter',
                        color: c.textTertiary,
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.6,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      WeightUnit.formatVolume(totalVolume),
                      style: TextStyle(
                        fontFamily: 'Inter',
                        color: c.textPrimary,
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        height: 1.05,
                        letterSpacing: -0.5,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    Text(
                      'lifetime volume',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        color: c.textTertiary,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: SizedBox(
              height: 6,
              child: LinearProgressIndicator(
                value: fraction,
                backgroundColor: c.surfaceHigh,
                valueColor: AlwaysStoppedAnimation<Color>(level.color),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            toNextLabel,
            style: TextStyle(
              fontFamily: 'Inter',
              color: c.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _ChallengeCard extends StatelessWidget {
  const _ChallengeCard({required this.challenge, required this.c});
  final MonthlyChallenge challenge;
  final AppColors c;

  @override
  Widget build(BuildContext context) {
    final accent = challenge.completed ? c.successLime : c.accentIron;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.surfaceElevated,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: accent.withValues(alpha: .35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: .18),
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: Icon(challenge.icon, color: accent, size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(challenge.title,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          color: c.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.2,
                        )),
                    const SizedBox(height: 2),
                    Text(challenge.description,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          color: c.textSecondary,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        )),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: SizedBox(
              height: 6,
              child: LinearProgressIndicator(
                value: challenge.fraction,
                backgroundColor: c.surfaceHigh,
                valueColor: AlwaysStoppedAnimation<Color>(accent),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${_fmt(challenge.current)} / ${_fmt(challenge.target)}',
            style: TextStyle(
              fontFamily: 'Inter',
              color: c.textTertiary,
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }

  String _fmt(num n) {
    if (n is double) return n.toStringAsFixed(0);
    return n.toString();
  }
}

class _BadgeCard extends StatelessWidget {
  const _BadgeCard({
    required this.progress,
    required this.c,
    this.tierIndex = 0,
  });
  final AchievementProgress progress;
  final AppColors c;
  final int tierIndex;

  @override
  Widget build(BuildContext context) {
    final a = progress.achievement;
    final bool unlocked = progress.unlocked;
    final bool inProgress = !unlocked && progress.current > 0;
    final bool locked = !unlocked && progress.current == 0;
    final vc = VeltColors.of(context);
    final Color color = vc.gold;
    final String? svgPath = _badgeSvgPath(a.category, tierIndex);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: vc.paper,
        borderRadius: BorderRadius.circular(VeltRadius.card),
        border: Border.all(
          color: unlocked ? vc.gold.withValues(alpha: 0.5) : vc.line,
        ),
      ),
      child: Row(
        children: [
          // SVG badge â€” full color if unlocked, dimmed greyscale if locked
          SizedBox(
            width: 52,
            height: 52,
            child: svgPath == null
                ? Icon(a.icon, color: color, size: 22)
                : ColorFiltered(
                    colorFilter: unlocked
                        ? const ColorFilter.mode(
                            Colors.transparent, BlendMode.dst)
                        : ColorFilter.matrix(<double>[
                            0.33, 0.33, 0.33, 0, 0,
                            0.33, 0.33, 0.33, 0, 0,
                            0.33, 0.33, 0.33, 0, 0,
                            0, 0, 0, locked ? 0.32 : 0.7, 0,
                          ]),
                    child: SvgPicture.asset(svgPath),
                  ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(a.title,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            color: unlocked
                                ? c.textPrimary
                                : inProgress
                                    ? c.textPrimary
                                    : c.textSecondary,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.1,
                          )),
                    ),
                    if (unlocked)
                      Icon(Icons.check_circle_rounded,
                          color: c.successLime, size: 16)
                    else if (inProgress)
                      Text(
                        '${(progress.fraction * 100).round()}%',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          color: c.accentIron,
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(a.description,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      color: c.textTertiary,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    )),
                const SizedBox(height: 7),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: SizedBox(
                    height: 4,
                    child: LinearProgressIndicator(
                      value: progress.fraction,
                      backgroundColor: c.surfaceHigh,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        unlocked ? c.successLime : color,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _UnlockedBadge extends StatelessWidget {
  const _UnlockedBadge({required this.progress, required this.c});
  final AchievementProgress progress;
  final AppColors c;

  @override
  Widget build(BuildContext context) {
    final a = progress.achievement;
    return Container(
      width: 140,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            c.surfaceElevated,
            c.accentIron.withValues(alpha: .22),
          ],
        ),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: c.accentIron.withValues(alpha: .45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: c.accentIron,
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(
                  color: c.accentIron.withValues(alpha: .35),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: Icon(a.icon,
                color: c.accentIron.computeLuminance() > .55
                    ? c.ink
                    : Colors.white,
                size: 19),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(a.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    color: c.textPrimary,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.1,
                  )),
              const SizedBox(height: 2),
              Text(a.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    color: c.textTertiary,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    height: 1.3,
                  )),
            ],
          ),
        ],
      ),
    );
  }
}

// "Next up" â€” closest-progress badge surfaced for users with 0 unlocks.
class _NextUpCard extends StatelessWidget {
  const _NextUpCard({required this.progress, required this.c});
  final AchievementProgress progress;
  final AppColors c;

  @override
  Widget build(BuildContext context) {
    final vc = VeltColors.of(context);
    final a = progress.achievement;
    final pct = (progress.fraction * 100).round();
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: vc.paperHi,
        borderRadius: BorderRadius.circular(VeltRadius.card),
        border: Border.all(color: vc.gold.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: vc.gold.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: vc.gold.withValues(alpha: 0.5)),
                ),
                alignment: Alignment.center,
                child: Icon(a.icon, color: vc.gold, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(a.title,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.3,
                          color: c.textPrimary,
                        )),
                    const SizedBox(height: 2),
                    Text(a.description,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          height: 1.4,
                          color: c.textSecondary,
                        )),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: SizedBox(
                    height: 5,
                    child: LinearProgressIndicator(
                      value: progress.fraction,
                      backgroundColor: vc.line,
                      valueColor: AlwaysStoppedAnimation<Color>(vc.gold),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text('$pct%',
                  style: TextStyle(
                    fontFamily: 'IBM Plex Mono',
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
                    color: vc.gold,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  )),
            ],
          ),
        ],
      ),
    );
  }
}
