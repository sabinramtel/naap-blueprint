import 'package:flutter/foundation.dart';

import '../models/post.dart';
import '../repo/post_repo.dart';
import 'follow_store.dart';
import 'post_store.dart';
import 'report_store.dart';
import 'saved_store.dart';
import 'social_store.dart';

/// The Home feed (US-052): posts from shops I follow first, then everyone
/// else, newest first, 10 at a time.
///
/// How a page is built:
/// 1. Posts from the shops I follow (up to 30 shops, Firestore's whereIn
///    limit), using a cursor so each page starts where the last one ended.
/// 2. When those run out, every post, again with a cursor. Posts from shops
///    I follow are skipped there, because they were already shown.
///
/// Skipping uses Sets: shops I follow, posts already shown and posts I
/// reported, so each check is O(1). One page costs one or two queries of 10
/// posts, and the cover photo is already on each post.
class FeedStore {
  FeedStore._();
  static final FeedStore instance = FeedStore._();

  static const int pageSize = 10;
  static const int maxFollowedShops = 30;

  final ValueNotifier<int> revision = ValueNotifier<int>(0);

  Object? _afterFollowing;
  Object? _afterAll;
  bool _followingDone = false;
  bool _allDone = false;
  final Set<String> _shown = {};

  bool get hasMore => !(_followingDone && _allDone);

  /// Starts again from the newest post, for pull to refresh.
  void reset() {
    _afterFollowing = null;
    _afterAll = null;
    _followingDone = false;
    _allDone = false;
    _shown.clear();
  }

  /// The next page. [fresh] asks the server, so pull to refresh shows new posts.
  Future<List<Post>> nextPage({bool fresh = false}) async {
    // Likes, saves, follows and reports are each one query, loaded once.
    await Future.wait([
      FollowStore.instance.load(),
      ReportStore.instance.load(),
      SocialStore.instance.load(),
      SavedStore.instance.load(),
    ]);
    final followed = FollowStore.instance.ids.take(maxFollowedShops).toList();
    final followedSet = followed.toSet();
    if (followed.isEmpty) _followingDone = true;

    final page = <Post>[];
    while (page.length < pageSize && hasMore) {
      final fromFollowing = !_followingDone;
      final docs = fromFollowing
          ? await PostRepo.instance.fromShops(followed, after: _afterFollowing, pageSize: pageSize, fresh: fresh)
          : await PostRepo.instance.latest(after: _afterAll, pageSize: pageSize, fresh: fresh);
      if (fromFollowing) {
        if (docs.isNotEmpty) _afterFollowing = docs.last;
        if (docs.length < pageSize) _followingDone = true;
      } else {
        if (docs.isNotEmpty) _afterAll = docs.last;
        if (docs.length < pageSize) _allDone = true;
      }
      for (final d in docs) {
        final post = Post.fromJson(d.id, d.data());
        if (!fromFollowing && followedSet.contains(post.shopId)) continue;
        if (ReportStore.instance.isHidden(post)) continue;
        if (!_shown.add(post.id)) continue; // already on screen
        page.add(PostStore.instance.remember(post));
      }
    }
    return page;
  }
}
