import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/measurements.dart';
import 'cloud.dart';

/// The current measurements (US-017), saved in Firestore at
/// users/{uid}/people/me, field "current". One document: O(1).
///
/// [email] is kept in the method signatures so the screens didn't change.
/// The data always belongs to the signed-in account.
class MeasurementStore {
  MeasurementStore._();
  static final MeasurementStore instance = MeasurementStore._();

  /// Goes up on every save so Home can refresh its size card.
  final ValueNotifier<int> revision = ValueNotifier<int>(0);

  static const String owner = 'me';

  Future<Measurements?> load(String email) async {
    final data = await Cloud.read(Cloud.person(owner));
    final current = data?['current'];
    if (current is! Map) return null;
    return Measurements.fromJson(Map<String, dynamic>.from(current));
  }

  Future<void> save(String email, Measurements m) async {
    final doc = Cloud.person(owner);
    if (doc != null) {
      Cloud.write(doc.set({'current': m.toJson()}, SetOptions(merge: true)), 'measurements');
    }
    revision.value++;
  }

  /// Forgets the current measurements, for example after the last scan is deleted.
  Future<void> clear(String email) async {
    final doc = Cloud.person(owner);
    if (doc != null) {
      Cloud.write(doc.set({'current': FieldValue.delete()}, SetOptions(merge: true)), 'clear measurements');
    }
    revision.value++;
  }
}
