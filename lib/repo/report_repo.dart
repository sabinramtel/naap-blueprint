import 'package:cloud_firestore/cloud_firestore.dart';

import 'firebase_repo.dart';

/// Reports of posts and shops (US-059).
///
///   reports/{id}                  sent to the team, who read them in the console
///   users/{uid}/hidden/{postId}   posts I reported, hidden from my feed
///   posts/{postId}.reports        a counter; at 5 the post is hidden for everyone
class ReportRepo {
  ReportRepo._();
  static final ReportRepo instance = ReportRepo._();

  /// Ids of the posts I have hidden.
  Future<List<String>> hiddenIds() async {
    final col = FirebaseRepo.userDoc()?.collection('hidden');
    if (col == null) return [];
    final docs = await FirebaseRepo.query(col, key: col.path);
    return [for (final d in docs) d.id];
  }

  /// Reports a post: the report, hiding it for me and the counter, in one batch.
  void reportPost({required String postId, required String shopId, required String reason}) {
    final uid = FirebaseRepo.uid;
    final hidden = FirebaseRepo.userDoc()?.collection('hidden').doc(postId);
    if (uid == null || hidden == null) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    final batch = FirebaseRepo.db.batch();
    batch.set(FirebaseRepo.db.collection('reports').doc(), {
      'uid': uid,
      'postId': postId,
      'shopId': shopId,
      'reason': reason,
      'createdAt': now,
    });
    batch.set(hidden, {'at': now});
    batch.update(FirebaseRepo.db.collection('posts').doc(postId), {'reports': FieldValue.increment(1)});
    FirebaseRepo.write(batch.commit(), 'report post');
  }

  /// Reports a shop to the team (US-059 AC4).
  void reportShop({required String shopId, required String shopName, required String reason}) {
    final uid = FirebaseRepo.uid;
    if (uid == null) return;
    FirebaseRepo.write(
      FirebaseRepo.db.collection('reports').doc().set({
        'uid': uid,
        'shopId': shopId,
        'shopName': shopName,
        'reason': reason,
        'createdAt': DateTime.now().millisecondsSinceEpoch,
      }),
      'report shop',
    );
  }
}
