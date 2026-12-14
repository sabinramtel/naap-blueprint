import 'package:cloud_firestore/cloud_firestore.dart';

import 'firebase_repo.dart';

/// Likes and comments on posts (US-054).
///
///   users/{uid}/liked/{postId}           the posts I like, read once as a set
///   posts/{postId}.likes / .comments     counters, changed by one each time
///   posts/{postId}/comments/{id}         the comments
///
/// Keeping my likes under my own account means the feed knows which hearts
/// to fill from one query, instead of one read per post.
class SocialRepo {
  SocialRepo._();
  static final SocialRepo instance = SocialRepo._();

  CollectionReference<Map<String, dynamic>> _comments(String postId) =>
      FirebaseRepo.db.collection('posts').doc(postId).collection('comments');

  /// Ids of every post I like.
  Future<List<String>> likedIds() async {
    final col = FirebaseRepo.userDoc()?.collection('liked');
    if (col == null) return [];
    final docs = await FirebaseRepo.query(col, key: col.path);
    return [for (final d in docs) d.id];
  }

  /// Like or unlike: my record and the counter in one batch. O(1).
  void setLiked(String postId, bool liked) {
    final mine = FirebaseRepo.userDoc()?.collection('liked').doc(postId);
    if (mine == null) return;
    final batch = FirebaseRepo.db.batch();
    if (liked) {
      batch.set(mine, {'at': DateTime.now().millisecondsSinceEpoch});
    } else {
      batch.delete(mine);
    }
    batch.update(FirebaseRepo.db.collection('posts').doc(postId), {'likes': FieldValue.increment(liked ? 1 : -1)});
    FirebaseRepo.write(batch.commit(), 'like');
  }

  /// The newest [limit] comments, newest first.
  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> comments(String postId,
      {int limit = 50, bool fresh = false}) {
    final col = _comments(postId);
    return FirebaseRepo.query(col.orderBy('createdAt', descending: true).limit(limit), key: col.path, fresh: fresh);
  }

  /// A new comment id, made on the phone.
  String newCommentId(String postId) => _comments(postId).doc().id;

  /// Adds a comment and raises the counter, in one batch.
  void addComment(String postId, String id, Map<String, dynamic> comment) {
    final batch = FirebaseRepo.db.batch();
    batch.set(_comments(postId).doc(id), comment);
    batch.update(FirebaseRepo.db.collection('posts').doc(postId), {'comments': FieldValue.increment(1)});
    FirebaseRepo.write(batch.commit(), 'comment');
  }

  /// Deletes my comment and lowers the counter, in one batch.
  void deleteComment(String postId, String id) {
    final batch = FirebaseRepo.db.batch();
    batch.delete(_comments(postId).doc(id));
    batch.update(FirebaseRepo.db.collection('posts').doc(postId), {'comments': FieldValue.increment(-1)});
    FirebaseRepo.write(batch.commit(), 'delete comment');
  }
}
