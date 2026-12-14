import 'firebase_repo.dart';

/// Scan history in Firestore (US-036), at
/// users/{uid}/people/{owner}/scans/{scanId}. Only the numbers are saved,
/// never the photos. Firestore sorts newest first, so the app doesn't.
class ScanRepo {
  ScanRepo._();
  static final ScanRepo instance = ScanRepo._();

  /// Every scan as saved JSON, newest first.
  Future<List<Map<String, dynamic>>> list(String owner) async {
    final scans = FirebaseRepo.person(owner)?.collection('scans');
    final docs = await FirebaseRepo.query(scans?.orderBy('scannedAt', descending: true), key: scans?.path ?? '');
    return [for (final d in docs) d.data()];
  }

  void add(String owner, String id, Map<String, dynamic> scan) {
    final doc = FirebaseRepo.person(owner)?.collection('scans').doc(id);
    if (doc == null) return;
    FirebaseRepo.write(doc.set(scan), 'scan');
  }

  void delete(String owner, String id) {
    final doc = FirebaseRepo.person(owner)?.collection('scans').doc(id);
    if (doc == null) return;
    FirebaseRepo.write(doc.delete(), 'delete scan');
  }
}
