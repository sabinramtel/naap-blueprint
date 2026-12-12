import 'package:flutter/foundation.dart';

import '../models/measurements.dart';
import '../repo/measurement_repo.dart';
import 'family_store.dart';

/// The current measurements (US-017), saved in Firestore through
/// MeasurementRepo (users/{uid}/people/{owner}). One document: O(1).
///
/// US-043: [owner] is 'me' for the account holder, or the family member
/// being shopped for, so every screen that reads measurements shows theirs.
///
/// [email] is kept in the method signatures so the screens didn't change.
/// The data always belongs to the signed-in account.
class MeasurementStore {
  MeasurementStore._();
  static final MeasurementStore instance = MeasurementStore._();

  /// Goes up on every save so Home can refresh its size card.
  final ValueNotifier<int> revision = ValueNotifier<int>(0);

  Future<String> _owner(String email) => FamilyStore.instance.ownerId(email);

  Future<Measurements?> load(String email) async {
    final json = await MeasurementRepo.instance.read(await _owner(email));
    return json == null ? null : Measurements.fromJson(json);
  }

  Future<void> save(String email, Measurements m) async {
    MeasurementRepo.instance.save(await _owner(email), m.toJson());
    revision.value++;
  }

  /// Forgets the current measurements of whoever is chosen now.
  Future<void> clear(String email) async {
    MeasurementRepo.instance.clear(await _owner(email));
    revision.value++;
  }
}
