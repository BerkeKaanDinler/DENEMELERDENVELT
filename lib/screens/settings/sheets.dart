// Settings sheets — bottom sheets for rest timer, level, goal, theme,
// nutrition, and account delete. Extracted from settings_screen.dart.

part of '../settings_screen.dart';
class _RestTimerSheet extends StatefulWidget {
  const _RestTimerSheet(
      {required this.value, required this.c, required this.onSave});
  final int value;
  final AppColors c;
  final ValueChanged<int> onSave;

  @override
  State<_RestTimerSheet> createState() => _RestTimerSheetState();
}

class _RestTimerSheetState extends State<_RestTimerSheet> {
  late int _v;

  @override
  void initState() {
    super.initState();
    _v = widget.value;
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.c;
    return Container(
      decoration: BoxDecoration(
        color: c.surfaceElevated,
        borderRadius:
            const BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _SheetHandle(c: c),
          const SizedBox(height: 16),
          Text('Default Rest Timer',
              style: AppTypography.titleM(c.textPrimary)
                  .copyWith(fontSize: 18, letterSpacing: -0.3)),
          const SizedBox(height: 20),
          // Big countdown display
          Text(
            '$_v',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 48,
              fontWeight: FontWeight.w700,
              color: c.accentIron,
              letterSpacing: -2,
              height: 1,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          Text('seconds',
              style:
                  AppTypography.bodyS(c.textSecondary).copyWith(fontSize: 12)),
          const SizedBox(height: 16),
          // Slider
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: c.accentIron,
              thumbColor: c.accentIron,
              inactiveTrackColor: c.surfaceHigh,
              trackHeight: 3,
              overlayColor: c.accentIron.withValues(alpha: 0.12),
            ),
            child: Slider(
              value: _v.toDouble(),
              min: 30,
              max: 300,
              divisions: 18,
              onChanged: (v) => setState(() => _v = v.round()),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('30s',
                  style: AppTypography.caption(c.textTertiary)
                      .copyWith(fontSize: 10)),
              Text('5min',
                  style: AppTypography.caption(c.textTertiary)
                      .copyWith(fontSize: 10)),
            ],
          ),
          const SizedBox(height: 16),
          // Quick chips
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [60, 90, 120, 180].map((t) {
              final active = _v == t;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _v = t);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    decoration: BoxDecoration(
                      color: active
                          ? c.accentIron.withValues(alpha: 0.12)
                          : c.surfaceHigh,
                      borderRadius: BorderRadius.circular(AppRadius.full),
                      border: Border.all(
                        color: active
                            ? c.accentIron.withValues(alpha: 0.5)
                            : c.divider.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Text(
                      '${t}s',
                      style: AppTypography.bodyS(
                        active ? c.accentIron : c.textSecondary,
                      ).copyWith(
                        fontSize: 12,
                        fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          PrimaryButton(
            label: 'Save',
            onPressed: () => widget.onSave(_v),
          ),
        ],
      ),
    );
  }
}

// â”€â”€ Level Sheet â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _LevelSheet extends StatefulWidget {
  const _LevelSheet(
      {required this.current, required this.c, required this.onSave});
  final String current;
  final AppColors c;
  final ValueChanged<String> onSave;

  @override
  State<_LevelSheet> createState() => _LevelSheetState();
}

class _LevelSheetState extends State<_LevelSheet> {
  late String _pick;

  @override
  void initState() {
    super.initState();
    _pick = widget.current;
  }

  static const _levels = [
    (
      id: 'beginner',
      label: 'Beginner',
      desc: 'Less than 1 year of training',
      rest: 75
    ),
    (
      id: 'intermediate',
      label: 'Intermediate',
      desc: '1 â€“ 3 years of training',
      rest: 90
    ),
    (
      id: 'advanced',
      label: 'Advanced',
      desc: '3+ years, programmed training',
      rest: 120
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final c = widget.c;
    return Container(
      decoration: BoxDecoration(
        color: c.surfaceElevated,
        borderRadius:
            const BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _SheetHandle(c: c),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerLeft,
            child: Text('Experience Level',
                style: AppTypography.titleM(c.textPrimary)
                    .copyWith(fontSize: 18, letterSpacing: -0.3)),
          ),
          const SizedBox(height: 16),
          ..._levels.map((l) {
            final active = _pick == l.id;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() => _pick = l.id);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: active
                        ? c.accentIron.withValues(alpha: 0.08)
                        : c.surfaceHigh,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(
                      color: active
                          ? c.accentIron
                          : c.divider.withValues(alpha: 0.6),
                      width: active ? 1.5 : 0.5,
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l.label,
                                style: AppTypography.titleM(c.textPrimary)
                                    .copyWith(fontSize: 14)),
                            const SizedBox(height: 2),
                            Text(l.desc,
                                style: AppTypography.bodyS(c.textSecondary)
                                    .copyWith(fontSize: 11)),
                            const SizedBox(height: 4),
                            Text(
                              'REST TIMER DEFAULT Â· ${l.rest}s',
                              style: AppTypography.caption(c.textTertiary)
                                  .copyWith(fontSize: 10, letterSpacing: 0.4),
                            ),
                          ],
                        ),
                      ),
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
                        ),
                    ],
                  ),
                ),
              ),
            );
          }),
          const SizedBox(height: 8),
          PrimaryButton(
            label: 'Save',
            onPressed: () => widget.onSave(_pick),
          ),
        ],
      ),
    );
  }
}

