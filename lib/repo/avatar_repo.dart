import 'package:cloud_firestore/cloud_firestore.dart';

import 'firebase_repo.dart';

/// My avatar's settings in Firestore (US-069, US-071, US-074), at
/// users/{uid}/people/{owner}/avatar/settings, next to that person's
/// measurements. One small document: O(1) to read, save or delete.
///
/// It sits inside my own folder, so the existing rules already keep it private.
class AvatarRepo {
  AvatarRepo._();
  static final AvatarRepo instance = AvatarRepo._();

  Future<Map<String, dynamic>?> read(String owner) => FirebaseRepo.read(_doc(owner));

  void save(String owner, Map<String, dynamic> avatar) {
    final doc = _doc(owner);
    if (doc == null) return;
    FirebaseRepo.write(doc.set(avatar), 'avatar');
  }

  /// US-074 AC2: removes the avatar from the server; Firestore removes the
  /// phone's copy at the same time.
  void delete(String owner) {
    final doc = _doc(owner);
    if (doc == null) return;
    FirebaseRepo.write(doc.delete(), 'delete avatar');
  }

  DocumentReference<Map<String, dynamic>>? _doc(String owner) => FirebaseRepo.person(owner)?.collection('avatar').doc('settings');
}
