import 'package:flutter/foundation.dart';
import '../models/routine.dart';
import 'json_store.dart';

class RoutineStore {
  RoutineStore._();

  static const _storeName = 'routines';
  static const _legacyPrefKey = 'routines';

  static final routines = ValueNotifier<List<Routine>>([]);

  static Future<void> init() async {
    final list = await JsonStore.readJsonList(
      _storeName,
      legacyPrefKey: _legacyPrefKey,
    );
    try {
      routines.value = list
          .map((e) => Routine.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      routines.value = [];
    }
  }

  static Future<void> _persist() async {
    await JsonStore.writeJsonList(
      _storeName,
      routines.value.map((r) => r.toJson()).toList(),
    );
  }

  static Future<void> clearAll() async {
    routines.value = [];
    await JsonStore.writeJsonList(_storeName, const []);
  }

  static Future<void> add(Routine r) async {
    routines.value = [...routines.value, r];
    await _persist();
  }

  static Future<void> addAll(List<Routine> list) async {
    routines.value = [...routines.value, ...list];
    await _persist();
  }

  static Future<void> update(Routine r) async {
    routines.value = [
      for (final e in routines.value)
        if (e.id == r.id) r else e,
    ];
    await _persist();
  }

  static Future<void> delete(String id) async {
    routines.value = routines.value.where((r) => r.id != id).toList();
    await _persist();
  }

  static Future<void> markDone(String id) async {
    routines.value = [
      for (final r in routines.value)
        if (r.id == id) r.copyWith(lastDone: DateTime.now()) else r,
    ];
    await _persist();
  }

  static bool containsId(String id) =>
      routines.value.any((r) => r.id == id);
}
