import 'package:flutter/foundation.dart';

import '../models/measurements.dart';
import '../models/scan_record.dart';
import 'cloud.dart';
import 'measurement_store.dart';

/// Every body scan for one account (US-036), saved in Firestore at
/// users/{uid}/people/me/scans/{scanId}. Only the numbers are saved, never
/// the photos.
///
/// - Newest scan first: Firestore sorts on scannedAt, so the app doesn't.
/// - A new scan also becomes the current measurements, so Home's size card
///   updates (US-036 AC1).
/// - [revision] goes up on every change so History and Home rebuild.
///
/// [email] stays in the signatures so the screens didn't change. The data
/// always belongs to the signed-in account.
class ScanHistoryStore {
  ScanHistoryStore._();
  static final ScanHistoryStore instance = ScanHistoryStore._();

  final ValueNotifier<int> revision = ValueNotifier<int>(0);

  static const String owner = MeasurementStore.owner;

  /// All scans, newest first. Empty when there are none or nobody is signed in.
  Future<List<ScanRecord>> loadAll(String email) async {
    final scans = Cloud.person(owner)?.collection('scans');
    final docs = await Cloud.query(scans?.orderBy('scannedAt', descending: true));
    return [for (final d in docs) ScanRecord.fromJson(d.data())];
  }

  /// Saves a new scan and makes it the current measurement (US-036 AC1).
  Future<void> save(String email, Measurements measurements) async {
    final now = DateTime.now();
    final record = ScanRecord(
      id: now.millisecondsSinceEpoch.toString(),
      scannedAt: now,
      measurements: measurements,
    );
    final doc = Cloud.person(owner)?.collection('scans').doc(record.id);
    if (doc != null) Cloud.write(doc.set(record.toJson()), 'scan');
    await MeasurementStore.instance.save(email, measurements);
    revision.value++;
  }

  /// Permanently deletes one scan (US-036 AC4). Returns false if it wasn't found.
  /// When the newest scan goes, the next one becomes current, or none at all.
  Future<bool> delete(String email, String id) async {
    final existing = await loadAll(email);
    final before = existing.length;
    existing.removeWhere((r) => r.id == id);
    if (existing.length == before) return false;

    final doc = Cloud.person(owner)?.collection('scans').doc(id);
    if (doc != null) Cloud.write(doc.delete(), 'delete scan');

    if (existing.isNotEmpty) {
      await MeasurementStore.instance.save(email, existing.first.measurements);
    } else {
      await MeasurementStore.instance.clear(email);
    }
    revision.value++;
    return true;
  }
}
