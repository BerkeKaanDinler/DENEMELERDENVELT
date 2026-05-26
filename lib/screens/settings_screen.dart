import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../theme/velt_tokens.dart';
import '../theme/velt_spacing.dart';
import '../widgets/shared_widgets.dart';
import '../widgets/velt/components.dart' as v;
import 'package:flutter_svg/flutter_svg.dart';
import '../services/nutrition_store.dart';
import '../services/prefs_service.dart';
import '../services/routine_store.dart';
import '../services/workout_history_store.dart';
import '../models/workout.dart' show CompletedWorkout;
import '../services/auth_service.dart';
import '../services/pro_service.dart';
import '../services/achievement_service.dart';
import '../services/export_service.dart';
import '../services/pro_gate.dart';
import '../widgets/animated_counter.dart';
import '../widgets/velt_snack.dart';
import 'about_screen.dart';
import 'achievements_screen.dart';
import 'auth_screen.dart';
import 'notifications_screen.dart';
import 'paywall_screen.dart';
import '../widgets/velt_redesign_widgets.dart';

// Split files — same library, private members stay private.
part 'settings/sheets.dart';

// â”€â”€ Theme preview data â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _ThemePreview {
  const _ThemePreview({
    required this.key,
    required this.name,
    required this.description,
    required this.tier,
    required this.bg,
    required this.card,
    required this.accent,
    required this.dividerColor,
  });
  final String key;
  final String name;
  final String description;
  final String tier; // 'free' | 'pro'
  final Color bg;
  final Color card;
  final Color accent;
  final Color dividerColor;
}

const _themePreviews = [
  _ThemePreview(
    key: 'iron',
    tier: 'free',
    name: 'Iron Dark',
    description: 'The default. Deep black with amber highlights.',
    bg: Color(0xFF0F0F0F),
    card: Color(0xFF1A1A1A),
    accent: Color(0xFFD97706),
    dividerColor: Color(0xFF2A2A2A),
  ),
  _ThemePreview(
    key: 'warm',
    tier: 'free',
    name: 'Warm Paper',
    description: 'Editorial warm ivory with terracotta accents.',
    bg: Color(0xFFF2EAD9),
    card: Color(0xFFFBF6ED),
    accent: Color(0xFFC55F18),
    dividerColor: Color(0xFFD8CEBC),
  ),
  _ThemePreview(
    key: 'court',
    tier: 'pro',
    name: 'Court Green',
    description: 'Cool dark with electric lime accent. Athletic.',
    bg: Color(0xFF0A1812),
    card: Color(0xFF13281E),
    accent: Color(0xFFA3E635),
    dividerColor: Color(0xFF1F3D2F),
  ),
  _ThemePreview(
    key: 'bone',
    tier: 'pro',
    name: 'Bone White',
    description: 'Clinical light with carmine red accent. Minimal.',
    bg: Color(0xFFFAFAF7),
    card: Color(0xFFFFFFFF),
    accent: Color(0xFFDC2626),
    dividerColor: Color(0xFFE7E5E0),
  ),
  _ThemePreview(
    key: 'cobalt',
    tier: 'pro',
    name: 'Cobalt Steel',
    description: 'Cool dark navy with royal blue accent. Technical.',
    bg: Color(0xFF0A1226),
    card: Color(0xFF131F3D),
    accent: Color(0xFF3B82F6),
    dividerColor: Color(0xFF1F3055),
  ),
];

// â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•
//  SETTINGS SCREEN
// â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.onThemeChange,
    required this.currentThemeKey,
  });

  final void Function(String key) onThemeChange;
  final String currentThemeKey;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late String _unit;
  late int _restSecs;
  late String _goal;
  late String _experience;

  @override
  void initState() {
    super.initState();
    _unit = PrefsService.unit;
    _restSecs = PrefsService.restSecs;
    _goal = PrefsService.fitnessGoal;
    _experience = PrefsService.experienceLevel;
  }

  String get _levelLabel => switch (_experience) {
        'beginner' => 'Beginner',
        'advanced' => 'Advanced',
        _ => 'Intermediate',
      };

  String get _nutritionSummary {
    final raw = PrefsService.nutritionTargets;
    if (raw == null) return 'Not set';
    try {
      final m = jsonDecode(raw) as Map;
      final cal = m['calories'] as int? ?? 0;
      final prot = m['protein'] as int? ?? 0;
      return '$cal kcal Â· ${prot}g protein';
    } catch (_) {
      return 'Not set';
    }
  }

  void _showRestSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _RestTimerSheet(
        value: _restSecs,
        c: Theme.of(context).extension<AppColors>()!,
        onSave: (v) {
          setState(() => _restSecs = v);
          PrefsService.setRestSecs(v);
          Navigator.pop(context);
        },
      ),
    );
  }

  void _showLevelSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _LevelSheet(
        current: _experience,
        c: Theme.of(context).extension<AppColors>()!,
        onSave: (l) {
          setState(() => _experience = l);
          PrefsService.setExperienceLevel(l);
          Navigator.pop(context);
        },
      ),
    );
  }

  void _showGoalSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _GoalSheet(
        current: _goal,
        c: Theme.of(context).extension<AppColors>()!,
        onSave: (g) {
          setState(() => _goal = g);
          PrefsService.setFitnessGoal(g);
          Navigator.pop(context);
        },
      ),
    );
  }

  void _showThemeSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ThemeSheet(
        currentKey: widget.currentThemeKey,
        onSelect: (k) {
          widget.onThemeChange(k);
        },
        c: Theme.of(context).extension<AppColors>()!,
      ),
    );
  }

  void _showNutriSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _NutriSheet(
        c: Theme.of(context).extension<AppColors>()!,
        onSave: (cal, prot, carbs, fat) {
          setState(() {});
          Navigator.pop(context);
        },
      ),
    );
  }

  void _showDeleteSheet() {
    final c = Theme.of(context).extension<AppColors>()!;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _DeleteSheet(
        c: c,
        onConfirm: () async {
          await WorkoutHistoryStore.clearAll();
          await RoutineStore.clearAll();
          await NutritionStore.clearAll();
          await PrefsService.clearActiveWorkout();
          await PrefsService.clearLastWorkout();
          await PrefsService.clearBodyweightHistory();
          if (!mounted) return;
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: const Text('All data deleted'),
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 3),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.sm)),
          ));
        },
      ),
    );
  }

  void _toggleUnit(String u) {
    setState(() => _unit = u);
    PrefsService.setUnit(u);
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColors>()!;
    final workoutCount = WorkoutHistoryStore.history.value.length;
    final streak = WorkoutHistoryStore.currentStreak;
    final thisWeek = WorkoutHistoryStore.workoutsInPeriod('week');

    return _FreshSettingsScreen(
      currentThemeKey: widget.currentThemeKey,
      onTheme: _showThemeSheet,
      onRest: _showRestSheet,
      onLevel: _showLevelSheet,
      onGoal: _showGoalSheet,
      onNutrition: _showNutriSheet,
      onDelete: _showDeleteSheet,
      unit: _unit,
      onToggleUnit: _toggleUnit,
    );
  }
}

