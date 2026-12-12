import 'package:flutter/foundation.dart';

import '../models/measurements.dart';
import '../repo/measurement_repo.dart';

/// The current measurements (US-017), saved in Firestore through
/// MeasurementRepo (users/{uid}/people/me). One document: O(1).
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
    final json = await MeasurementRepo.instance.read(owner);
    return json == null ? null : Measurements.fromJson(json);
  }

  Future<void> save(String email, Measurements m) async {
    MeasurementRepo.instance.save(owner, m.toJson());
    revision.value++;
  }

  /// Forgets the current measurements, for example after the last scan is deleted.
  Future<void> clear(String email) async {
    MeasurementRepo.instance.clear(owner);
    revision.value++;
  }
}
