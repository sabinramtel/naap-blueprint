import 'firebase_repo.dart';

/// Notifications in Firestore (US-021), at users/{uid}/notifications/{id}.
/// Firestore sorts newest first, so the app doesn't.
class NotificationRepo {
  NotificationRepo._();
  static final NotificationRepo instance = NotificationRepo._();

  /// Every notification as saved JSON, newest first.
  Future<List<Map<String, dynamic>>> list() async {
    final col = FirebaseRepo.userDoc()?.collection('notifications');
    final docs = await FirebaseRepo.query(col?.orderBy('createdAt', descending: true), key: col?.path ?? '');
    return [for (final d in docs) d.data()];
  }

  /// Saves several at once, in one batch. Each map needs an 'id'.
  void addAll(List<Map<String, dynamic>> items) {
    final col = FirebaseRepo.userDoc()?.collection('notifications');
    if (col == null) return;
    final batch = FirebaseRepo.db.batch();
    for (final n in items) {
      batch.set(col.doc(n['id'] as String), n);
    }
    FirebaseRepo.write(batch.commit(), 'notifications');
  }

  void markRead(String id) {
    final doc = FirebaseRepo.userDoc()?.collection('notifications').doc(id);
    if (doc == null) return;
    FirebaseRepo.write(doc.update({'read': true}), 'mark read');
  }
}
