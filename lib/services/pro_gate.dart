// VELT — Pro feature gating.
//
// Single source of truth for "is this feature free or Pro?". Call site
// reads `ProGate.has(feature)` to check entitlement. If false, show
// `ProGate.upsell(context, feature)` which opens the paywall.

import 'package:flutter/material.dart';
import 'pro_service.dart';
import '../screens/paywall_screen.dart';
import '../theme/app_motion.dart';

enum ProFeature {
  // Themes
  premiumThemes, // Slate, Rose Gold, Emerald
  // History & data
  unlimitedHistory, // > 30 days
  fullExport, // JSON + all history
  // Charts & analytics
  monthYearCharts, // month + year views in Progress
  muscleHeatmap, // advanced anatomy view
  // Programs
  customPrograms, // build & save your own multi-week
  // Health
  appleHealthRead, // 2-way sync (read bodyweight)
  // AI
  aiNutritionist, // weekly meal plans
  aiCoachInsights, // plateau, deload, recovery
  // Exercise content
  exerciseVideos, // 5-sec clips
  // Sharing
  prVideoShare, // animated 1080×1920 MP4
}

/// Free-tier hard limits. Touch these in one place if pricing changes.
abstract class FreeLimits {
  FreeLimits._();
  static const historyDays = 30;
}

class ProGate {
  ProGate._();

  /// Whether the current account has access to [feature].
  static bool has(ProFeature feature) {
    if (ProService.isPro.value) return true;
    // Future-proof: hooks for promo / referral / lifetime tracking go here.
    return false;
  }

  /// Convenience copy for each feature — used in upsell sheets and the
  /// inline "Pro" badges throughout the app.
  static String label(ProFeature feature) => switch (feature) {
        ProFeature.premiumThemes =>
          'Premium themes (Slate, Rose Gold, Emerald)',
        ProFeature.unlimitedHistory => 'Full workout history',
        ProFeature.fullExport => 'JSON export & full backup',
        ProFeature.monthYearCharts => 'Month & year progress views',
        ProFeature.muscleHeatmap => 'Anatomy heatmap',
        ProFeature.customPrograms => 'Custom multi-week programs',
        ProFeature.appleHealthRead => 'Apple Health 2-way sync',
        ProFeature.aiNutritionist => 'AI Nutritionist meal plans',
        ProFeature.aiCoachInsights => 'AI Coach insights',
        ProFeature.exerciseVideos => 'Exercise demo clips',
        ProFeature.prVideoShare => 'Animated PR share cards',
      };

  /// Short marketing line per feature, shown in the paywall comparison.
  static String tagline(ProFeature feature) => switch (feature) {
        ProFeature.premiumThemes =>
          'Three premium themes designed for serious lifters',
        ProFeature.unlimitedHistory =>
          'Every set you\'ve ever logged, forever',
        ProFeature.fullExport =>
          'Own your data — CSV + JSON, all history',
        ProFeature.monthYearCharts =>
          'Spot trends across months and years',
        ProFeature.muscleHeatmap =>
          'See exactly which muscles are over- or under-trained',
        ProFeature.customPrograms =>
          'Build your own multi-week programs from scratch',
        ProFeature.appleHealthRead =>
          'Read bodyweight from Health, write workouts back',
        ProFeature.aiNutritionist =>
          'Weekly meal plans tuned to your goals & macros',
        ProFeature.aiCoachInsights =>
          'Plateau alerts, deload timing, recovery score',
        ProFeature.exerciseVideos =>
          '5-second looping demo clips for the top 30 movements',
        ProFeature.prVideoShare =>
          'Auto-generate Instagram-ready PR videos',
      };

  /// Opens the paywall and (optionally) shows a one-line context about
  /// what triggered the upsell.
  static Future<void> upsell(
    BuildContext context, {
    ProFeature? feature,
  }) async {
    if (has(feature ?? ProFeature.aiCoachInsights)) return;
    await Navigator.of(context).push(
      veltRoute(builder: (_) => const PaywallScreen()),
    );
  }
}
