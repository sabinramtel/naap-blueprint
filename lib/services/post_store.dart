import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../models/post.dart';
import '../repo/post_repo.dart';

/// Shops' posts (US-047, US-048, US-050), through PostRepo.
///
/// Photos come in already shrunk by the picker (800 px wide, quality 60),
/// which is about 60 to 120 KB each. They are turned into text (base64) here,
/// once, so the repo can store them.
///
/// Every post read is kept in a Map by id, so opening a post from the feed,
/// Saved or a shop's grid reuses it: O(1), no network.
class PostStore {
  PostStore._();
  static final PostStore instance = PostStore._();

  /// A photo bigger than this after encoding is refused, so a post with four
  /// photos still fits easily in Firestore's 1 MB per document.
  static const int maxPhotoChars = 230 * 1024;

  /// Goes up on every publish or stock change, so grids and the feed reload.
  final ValueNotifier<int> revision = ValueNotifier<int>(0);

  final Map<String, Post> _cache = {};

  String newId() => PostRepo.instance.newId();

  /// Encodes one photo, or returns null when it is too big. O(photo size).
  String? encodePhoto(Uint8List bytes) {
    final text = base64Encode(bytes);
    return text.length > maxPhotoChars ? null : text;
  }

  /// Keeps a post that came from a list, so opening it later costs nothing.
  Post remember(Post post) => _cache[post.id] = post;

  /// One post. From memory when seen before, unless [fresh] (a product page
  /// asks fresh so stock is never more than a moment old).
  Future<Post?> byId(String id, {bool fresh = false}) async {
    final cached = _cache[id];
    if (!fresh && cached != null) return cached;
    final json = await PostRepo.instance.read(id, fresh: fresh);
    if (json == null) return cached;
    return _cache[id] = Post.fromJson(id, json);
  }

  /// US-048: one page of a shop's posts, newest first, 12 at a time.
  /// Returns the posts and the cursor for the next page (null when done).
  Future<(List<Post>, Object?)> shopPage(String shopId, {Object? after, bool fresh = false}) async {
    const pageSize = 12;
    final docs = await PostRepo.instance.byShop(shopId, after: after, pageSize: pageSize, fresh: fresh);
    final posts = [for (final d in docs) remember(Post.fromJson(d.id, d.data()))];
    return (posts, docs.length < pageSize ? null : docs.last as Object);
  }

  /// Saves the post as a draft with its photos. Nothing shows to shoppers.
  void saveDraft(Post post, List<String> photos) {
    PostRepo.instance.saveDraft(post.id, _withCover(post, photos).toJson(), photos);
    revision.value++;
  }

  /// A saved draft and its photos, for editing.
  Future<(Post, List<String>)?> loadDraft(String id) async {
    final json = await PostRepo.instance.readDraft(id);
    if (json == null) return null;
    final photos = [for (final p in (json['photos'] as List?) ?? const []) p.toString()];
    return (Post.fromJson(id, json), photos);
  }

  /// My shop's drafts, newest first.
  Future<List<Post>> drafts() async =>
      [for (final d in await PostRepo.instance.drafts()) Post.fromJson(d.id, d.data())];

  /// Every photo of a published post (US-058, and editing for US-047 AC4).
  Future<List<String>> photosOf(String id) => PostRepo.instance.photos(id);

  /// Publishes the post: shoppers see it in the feed (US-047 AC3).
  /// Publishing again with the same id replaces it, which is how edits work
  /// (AC4); the like, comment and report counters stay as they were.
  void publish(Post post, List<String> photos, {required bool isNew}) {
    final full = _withCover(post, photos);
    final json = full.toJson();
    if (!isNew) {
      json
        ..remove('likes')
        ..remove('comments')
        ..remove('reports');
    }
    PostRepo.instance.publish(post.id, json, photos);
    _cache[post.id] = full;
    revision.value++;
  }

  /// US-050: saves pieces left per size. Shoppers see it on their next look
  /// at the product page, which always reads fresh.
  void setStock(Post post, Map<String, int> stock) {
    PostRepo.instance.setStock(post.id, stock);
    final json = post.toJson()..['stock'] = stock;
    _cache[post.id] = Post.fromJson(post.id, json);
    revision.value++;
  }

  /// The cover is the first photo. Kept on the post so the feed needs no extra read.
  Post _withCover(Post post, List<String> photos) {
    final json = post.toJson()
      ..['cover'] = photos.isEmpty ? null : photos.first
      ..['photoCount'] = photos.length;
    return Post.fromJson(post.id, json);
  }

  /// Forgets every post, on log out.
  void clear() => _cache.clear();
}
