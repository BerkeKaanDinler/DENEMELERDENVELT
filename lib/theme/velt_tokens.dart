// VELT Premium Redesign — Design Token resolver.
// Claude Design'ın handoff PDF'inden alındı (Iron Dark + Warm Paper).
// Mevcut AppColors sistemini KIRMADAN yan yana yaşar.
// Yeni widget'lar VeltColors.of(context) ile bunu kullanır.

import 'package:flutter/material.dart';
import 'app_colors.dart';

class VeltDark {
  static const bg      = Color(0xFF08080A);
  static const bg2     = Color(0xFF0F0E10);
  static const paper   = Color(0xFF16141A);
  static const paperHi = Color(0xFF1C1A20);
  static const ink     = Color(0xFFF2EAD9);
  static const inkDim  = Color(0xFFA39A88);
  static const inkMute = Color(0xFF5C5648);
  static const line    = Color(0xFF221F26);
  static const lineHi  = Color(0xFF2E2A33);
  static const gold    = Color(0xFFD97706);
  static const goldHi  = Color(0xFFF59E0B);
  static const goldInk = Color(0xFF0A0A0A);
  static const danger  = Color(0xFFE2533C);
}

class VeltPaper {
  static const bg      = Color(0xFFF2EAD9);
  static const bg2     = Color(0xFFEFE6D2);
  static const paper   = Color(0xFFFBF5E8);
  static const paperHi = Color(0xFFFFFBF1);
  static const ink     = Color(0xFF161310);
  static const inkDim  = Color(0xFF6B5F4C);
  static const inkMute = Color(0xFFA39078);
  static const line    = Color(0xFFE0D5BC);
  static const lineHi  = Color(0xFFCFC2A6);
  static const gold    = Color(0xFFB45309);
  static const goldHi  = Color(0xFF92400E);
  static const goldInk = Color(0xFFFFF9EC);
  static const danger  = Color(0xFF9A2A1A);
}

class VeltCourtGreen {
  static const bg      = Color(0xFF0A1812);
  static const bg2     = Color(0xFF0F2018);
  static const paper   = Color(0xFF13281E);
  static const paperHi = Color(0xFF1A3528);
  static const ink     = Color(0xFFE8F0E4);
  static const inkDim  = Color(0xFF8FA395);
  static const inkMute = Color(0xFF4D5F54);
  static const line    = Color(0xFF1F3D2F);
  static const lineHi  = Color(0xFF2A4D3C);
  static const gold    = Color(0xFFA3E635);
  static const goldHi  = Color(0xFFBEF264);
  static const goldInk = Color(0xFF0A1812);
  static const danger  = Color(0xFFEF4444);
}

class VeltBoneWhite {
  static const bg      = Color(0xFFFAFAF7);
  static const bg2     = Color(0xFFF4F3EE);
  static const paper   = Color(0xFFFFFFFF);
  static const paperHi = Color(0xFFFFFFFF);
  static const ink     = Color(0xFF0A0908);
  static const inkDim  = Color(0xFF57534E);
  static const inkMute = Color(0xFFA8A29E);
  static const line    = Color(0xFFE7E5E0);
  static const lineHi  = Color(0xFFD6D3CD);
  static const gold    = Color(0xFFDC2626);
  static const goldHi  = Color(0xFFB91C1C);
  static const goldInk = Color(0xFFFFFFFF);
  static const danger  = Color(0xFFB91C1C);
}

class VeltCobaltSteel {
  static const bg      = Color(0xFF0A1226);
  static const bg2     = Color(0xFF0F1A33);
  static const paper   = Color(0xFF131F3D);
  static const paperHi = Color(0xFF1A2A4D);
  static const ink     = Color(0xFFE4ECF7);
  static const inkDim  = Color(0xFF93A4C2);
  static const inkMute = Color(0xFF4D5C7A);
  static const line    = Color(0xFF1F3055);
  static const lineHi  = Color(0xFF2A3F6B);
  static const gold    = Color(0xFF3B82F6);
  static const goldHi  = Color(0xFF60A5FA);
  static const goldInk = Color(0xFFFFFFFF);
  static const danger  = Color(0xFFEF4444);
}

class VeltColors {
  final Color bg, bg2, paper, paperHi, ink, inkDim, inkMute;
  final Color line, lineHi, gold, goldHi, goldInk, danger;