// â”€â”€ Goal Sheet (2Ã—2 grid) â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _GoalSheet extends StatefulWidget {
  const _GoalSheet(
      {required this.current, required this.c, required this.onSave});
  final String current;
  final AppColors c;
  final ValueChanged<String> onSave;

  @override
  State<_GoalSheet> createState() => _GoalSheetState();
}

class _GoalSheetState extends State<_GoalSheet> {
  late String _pick;

  @override
  void initState() {
    super.initState();
    _pick = widget.current;
  }

  static const _goals = [
    (
      id: 'Build Muscle',
      desc: 'Add lean mass & size',
      color: Color(0xFFD97706)
    ),
    (id: 'Lose Fat', desc: 'Lean out, keep strength', color: Color(0xFF22C55E)),
    (id: 'Strength', desc: 'Push your 1RM higher', color: Color(0xFF6366F1)),
    (
      id: 'Endurance',
      desc: 'Last longer, recover faster',
      color: Color(0xFF06B6D4)
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final c = widget.c;
    return Container(
      decoration: BoxDecoration(
        color: c.surfaceElevated,
        borderRadius:
            const BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _SheetHandle(c: c),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerLeft,
            child: Text('Fitness Goal',
                style: AppTypography.titleM(c.textPrimary)
                    .copyWith(fontSize: 18, letterSpacing: -0.3)),
          ),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            childAspectRatio: 1.8,
            children: _goals.map((g) {
              final active = _pick == g.id;
              return GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() => _pick = g.id);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: active
                        ? g.color.withValues(alpha: 0.08)
                        : c.surfaceHigh,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(
                      color:
                          active ? g.color : c.divider.withValues(alpha: 0.5),
                      width: active ? 1.5 : 0.5,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(g.id,
                          style: AppTypography.titleM(c.textPrimary).copyWith(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.05)),
                      const SizedBox(height: 3),
                      Text(g.desc,
                          style: AppTypography.bodyS(c.textSecondary)
                              .copyWith(fontSize: 10, height: 1.3),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            label: 'Save',
            onPressed: () => widget.onSave(_pick),
          ),
        ],
      ),
    );
  }
}

// â”€â”€ Theme Sheet â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _ThemeSheet extends StatefulWidget {
  const _ThemeSheet({
    required this.currentKey,
    required this.onSelect,
    required this.c,
  });
  final String currentKey;
  final ValueChanged<String> onSelect;
  final AppColors c;

  @override
  State<_ThemeSheet> createState() => _ThemeSheetState();
}

class _ThemeSheetState extends State<_ThemeSheet> {
  _ThemePreview? _upgradeTarget;

