// VELT type scale — Claude Design handoff.
// Display: Inter Tight · UI: Inter · Label/Number: IBM Plex Mono.
//
// Fonts are loaded via google_fonts at runtime (preloaded in main()).
// Once GoogleFonts.pendingFonts() resolves, raw `fontFamily: '...'`
// lookups inside TextStyle work because google_fonts registers each
// loaded face under its canonical family name. Falls back silently to
// Inter when offline on first launch.

import 'dart:ui';
import 'package:flutter/material.dart';

class VeltType {
  static const _interTight = 'Inter Tight';
  static const _inter = 'Inter';
  static const _mono = 'IBM Plex Mono';

  static const tabular = [FontFeature.tabularFigures()];

  static const display = TextStyle(
    fontFamily: _interTight, fontWeight: FontWeight.w800,
    fontSize: 56, height: 0.92, letterSpacing: -2.5,
  );
  static const title1 = TextStyle(
    fontFamily: _interTight, fontWeight: FontWeight.w800,
    fontSize: 44, height: 0.95, letterSpacing: -1.76,
  );
  static const title2 = TextStyle(
    fontFamily: _interTight, fontWeight: FontWeight.w700,
    fontSize: 28, height: 1.05, letterSpacing: -0.84,
  );
  static const title3 = TextStyle(
    fontFamily: _interTight, fontWeight: FontWeight.w700,
    fontSize: 18, height: 1.1, letterSpacing: -0.36,
  );
  static const numXL = TextStyle(
    fontFamily: _interTight, fontWeight: FontWeight.w800,
    fontSize: 72, height: 0.9, letterSpacing: -2.88,
    fontFeatures: tabular,
  );
  static const numLg = TextStyle(
    fontFamily: _interTight, fontWeight: FontWeight.w800,
    fontSize: 44, height: 0.9, letterSpacing: -1.76,
    fontFeatures: tabular,
  );
  static const body = TextStyle(
    fontFamily: _inter, fontWeight: FontWeight.w400,
    fontSize: 14, height: 1.5,
  );
  static const bodyBold = TextStyle(
    fontFamily: _inter, fontWeight: FontWeight.w600,
    fontSize: 14, height: 1.5,
  );
  static const caption = TextStyle(
    fontFamily: _inter, fontWeight: FontWeight.w500,
    fontSize: 11, height: 1.45,
  );
  static const eyebrow = TextStyle(
    fontFamily: _mono, fontWeight: FontWeight.w600,
    fontSize: 10, letterSpacing: 2.0,
  );
  static const mono = TextStyle(
    fontFamily: _mono, fontWeight: FontWeight.w500,
    fontSize: 11, letterSpacing: 0.8,
    fontFeatures: tabular,
  );
}
