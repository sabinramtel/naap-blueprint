import 'package:cloud_firestore/cloud_firestore.dart';

import 'firebase_repo.dart';

/// Family profiles in Firestore (US-043). Each person has a document at
/// users/{uid}/people/{memberId} with name, relation and height, marked
/// member: true. Their measurements and scans sit inside it, next to the
/// account holder's own document, people/me.
class FamilyRepo {
  FamilyRepo._();
  static final FamilyRepo instance = FamilyRepo._();

  CollectionReference<Map<String, dynamic>>? get _people => FirebaseRepo.userDoc()?.collection('people');

  /// Every family member as saved JSON, with 'id' filled in.
  Future<List<Map<String, dynamic>>> list() async {
    final docs = await FirebaseRepo.query(_people?.where('member', isEqualTo: true), key: '${_people?.path}/members');
    return [for (final d in docs) {...d.data(), 'id': d.id}];
  }

  /// One family member, or null when they don't exist (any more).
  Future<Map<String, dynamic>?> read(String id) async {
    final data = await FirebaseRepo.read(_people?.doc(id));
    if (data == null || data['member'] != true) return null;
    return {...data, 'id': id};
  }

  void save(String id, Map<String, dynamic> member) {
    final doc = _people?.doc(id);
    if (doc == null) return;
    FirebaseRepo.write(doc.set({...member, 'member': true}, SetOptions(merge: true)), 'family member');
  }

  /// Deletes the person with their measurements and every scan, in one batch.
  Future<void> delete(String id) async {
    final doc = _people?.doc(id);
    if (doc == null) return;
    final scans = await FirebaseRepo.query(doc.collection('scans'), key: '${doc.path}/scans', fresh: true);
    final batch = FirebaseRepo.db.batch();
    for (final s in scans) {
      batch.delete(s.reference);
    }
    batch.delete(doc);
    FirebaseRepo.write(batch.commit(), 'remove family member');
  }
}
