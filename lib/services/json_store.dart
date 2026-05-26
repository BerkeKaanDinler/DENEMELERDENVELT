// VELT — Lightweight file-based JSON store.
//
// SharedPreferences is meant for small key-value pairs. Storing the full
// workout history (potentially hundreds of sessions, many MB) as a single
// JSON string in prefs degrades app launch and write latency badly.
//
// `JsonStore` writes JSON blobs to the app's documents directory instead.
// Atomic via tmp-then-rename. On first read it migrates from the old
// SharedPreferences key automatically, then deletes the legacy entry.
//
// No new packages required — `path_provider` is already in pubspec.

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class JsonStore {
  /// Read a JSON blob by [name]. If the file is missing but [legacyPrefKey]
  /// is set, migrates the value from SharedPreferences (one-time), writes
  /// the file, and clears the pref entry.
  static Future<String?> readString(
    String name, {
    String? legacyPrefKey,
  }) async {
    try {
      final file = await _fileFor(name);
      if (await file.exists()) {
        return await file.readAsString();
      }
      // Migration path
      if (legacyPrefKey != null) {
        final p = await SharedPreferences.getInstance();
        final legacy = p.getString(legacyPrefKey);
        if (legacy != null) {
          await _atomicWrite(file, legacy);
          await p.remove(legacyPrefKey);
          return legacy;
        }
      }
      return null;
    } catch (e, st) {
      debugPrint('[JsonStore] read failed for $name: $e\n$st');
      return null;
    }
  }

  /// Atomic write — writes to a `.tmp` then renames. Survives mid-write
  /// crashes without leaving a half-written file.
  static Future<void> writeString(String name, String content) async {
    try {
      final file = await _fileFor(name);
      await _atomicWrite(file, content);
    } catch (e, st) {
      debugPrint('[JsonStore] write failed for $name: $e\n$st');
    }
  }

  static Future<void> delete(String name) async {
    try {
      final file = await _fileFor(name);
      if (await file.exists()) await file.delete();
    } catch (_) {
      // best-effort
    }
  }

  static Future<File> _fileFor(String name) async {
    final dir = await getApplicationDocumentsDirectory();
    final safeName = name.replaceAll(RegExp(r'[^a-zA-Z0-9_.-]'), '_');
    return File('${dir.path}/$safeName.json');
  }

  static Future<void> _atomicWrite(File file, String content) async {
    final tmp = File('${file.path}.tmp');
    await tmp.writeAsString(content, flush: true);
    await tmp.rename(file.path);
  }

  /// Helper for stores that pack/unpack `List<Map>`.
  static Future<List<dynamic>> readJsonList(
    String name, {
    String? legacyPrefKey,
  }) async {
    final s = await readString(name, legacyPrefKey: legacyPrefKey);
    if (s == null || s.isEmpty) return const [];
    try {
      final parsed = jsonDecode(s);
      if (parsed is List) return parsed;
      return const [];
    } catch (_) {
      return const [];
    }
  }

  static Future<void> writeJsonList(String name, List<dynamic> list) {
    return writeString(name, jsonEncode(list));
  }
}