// â”€â”€ Section label â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _FreshSettingsScreen extends StatelessWidget {
  const _FreshSettingsScreen({
    required this.currentThemeKey,
    required this.onTheme,
    required this.onRest,
    required this.onLevel,
    required this.onGoal,
    required this.onNutrition,
    required this.onDelete,
    required this.unit,
    required this.onToggleUnit,
  });

  final String currentThemeKey;
  final VoidCallback onTheme;
  final VoidCallback onRest;
  final VoidCallback onLevel;
  final VoidCallback onGoal;
  final VoidCallback onNutrition;
  final VoidCallback onDelete;
  final String unit;
  final ValueChanged<String> onToggleUnit;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColors>()!;
    final themeName = _themePreviews
        .firstWhere((t) => t.key == currentThemeKey,
            orElse: () => _themePreviews.first)
        .name;

    return VeltScreen(
      child: ValueListenableBuilder<List<CompletedWorkout>>(
        valueListenable: WorkoutHistoryStore.history,
        builder: (context, history, _) {
          final totalWorkouts = history.length;
          final totalVolume =
              history.fold<double>(0, (a, w) => a + w.totalVolume);
          final totalSets =
              history.fold<int>(0, (a, w) => a + w.doneSets);
          final totalMinutes =
              history.fold<int>(0, (a, w) => a + w.elapsedSecs ~/ 60);
          final streak = WorkoutHistoryStore.currentStreak;
          final prCount = WorkoutHistoryStore.allTimePRs.length;
          final name = PrefsService.displayName;
          final level = AchievementService.levelForVolume(totalVolume);
          final nextLevel = AchievementService.nextLevel(totalVolume);
          final levelFraction = AchievementService.levelProgress(totalVolume);
          final bw = PrefsService.bodyweightKg;
          final initial =
              name.isEmpty ? 'L' : name.characters.first.toUpperCase();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ValueListenableBuilder<bool>(
                valueListenable: ProService.isPro,
                builder: (_, isPro, __) => v.Header(
                  eyebrow: 'Profile',
                  title: 'You.',
                  trailing: _ProfileTierPill(isPro: isPro),
                ),
              ),
              // â”€â”€ Hero profile card (Claude Design) â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
              Builder(builder: (ctx) {
                final vc = VeltColors.of(ctx);
                return Container(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
                decoration: BoxDecoration(
                  color: vc.paperHi,
                  border: Border.all(color: vc.line),
                  borderRadius: BorderRadius.circular(VeltRadius.card),
                  boxShadow: [
                    BoxShadow(
                      color: Theme.of(ctx).brightness == Brightness.dark
                          ? Colors.black.withValues(alpha: 0.4)
                          : const Color(0xFF503700).withValues(alpha: 0.08),
                      blurRadius: 28,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        // Level insignia SVG (tier-N-name.svg based on volume)
                        SizedBox(
                          width: 64,
                          height: 64,
                          child: SvgPicture.asset(
                            _insigniaPathForLevel(level),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    'Lifter',
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: -0.2,
                                      color: vc.ink,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'LVL ${_levelIndex(level).toString().padLeft(2, '0')} Â· ${level.name.toUpperCase()}',
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 9,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 1.6,
                                      color: vc.gold,
                                    ),
                                  ),
                                  const Spacer(),
                                  GestureDetector(
                                    onTap: () => _editName(context),
                                    child: Icon(Icons.edit_outlined,
                                        color: vc.inkDim, size: 16),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${PrefsService.fitnessGoal} Â· ${PrefsService.experienceLevel} Â· ${(bw ?? 0).round()}kg',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  color: vc.inkDim,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.4,
                                ),
                              ),
                              const SizedBox(height: 10),
                              // XP progress bar
                              ClipRRect(
                                borderRadius: BorderRadius.circular(999),
                                child: SizedBox(
                                  height: 4,
                                  child: LinearProgressIndicator(
                                    value: levelFraction,
                                    backgroundColor: vc.line,
                                    valueColor:
                                        AlwaysStoppedAnimation<Color>(vc.gold),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '${_formatVol(totalVolume)} xp',
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 9,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 0.6,
                                      color: vc.inkMute,
                                    ),
                                  ),
                                  Text(
                                    '${_formatVol(nextLevel.minVolume)} â†’ ${nextLevel.name.toUpperCase()}',
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 9,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 0.6,
                                      color: vc.inkMute,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    // Theme swatch â€” tap = open theme sheet
                    GestureDetector(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        onTheme();
                      },
                      behavior: HitTestBehavior.opaque,
                      child: Row(
                        children: [
                          Text(
                            'THEME',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              color: c.textTertiary,
                              fontSize: 9.5,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.4,
                            ),
                          ),
                          const SizedBox(width: 10),
                          for (final t in _themePreviews) ...[
                            Container(
                              width: 16,
                              height: 16,
                              margin: const EdgeInsets.only(right: 5),
                              decoration: BoxDecoration(
                                color: t.card,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: t.key == currentThemeKey
                                      ? c.accentIron
                                      : c.divider,
                                  width:
                                      t.key == currentThemeKey ? 2 : 1,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: t.accent,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                          ],
                          const Spacer(),
                          Icon(Icons.chevron_right_rounded,
                              color: c.textTertiary, size: 16),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                            child: _ProfileStat(
                                value: '$totalWorkouts',
                                label: 'WORKOUTS',
                                c: c)),
                        Container(
                            width: 1, height: 32, color: c.divider),
                        Expanded(
                            child: _ProfileStat(
                                value: '$streak',
                                label: 'STREAK',
                                c: c)),
                        Container(
                            width: 1, height: 32, color: c.divider),
                        Expanded(
                            child: _ProfileStat(
                                value: '$prCount', label: 'PRs', c: c)),
                      ],
                    ),
                  ],
                ),
              );
              }),

              const SizedBox(height: 18),
              const v.Label('Lifetime'),
              const SizedBox(height: 10),
              _LifetimeHero(
                totalVolume: totalVolume,
                totalSets: totalSets,
                totalMinutes: totalMinutes,
                c: c,
              ),

              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const v.Label('Achievements'),
                  GestureDetector(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const AchievementsScreen()),
                      );
                    },
                    child: Builder(builder: (ctx) {
                      final vc = VeltColors.of(ctx);
                      return Row(
                        children: [
                          Text(
                            '${AchievementService.unlockedCount()} / ${AchievementService.catalogue.length}',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.4,
                              color: vc.gold,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(Icons.arrow_forward, size: 13, color: vc.gold),
                        ],
                      );
                    }),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // SVG badge strip â€” 5 most-relevant achievements
              SizedBox(
                height: 96,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _BadgeStripTile(
                      svgPath: 'assets/badges/consistency-1.svg',
                      title: 'On fire',
                      sub: '3-day streak',
                      unlocked: streak >= 3,
                    ),
                    _BadgeStripTile(
                      svgPath: 'assets/badges/power-3.svg',
                      title: 'PR Hunter',
                      sub: '5+ PRs',
                      unlocked: prCount >= 5,
                    ),
                    _BadgeStripTile(
                      svgPath: 'assets/badges/consistency-3.svg',
                      title: 'Consistent',
                      sub: '10 workouts',
                      unlocked: totalWorkouts >= 10,
                    ),
                    _BadgeStripTile(
                      svgPath: 'assets/badges/volume-3.svg',
                      title: 'Heavy lifter',
                      sub: '10k volume',
                      unlocked: totalVolume >= 10000,
                    ),
                    _BadgeStripTile(
                      svgPath: 'assets/badges/mastery-3.svg',
                      title: 'Marathon',
                      sub: '10h in gym',
                      unlocked: totalMinutes >= 600,
                    ),
                    const SizedBox(width: 4),
                  ],
                ),
              ),

              // â”€â”€ Pro upgrade card (Claude Design â€” always dark) â”€â”€â”€â”€
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color(0xFF08080A),
                  border: Border.all(color: const Color(0xFF221F26)),
                  borderRadius: BorderRadius.circular(VeltRadius.card),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFD97706).withValues(alpha: 0.18),
                      blurRadius: 32,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        // Gold V monogram
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: const Color(0xFFD97706),
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFD97706)
                                    .withValues(alpha: 0.4),
                                blurRadius: 14,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          alignment: Alignment.center,
                          child: const Text(
                            'V',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -1.2,
                              color: Color(0xFF0A0A0A),
                              height: 1,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              'VELT Â· PRO',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 2.4,
                                color: Color(0xFFD97706),
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Unlock everything.',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -0.6,
                                color: Color(0xFFF2EAD9),
                                height: 1,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'AI coach Â· Premium themes Â· Advanced analytics Â· Export Â· Plate math',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        color: const Color(0xFFA39A88),
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Gold CTA
                    Material(
                      color: const Color(0xFFD97706),
                      borderRadius: BorderRadius.circular(14),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const PaywallScreen()),
                        ),
                        child: Container(
                          height: 48,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFD97706)
                                    .withValues(alpha: 0.32),
                                blurRadius: 16,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          alignment: Alignment.center,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Text(
                                'See plans',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  color: Color(0xFF0A0A0A),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.2,
                                ),
                              ),
                              SizedBox(width: 6),
                              Icon(Icons.arrow_forward,
                                  size: 15, color: Color(0xFF0A0A0A)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),
              const v.Label('Account'),
              const SizedBox(height: 10),
              ValueListenableBuilder<VeltUser?>(
                valueListenable: AuthService.currentUser,
                builder: (_, user, __) {
                  if (user == null) {
                    return VeltRowCard(
                      icon: 'S',
                      title: 'Sign in to sync',
                      subtitle:
                          'Backup workouts, switch devices, never lose data',
                      trailing:
                          const VeltPill('Sign in', accent: true),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const AuthScreen()),
                      ),
                    );
                  }
                  final name =
                      user.displayName ?? user.email.split('@').first;
                  return Column(
                    children: [
                      VeltRowCard(
                        icon: name.characters.first.toUpperCase(),
                        title: name,
                        subtitle: user.email,
                        trailing: const VeltPill('Synced', success: true),
                      ),
                      const SizedBox(height: 8),
                      VeltRowCard(
                        icon: 'O',
                        title: 'Sign out',
                        subtitle: 'Keep local data, remove cloud session',
                        trailing: const VeltPill('Sign out'),
                        onTap: () async {
                          HapticFeedback.selectionClick();
                          await AuthService.signOut();
                          await ProService.logout();
                        },
                      ),
                    ],
                  );
                },
              ),

              // â”€â”€ WORKOUT â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
              // Merges old Preferences (theme, rest, unit) + Goals
              // (level, fitness goal, nutrition, RPE) into one section.
              const VeltSection(label: 'Workout'),
              VeltRowCard(
                icon: 'T',
                title: 'Theme',
                subtitle: themeName,
                trailing: const VeltPill('Edit'),
                onTap: onTheme,
              ),
              const SizedBox(height: 8),
              VeltRowCard(
                icon: 'R',
                title: 'Default rest timer',
                subtitle: '${PrefsService.restSecs} seconds',
                trailing: const VeltPill('Edit'),
                onTap: onRest,
              ),
              const SizedBox(height: 8),
              VeltRowCard(
                icon: 'K',
                title: 'Weight unit',
                subtitle: unit == 'kg' ? 'Kilograms' : 'Pounds',
                trailing: VeltPill(unit.toUpperCase(), success: true),
                onTap: () => onToggleUnit(unit == 'kg' ? 'lbs' : 'kg'),
              ),
              const SizedBox(height: 8),
              VeltRowCard(
                icon: 'L',
                title: 'Experience level',
                subtitle: PrefsService.experienceLevel,
                trailing: const VeltPill('Edit'),
                onTap: onLevel,
              ),
              const SizedBox(height: 8),
              VeltRowCard(
                icon: 'G',
                title: 'Fitness goal',
                subtitle: PrefsService.fitnessGoal,
                trailing: const VeltPill('Edit'),
                onTap: onGoal,
              ),
              const SizedBox(height: 8),
              VeltRowCard(
                icon: 'M',
                title: 'Nutrition targets',
                subtitle: 'Daily macro goals',
                trailing: const VeltPill('Edit'),
                onTap: onNutrition,
              ),
              const SizedBox(height: 8),
              StatefulBuilder(
                builder: (ctx, setLocal) {
                  final on = PrefsService.showRpe;
                  return VeltRowCard(
                    icon: 'E',
                    title: 'Show RPE per set',
                    subtitle: on
                        ? 'Tap RPE chip to set (6â€“10)'
                        : 'Track effort per set (advanced)',
                    trailing:
                        VeltPill(on ? 'ON' : 'OFF', accent: on),
                    onTap: () {
                      PrefsService.setShowRpe(!on);
                      setLocal(() {});
                      HapticFeedback.selectionClick();
                    },
                  );
                },
              ),

              // â”€â”€ NOTIFICATIONS â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
              const VeltSection(label: 'Notifications'),
              VeltRowCard(
                icon: 'N',
                title: 'Reminders',
                subtitle: 'Workouts, streak save, weekly digest',
                trailing: const VeltPill('Edit'),
                onTap: () {
                  HapticFeedback.selectionClick();
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const NotificationsScreen()),
                  );
                },
              ),

              // â”€â”€ DATA & ABOUT â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
              const VeltSection(label: 'Data & about'),
              VeltRowCard(
                icon: 'D',
                title: 'Export workouts',
                subtitle: ProService.isPro.value
                    ? 'CSV or JSON Â· full history'
                    : 'CSV or JSON Â· last 30 days (Pro = full)',
                trailing: const VeltPill('Share'),
                onTap: () => _showExportSheet(context),
              ),
              const SizedBox(height: 8),
              VeltRowCard(
                icon: 'i',
                title: 'About VELT',
                subtitle: 'Version, privacy, terms, disclaimer',
                trailing: const VeltPill('Open'),
                onTap: () {
                  HapticFeedback.selectionClick();
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AboutScreen()),
                  );
                },
              ),

              const VeltSection(label: 'Danger zone'),
              GestureDetector(
                onTap: onDelete,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 14),
                  decoration: BoxDecoration(
                    color: c.errorRose.withValues(alpha: .08),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(
                        color: c.errorRose.withValues(alpha: .32)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.delete_forever_rounded,
                          color: c.errorRose, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Delete all data',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            color: c.errorRose,
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      Icon(Icons.chevron_right_rounded,
                          color: c.errorRose, size: 18),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showExportSheet(BuildContext context) {
    final c = Theme.of(context).extension<AppColors>()!;
    HapticFeedback.selectionClick();
    ExportScope scope = ExportScope.all;
    ExportFormat format = ExportFormat.json;
    bool busy = false;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => Container(
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
            border: Border.all(color: c.divider),
          ),
          padding: EdgeInsets.fromLTRB(
              AppSpacing.screenH, 12, AppSpacing.screenH,
              MediaQuery.of(ctx).padding.bottom + 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: c.divider,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text('Export your data',
                  style: AppTypography.displayM(c.textPrimary)
                      .copyWith(fontSize: 22, letterSpacing: -0.4)),
              const SizedBox(height: 6),
              Text(
                ProService.isPro.value
                    ? 'Full history will be included.'
                    : 'Free export covers the last 30 days only.',
                style: AppTypography.bodyS(c.textSecondary)
                    .copyWith(fontSize: 13, height: 1.45),
              ),
              if (!ProService.isPro.value) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
                  decoration: BoxDecoration(
                    color: c.accentIron.withValues(alpha: 0.08),
                    border: Border.all(
                        color: c.accentIron.withValues(alpha: 0.35)),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: c.accentIron,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        alignment: Alignment.center,
                        child: Icon(Icons.lock_rounded,
                            size: 16, color: c.surface),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('PRO · FULL EXPORT',
                                style: TextStyle(
                                  fontFamily: 'IBM Plex Mono',
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.6,
                                  color: c.accentIron,
                                )),
                            const SizedBox(height: 2),
                            Text('Every set + meal · CSV + JSON · all-time',
                                style: AppTypography.bodyS(c.textPrimary)
                                    .copyWith(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      InkWell(
                        onTap: () {
                          Navigator.pop(ctx);
                          ProGate.upsell(context,
                              feature: ProFeature.fullExport);
                        },
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: c.accentIron,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text('Unlock',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                                color: c.surface,
                              )),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 18),
              _SheetLabel('Include', c: c),
              const SizedBox(height: 8),
              _SegTriple(
                items: const ['Workouts', 'Nutrition', 'Everything'],
                selectedIndex: scope == ExportScope.workouts
                    ? 0
                    : scope == ExportScope.nutrition
                        ? 1
                        : 2,
                onSelect: (i) => setLocal(() => scope = i == 0
                    ? ExportScope.workouts
                    : i == 1
                        ? ExportScope.nutrition
                        : ExportScope.all),
                c: c,
              ),
              const SizedBox(height: 16),
              _SheetLabel('Format', c: c),
              const SizedBox(height: 8),
              _SegTriple(
                items: const ['JSON', 'CSV'],
                selectedIndex: format == ExportFormat.json ? 0 : 1,
                onSelect: (i) => setLocal(() =>
                    format = i == 0 ? ExportFormat.json : ExportFormat.csv),
                c: c,
              ),
              const SizedBox(height: 20),
              VeltButton(
                label: busy ? 'Buildingâ€¦' : 'Export & share',
                onTap: busy
                    ? null
                    : () async {
                        setLocal(() => busy = true);
                        final path = await ExportService.export(
                          scope: scope,
                          format: format,
                          proUnlocked: ProService.isPro.value,
                        );
                        if (!ctx.mounted) return;
                        setLocal(() => busy = false);
                        if (path == null) {
                          VeltSnack.show(ctx, 'No data to export yet.',
                              kind: VeltSnackKind.warning);
                        } else {
                          Navigator.pop(ctx);
                          VeltSnack.show(context, 'Exported. Shared.',
                              kind: VeltSnackKind.success);
                        }
                      },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _editName(BuildContext context) async {
    final c = Theme.of(context).extension<AppColors>()!;
    final ctrl = TextEditingController(text: PrefsService.displayName);
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: c.surfaceElevated,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg)),
        title: Text('Display name',
            style: AppTypography.titleM(c.textPrimary)),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          maxLength: 20,
          decoration: const InputDecoration(hintText: 'Your name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel',
                style: AppTypography.bodyM(c.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: Text('Save',
                style: AppTypography.bodyM(c.accentIron)
                    .copyWith(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
    if (result != null && result.isNotEmpty) {
      await PrefsService.setDisplayName(result);
      if (context.mounted) {
        (context as Element).markNeedsBuild();
      }
    }
  }
}

String _shortVol(double v) {
  if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}M';
  if (v >= 1000) return '${(v / 1000).toStringAsFixed(1)}k';
  return v.toStringAsFixed(0);
}

class _LifetimeHero extends StatelessWidget {
  const _LifetimeHero({
    required this.totalVolume,
    required this.totalSets,
    required this.totalMinutes,
    required this.c,
  });
  final double totalVolume;
  final int totalSets;
  final int totalMinutes;
  final AppColors c;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      decoration: BoxDecoration(
        color: c.surfaceElevated,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: c.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Hero number â€” animated count up
          Text(
            'VOLUME LIFTED',
            style: TextStyle(
              fontFamily: 'Inter',
              color: c.textTertiary,
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.4,
            ),
          ),
          const SizedBox(height: 4),
          AnimatedCounter(
            value: totalVolume,
            style: AppTypography.display2XL(c.textPrimary),
            format: (n) {
              final v = n.toDouble();
              if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}M';
              if (v >= 1000) return '${(v / 1000).toStringAsFixed(1)}k';
              return v.toStringAsFixed(0);
            },
            suffix: ' kg',
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _MiniLifetimeStat(
                  label: 'Sets done',
                  value: totalSets,
                  format: (n) => n.round().toString(),
                  c: c,
                ),
              ),
              Container(width: 1, height: 36, color: c.divider),
              Expanded(
                child: _MiniLifetimeStat(
                  label: 'Time in gym',
                  value: totalMinutes ~/ 60,
                  format: (n) => '${n.round()}h',
                  c: c,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniLifetimeStat extends StatelessWidget {
  const _MiniLifetimeStat({
    required this.label,
    required this.value,
    required this.format,
    required this.c,
  });
  final String label;
  final num value;
  final String Function(num) format;
  final AppColors c;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          AnimatedCounter(
            value: value,
            format: format,
            style: TextStyle(
              fontFamily: 'Inter',
              color: c.textPrimary,
              fontSize: 24,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.5,
              height: 1.0,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label.toUpperCase(),
            style: TextStyle(
              fontFamily: 'Inter',
              color: c.textTertiary,
              fontSize: 9.5,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _SheetLabel extends StatelessWidget {
  const _SheetLabel(this.text, {required this.c});
  final String text;
  final AppColors c;
  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: TextStyle(
        fontFamily: 'Inter',
        color: c.textSecondary,
        fontSize: 10,
        fontWeight: FontWeight.w900,
        letterSpacing: 1.4,
      ),
    );
  }
}

class _SegTriple extends StatelessWidget {
  const _SegTriple({
    required this.items,
    required this.selectedIndex,
    required this.onSelect,
    required this.c,
  });
  final List<String> items;
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final AppColors c;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: c.surfaceElevated,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: c.divider),
      ),
      child: Row(
        children: [
          for (int i = 0; i < items.length; i++)
            Expanded(
              child: GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  onSelect(i);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  decoration: BoxDecoration(
                    color: i == selectedIndex
                        ? c.accentIron
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(AppRadius.xs),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    items[i],
                    style: TextStyle(
                      fontFamily: 'Inter',
                      color: i == selectedIndex
                          ? (c.accentIron.computeLuminance() > .55
                              ? c.ink
                              : Colors.white)
                          : c.textSecondary,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// Level â†’ tier insignia SVG path
String _insigniaPathForLevel(VeltLevel level) {
  const names = ['rookie', 'apprentice', 'adept', 'veteran', 'master', 'champion', 'mythic'];
  const levelNames = ['Rookie', 'Trainee', 'Lifter', 'Athlete', 'Beast', 'Legend', 'Mythic'];
  final idx = levelNames.indexOf(level.name);
  final tier = (idx < 0 ? 0 : idx) + 1;
  final name = names[idx < 0 ? 0 : idx];
  return 'assets/insignia/tier-$tier-$name.svg';
}

int _levelIndex(VeltLevel level) {
  const levelNames = ['Rookie', 'Trainee', 'Lifter', 'Athlete', 'Beast', 'Legend', 'Mythic'];
  return levelNames.indexOf(level.name) + 1;
}

String _formatVol(num v) {
  if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}M';
  if (v >= 1000) return '${(v / 1000).toStringAsFixed(v >= 10000 ? 0 : 1)}k';
  return v.toStringAsFixed(0);
}

class _ProfileTierPill extends StatelessWidget {
  final bool isPro;
  const _ProfileTierPill({required this.isPro});
  @override
  Widget build(BuildContext context) {
    final c = VeltColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isPro ? c.gold : Colors.transparent,
        border: isPro ? null : Border.all(color: c.line),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        isPro ? 'PRO' : 'FREE',
        style: TextStyle(
          fontFamily: 'Inter',
          fontSize: 10,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.8,
          color: isPro ? c.goldInk : c.inkDim,
        ),
      ),
    );
  }
}

class _ProfileStat extends StatelessWidget {
  const _ProfileStat({
    required this.value,
    required this.label,
    required this.c,
  });
  final String value;
  final String label;
  final AppColors c;
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: TextStyle(
            fontFamily: 'Inter',
            color: c.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.w900,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Inter',
            color: c.textTertiary,
            fontSize: 9.5,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.2,
          ),
        ),
      ],
    );
  }
}

// Claude Design badge strip tile â€” uses SVG badge, dim+grey-scale when locked
class _BadgeStripTile extends StatelessWidget {
  final String svgPath;
  final String title;
  final String sub;
  final bool unlocked;
  const _BadgeStripTile({
    required this.svgPath,
    required this.title,
    required this.sub,
    required this.unlocked,
  });

  @override
  Widget build(BuildContext context) {
    final vc = VeltColors.of(context);
    return Container(
      width: 110,
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
      decoration: BoxDecoration(
        color: vc.paper,
        border: Border.all(
          color: unlocked ? vc.gold.withValues(alpha: 0.5) : vc.line,
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 38,
            height: 38,
            child: ColorFiltered(
              colorFilter: unlocked
                  ? const ColorFilter.mode(Colors.transparent, BlendMode.dst)
                  : const ColorFilter.matrix(<double>[
                      0.33, 0.33, 0.33, 0, 0,
                      0.33, 0.33, 0.33, 0, 0,
                      0.33, 0.33, 0.33, 0, 0,
                      0, 0, 0, 0.32, 0,
                    ]),
              child: SvgPicture.asset(svgPath),
            ),
          ),
          const Spacer(),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.2,
              color: unlocked ? vc.ink : vc.inkDim,
            ),
          ),
          const SizedBox(height: 1),
          Text(
            sub,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
              color: vc.inkMute,
            ),
          ),
        ],
      ),
    );
  }
}

class _Achievement extends StatelessWidget {
  const _Achievement({
    required this.icon,
    required this.title,
    required this.sub,
    required this.unlocked,
    required this.c,
  });
  final IconData icon;
  final String title;
  final String sub;
  final bool unlocked;
  final AppColors c;
  @override
  Widget build(BuildContext context) {
    final color = unlocked ? c.accentIron : c.textTertiary;
    return Container(
      width: 100,
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: c.surfaceElevated,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: unlocked
              ? c.accentIron.withValues(alpha: .35)
              : c.divider,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: color.withValues(alpha: unlocked ? .18 : .08),
              borderRadius: BorderRadius.circular(8),
            ),
            alignment: Alignment.center,
            child: Icon(icon, color: color, size: 16),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Inter',
                  color: unlocked ? c.textPrimary : c.textSecondary,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                sub,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Inter',
                  color: c.textTertiary,
                  fontSize: 9.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AboutRow extends StatelessWidget {
  const _AboutRow({required this.label, required this.value, required this.c});
  final String label;
  final String value;
  final AppColors c;
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(label,
              style: TextStyle(
                fontFamily: 'Inter',
                color: c.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              )),
        ),
        Text(value,
            style: TextStyle(
              fontFamily: 'Inter',
              color: c.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w900,
              fontFeatures: const [FontFeature.tabularFigures()],
            )),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label, required this.c});
  final String label;
  final AppColors c;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 10),
      child: Text(
        label,
        style: AppTypography.caption(c.textSecondary).copyWith(
          fontWeight: FontWeight.w700,
          fontSize: 11,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

// â”€â”€ Section card â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.c, required this.children});
  final AppColors c;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: c.surfaceElevated,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: c.divider.withValues(alpha: 0.5)),
      ),
      clipBehavior: Clip.hardEdge,
      child: Column(children: children),
    );
  }
}

// â”€â”€ Setting row â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _SettingRow extends StatefulWidget {
  const _SettingRow({
    required this.label,
    required this.c,
    this.value,
    this.rightWidget,
    this.chevron = false,
    this.danger = false,
    this.isLast = false,
    this.onTap,
  });
  final String label;
  final String? value;
  final Widget? rightWidget;
  final bool chevron;
  final bool danger;
  final bool isLast;
  final VoidCallback? onTap;
  final AppColors c;

  @override
  State<_SettingRow> createState() => _SettingRowState();
}