  @override
  Widget build(BuildContext context) {
    final c = widget.c;
    final freeThemes = _themePreviews.where((t) => t.tier == 'free').toList();
    final proThemes = _themePreviews.where((t) => t.tier == 'pro').toList();

    if (_upgradeTarget != null) {
      return _UpgradePrompt(
        theme: _upgradeTarget!,
        c: c,
        onBack: () => setState(() => _upgradeTarget = null),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: c.surfaceElevated,
        borderRadius:
            const BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _SheetHandle(c: c),
          // Title + close
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                Text('Choose Theme',
                    style: AppTypography.titleM(c.textPrimary)
                        .copyWith(fontSize: 16, fontWeight: FontWeight.w700)),
                const Spacer(),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Text('Ã—',
                      style: TextStyle(
                          color: c.textSecondary,
                          fontSize: 22,
                          fontWeight: FontWeight.w300,
                          height: 1)),
                ),
              ],
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Theme changes apply instantly across every screen.',
                    style: AppTypography.bodyS(c.textTertiary)
                        .copyWith(fontSize: 12, height: 1.5),
                  ),
                  const SizedBox(height: 16),
                  // FREE section
                  Text('FREE',
                      style: AppTypography.caption(c.textTertiary).copyWith(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1.2)),
                  const SizedBox(height: 8),
                  ...freeThemes.map((t) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: _ThemeCard(
                          preview: t,
                          active: widget.currentKey == t.key,
                          locked: false,
                          c: c,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            widget.onSelect(t.key);
                            Navigator.pop(context);
                          },
                        ),
                      )),
                  const SizedBox(height: 12),
                  // PRO section
                  Row(
                    children: [
                      Text('VELT PRO',
                          style: AppTypography.caption(c.textTertiary).copyWith(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1.2)),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: c.accentIron.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(AppRadius.full),
                        ),
                        child: Text('UPGRADE',
                            style: AppTypography.caption(c.accentIron).copyWith(
                                fontSize: 9, fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ...proThemes.map((t) {
                    final unlocked = ProGate.has(ProFeature.premiumThemes);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _ThemeCard(
                        preview: t,
                        active: widget.currentKey == t.key,
                        locked: !unlocked,
                        c: c,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          if (unlocked) {
                            widget.onSelect(t.key);
                          } else {
                            setState(() => _upgradeTarget = t);
                          }
                        },
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// â”€â”€ Upgrade prompt (inline, replaces the theme list) â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _UpgradePrompt extends StatelessWidget {
  const _UpgradePrompt(
      {required this.theme, required this.c, required this.onBack});
  final _ThemePreview theme;
  final AppColors c;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: c.surfaceElevated,
        borderRadius:
            const BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _SheetHandle(c: c),
          const SizedBox(height: 8),
          // Back button
          Align(
            alignment: Alignment.centerLeft,
            child: GestureDetector(
              onTap: onBack,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(0, 4, 16, 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.arrow_back_ios_rounded,
                        size: 14, color: c.textSecondary),
                    const SizedBox(width: 4),
                    Text('Back to themes',
                        style: AppTypography.bodyS(c.textSecondary).copyWith(
                            fontSize: 13, fontWeight: FontWeight.w500)),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Big preview box
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: theme.bg,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: theme.dividerColor, width: 0.5),
            ),
            child: Column(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: theme.accent.withValues(alpha: 0.18),
                  ),
                  child: Icon(Icons.lock_outline_rounded,
                      size: 20, color: theme.accent),
                ),
                const SizedBox(height: 12),
                Text(
                  theme.name,
                  style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: theme.bg.computeLuminance() > 0.3
                          ? const Color(0xFF1A1410)
                          : const Color(0xFFF1F5F9),
                      letterSpacing: -0.4),
                ),
                const SizedBox(height: 6),
                Text(
                  theme.description,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12,
                      height: 1.5,
                      color: theme.bg.computeLuminance() > 0.3
                          ? const Color(0xFF6B5B4E)
                          : const Color(0xFF94A3B8)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Premium themes are part of VELT Pro, alongside advanced analytics, cloud backup, and more.',
            textAlign: TextAlign.center,
            style: AppTypography.bodyS(c.textSecondary)
                .copyWith(fontSize: 13, height: 1.5),
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            label: 'Upgrade to VELT Pro',
            onPressed: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PaywallScreen()),
              );
            },
          ),
        ],
      ),
    );
  }
}

// â”€â”€ Nutrition Targets Sheet â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _NutriSheet extends StatefulWidget {
  const _NutriSheet({required this.c, required this.onSave});
  final AppColors c;
  final void Function(int cal, int prot, int carbs, int fat) onSave;

  @override
  State<_NutriSheet> createState() => _NutriSheetState();
}

class _NutriSheetState extends State<_NutriSheet> {
  late TextEditingController _calCtrl;
  late TextEditingController _protCtrl;
  late TextEditingController _carbsCtrl;
  late TextEditingController _fatCtrl;

  @override
  void initState() {
    super.initState();
    final raw = PrefsService.nutritionTargets;
    int cal = 2500, prot = 180, carbs = 280, fat = 70;
    if (raw != null) {
      try {
        final m = jsonDecode(raw) as Map;
        cal = m['calories'] as int? ?? cal;
        prot = m['protein'] as int? ?? prot;
        carbs = m['carbs'] as int? ?? carbs;
        fat = m['fat'] as int? ?? fat;
      } catch (_) {}
    }
    _calCtrl = TextEditingController(text: '$cal');
    _protCtrl = TextEditingController(text: '$prot');
    _carbsCtrl = TextEditingController(text: '$carbs');
    _fatCtrl = TextEditingController(text: '$fat');
  }

