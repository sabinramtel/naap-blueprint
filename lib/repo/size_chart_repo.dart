import 'package:cloud_firestore/cloud_firestore.dart';

import 'firebase_repo.dart';

/// Shops' size charts in Firestore (US-065, US-066), at sizeCharts/{shopId}:
///
///   charts      a map from kind of clothing ('top', 'jeans', 'dress') to
///               its rows and the date it was saved
///
/// All of a shop's charts are in one document, so showing size advice for a
/// shop's posts is one read per shop: O(1).
class SizeChartRepo {
  SizeChartRepo._();
  static final SizeChartRepo instance = SizeChartRepo._();

  Future<Map<String, dynamic>?> read(String shopId) =>
      FirebaseRepo.read(FirebaseRepo.db.collection('sizeCharts').doc(shopId));

  /// Saves one kind of clothing's chart for my shop, keeping the others.
  void save(String garment, Map<String, dynamic> chart) {
    final id = FirebaseRepo.uid;
    if (id == null) return;
    FirebaseRepo.write(
      FirebaseRepo.db.collection('sizeCharts').doc(id).set({
        'charts': {garment: chart},
      }, SetOptions(merge: true)),
      'size chart',
    );
  }
}