class _SettingRowState extends State<_SettingRow> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final c = widget.c;
    return GestureDetector(
      onTapDown: (_) =>
          widget.onTap != null ? setState(() => _pressed = true) : null,
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: _pressed ? c.surfaceHigh : Colors.transparent,
          border: widget.isLast
              ? null
              : Border(
                  bottom: BorderSide(
                    color: c.divider.withValues(alpha: 0.5),
                    width: 0.5,
                  ),
                ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.label,
                    style: AppTypography.bodyM(
                      widget.danger ? c.errorRose : c.textPrimary,
                    ).copyWith(
                      fontWeight: FontWeight.w500,
                      fontSize: 14,
                      letterSpacing: -0.05,
                    ),
                  ),
                  if (widget.value != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      widget.value!,
                      style: AppTypography.bodyS(c.textTertiary)
                          .copyWith(fontSize: 11),
                    ),
                  ],
                ],
              ),
            ),
            if (widget.rightWidget != null) widget.rightWidget!,
            if (widget.chevron)
              Padding(
                padding: const EdgeInsets.only(left: 6),
                child: Icon(Icons.chevron_right_rounded,
                    size: 16, color: c.textTertiary),
              ),
          ],
        ),
      ),
    );
  }
}

// â”€â”€ Small widgets â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _ThemeDot extends StatelessWidget {
  const _ThemeDot(
      {required this.color, required this.outline, required this.ring});
  final Color color;
  final Color outline;
  final Color ring;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        border: Border.all(color: outline, width: 2),
        boxShadow: [
          BoxShadow(
            color: ring.withValues(alpha: 0.8),
            blurRadius: 0,
            spreadRadius: 1,
          ),
        ],
      ),
    );
  }
}

