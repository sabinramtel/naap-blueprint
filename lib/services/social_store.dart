import 'package:flutter/foundation.dart';

import '../models/comment.dart';
import '../repo/firebase_repo.dart';
import '../repo/social_repo.dart';
import 'auth_service.dart';

/// Likes and comments (US-054), through SocialRepo.
///
/// My likes are read once into a Set, so filling the like button on every
/// post in the feed is O(1) each. Comments are read per post, only when the
/// comments sheet opens.
class SocialStore {
  SocialStore._();
  static final SocialStore instance = SocialStore._();

  final ValueNotifier<int> revision = ValueNotifier<int>(0);

  final Set<String> _liked = {};
  Future<void>? _loading;

  Future<void> load() => _loading ??= SocialRepo.instance.likedIds().then((ids) {
        _liked
          ..clear()
          ..addAll(ids);
      });

  bool isLiked(String postId) => _liked.contains(postId);

  /// Likes or unlikes and returns the new state. The Set changes first, so
  /// the button fills at once even offline.
  Future<bool> toggleLike(String postId) async {
    await load();
    final liked = !_liked.remove(postId);
    if (liked) _liked.add(postId);
    SocialRepo.instance.setLiked(postId, liked);
    revision.value++;
    return liked;
  }

  Future<List<Comment>> comments(String postId, {bool fresh = false}) async =>
      [for (final d in await SocialRepo.instance.comments(postId, fresh: fresh)) Comment.fromJson(d.id, d.data())];

  /// Adds my comment and returns it, so the sheet shows it at once.
  Comment addComment(String postId, String text) {
    final user = AuthService.instance.currentUser;
    final comment = Comment(
      id: SocialRepo.instance.newCommentId(postId),
      uid: FirebaseRepo.uid ?? '',
      name: user?.name ?? '',
      text: text.trim(),
      createdAt: DateTime.now(),
    );
    SocialRepo.instance.addComment(postId, comment.id, comment.toJson());
    revision.value++;
    return comment;
  }

  /// Only my own comments can be deleted (AC4); the rules check it too.
  bool isMine(Comment c) => c.uid == FirebaseRepo.uid;

  void deleteComment(String postId, Comment c) {
    if (!isMine(c)) return;
    SocialRepo.instance.deleteComment(postId, c.id);
    revision.value++;
  }

  void clear() {
    _liked.clear();
    _loading = null;
  }
}
