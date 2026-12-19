import 'package:cloud_firestore/cloud_firestore.dart';

import 'firebase_repo.dart';

/// The NAAP team's review work (US-075).
///
///   admins/{uid}            one document per team account, added by hand in
///                           the Firebase console; the rules check it
///   shops/{id}.status       pending, approved or rejected
///   shops/{id}.verified     the badge (US-051)
///   badgeRequests/{shopId}  a shop's request with its registration photo
///   reports/{id}            reports of posts and shops (US-059)
///
/// Lists are read straight from the server ([FirebaseRepo.query] with
/// fresh), since two team members may be reviewing at once, and 20 or 50 at
/// a time so the screen stays quick.
class AdminRepo {
  AdminRepo._();
  static final AdminRepo instance = AdminRepo._();

  static const int page = 20;

  /// True when my account is on the team's admin list. One read: O(1).
  Future<bool> isAdmin() async {
    final uid = FirebaseRepo.uid;
    if (uid == null) return false;
    final json = await FirebaseRepo.readFresh(FirebaseRepo.db.collection('admins').doc(uid));
    return json != null;
  }

  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> pendingShops() => FirebaseRepo.query(
        FirebaseRepo.db.collection('shops').where('status', isEqualTo: 'pending').limit(page),
        key: 'admin-pending-shops',
        fresh: true,
      );

  /// Approve or reject a shop (AC2).
  void setShopStatus(String shopId, String status) => FirebaseRepo.write(
        FirebaseRepo.db.collection('shops').doc(shopId).update({'status': status}),
        'shop status',
      );

  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> badgeRequests() => FirebaseRepo.query(
        FirebaseRepo.db.collection('badgeRequests').limit(page),
        key: 'admin-badge-requests',
        fresh: true,
      );

  /// Grant gives the shop the badge; both end the request (AC3).
  void answerBadge(String shopId, {required bool grant}) {
    final batch = FirebaseRepo.db.batch();
    if (grant) batch.update(FirebaseRepo.db.collection('shops').doc(shopId), {'verified': true});
    batch.delete(FirebaseRepo.db.collection('badgeRequests').doc(shopId));
    FirebaseRepo.write(batch.commit(), 'badge answer');
  }

  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> reports() => FirebaseRepo.query(
        FirebaseRepo.db.collection('reports').orderBy('createdAt', descending: true).limit(50),
        key: 'admin-reports',
        fresh: true,
      );

  /// Remove takes the post down for everyone; Restore shows it again and
  /// starts its report count from zero. Either way the reports are done (AC4).
  void answerPost(String postId, List<String> reportIds, {required bool remove}) {
    final batch = FirebaseRepo.db.batch();
    batch.update(
      FirebaseRepo.db.collection('posts').doc(postId),
      remove ? {'removed': true} : {'removed': false, 'reports': 0},
    );
    for (final id in reportIds) {
      batch.delete(FirebaseRepo.db.collection('reports').doc(id));
    }
    FirebaseRepo.write(batch.commit(), 'post review');
  }

  /// A report about a whole shop is read and then cleared.
  void clearReports(List<String> reportIds) {
    final batch = FirebaseRepo.db.batch();
    for (final id in reportIds) {
      batch.delete(FirebaseRepo.db.collection('reports').doc(id));
    }
    FirebaseRepo.write(batch.commit(), 'clear reports');
  }
}