class _GoalPill extends StatelessWidget {
  const _GoalPill({required this.goal, required this.c});
  final String goal;
  final AppColors c;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: c.accentIron.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Text(
        goal,
        style: AppTypography.caption(c.accentIron)
            .copyWith(fontSize: 11, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _ComingSoonPill extends StatelessWidget {
  const _ComingSoonPill({required this.c});
  final AppColors c;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: 0.6,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: c.surfaceHigh,
          borderRadius: BorderRadius.circular(AppRadius.full),
          border: Border.all(color: c.divider.withValues(alpha: 0.5)),
        ),
        child: Text(
          'Coming Soon',
          style: AppTypography.caption(c.textTertiary).copyWith(fontSize: 10),
        ),
      ),
    );
  }
}

class _UnitToggle extends StatelessWidget {
  const _UnitToggle(
      {required this.selected, required this.onSelect, required this.c});
  final String selected;
  final ValueChanged<String> onSelect;
  final AppColors c;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: c.surfaceHigh,
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(color: c.divider.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: ['kg', 'lbs'].map((u) {
          final active = selected == u;
          return GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              onSelect(u);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: active ? c.accentIron : Colors.transparent,
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
              child: Text(
                u,
                style: AppTypography.bodyS(
                  active ? Colors.white : c.textTertiary,
                ).copyWith(fontWeight: FontWeight.w700, fontSize: 11),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•
//  SHEETS
// â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•

// â”€â”€ Rest Timer Sheet â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

// â”€â”€ Sheet handle â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _SheetHandle extends StatelessWidget {
  const _SheetHandle({required this.c});
  final AppColors c;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 36,
        height: 4,
        decoration: BoxDecoration(
          color: c.divider,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}

// â”€â”€ Mini stat (header strip) â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.label,
    required this.value,
    required this.c,
    this.isLast = false,
  });
  final String label;
  final String value;
  final AppColors c;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        margin: EdgeInsets.only(right: isLast ? 0 : 8),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        decoration: BoxDecoration(
          color: c.surfaceElevated,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          border: Border.all(color: c.divider.withValues(alpha: 0.5)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: c.textPrimary,
                letterSpacing: -0.5,
                height: 1,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style:
                  AppTypography.caption(c.textTertiary).copyWith(fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }
}

// â”€â”€ VELT Pro card (standalone promo, top of list) â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _VeltProCard extends StatefulWidget {
  const _VeltProCard({required this.c});
  final AppColors c;

  @override
  State<_VeltProCard> createState() => _VeltProCardState();
}

class _VeltProCardState extends State<_VeltProCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final c = widget.c;
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const PaywallScreen()),
      ),
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 100),
        opacity: _pressed ? 0.8 : 1.0,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: c.surfaceElevated,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: c.accentIron.withValues(alpha: 0.35)),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                c.accentIron.withValues(alpha: 0.06),
                c.surfaceElevated,
              ],
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: c.accentIron.withValues(alpha: 0.15),
                ),
                child: Icon(Icons.bolt_rounded, size: 20, color: c.accentIron),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'VELT Pro',
                      style: AppTypography.titleM(c.textPrimary).copyWith(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.2),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Premium themes, advanced analytics & more.',
                      style: AppTypography.bodyS(c.textSecondary)
                          .copyWith(fontSize: 11, height: 1.4),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.chevron_right_rounded,
                  size: 18, color: c.accentIron.withValues(alpha: 0.7)),
            ],
          ),
        ),
      ),
    );
  }
}

