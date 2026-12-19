import 'package:flutter/foundation.dart';

import '../models/avatar.dart';
import '../repo/avatar_repo.dart';
import '../utils/avatar_mesh.dart';
import 'auth_service.dart';
import 'family_store.dart';
import 'measurement_store.dart';
import 'profile_store.dart';

/// My avatar (US-069, US-071, US-073, US-074), through AvatarRepo.
///
/// The settings of whoever I'm shopping for are kept in memory, so opening
/// the avatar again is instant. Firestore keeps a copy on the phone, so the
/// avatar also opens with no internet after the first time (US-073 AC4).
/// The body itself is built on the phone from the measurements, so there is
/// no model file to download at all (US-073 AC3).
class AvatarStore {
  AvatarStore._();
  static final AvatarStore instance = AvatarStore._();

  /// Goes up when the avatar is created, changed or deleted.
  final ValueNotifier<int> revision = ValueNotifier<int>(0);

  final Map<String, Avatar?> _cache = {};

  Future<String> _owner() => FamilyStore.instance.ownerId(AuthService.instance.currentUser?.email ?? '');

  /// The avatar, or null when none has been made or it was deleted.
  Future<Avatar?> load() async {
    final owner = await _owner();
    if (_cache.containsKey(owner)) return _cache[owner];
    final json = await AvatarRepo.instance.read(owner);
    final avatar = json == null ? null : Avatar.fromJson(json);
    _cache[owner] = avatar;
    return avatar;
  }

  /// Creates the avatar with the default look (US-069).
  Future<Avatar> create() async {
    final avatar = Avatar(createdAt: DateTime.now());
    await save(avatar);
    return avatar;
  }

  /// Saves a new skin tone, hair style or ring setting (US-071, US-072).
  Future<void> save(Avatar avatar) async {
    final owner = await _owner();
    AvatarRepo.instance.save(owner, avatar.toJson());
    _cache[owner] = avatar;
    revision.value++;
  }

  /// US-074: removes the avatar from the phone and the server.
  Future<void> delete() async {
    final owner = await _owner();
    AvatarRepo.instance.delete(owner);
    _cache[owner] = null;
    revision.value++;
  }

  /// The body sizes to build the avatar from: the current measurements and
  /// the height from the profile (US-069 AC1, AC2). Null before there are
  /// any measurements. Without a saved height it is worked out from the
  /// inseam, which is about 45% of height.
  Future<AvatarShape?> shape() async {
    final email = AuthService.instance.currentUser?.email ?? '';
    final (profile, m) = await (ProfileStore.instance.load(email), MeasurementStore.instance.load(email)).wait;
    if (m == null) return null;
    final height = profile?.heightCm ?? (m.inseam / 0.45).round();
    return AvatarShape.from(m, height);
  }

  void clear() => _cache.clear();
}
