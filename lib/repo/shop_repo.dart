import 'firebase_repo.dart';

/// Shops in Firestore (US-046, US-048, US-051), at shops/{ownerUid}. The shop
/// id is the owner's account id, so "my shop" is one document read: O(1).
///
/// A new shop is saved as pending. Only the NAAP team can approve it or give
/// it the verified badge, in the Firebase console; firestore.rules stops a
/// shop owner from changing either field themselves.
class ShopRepo {
  ShopRepo._();
  static final ShopRepo instance = ShopRepo._();

  /// The signed-in person's shop, or null if they haven't registered one.
  /// [fresh] asks the server, used by "Check again" while waiting for approval.
  Future<Map<String, dynamic>?> mine({bool fresh = false}) {
    final id = FirebaseRepo.uid;
    if (id == null) return Future.value(null);
    final ref = FirebaseRepo.db.collection('shops').doc(id);
    return fresh ? FirebaseRepo.readFresh(ref) : FirebaseRepo.read(ref);
  }

  /// Any shop by id, for its profile page (US-048).
  Future<Map<String, dynamic>?> byId(String id, {bool fresh = false}) {
    final ref = FirebaseRepo.db.collection('shops').doc(id);
    return fresh ? FirebaseRepo.readFresh(ref) : FirebaseRepo.read(ref);
  }

  /// Sends the business account request (US-046).
  void register(Map<String, dynamic> shop) {
    final id = FirebaseRepo.uid;
    if (id == null) return;
    FirebaseRepo.write(FirebaseRepo.db.collection('shops').doc(id).set(shop), 'shop');
  }

  /// The owner edits the shop's name, bio, phone or address (US-048 AC4).
  void update(Map<String, dynamic> fields) {
    final id = FirebaseRepo.uid;
    if (id == null) return;
    FirebaseRepo.write(FirebaseRepo.db.collection('shops').doc(id).update(fields), 'shop details');
  }

  /// US-051 AC3: asks the team for the verified badge, with a photo of the
  /// shop's PAN or VAT registration. One request per shop: a new one replaces it.
  void requestBadge(String document) {
    final id = FirebaseRepo.uid;
    if (id == null) return;
    FirebaseRepo.write(
      FirebaseRepo.db.collection('badgeRequests').doc(id).set({
        'shopId': id,
        'document': document,
        'createdAt': DateTime.now().millisecondsSinceEpoch,
      }),
      'badge request',
    );
  }
}