// â”€â”€ Theme Card (horizontal list item) â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _ThemeCard extends StatelessWidget {
  const _ThemeCard({
    required this.preview,
    required this.active,
    required this.locked,
    required this.c,
    required this.onTap,
  });
  final _ThemePreview preview;
  final bool active;
  final bool locked;
  final AppColors c;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: c.surfaceHigh,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: active ? c.accentIron : c.divider.withValues(alpha: 0.5),
            width: active ? 1.5 : 0.5,
          ),
        ),
        child: Row(
          children: [
            // 64Ã—64 preview swatch
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: preview.bg,
                borderRadius: BorderRadius.circular(AppRadius.sm),
                border: Border.all(
                    color: preview.dividerColor.withValues(alpha: 0.8),
                    width: 0.5),
              ),
              child: Stack(
                children: [
                  Positioned(
                    top: 8,
                    left: 6,
                    right: 6,
                    child: Container(
                      height: 14,
                      decoration: BoxDecoration(
                        color: preview.card,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 26,
                    left: 6,
                    child: Container(
                      width: 28,
                      height: 8,
                      decoration: BoxDecoration(
                        color: preview.card.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 8,
                    left: 6,
                    child: Container(
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: preview.accent,
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 14,
                    right: 6,
                    child: Container(
                      width: 22,
                      height: 6,
                      decoration: BoxDecoration(
                        color: preview.accent.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        preview.name,
                        style: AppTypography.titleM(c.textPrimary)
                            .copyWith(fontSize: 14, letterSpacing: -0.1),
                      ),
                      if (locked) ...[
                        const SizedBox(width: 6),
                        Icon(Icons.lock_outline_rounded,
                            size: 12, color: c.textTertiary),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    preview.description,
                    style: AppTypography.bodyS(c.textTertiary)
                        .copyWith(fontSize: 11, height: 1.4),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            // Trailing
            if (active)
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: c.accentIron,
                ),
                child: const Icon(Icons.check_rounded,
                    size: 12, color: Colors.white),
              )
            else if (locked)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: c.accentIron.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
                child: Text('PRO',
                    style: AppTypography.caption(c.accentIron).copyWith(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5)),
              ),
          ],
        ),
      ),
    );
  }
}
