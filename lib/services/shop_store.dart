import 'package:flutter/foundation.dart';

import '../models/shop.dart';
import '../repo/firebase_repo.dart';
import '../repo/shop_repo.dart';

/// Shops (US-046, US-048, US-051), through ShopRepo.
///
/// Every shop read is kept in a Map by id, so opening the same shop again
/// (from another post in the feed, say) is O(1) with no network. My own shop
/// is just the entry under my account id.
class ShopStore {
  ShopStore._();
  static final ShopStore instance = ShopStore._();

  /// Goes up whenever a shop changes, so Profile and the workspace rebuild.
  final ValueNotifier<int> revision = ValueNotifier<int>(0);

  final Map<String, Shop> _cache = {};

  /// My shop, or null if I haven't registered one.
  /// [fresh] asks the server, for "Check again" while waiting for approval.
  Future<Shop?> mine({bool fresh = false}) async {
    final uid = FirebaseRepo.uid;
    if (uid == null) return null;
    final before = _cache[uid];
    final shop = await byId(uid, fresh: fresh);
    if (before?.status != shop?.status) revision.value++;
    return shop;
  }

  /// Any shop by id (US-048). From memory when it was read before: O(1).
  Future<Shop?> byId(String id, {bool fresh = false}) async {
    final cached = _cache[id];
    if (!fresh && cached != null) return cached;
    final json = id == FirebaseRepo.uid
        ? await ShopRepo.instance.mine(fresh: fresh)
        : await ShopRepo.instance.byId(id, fresh: fresh);
    if (json == null) {
      _cache.remove(id);
      return null;
    }
    return _cache[id] = Shop.fromJson(id, json);
  }

  /// Sends the business account request. The shop starts as pending until
  /// the NAAP team approves it.
  Future<Shop?> register({
    required String name,
    required String pan,
    required String phone,
    required String address,
  }) async {
    final uid = FirebaseRepo.uid;
    if (uid == null) return null;
    final shop = Shop(
      id: uid,
      name: name.trim(),
      pan: pan.trim(),
      phone: phone.trim(),
      address: address.trim(),
      createdAt: DateTime.now(),
    );
    ShopRepo.instance.register(shop.toJson());
    _cache[uid] = shop;
    revision.value++;
    return shop;
  }

  /// US-048 AC4: the owner edits the shop's details.
  Future<void> updateMine({required String name, required String bio, required String address}) async {
    final uid = FirebaseRepo.uid;
    final current = uid == null ? null : _cache[uid];
    if (current == null) return;
    ShopRepo.instance.update({'name': name.trim(), 'bio': bio.trim(), 'address': address.trim()});
    _cache[current.id] = Shop(
      id: current.id,
      name: name.trim(),
      pan: current.pan,
      phone: current.phone,
      address: address.trim(),
      bio: bio.trim(),
      status: current.status,
      verified: current.verified,
      followers: current.followers,
      createdAt: current.createdAt,
    );
    revision.value++;
  }

  /// US-053: keeps the follower count in memory in step after a follow or
  /// unfollow, so the profile shows it at once (AC1).
  void changeFollowers(String id, int by) {
    final s = _cache[id];
    if (s == null) return;
    _cache[id] = Shop(
      id: s.id,
      name: s.name,
      pan: s.pan,
      phone: s.phone,
      address: s.address,
      bio: s.bio,
      status: s.status,
      verified: s.verified,
      followers: (s.followers + by).clamp(0, 1 << 31),
      createdAt: s.createdAt,
    );
    revision.value++;
  }

  /// US-051 AC3: sends a photo of the PAN or VAT registration to the team.
  void requestBadge(String document) => ShopRepo.instance.requestBadge(document);

  /// Forgets every shop, on log out.
  void clear() => _cache.clear();
}
