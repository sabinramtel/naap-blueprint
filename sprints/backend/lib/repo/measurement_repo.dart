import 'package:cloud_firestore/cloud_firestore.dart';

import 'firebase_repo.dart';

/// Current measurements in Firestore (US-017), at
/// users/{uid}/people/{owner}, field "current". [owner] is 'me' for the
/// account holder. One document: O(1).
class MeasurementRepo {
  MeasurementRepo._();
  static final MeasurementRepo instance = MeasurementRepo._();

  Future<Map<String, dynamic>?> read(String owner) async {
    final data = await FirebaseRepo.read(FirebaseRepo.person(owner));
    final current = data?['current'];
    return current is Map ? Map<String, dynamic>.from(current) : null;
  }

  void save(String owner, Map<String, dynamic> measurements) {
    final doc = FirebaseRepo.person(owner);
    if (doc == null) return;
    FirebaseRepo.write(doc.set({'current': measurements}, SetOptions(merge: true)), 'measurements');
  }

  void clear(String owner) {
    final doc = FirebaseRepo.person(owner);
    if (doc == null) return;
    FirebaseRepo.write(doc.set({'current': FieldValue.delete()}, SetOptions(merge: true)), 'clear measurements');
  }
}
