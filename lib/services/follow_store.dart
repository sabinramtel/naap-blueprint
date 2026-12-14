import 'package:flutter/foundation.dart';

import '../repo/follow_repo.dart';
import 'shop_store.dart';

/// One shop I follow, for the Following list (US-053 AC4).
class FollowedShop {
  final String id;
  final String name;
  const FollowedShop(this.id, this.name);
}

/// The shops I follow (US-053), through FollowRepo.
///
/// The ids are loaded once into a Set, so "do I follow this shop?" on every
/// post in the feed is O(1). The list keeps the newest follow first.
class FollowStore {
  FollowStore._();
  static final FollowStore instance = FollowStore._();

  /// Goes up on every follow or unfollow, so the feed and buttons update.
  final ValueNotifier<int> revision = ValueNotifier<int>(0);

  final Set<String> _ids = {};
  final List<FollowedShop> _list = [];
  Future<void>? _loading;

  /// Loads the list once per session; later calls reuse it.
  Future<void> load() => _loading ??= _fetch();

  Future<void> _fetch() async {
    final rows = await FollowRepo.instance.list();
    _list
      ..clear()
      ..addAll([for (final r in rows) FollowedShop(r['id'] as String, r['shopName'] as String? ?? '')]);
    _ids
      ..clear()
      ..addAll(_list.map((s) => s.id));
  }

  bool isFollowing(String shopId) => _ids.contains(shopId);

  /// Newest follow first. Copy, so callers can't change the store.
  List<FollowedShop> get following => List.unmodifiable(_list);

  /// Ids for the feed, newest follow first.
  List<String> get ids => [for (final s in _list) s.id];

  /// Follows or unfollows. Memory changes first, so the button flips at once.
  Future<void> toggle(String shopId, String shopName) async {
    await load();
    if (_ids.remove(shopId)) {
      _list.removeWhere((s) => s.id == shopId); // O(n) in shops I follow
      FollowRepo.instance.unfollow(shopId);
      ShopStore.instance.changeFollowers(shopId, -1);
    } else {
      _ids.add(shopId);
      _list.insert(0, FollowedShop(shopId, shopName));
      FollowRepo.instance.follow(shopId, shopName);
      ShopStore.instance.changeFollowers(shopId, 1);
    }
    revision.value++;
  }

  /// Forgets everything, on log out.
  void clear() {
    _ids.clear();
    _list.clear();
    _loading = null;
  }
}
