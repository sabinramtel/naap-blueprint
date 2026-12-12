import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_profile.dart';
import 'auth_service.dart';
import 'cloud.dart';

/// The profile from setup (US-011 to US-016), saved in Firestore at
/// users/{uid}, field "profile". Logging in on a new phone brings it back.
///
/// The profile photo stays on this phone: only its file path is kept, in the
/// phone's settings, because a path means nothing on another phone and photos
/// are never uploaded. The onboarding flag also stays on the phone (US-009),
/// since it is about this device, not the account.
///
/// Load and save each touch one document: O(1).
class ProfileStore {
  ProfileStore._();
  static final ProfileStore instance = ProfileStore._();

  static const String _onboardingKey = 'naap_onboarding_done';

  /// Goes up by one on every save. Screens that show sizes (Home, product
  /// pages) listen to it, so a fit change in Profile updates them (US-013).
  final ValueNotifier<int> revision = ValueNotifier<int>(0);

  String _photoKey(String email) => 'naap_photo_${email.toLowerCase()}';

  /// [email] picks the photo on this phone. The profile itself always comes
  /// from the signed-in account's folder.
  Future<UserProfile?> load(String email) async {
    final data = await Cloud.read(Cloud.userDoc());
    final map = data?['profile'];
    if (map is! Map) return null;
    final json = Map<String, dynamic>.from(map);
    final prefs = await SharedPreferences.getInstance();
    json['photoPath'] = prefs.getString(_photoKey(email));
    return UserProfile.fromJson(json);
  }

  Future<void> save(String email, UserProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    final photo = profile.photoPath;
    if (photo == null) {
      await prefs.remove(_photoKey(email));
    } else {
      await prefs.setString(_photoKey(email), photo);
    }
    final json = profile.toJson()..remove('photoPath');
    final doc = Cloud.userDoc();
    if (doc != null) {
      Cloud.write(doc.set({'name': profile.name, 'profile': json}, SetOptions(merge: true)), 'profile');
    }
    revision.value++;
  }

  /// The signed-in user's profile, or null before setup starts.
  Future<UserProfile?> loadCurrent() => load(AuthService.instance.currentUser?.email ?? '');

  /// Reads the latest saved profile, applies [change] and saves it. Every setup
  /// step uses this, so no step can overwrite a field another step just saved.
  Future<void> updateCurrent(UserProfile Function(UserProfile profile) change) async {
    final user = AuthService.instance.currentUser;
    final email = user?.email ?? '';
    final current = await load(email) ?? UserProfile(name: user?.name ?? '');
    await save(email, change(current));
  }

  // US-009: welcome screens are shown only once on this phone.
  Future<bool> hasSeenOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_onboardingKey) ?? false;
  }

  Future<void> markOnboardingSeen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_onboardingKey, true);
  }
}
