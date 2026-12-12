import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/family_member.dart';
import '../repo/family_repo.dart';
import 'measurement_store.dart';
import 'scan_history_store.dart';

/// Family profiles under one account, and who the app is shopping for (US-043).
///
/// Members are saved in Firestore through FamilyRepo, each in their own
/// people/{memberId} document. Their measurements and scans sit inside it,
/// so switching person only changes which document the stores read. Home,
/// recommendations and the scan all follow along.
///
/// Who you're shopping for is a choice on this phone, so it is kept in the
/// phone's settings.
class FamilyStore {
  FamilyStore._();
  static final FamilyStore instance = FamilyStore._();

  static const String me = 'me';

  /// Goes up when someone is added, removed or chosen.
  final ValueNotifier<int> revision = ValueNotifier<int>(0);

  String _activeKey(String email) => 'naap_family_active_${email.toLowerCase()}';

  Future<List<FamilyMember>> load(String email) async {
    final list = [for (final json in await FamilyRepo.instance.list()) FamilyMember.fromJson(json)];
    list.sort((a, b) => a.id.compareTo(b.id)); // ids are creation times, so oldest first
    return list;
  }

  Future<FamilyMember> add(String email, {required String name, required Relation relation, required int heightCm}) async {
    final member = FamilyMember(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name.trim(),
      relation: relation,
      heightCm: heightCm,
    );
    FamilyRepo.instance.save(member.id, member.toJson());
    revision.value++;
    return member;
  }

  /// Removes the person and everything saved for them: their current
  /// measurements and every scan (the avatar is drawn from those, so it goes too).
  Future<void> remove(String email, String id) async {
    await FamilyRepo.instance.delete(id);
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getString(_activeKey(email)) == id) {
      await setActive(email, null);
    } else {
      revision.value++;
    }
  }

  /// The person being shopped for, or null for the account holder.
  Future<FamilyMember?> active(String email) async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getString(_activeKey(email));
    if (id == null) return null;
    final json = await FamilyRepo.instance.read(id);
    return json == null ? null : FamilyMember.fromJson(json);
  }

  /// Chooses who the app is shopping for. Null means the account holder.
  Future<void> setActive(String email, String? id) async {
    final prefs = await SharedPreferences.getInstance();
    if (id == null) {
      await prefs.remove(_activeKey(email));
    } else {
      await prefs.setString(_activeKey(email), id);
    }
    revision.value++;
    MeasurementStore.instance.revision.value++;
    ScanHistoryStore.instance.revision.value++;
  }

  /// Which people/{owner} document the stores read now: 'me' or a member id.
  Future<String> ownerId(String email) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_activeKey(email)) ?? me;
  }
}
