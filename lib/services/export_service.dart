// VELT — Data export service.
//
// Generates CSV or JSON of the user's data and offers it via the native
// share sheet (iOS / Android). Free users get last 30 days, Pro gets full
// history. Gating is enforced at the call site, not here.

import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'nutrition_store.dart';
import 'prefs_service.dart';
import 'workout_history_store.dart';
import '../models/workout.dart';

enum ExportFormat { csv, json }
enum ExportScope { workouts, nutrition, all }

class ExportService {
  ExportService._();

  /// Exports the requested scope in the requested format and opens the
  /// share sheet. Returns the temp file path on success, or null on error.
  static Future<String?> export({
    required ExportScope scope,
    required ExportFormat format,
    bool proUnlocked = false,
  }) async {
    final ts = DateTime.now();
    final stamp = '${ts.year}${_pad(ts.month)}${_pad(ts.day)}'
        '_${_pad(ts.hour)}${_pad(ts.minute)}';
    final ext = format == ExportFormat.csv ? 'csv' : 'json';
    final scopeLabel = scope.name;
    final fileName = 'velt_${scopeLabel}_$stamp.$ext';

    final content = format == ExportFormat.csv
        ? _buildCsv(scope, proUnlocked)
        : _buildJson(scope, proUnlocked);

    if (content.trim().isEmpty) return null;

    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$fileName');
    await file.writeAsString(content);

    final mime = format == ExportFormat.csv ? 'text/csv' : 'application/json';
    await Share.shareXFiles(
      [XFile(file.path, mimeType: mime)],
      subject: 'VELT export — $scopeLabel',
    );
    return file.path;
  }

  // ── CSV builders ───────────────────────────────────────────

  static String _buildCsv(ExportScope scope, bool pro) {
    final buf = StringBuffer();
    final history = _filteredHistory(pro);

    if (scope == ExportScope.workouts || scope == ExportScope.all) {
      buf.writeln('# VELT workouts export');
      buf.writeln(
          'date,workout,exercise,muscle,equipment,set,type,weight,reps,rpe,is_done');
      for (final w in history) {
        for (final ex in w.exercises) {
          for (final s in ex.sets) {
            buf.write(_csvEscape(_isoDate(w.completedAt)));
            buf.write(',');
            buf.write(_csvEscape(w.routineName));
            buf.write(',');
            buf.write(_csvEscape(ex.name));
            buf.write(',');
            buf.write(_csvEscape(ex.muscle));
            buf.write(',');
            buf.write(_csvEscape(ex.equipment));
            buf.write(',');
            buf.write(s.index + 1);
            buf.write(',');
            buf.write(s.type.name);
            buf.write(',');
            buf.write(s.weight);
            buf.write(',');
            buf.write(s.reps);
            buf.write(',');
            buf.write(s.rpe ?? '');
            buf.write(',');
            buf.writeln(s.isDone);
          }
        }
      }
    }

    if (scope == ExportScope.nutrition || scope == ExportScope.all) {
      if (buf.isNotEmpty) buf.writeln();
      buf.writeln('# VELT nutrition export (today only)');
      buf.writeln('logged_at,food,calories,protein,carbs,fat');
      for (final e in NutritionStore.entries.value) {
        buf.write(_csvEscape(e.loggedAt.toIso8601String()));
        buf.write(',');
        buf.write(_csvEscape(e.name));
        buf.write(',');
        buf.write(e.calories);
        buf.write(',');
        buf.write(e.protein);
        buf.write(',');
        buf.write(e.carbs);
        buf.write(',');
        buf.writeln(e.fat);
      }
    }

    return buf.toString();
  }

  // ── JSON builder ──────────────────────────────────────────

  static String _buildJson(ExportScope scope, bool pro) {
    final out = <String, dynamic>{
      'app': 'velt',
      'version': '1.0.0',
      'exported_at': DateTime.now().toIso8601String(),
      'pro_unlocked': pro,
      'scope': scope.name,
    };

    if (scope == ExportScope.workouts || scope == ExportScope.all) {
      out['workouts'] =
          _filteredHistory(pro).map((w) => w.toJson()).toList();
    }
    if (scope == ExportScope.nutrition || scope == ExportScope.all) {
      out['nutrition'] = {
        'today': NutritionStore.entries.value
            .map((e) => e.toJson())
            .toList(),
        'targets': NutritionStore.targets.value.toJson(),
        'water_glasses_today': NutritionStore.waterGlasses.value,
      };
    }
    if (scope == ExportScope.all) {
      out['profile'] = {
        'display_name': PrefsService.displayName,
        'experience_level': PrefsService.experienceLevel,
        'fitness_goal': PrefsService.fitnessGoal,
        'unit': PrefsService.unit,
        'bodyweight_kg': PrefsService.bodyweightKg,
        'height_cm': PrefsService.heightCm,
      };
    }

    return const JsonEncoder.withIndent('  ').convert(out);
  }

  // ── Helpers ──────────────────────────────────────────────

  static List<CompletedWorkout> _filteredHistory(bool pro) {
    final all = WorkoutHistoryStore.history.value;
    if (pro) return all;
    // Free tier: last 30 days only
    final cutoff = DateTime.now().subtract(const Duration(days: 30));
    return all.where((w) => w.completedAt.isAfter(cutoff)).toList();
  }

  static String _csvEscape(String s) {
    if (s.contains(',') || s.contains('"') || s.contains('\n')) {
      return '"${s.replaceAll('"', '""')}"';
    }
    return s;
  }

  static String _isoDate(DateTime d) =>
      '${d.year}-${_pad(d.month)}-${_pad(d.day)}';
  static String _pad(int n) => n.toString().padLeft(2, '0');
}
