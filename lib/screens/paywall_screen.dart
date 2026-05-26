// VELT â€” Paywall screen.
//
// Three-tier purchase: Monthly / Annual (recommended) / Lifetime.
// Built around RevenueCat ProService. Offline-friendly skeleton state
// when offerings haven't loaded.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/pro_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';
import '../theme/velt_tokens.dart';
import '../widgets/velt_redesign_widgets.dart';
import '../widgets/velt_snack.dart';
// Re-export ProGate so call sites only need to import this file.
export '../services/pro_gate.dart';

class PaywallScreen extends StatefulWidget {
  const PaywallScreen({super.key});

  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends State<PaywallScreen> {
  int _selectedIdx = -1;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (ProService.isConfigured) {
      ProService.refresh();
    }
  }

  Future<void> _purchase() async {
    final list = ProService.offerings.value;
    if (_selectedIdx < 0 || _selectedIdx >= list.length) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final err = await ProService.purchase(list[_selectedIdx]);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = err;
    });
    if (err == null && mounted) {
      HapticFeedback.heavyImpact();
      VeltSnack.show(context, 'Welcome to VELT Pro.',
          kind: VeltSnackKind.success);
      Navigator.of(context).maybePop();
    }
  }

  Future<void> _restore() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final err = await ProService.restore();
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = err ?? 'Purchases restored. Welcome back.';
    });
  }

  @override
  Widget build(BuildContext context) {
    // Paywall is ALWAYS dark by design â€” wrap in Iron Dark theme override.
    return Theme(
      data: AppTheme.darkIron,
      child: Builder(builder: (context) {
        final c = Theme.of(context).extension<AppColors>()!;
        return ValueListenableBuilder<List<ProOffering>>(
      valueListenable: ProService.offerings,
      builder: (context, offerings, _) {
        if (_selectedIdx < 0 && offerings.isNotEmpty) {
          _selectedIdx = offerings.indexWhere((o) => o.period == 'annual');
          if (_selectedIdx < 0) _selectedIdx = 0;
        }

        return VeltScreen(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // â”€â”€ Close X + VELT PRO eyebrow â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
              _PaywallTopBar(onClose: () => Navigator.of(context).maybePop()),
              const SizedBox(height: 18),

              // â”€â”€ HERO (V monogram + Claude Design headline) â”€
              _ProHero(c: c),
              const SizedBox(height: 20),

              // â”€â”€ Numbered feature list (Claude Design "16 Â· Paywall") â”€â”€
              _NumberedFeatureList(),
              const SizedBox(height: 16),

              // â”€â”€ Testimonial â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
              _PaywallTestimonial(),
              const SizedBox(height: 20),

              // â”€â”€ PLAN SELECTOR â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
              if (!ProService.isConfigured)
                _OfflinePlaceholder(c: c)
              else if (offerings.isEmpty) ...[
                for (int i = 0; i < 3; i++) ...[
                  _PlanSkeleton(c: c),
                  const SizedBox(height: 8),
                ],
              ] else
                for (int i = 0; i < offerings.length; i++) ...[
                  _PlanCard(
                    offering: offerings[i],
                    selected: i == _selectedIdx,
                    onTap: () => setState(() => _selectedIdx = i),
                    c: c,
                  ),
                  const SizedBox(height: 8),
                ],

              if (_error != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: c.warningAmber.withValues(alpha: .12),
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    border: Border.all(
                        color: c.warningAmber.withValues(alpha: .4)),
                  ),
                  child: Text(
                    _error!,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      color: c.textPrimary,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 16),
              Builder(builder: (_) {
                final selected = (_selectedIdx >= 0 &&
                        _selectedIdx < offerings.length)
                    ? offerings[_selectedIdx]
                    : null;
                final hasTrial = selected?.hasIntroOffer ?? false;
                final ctaLabel = _busy
                    ? 'Processingâ€¦'
                    : offerings.isEmpty
                        ? 'Coming soon'
                        : hasTrial
                            ? 'Start ${selected!.introOfferLabel}'
                            : 'Continue';
                return VeltButton(
                  label: ctaLabel,
                  onTap: (_busy ||
                          offerings.isEmpty ||
                          !ProService.isConfigured)
                      ? null
                      : _purchase,
                );
              }),
              const SizedBox(height: 8),
              // Trust row â€” "No card required" only when the selected offer
              // actually carries an intro/trial; otherwise drop it.
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Builder(builder: (_) {
                    final selected = (_selectedIdx >= 0 &&
                            _selectedIdx < offerings.length)
                        ? offerings[_selectedIdx]
                        : null;
                    final hasTrial = selected?.hasIntroOffer ?? false;
                    return Wrap(
                      spacing: 16,
                      runSpacing: 6,
                      alignment: WrapAlignment.center,
                      children: [
                        if (hasTrial)
                          _TrustItem(
                              icon: Icons.lock_outline_rounded,
                              label: 'No charge today',
                              c: c),
                        _TrustItem(
                            icon: Icons.event_busy_rounded,
                            label: 'Cancel anytime',
                            c: c),
                        _TrustItem(
                            icon: Icons.shield_outlined,
                            label: 'No ads, ever',
                            c: c),
                      ],
                    );
                  }),
                ),
              ),
              GestureDetector(
                onTap: _busy ? null : _restore,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Text(
                    'Restore purchases',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      color: c.textSecondary,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w900,
                      decoration: TextDecoration.underline,
                      decorationColor: c.textTertiary,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Subscription auto-renews unless cancelled 24 h before the '
                'period ends. Manage in App Store / Play Store.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Inter',
                  color: c.textTertiary,
                  fontSize: 10.5,
                  height: 1.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
      }),
    );
  }
}

// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
// HERO
// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
// Claude Design "16 Â· Paywall" numbered feature list
class _NumberedFeatureList extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final c = VeltColors.of(context);
    const features = [
      ('01', 'AI coach', 'Plateau detection Â· deload timing'),
      ('02', 'Plate math', 'Bar loading, calibrated to your gym'),
      ('03', 'Premium themes', 'Iron Dark + 4 editorial palettes'),
      ('04', 'Export & sync', 'Full history Â· CSV Â· Apple Health'),
    ];
    return Column(
      children: features.map((f) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: c.line)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 3, right: 16),
                child: Text(
                  f.$1,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.4,
                    color: c.gold,
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      f.$2,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.2,
                        color: c.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      f.$3,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: c.inkDim,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.check_rounded, size: 16, color: c.gold),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _PaywallTestimonial extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final c = VeltColors.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.02),
        border: Border.all(color: c.line),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: List.generate(
                5,
                (_) =>
                    Icon(Icons.star_rounded, size: 14, color: c.gold)),
          ),
          const SizedBox(height: 10),
          Text(
            '"Replaced three apps. The PR tracking alone is worth it â€” finally an editorial fitness app that doesn\'t shout."',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              fontWeight: FontWeight.w500,
              height: 1.45,
              letterSpacing: -0.2,
              color: c.ink,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'D.K. Â· LIFTING 6 YRS Â· PRO MEMBER',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.8,
              color: c.inkDim,
            ),
          ),
        ],
      ),
    );
  }
}

