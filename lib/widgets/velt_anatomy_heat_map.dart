// Claude Design "06 · Progress · anatomy" heat map.
// Loads front.svg/back.svg, injects per-muscle fill colors based on volume.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_svg/flutter_svg.dart';
import '../theme/velt_tokens.dart';

class VeltAnatomyHeatMap extends StatelessWidget {
  /// Map of user-facing muscle name → total volume (already aggregated).
  final Map<String, double> volumes;
  final double height;
  const VeltAnatomyHeatMap({
    super.key,
    required this.volumes,
    this.height = 280,
  });

  // Muscle name → list of SVG path IDs.
  static const _muscleToPaths = <String, List<String>>{
    'Chest':      ['chest_l', 'chest_r'],
    'Back':       ['lats_l', 'lats_r', 'traps_upper', 'traps_mid', 'erectors'],
    'Shoulders':  ['delts_l', 'delts_r', 'delts_rear_l', 'delts_rear_r'],
    'Biceps':     ['biceps_l', 'biceps_r'],
    'Triceps':    ['triceps_l', 'triceps_r'],
    'Forearms':   ['forearms_l', 'forearms_r', 'forearms_back_l', 'forearms_back_r'],
    'Core':       ['core', 'obliques_l', 'obliques_r'],
    'Quads':      ['quads_l', 'quads_r'],
    'Hamstrings': ['hamstrings_l', 'hamstrings_r'],
    'Glutes':     ['glutes_l', 'glutes_r'],
    'Calves':     ['calves_l', 'calves_r'],
    'Traps':      ['traps', 'traps_upper', 'traps_mid'],
  };

  @override
  Widget build(BuildContext context) {
    final c = VeltColors.of(context);
    final maxVol =
        volumes.values.isEmpty ? 0.0 : volumes.values.reduce((a, b) => a > b ? a : b);

    // Build pathId → fill color
    final pathFill = <String, String>{};
    for (final e in volumes.entries) {
      if (e.value <= 0) continue;
      final frac = (maxVol > 0 ? e.value / maxVol : 0.0).clamp(0.0, 1.0);
      final color = _blend(c.inkMute, c.gold, frac);
      final hex = _hex(color);
      final paths = _muscleToPaths[e.key] ?? const [];
      for (final p in paths) {
        pathFill[p] = hex;
      }
    }

    return SizedBox(
      height: height,
      child: Row(
        children: [
          Expanded(child: _AnatomyHalf(asset: 'assets/anatomy/front.svg', pathFill: pathFill, baseInk: c.inkMute, lineColor: c.line)),
          const SizedBox(width: 8),
          Expanded(child: _AnatomyHalf(asset: 'assets/anatomy/back.svg', pathFill: pathFill, baseInk: c.inkMute, lineColor: c.line)),
        ],
      ),
    );
  }

  static Color _blend(Color a, Color b, double t) =>
      Color.lerp(a, b, t.clamp(0.0, 1.0))!;

  static String _hex(Color c) {
    final r = c.r.toInt().toRadixString(16).padLeft(2, '0');
    final g = c.g.toInt().toRadixString(16).padLeft(2, '0');
    final bl = c.b.toInt().toRadixString(16).padLeft(2, '0');
    return '#$r$g$bl';
  }
}

class _AnatomyHalf extends StatefulWidget {
  final String asset;
  final Map<String, String> pathFill; // pathId → hex color
  final Color baseInk;
  final Color lineColor;
  const _AnatomyHalf({
    required this.asset,
    required this.pathFill,
    required this.baseInk,
    required this.lineColor,
  });

  @override
  State<_AnatomyHalf> createState() => _AnatomyHalfState();
}

class _AnatomyHalfState extends State<_AnatomyHalf> {
  // Process-wide caches. Asset strings are loaded once; tinted variants are
  // memoized per (asset, lineColor, pathFill) fingerprint so repeated builds
  // (theme rebuilds, scrolling) don't re-parse the SVG every frame.
  static final Map<String, String> _assetCache = {};
  static final Map<String, String> _tintedCache = {};

  String? _source;

  @override
  void initState() {
    super.initState();
    final cached = _assetCache[widget.asset];
    if (cached != null) {
      _source = cached;
    } else {
      rootBundle.loadString(widget.asset).then((s) {
        _assetCache[widget.asset] = s;
        if (mounted) setState(() => _source = s);
      });
    }
  }

  String _fingerprint() {
    final lineHex = _hex(widget.lineColor);
    final fills = widget.pathFill.entries
        .map((e) => '${e.key}=${e.value}')
        .toList()
      ..sort();
    return '${widget.asset}|$lineHex|${fills.join(",")}';
  }

  String _injectFills(String src) {
    final fp = _fingerprint();
    final hit = _tintedCache[fp];
    if (hit != null) return hit;

    var out = src;
    final lineHex = _hex(widget.lineColor);
    out = out.replaceFirst('stroke="currentColor"', 'stroke="$lineHex"');
    widget.pathFill.forEach((id, hex) {
      final regex = RegExp(r'(id="' + RegExp.escape(id) + r'")');
      out = out.replaceFirst(regex, '\$1 fill="$hex"');
    });

    // Keep cache bounded to avoid pathological growth under theme storms.
    if (_tintedCache.length > 32) _tintedCache.clear();
    _tintedCache[fp] = out;
    return out;
  }

  static String _hex(Color c) {
    final r = c.r.toInt().toRadixString(16).padLeft(2, '0');
    final g = c.g.toInt().toRadixString(16).padLeft(2, '0');
    final bl = c.b.toInt().toRadixString(16).padLeft(2, '0');
    return '#$r$g$bl';
  }

  @override
  Widget build(BuildContext context) {
    if (_source == null) return const SizedBox.shrink();
    final modified = _injectFills(_source!);
    return SvgPicture.string(modified, fit: BoxFit.contain);
  }
}
