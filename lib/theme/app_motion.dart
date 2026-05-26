// VELT — Motion system.
//
// Centralized durations + curves + transition helpers. Use these
// constants for every animation; raw Duration / Curves are forbidden
// outside of test code.

import 'dart:io' show Platform;
import 'package:flutter/cupertino.dart';

abstract class AppMotion {
  AppMotion._();

  // ── Durations ──────────────────────────────────────────────
  /// Instant micro-feedback (button tap glow, chip selection ripple).
  static const micro = Duration(milliseconds: 120);

  /// Standard UI transition (sheet, modal, tab crossfade).
  static const short = Duration(milliseconds: 220);

  /// Standard page transitions, theme change, slide-in cards.
  static const medium = Duration(milliseconds: 320);

  /// Number count-up, hero entrance, paywall stagger end.
  static const long = Duration(milliseconds: 600);

  /// Celebration animations (PR badge, confetti substitute).
  static const celebration = Duration(milliseconds: 800);

  // ── Curves ─────────────────────────────────────────────────
  /// Default ease — feels iOS-native.
  static const ease = Curves.easeOutCubic;

  /// Snappy material default for taps/chip selection.
  static const snap = Curves.easeOutQuart;

  /// Spring-ish bounce for celebration (PR, check mark).
  static const bounce = Curves.elasticOut;

  /// Decelerate — for value count-up so it slows at the end.
  static const decelerate = Curves.decelerate;
}

/// Returns a page route that feels native to the platform.
///
/// iOS / macOS: right→left slide (Cupertino).
/// Android: bottom→top fade-up (Material). Both use AppMotion.medium.
PageRoute<T> veltRoute<T>({
  required WidgetBuilder builder,
  RouteSettings? settings,
  bool fullscreenDialog = false,
}) {
  if (Platform.isIOS || Platform.isMacOS) {
    return CupertinoPageRoute<T>(
      builder: builder,
      settings: settings,
      fullscreenDialog: fullscreenDialog,
    );
  }
  return PageRouteBuilder<T>(
    settings: settings,
    fullscreenDialog: fullscreenDialog,
    transitionDuration: AppMotion.medium,
    reverseTransitionDuration: AppMotion.short,
    pageBuilder: (ctx, anim, _) => builder(ctx),
    transitionsBuilder: (ctx, anim, _, child) {
      final curved = CurvedAnimation(parent: anim, curve: AppMotion.ease);
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.05),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}