// Top bar: close X Â· VELT PRO eyebrow
class _PaywallTopBar extends StatelessWidget {
  final VoidCallback onClose;
  const _PaywallTopBar({required this.onClose});

  @override
  Widget build(BuildContext context) {
    final vc = VeltColors.of(context);
    return Row(
      children: [
        Semantics(
          label: 'Close paywall',
          button: true,
          child: Material(
            color: vc.paper,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onClose,
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: vc.line),
                ),
                alignment: Alignment.center,
                child: Icon(Icons.close_rounded, size: 17, color: vc.ink),
              ),
            ),
          ),
        ),
        const Spacer(),
        Text(
          'VELT Â· PRO',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 11,
            fontWeight: FontWeight.w900,
            letterSpacing: 3.0,
            color: vc.gold,
          ),
        ),
        const Spacer(),
        const SizedBox(width: 38), // mirror spacing
      ],
    );
  }
}

class _ProHero extends StatelessWidget {
  const _ProHero({required this.c});
  final AppColors c;

  @override
  Widget build(BuildContext context) {
    final vc = VeltColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // V monogram â€” gold rounded square, heavy shadow
        Center(
          child: Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: vc.gold,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: vc.gold.withValues(alpha: 0.45),
                  blurRadius: 32,
                  offset: const Offset(0, 14),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: Text(
              'V',
              style: TextStyle(
                fontFamily: 'Inter',
                fontWeight: FontWeight.w900,
                fontSize: 42,
                letterSpacing: -2.5,
                color: vc.goldInk,
                height: 1,
              ),
            ),
          ),
        ),
        const SizedBox(height: 26),
        // Display headline: "Heavier. Smarter. Together." (Together = gold)
        Center(
          child: RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
              style: TextStyle(
                fontFamily: 'Inter',
                fontWeight: FontWeight.w900,
                fontSize: 36,
                height: 0.98,
                letterSpacing: -1.4,
                color: vc.ink,
              ),
              children: [
                const TextSpan(text: 'Heavier.\nSmarter.\n'),
                TextSpan(
                  text: 'Together.',
                  style: TextStyle(color: vc.gold),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              'Every feature unlocked. AI coach, plate math, premium themes, unlimited history.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 13,
                height: 1.55,
                fontWeight: FontWeight.w500,
                color: vc.inkDim,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
// FEATURE COMPARISON TABLE
// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _ComparisonTable extends StatelessWidget {
  const _ComparisonTable({required this.c});
  final AppColors c;

  static const _rows = <_FeatureRow>[
    _FeatureRow(label: 'Workout history',          free: 'Last 30 days',  pro: 'Unlimited'),
    _FeatureRow(label: 'Themes',                   free: '2',             pro: '5 (premium)'),
    _FeatureRow(label: 'Progress charts',          free: 'Week only',     pro: 'Week Â· Month Â· Year'),
    _FeatureRow(label: 'Muscle balance',           free: 'Basic',         pro: 'Anatomy heatmap'),
    _FeatureRow(label: 'Custom programs',          free: 'â€”',             pro: 'Build multi-week'),
    _FeatureRow(label: 'Apple Health',             free: 'Write only',    pro: '2-way sync'),
    _FeatureRow(label: 'Export',                   free: 'CSV (30 days)', pro: 'CSV + JSON, all'),
    _FeatureRow(label: 'AI Nutritionist',          free: 'â€”',             pro: 'Weekly meal plans'),
    _FeatureRow(label: 'AI Coach insights',        free: 'â€”',             pro: 'Plateau, deload, recovery'),
    _FeatureRow(label: 'Exercise demo clips',      free: 'Text cues',     pro: '5-sec loops'),
    _FeatureRow(label: 'PR share videos',          free: 'Static PNG',    pro: 'Animated MP4'),
    _FeatureRow(label: 'Priority support',         free: 'Email',         pro: 'Email + Slack DM'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: c.surfaceElevated,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: c.divider),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              border: Border(
                  bottom: BorderSide(color: c.divider, width: 0.5)),
            ),
            child: Row(
              children: [
                const Expanded(flex: 5, child: SizedBox.shrink()),
                Expanded(
                  flex: 3,
                  child: Text(
                    'FREE',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      color: c.textTertiary,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.4,
                    ),
                  ),
                ),
                Expanded(
                  flex: 4,
                  child: Text(
                    'PRO',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      color: c.accentIron,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Rows
          for (int i = 0; i < _rows.length; i++)
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 14, vertical: 11),
              decoration: BoxDecoration(
                border: Border(
                  bottom: i < _rows.length - 1
                      ? BorderSide(
                          color: c.divider.withValues(alpha: .4),
                          width: 0.5)
                      : BorderSide.none,
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 5,
                    child: Text(
                      _rows[i].label,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        color: c.textPrimary,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 3,
                    child: Text(
                      _rows[i].free,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        color: c.textTertiary,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 4,
                    child: Text(
                      _rows[i].pro,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        color: c.accentIron,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w900,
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

class _FeatureRow {
  const _FeatureRow({
    required this.label,
    required this.free,
    required this.pro,
  });
  final String label;
  final String free;
  final String pro;
}

class _TrustItem extends StatelessWidget {
  const _TrustItem(
      {required this.icon, required this.label, required this.c});
  final IconData icon;
  final String label;
  final AppColors c;
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: c.successLime, size: 13),
        const SizedBox(width: 5),
        Text(label,
            style: TextStyle(
              fontFamily: 'Inter',
              color: c.textSecondary,
              fontSize: 10.5,
              fontWeight: FontWeight.w900,
            )),
      ],
    );
  }
}

// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
// PLAN CARD
// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.offering,
    required this.selected,
    required this.onTap,
    required this.c,
  });
  final ProOffering offering;
  final bool selected;
  final VoidCallback onTap;
  final AppColors c;

  String get _label {
    switch (offering.period) {
      case 'annual':
        return 'Annual';
      case 'monthly':
        return 'Monthly';
      case 'lifetime':
        return 'Lifetime';
      case 'weekly':
        return 'Weekly';
      default:
        return offering.title;
    }
  }

  String get _sub {
    // Only promise a free trial when the store product actually carries
    // one. Avoids false trust copy when intro offer isn't configured or
    // when the user is no longer eligible.
    final intro = offering.introOfferLabel;
    switch (offering.period) {
      case 'annual':
        return intro != null
            ? '$intro Â· then ${offering.priceString} / year'
            : '${offering.priceString} / year';
      case 'monthly':
        return intro != null
            ? '$intro Â· then ${offering.priceString} / month'
            : '${offering.priceString} / month';
      case 'lifetime':
        return 'One-time ${offering.priceString} Â· all future updates';
      default:
        return offering.priceString;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected
              ? c.accentIron.withValues(alpha: .14)
              : c.surfaceElevated,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: selected ? c.accentIron : c.divider,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: selected ? c.accentIron : Colors.transparent,
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? c.accentIron : c.divider,
                  width: 2,
                ),
              ),
              child: selected
                  ? Icon(Icons.check_rounded,
                      color: c.accentIron.computeLuminance() > .55
                          ? c.ink
                          : Colors.white,
                      size: 16)
                  : null,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Text(
                        _label,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          color: c.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.3,
                        ),
                      ),
                      if (offering.period == 'annual') ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: c.successLime,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            'BEST VALUE',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              color: c.successLime.computeLuminance() > .55
                                  ? c.ink
                                  : Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ),
                      ],
                      if (offering.period == 'lifetime') ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: c.warningAmber,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            'NO RENEWAL',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              color: c.warningAmber.computeLuminance() > .55
                                  ? c.ink
                                  : Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    _sub,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      color: c.textSecondary,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              offering.priceString,
              style: TextStyle(
                fontFamily: 'Inter',
                color: c.textPrimary,
                fontSize: 17,
                fontWeight: FontWeight.w900,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
// PLACEHOLDERS
// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _PlanSkeleton extends StatefulWidget {
  const _PlanSkeleton({required this.c});
  final AppColors c;
  @override
  State<_PlanSkeleton> createState() => _PlanSkeletonState();
}

class _PlanSkeletonState extends State<_PlanSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.c;
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) {
        final t = _ctrl.value;
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: c.surfaceElevated,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: c.divider),
          ),
          child: Row(
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: c.surfaceHigh.withValues(alpha: .6 + .4 * t),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      height: 14,
                      width: 100,
                      decoration: BoxDecoration(
                        color: c.surfaceHigh.withValues(alpha: .6 + .4 * t),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      height: 11,
                      width: 160,
                      decoration: BoxDecoration(
                        color: c.surfaceHigh.withValues(alpha: .4 + .4 * t),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                height: 16,
                width: 60,
                decoration: BoxDecoration(
                  color: c.surfaceHigh.withValues(alpha: .6 + .4 * t),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _OfflinePlaceholder extends StatelessWidget {
  const _OfflinePlaceholder({required this.c});
  final AppColors c;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.surfaceElevated,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: c.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.lock_outline_rounded,
                  color: c.warningAmber, size: 18),
              const SizedBox(width: 8),
              Text(
                'Coming at launch',
                style: TextStyle(
                  fontFamily: 'Inter',
                  color: c.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Subscriptions go live the day VELT hits the App Store. '
            'You\'re on the early-access list.',
            style: TextStyle(
              fontFamily: 'Inter',
              color: c.textSecondary,
              fontSize: 12.5,
              height: 1.45,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

