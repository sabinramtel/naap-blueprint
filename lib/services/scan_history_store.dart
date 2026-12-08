import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/measurements.dart';
import '../models/scan_record.dart';
import 'measurement_store.dart';

/// Persists the full list of body scans for one account (US-036).
///
/// Design decisions:
/// • One SharedPreferences key per email, holding a JSON array — same pattern
///   as [MeasurementStore] so the two services stay consistent.
/// • Newest scan is always index 0 (sorted descending on [ScanRecord.scannedAt]).
/// • On [save], the new scan also overwrites [MeasurementStore] so Home's size
///   card updates automatically (US-036 AC1: new results become current).
/// • [revision] fires on every mutation so History and Home rebuild.
class ScanHistoryStore {
  ScanHistoryStore._();
  static final ScanHistoryStore instance = ScanHistoryStore._();

  final ValueNotifier<int> revision = ValueNotifier<int>(0);

  String _keyFor(String email) =>
      'naap_scan_history_${email.toLowerCase()}';

  // ── Read ──────────────────────────────────────────────────────────────────

  /// Returns all scans for [email], newest first. Empty list if none.
  Future<List<ScanRecord>> loadAll(String email) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyFor(email));
    if (raw == null) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    final records = list
        .map((e) => ScanRecord.fromJson(e as Map<String, dynamic>))
        .toList()
      ..sort((a, b) => b.scannedAt.compareTo(a.scannedAt));
    return records;
  }

  // ── Write ─────────────────────────────────────────────────────────────────

  /// Appends a new scan and makes it the current measurement.
  ///
  /// US-036 AC1: "new results become my current measurements."
  Future<void> save(String email, Measurements measurements) async {
    final record = ScanRecord(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      scannedAt: DateTime.now(),
      measurements: measurements,
    );

    final existing = await loadAll(email);
    existing.insert(0, record);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _keyFor(email),
      jsonEncode(existing.map((r) => r.toJson()).toList()),
    );

    // Keep MeasurementStore in sync so Home's size card refreshes (US-036 AC1).
    await MeasurementStore.instance.save(email, measurements);

    revision.value++;
  }

  /// Permanently deletes one scan by [id] (US-036 AC4).
  /// Returns false if no record with that id was found.
  Future<bool> delete(String email, String id) async {
    final existing = await loadAll(email);
    final before = existing.length;
    existing.removeWhere((r) => r.id == id);
    if (existing.length == before) return false;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _keyFor(email),
      jsonEncode(existing.map((r) => r.toJson()).toList()),
    );

    // If we deleted the most-recent scan, promote the next one (or clear).
    if (existing.isNotEmpty) {
      await MeasurementStore.instance.save(email, existing.first.measurements);
    } else {
      await prefs.remove('naap_measurements_${email.toLowerCase()}');
      MeasurementStore.instance.revision.value++;
    }

    revision.value++;
    return true;
  }
}
