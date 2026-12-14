import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/post.dart';
import 'firebase_repo.dart';

/// Product posts in Firestore (US-047, US-048, US-050, US-052).
///
///   shops/{shopId}/drafts/{postId}    a post that isn't published yet, with
///                                     its photos (only the owner can read it)
///   posts/{postId}                    a published post, with the cover photo
///   posts/{postId}/photos/{index}     every photo, one per document
///
/// One photo per document keeps each document well under Firestore's 1 MB
/// limit, and the feed only ever reads the posts themselves.
///
/// Photos are stored as small JPEGs in Firestore so the project can stay on
/// the free Spark plan. Moving to Firebase Storage later only changes this
/// file: the rest of the app sees the same post and photo lists.
class PostRepo {
  PostRepo._();
  static final PostRepo instance = PostRepo._();

  CollectionReference<Map<String, dynamic>> get _posts => FirebaseRepo.db.collection('posts');

  /// A new post id, made on the phone with no network trip.
  String newId() => _posts.doc().id;

  /// Saves or replaces a draft, photos included. One document write: O(1).
  void saveDraft(String id, Map<String, dynamic> post, List<String> photos) {
    final shop = FirebaseRepo.uid;
    if (shop == null) return;
    final doc = FirebaseRepo.db.collection('shops').doc(shop).collection('drafts').doc(id);
    FirebaseRepo.write(doc.set({...post, 'photos': photos}), 'draft');
  }

  /// The draft with its photos, or null.
  Future<Map<String, dynamic>?> readDraft(String id) {
    final shop = FirebaseRepo.uid;
    if (shop == null) return Future.value(null);
    return FirebaseRepo.read(FirebaseRepo.db.collection('shops').doc(shop).collection('drafts').doc(id));
  }

  /// Every draft of my shop, newest first.
  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> drafts() async {
    final shop = FirebaseRepo.uid;
    if (shop == null) return [];
    final col = FirebaseRepo.db.collection('shops').doc(shop).collection('drafts');
    return FirebaseRepo.query(col.orderBy('createdAt', descending: true), key: col.path);
  }

  /// Publishes a post: the post, each photo and removing the draft go in one
  /// batch, so shoppers never see a post with missing photos.
  /// At most Post.maxPhotos * 2 + 2 writes: O(1).
  ///
  /// [post] leaves out the like, comment and report counters when editing,
  /// and the merge keeps the ones already saved.
  void publish(String id, Map<String, dynamic> post, List<String> photos) {
    final shop = FirebaseRepo.uid;
    if (shop == null) return;
    final batch = FirebaseRepo.db.batch();
    final doc = _posts.doc(id);
    batch.set(doc, post, SetOptions(merge: true));
    for (var i = 0; i < photos.length; i++) {
      batch.set(doc.collection('photos').doc('$i'), {'data': photos[i], 'shopId': shop});
    }
    // An edit may have fewer photos than before, so clear the slots after them.
    for (var i = photos.length; i < Post.maxPhotos; i++) {
      batch.delete(doc.collection('photos').doc('$i'));
    }
    batch.delete(FirebaseRepo.db.collection('shops').doc(shop).collection('drafts').doc(id));
    FirebaseRepo.write(batch.commit(), 'publish post');
  }

  /// One published post. [fresh] asks the server, so a product page shows
  /// stock changed in the last minute (US-050 AC4).
  Future<Map<String, dynamic>?> read(String id, {bool fresh = false}) =>
      fresh ? FirebaseRepo.readFresh(_posts.doc(id)) : FirebaseRepo.read(_posts.doc(id));

  /// Every photo of a published post, in order. Only read when the post is
  /// opened, never for the feed.
  Future<List<String>> photos(String id) async {
    final col = _posts.doc(id).collection('photos');
    final docs = await FirebaseRepo.query(col, key: col.path);
    final list = [...docs]..sort((a, b) => int.parse(a.id).compareTo(int.parse(b.id))); // at most 4: O(1)
    return [for (final d in list) d.data()['data'] as String? ?? ''];
  }

  /// US-050: pieces left per size. Only the shop owner can change it.
  void setStock(String id, Map<String, int> stock) {
    FirebaseRepo.write(_posts.doc(id).update({'stock': stock}), 'stock');
  }

  /// [after] is the last document of the page before: the cursor services
  /// pass back without needing to know it's a Firestore snapshot.
  static String _idOf(Object? after) => after is DocumentSnapshot ? after.id : '';

  /// One page of a shop's posts, newest first (US-048). [after] is the last
  /// post of the page before. Needs the shopId + createdAt index in
  /// firestore.indexes.json.
  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> byShop(
    String shopId, {
    Object? after,
    int pageSize = 12,
    bool fresh = false,
  }) {
    var q = _posts.where('shopId', isEqualTo: shopId).orderBy('createdAt', descending: true);
    if (after is DocumentSnapshot) q = q.startAfterDocument(after);
    return FirebaseRepo.query(q.limit(pageSize), key: 'posts/shop/$shopId/${_idOf(after)}', fresh: fresh);
  }

  /// One page of posts from the given shops (at most 30 ids, Firestore's
  /// limit for whereIn), newest first. Used for "shops I follow first" (US-052).
  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> fromShops(
    List<String> shopIds, {
    Object? after,
    int pageSize = 10,
    bool fresh = false,
  }) {
    if (shopIds.isEmpty) return Future.value(const []);
    var q = _posts.where('shopId', whereIn: shopIds).orderBy('createdAt', descending: true);
    if (after is DocumentSnapshot) q = q.startAfterDocument(after);
    return FirebaseRepo.query(q.limit(pageSize), key: 'posts/following/${_idOf(after)}', fresh: fresh);
  }

  /// One page of every post, newest first (US-052).
  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> latest({
    Object? after,
    int pageSize = 10,
    bool fresh = false,
  }) {
    var q = _posts.orderBy('createdAt', descending: true);
    if (after is DocumentSnapshot) q = q.startAfterDocument(after);
    return FirebaseRepo.query(q.limit(pageSize), key: 'posts/all/${_idOf(after)}', fresh: fresh);
  }
}
