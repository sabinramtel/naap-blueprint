import 'firebase_repo.dart';

/// Saved items (US-055, US-056), at users/{uid}/saved/{postId}. Each record
/// keeps the price when it was saved, so Saved can show a price drop.
class SavedRepo {
  SavedRepo._();
  static final SavedRepo instance = SavedRepo._();

  /// Every saved item, newest first, as {id, priceNpr, savedAt}.
  Future<List<Map<String, dynamic>>> list() async {
    final col = FirebaseRepo.userDoc()?.collection('saved');
    if (col == null) return [];
    final docs = await FirebaseRepo.query(col.orderBy('savedAt', descending: true), key: col.path);
    return [for (final d in docs) {...d.data(), 'id': d.id}];
  }

  void save(String postId, int priceNpr) {
    final doc = FirebaseRepo.userDoc()?.collection('saved').doc(postId);
    if (doc == null) return;
    FirebaseRepo.write(doc.set({'priceNpr': priceNpr, 'savedAt': DateTime.now().millisecondsSinceEpoch}), 'save');
  }

  void remove(String postId) {
    final doc = FirebaseRepo.userDoc()?.collection('saved').doc(postId);
    if (doc == null) return;
    FirebaseRepo.write(doc.delete(), 'unsave');
  }
}