  @override
  void dispose() {
    _calCtrl.dispose();
    _protCtrl.dispose();
    _carbsCtrl.dispose();
    _fatCtrl.dispose();
    super.dispose();
  }

  void _save() {
    final cal = int.tryParse(_calCtrl.text) ?? 0;
    final prot = int.tryParse(_protCtrl.text) ?? 0;
    final carbs = int.tryParse(_carbsCtrl.text) ?? 0;
    final fat = int.tryParse(_fatCtrl.text) ?? 0;
    NutritionStore.updateTargets(
        NutritionTargets(calories: cal, protein: prot, carbs: carbs, fat: fat));
    widget.onSave(cal, prot, carbs, fat);
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.c;
    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        decoration: BoxDecoration(
          color: c.surfaceElevated,
          borderRadius:
              const BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SheetHandle(c: c),
            const SizedBox(height: 16),
            Text('Nutrition Targets',
                style: AppTypography.titleM(c.textPrimary)
                    .copyWith(fontSize: 18, letterSpacing: -0.3)),
            const SizedBox(height: 4),
            Text('Set your daily macro targets.',
                style:
                    AppTypography.bodyS(c.textTertiary).copyWith(fontSize: 12)),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                    child: _NutriField(
                  label: 'Calories',
                  unit: 'kcal',
                  ctrl: _calCtrl,
                  c: c,
                )),
                const SizedBox(width: 8),
                Expanded(
                    child: _NutriField(
                  label: 'Protein',
                  unit: 'g',
                  ctrl: _protCtrl,
                  c: c,
                )),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                    child: _NutriField(
                  label: 'Carbs',
                  unit: 'g',
                  ctrl: _carbsCtrl,
                  c: c,
                )),
                const SizedBox(width: 8),
                Expanded(
                    child: _NutriField(
                  label: 'Fat',
                  unit: 'g',
                  ctrl: _fatCtrl,
                  c: c,
                )),
              ],
            ),
            const SizedBox(height: 24),
            PrimaryButton(label: 'Save', onPressed: _save),
          ],
        ),
      ),
    );
  }
}

class _NutriField extends StatelessWidget {
  const _NutriField({
    required this.label,
    required this.unit,
    required this.ctrl,
    required this.c,
  });
  final String label;
  final String unit;
  final TextEditingController ctrl;
  final AppColors c;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: AppTypography.caption(c.textTertiary).copyWith(
              fontSize: 9, fontWeight: FontWeight.w700, letterSpacing: 0.8),
        ),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: c.surfaceHigh,
            borderRadius: BorderRadius.circular(AppRadius.sm),
            border: Border.all(color: c.divider.withValues(alpha: 0.5)),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: ctrl,
                  keyboardType: TextInputType.number,
                  style: AppTypography.bodyM(c.textPrimary)
                      .copyWith(fontSize: 15, fontWeight: FontWeight.w600),
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    border: InputBorder.none,
                    hintText: '0',
                    hintStyle: AppTypography.bodyM(c.textTertiary),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 10),
                child: Text(unit,
                    style: AppTypography.caption(c.textTertiary)
                        .copyWith(fontSize: 11, fontWeight: FontWeight.w500)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// â”€â”€ Delete Sheet â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _DeleteSheet extends StatelessWidget {
  const _DeleteSheet({required this.c, required this.onConfirm});
  final AppColors c;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: c.surfaceElevated,
        borderRadius:
            const BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SheetHandle(c: c),
          const SizedBox(height: 16),
          Text('Clear All Data?',
              style: AppTypography.titleM(c.textPrimary)
                  .copyWith(fontSize: 18, letterSpacing: -0.3)),
          const SizedBox(height: 12),
          RichText(
            text: TextSpan(
              style: AppTypography.bodyS(c.textSecondary)
                  .copyWith(fontSize: 14, height: 1.6),
              children: [
                const TextSpan(
                    text:
                        'This will permanently delete all your workouts, routines, PRs, and nutrition logs. '),
                TextSpan(
                  text: 'This cannot be undone.',
                  style: TextStyle(
                      color: c.errorRose, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: GhostButton(
                  label: 'Cancel',
                  onPressed: () => Navigator.pop(context),
                  height: 44,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: GestureDetector(
                  onTap: onConfirm,
                  child: Container(
                    height: 44,
                    decoration: BoxDecoration(
                      color: c.errorRose,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: Center(
                      child: Text(
                        'Delete Everything',
                        style: AppTypography.titleS(Colors.white).copyWith(
                            fontSize: 13, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