  const VeltColors._({
    required this.bg, required this.bg2, required this.paper,
    required this.paperHi, required this.ink, required this.inkDim,
    required this.inkMute, required this.line, required this.lineHi,
    required this.gold, required this.goldHi, required this.goldInk,
    required this.danger,
  });

  static const dark = VeltColors._(
    bg: VeltDark.bg, bg2: VeltDark.bg2, paper: VeltDark.paper,
    paperHi: VeltDark.paperHi, ink: VeltDark.ink, inkDim: VeltDark.inkDim,
    inkMute: VeltDark.inkMute, line: VeltDark.line, lineHi: VeltDark.lineHi,
    gold: VeltDark.gold, goldHi: VeltDark.goldHi, goldInk: VeltDark.goldInk,
    danger: VeltDark.danger,
  );

  static const paperColors = VeltColors._(
    bg: VeltPaper.bg, bg2: VeltPaper.bg2, paper: VeltPaper.paper,
    paperHi: VeltPaper.paperHi, ink: VeltPaper.ink, inkDim: VeltPaper.inkDim,
    inkMute: VeltPaper.inkMute, line: VeltPaper.line, lineHi: VeltPaper.lineHi,
    gold: VeltPaper.gold, goldHi: VeltPaper.goldHi, goldInk: VeltPaper.goldInk,
    danger: VeltPaper.danger,
  );

  static const court = VeltColors._(
    bg: VeltCourtGreen.bg, bg2: VeltCourtGreen.bg2, paper: VeltCourtGreen.paper,
    paperHi: VeltCourtGreen.paperHi, ink: VeltCourtGreen.ink,
    inkDim: VeltCourtGreen.inkDim, inkMute: VeltCourtGreen.inkMute,
    line: VeltCourtGreen.line, lineHi: VeltCourtGreen.lineHi,
    gold: VeltCourtGreen.gold, goldHi: VeltCourtGreen.goldHi,
    goldInk: VeltCourtGreen.goldInk, danger: VeltCourtGreen.danger,
  );

  static const bone = VeltColors._(
    bg: VeltBoneWhite.bg, bg2: VeltBoneWhite.bg2, paper: VeltBoneWhite.paper,
    paperHi: VeltBoneWhite.paperHi, ink: VeltBoneWhite.ink,
    inkDim: VeltBoneWhite.inkDim, inkMute: VeltBoneWhite.inkMute,
    line: VeltBoneWhite.line, lineHi: VeltBoneWhite.lineHi,
    gold: VeltBoneWhite.gold, goldHi: VeltBoneWhite.goldHi,
    goldInk: VeltBoneWhite.goldInk, danger: VeltBoneWhite.danger,
  );

  static const cobalt = VeltColors._(
    bg: VeltCobaltSteel.bg, bg2: VeltCobaltSteel.bg2, paper: VeltCobaltSteel.paper,
    paperHi: VeltCobaltSteel.paperHi, ink: VeltCobaltSteel.ink,
    inkDim: VeltCobaltSteel.inkDim, inkMute: VeltCobaltSteel.inkMute,
    line: VeltCobaltSteel.line, lineHi: VeltCobaltSteel.lineHi,
    gold: VeltCobaltSteel.gold, goldHi: VeltCobaltSteel.goldHi,
    goldInk: VeltCobaltSteel.goldInk, danger: VeltCobaltSteel.danger,
  );

  /// Resolve current Velt palette via the active theme's stable
  /// `AppColors.themeId`. This is the single source of truth for theme
  /// identity — keying off `themeId` instead of accent colors removes
  /// the brittleness flagged in the May 2026 audit (palettes used to be
  /// matched by hex; any accent tweak would silently fall back to dark).
  static VeltColors of(BuildContext context) {
    final ext = Theme.of(context).extension<AppColors>();
    return forId(ext?.themeId);
  }

  /// Pure resolver — useful in tests or anywhere a BuildContext is unavailable.
  static VeltColors forId(String? id) {
    switch (id) {
      case 'court':
        return court;
      case 'bone':
        return bone;
      case 'cobalt':
        return cobalt;
      case 'paper':
        return paperColors;
      case 'iron':
      default:
        return dark;
    }
  }
}
