import 'package:flutter/foundation.dart';

import '../models/post.dart';
import '../repo/saved_repo.dart';
import 'post_store.dart';

/// One saved item with the price it had when saved (US-056 AC3).
class SavedItem {
  final Post post;
  final int savedPriceNpr;
  const SavedItem(this.post, this.savedPriceNpr);

  bool get priceDropped => post.priceNpr < savedPriceNpr;
}

/// Saved items (US-055, US-056), through SavedRepo.
///
/// The saved ids sit in a Map from post id to the price when saved, so the
/// heart on every card is an O(1) lookup.
class SavedStore {
  SavedStore._();
  static final SavedStore instance = SavedStore._();

  final ValueNotifier<int> revision = ValueNotifier<int>(0);

  final Map<String, int> _savedPrice = {};
  final List<String> _order = []; // newest first
  Future<void>? _loading;

  Future<void> load() => _loading ??= _fetch();

  Future<void> _fetch() async {
    final rows = await SavedRepo.instance.list();
    _savedPrice.clear();
    _order.clear();
    for (final r in rows) {
      final id = r['id'] as String;
      _savedPrice[id] = (r['priceNpr'] as num?)?.toInt() ?? 0;
      _order.add(id);
    }
  }

  bool isSaved(String postId) => _savedPrice.containsKey(postId);

  /// Saves or removes and returns the new state (US-055 AC1, AC2).
  Future<bool> toggle(Post post) async {
    await load();
    final nowSaved = _savedPrice.remove(post.id) == null;
    if (nowSaved) {
      _savedPrice[post.id] = post.priceNpr;
      _order.insert(0, post.id);
      SavedRepo.instance.save(post.id, post.priceNpr);
      PostStore.instance.remember(post);
    } else {
      _order.remove(post.id); // O(n) in saved items
      SavedRepo.instance.remove(post.id);
    }
    revision.value++;
    return nowSaved;
  }

  /// Every saved item with its current post (US-056). The posts are read at
  /// the same time, not one after another, and come from memory when the
  /// feed already loaded them. A post that was deleted is skipped.
  Future<List<SavedItem>> items() async {
    await load();
    final ids = List.of(_order);
    final posts = await Future.wait([for (final id in ids) PostStore.instance.byId(id)]);
    return [
      for (var i = 0; i < ids.length; i++)
        if (posts[i] != null) SavedItem(posts[i]!, _savedPrice[ids[i]] ?? posts[i]!.priceNpr),
    ];
  }

  void clear() {
    _savedPrice.clear();
    _order.clear();
    _loading = null;
  }
}
