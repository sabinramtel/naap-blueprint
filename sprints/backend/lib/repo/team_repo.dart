import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'firebase_repo.dart';

/// Things sent to the NAAP team: Help feedback (US-023) and brand requests
/// (US-015). They go in shared collections the team reads in the Firebase
/// console. The app can add to them but never read them back.
class TeamRepo {
  TeamRepo._();
  static final TeamRepo instance = TeamRepo._();

  void sendFeedback(String text) => _send('feedback', {'text': text});

  void requestBrand(String brand) => _send('brandRequests', {'brand': brand});

  void _send(String collection, Map<String, dynamic> data) {
    final uid = FirebaseRepo.uid;
    if (uid == null) return;
    FirebaseRepo.write(
      FirebaseRepo.db.collection(collection).doc().set({
        ...data,
        'uid': uid,
        'email': FirebaseAuth.instance.currentUser?.email,
        'sentAt': FieldValue.serverTimestamp(),
      }),
      collection,
    );
  }
}
