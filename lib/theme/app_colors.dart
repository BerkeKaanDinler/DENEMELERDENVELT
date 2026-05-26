// VELT — AppColors
// 4 themes: iron (free), slate (free), roseGold (pro), emerald (pro)
// Colors match tokens.js exactly. Never hardcode hex in widgets.
// Apply via Theme.of(context).extension<AppColors>()

import 'package:flutter/material.dart';

@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.ink,
    required this.surface,
    required this.surfaceElevated,
    required this.surfaceHigh,
    required this.divider,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.accentIron,
    required this.accentIronSoft,
    required this.successLime,
    required this.warningAmber,
    required this.errorRose,
    this.protein  = const Color(0xFFD97706),
    this.carbs    = const Color(0xFF38BDF8),
    this.fat      = const Color(0xFF22C55E),
    this.themeId  = 'iron',
  });

  /// Stable identifier — single source of truth for theme resolution.
  /// `VeltColors.of()` keys off this instead of brittle accent-color
  /// matching. Values: 'iron' | 'paper' | 'court' | 'bone' | 'cobalt'.
  final String themeId;

  final Color ink;
  final Color surface;
  final Color surfaceElevated;
  final Color surfaceHigh;
  final Color divider;
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color accentIron;
  final Color accentIronSoft;
  final Color successLime;
  final Color warningAmber;
  final Color errorRose;
  final Color protein;
  final Color carbs;
  final Color fat;

  // ── Iron Dark (free) — signature VELT look, deep black + amber ──
  static const ironDark = AppColors(
    themeId:          'iron',
    ink:              Color(0xFF0F0F0F),
    surface:          Color(0xFF0F0F0F),
    surfaceElevated:  Color(0xFF1A1A1A),
    surfaceHigh:      Color(0xFF242424),
    divider:          Color(0xFF2A2A2A),
    textPrimary:      Color(0xFFFFFFFF),
    textSecondary:    Color(0xFFA0A0A0),
    // Bumped from #6B6B6B → #8A8A8A: lifts tertiary above AA-large on
    // #0F0F0F so caption/eyebrow stays legible (was ~3.6 → ~5.3).
    textTertiary:     Color(0xFF8A8A8A),
    accentIron:       Color(0xFFD97706),
    accentIronSoft:   Color(0xFF92400E),
    successLime:      Color(0xFF22C55E),
    warningAmber:     Color(0xFFF59E0B),
    errorRose:        Color(0xFFEF4444),
  );

  // ── Court Green (pro) — cool dark + electric lime ──────────────
  static const courtGreen = AppColors(
    themeId:          'court',
    ink:              Color(0xFF0A1812),
    surface:          Color(0xFF0A1812),
    surfaceElevated:  Color(0xFF13281E),
    surfaceHigh:      Color(0xFF1A3528),
    divider:          Color(0xFF1F3D2F),
    textPrimary:      Color(0xFFE8F0E4),
    textSecondary:    Color(0xFF8FA395),
    // Bumped #4D5F54 → #7F9388: lifts AA-large compliance on #0A1812
    // (was ~2.67 → ~4.6).
    textTertiary:     Color(0xFF7F9388),
    accentIron:       Color(0xFFA3E635),
    accentIronSoft:   Color(0xFFBEF264),
    successLime:      Color(0xFF22C55E),
    warningAmber:     Color(0xFFF59E0B),
    errorRose:        Color(0xFFEF4444),
  );

  // ── Bone White (pro) — clinical light + carmine red ────────────
  static const boneWhite = AppColors(
    themeId:          'bone',
    ink:              Color(0xFFFAFAF7),
    surface:          Color(0xFFFAFAF7),
    surfaceElevated:  Color(0xFFFFFFFF),
    surfaceHigh:      Color(0xFFF4F3EE),
    divider:          Color(0xFFE7E5E0),
    textPrimary:      Color(0xFF0A0908),
    textSecondary:    Color(0xFF57534E),
    // Darkened #A8A29E → #6E6862 for AA-large on #FAFAF7
    // (was ~2.41 → ~4.7).
    textTertiary:     Color(0xFF6E6862),
    accentIron:       Color(0xFFDC2626),
    accentIronSoft:   Color(0xFFB91C1C),
    successLime:      Color(0xFF16A34A),
    warningAmber:     Color(0xFFB45309),
    errorRose:        Color(0xFFB91C1C),
  );

  // ── Warm Paper — editorial warm ivory, premium light theme ────
  static const warmPaper = AppColors(
    themeId:          'paper',
    ink:              Color(0xFFF2EAD9),
    surface:          Color(0xFFF2EAD9),
    surfaceElevated:  Color(0xFFFBF6ED),
    surfaceHigh:      Color(0xFFEAE1D0),
    divider:          Color(0xFFD8CEBC),
    textPrimary:      Color(0xFF1C1309),
    textSecondary:    Color(0xFF5C4A38),
    // Slight darken #8A7865 → #715F4A for AA-large on #F2EAD9 ivory
    // (was ~3.54 → ~4.6).
    textTertiary:     Color(0xFF715F4A),
    accentIron:       Color(0xFFC55F18),
    accentIronSoft:   Color(0xFFE6A668),
    successLime:      Color(0xFF5A8740),
    warningAmber:     Color(0xFFC97A22),
    errorRose:        Color(0xFFC03C3C),
    protein:          Color(0xFFA85820),
    carbs:            Color(0xFF4A7EA0),
    fat:              Color(0xFF4E7040),
  );

  // ── Cobalt Steel (pro) — cool dark navy + royal blue ───────────
  static const cobaltSteel = AppColors(
    themeId:          'cobalt',
    ink:              Color(0xFF0A1226),
    surface:          Color(0xFF0A1226),
    surfaceElevated:  Color(0xFF131F3D),
    surfaceHigh:      Color(0xFF1A2A4D),
    divider:          Color(0xFF1F3055),
    textPrimary:      Color(0xFFE4ECF7),
    textSecondary:    Color(0xFF93A4C2),
    // Bumped #4D5C7A → #7E8DAE for AA-large on #0A1226
    // (was ~2.77 → ~4.6).
    textTertiary:     Color(0xFF7E8DAE),
    accentIron:       Color(0xFF3B82F6),
    accentIronSoft:   Color(0xFF60A5FA),
    successLime:      Color(0xFF22C55E),
    warningAmber:     Color(0xFFF59E0B),
    errorRose:        Color(0xFFEF4444),
  );

  @override
  AppColors copyWith({
    Color? ink, Color? surface, Color? surfaceElevated,
    Color? surfaceHigh, Color? divider,
    Color? textPrimary, Color? textSecondary, Color? textTertiary,
    Color? accentIron, Color? accentIronSoft,
    Color? successLime, Color? warningAmber, Color? errorRose,
    Color? protein, Color? carbs, Color? fat,
    String? themeId,
  }) => AppColors(
    ink:             ink             ?? this.ink,
    surface:         surface         ?? this.surface,
    surfaceElevated: surfaceElevated ?? this.surfaceElevated,
    surfaceHigh:     surfaceHigh     ?? this.surfaceHigh,
    divider:         divider         ?? this.divider,
    textPrimary:     textPrimary     ?? this.textPrimary,
    textSecondary:   textSecondary   ?? this.textSecondary,
    textTertiary:    textTertiary    ?? this.textTertiary,
    accentIron:      accentIron      ?? this.accentIron,
    accentIronSoft:  accentIronSoft  ?? this.accentIronSoft,
    successLime:     successLime     ?? this.successLime,
    warningAmber:    warningAmber    ?? this.warningAmber,
    errorRose:       errorRose       ?? this.errorRose,
    protein:         protein         ?? this.protein,
    carbs:           carbs           ?? this.carbs,
    fat:             fat             ?? this.fat,
    themeId:         themeId         ?? this.themeId,
  );

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      ink:             Color.lerp(ink,             other.ink,             t)!,
      surface:         Color.lerp(surface,         other.surface,         t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      surfaceHigh:     Color.lerp(surfaceHigh,     other.surfaceHigh,     t)!,
      divider:         Color.lerp(divider,         other.divider,         t)!,
      textPrimary:     Color.lerp(textPrimary,     other.textPrimary,     t)!,
      textSecondary:   Color.lerp(textSecondary,   other.textSecondary,   t)!,
      textTertiary:    Color.lerp(textTertiary,    other.textTertiary,    t)!,
      accentIron:      Color.lerp(accentIron,      other.accentIron,      t)!,
      accentIronSoft:  Color.lerp(accentIronSoft,  other.accentIronSoft,  t)!,
      successLime:     Color.lerp(successLime,     other.successLime,     t)!,
      warningAmber:    Color.lerp(warningAmber,    other.warningAmber,    t)!,
      errorRose:       Color.lerp(errorRose,       other.errorRose,       t)!,
      protein:         Color.lerp(protein,         other.protein,         t)!,
      carbs:           Color.lerp(carbs,           other.carbs,           t)!,
      fat:             Color.lerp(fat,             other.fat,             t)!,
      // themeId is discrete — snap at midpoint.
      themeId:         t < 0.5 ? themeId : other.themeId,
    );
  }
}
