import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_strings.dart';
import '../models/naap_user.dart';
import '../repo/auth_repo.dart';
import '../repo/profile_repo.dart';
import '../utils/login_guard.dart';
import 'admin_store.dart';
import 'avatar_store.dart';
import 'follow_store.dart';
import 'language_controller.dart';
import 'post_store.dart';
import 'report_store.dart';
import 'saved_store.dart';
import 'session_store.dart';
import 'shop_store.dart';
import 'size_advice.dart';
import 'size_chart_store.dart';
import 'social_store.dart';

/// Error shown to the user. [code] is for tests and logs, [message] is for the screen.
class AuthException implements Exception {
  final String code;
  final String message;
  final Duration? retryAfter;

  const AuthException(this.code, this.message, {this.retryAfter});

  @override
  String toString() => 'AuthException($code): $message';
}

/// Accounts (US-001 to US-008). The screens call the same methods as before;
/// the Firebase calls themselves live in lib/repo/auth_repo.dart.
///
/// What this service adds on top of Firebase:
/// - Firebase's error codes become the messages the screens already show.
/// - The 5-tries lockout (US-003) is kept per phone, like before.
/// - The 30-day session (US-005): Firebase would keep someone signed in
///   forever, so the splash screen signs them out after 30 days.
/// - The name and email are saved in users/{uid} through ProfileRepo.
class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  final AuthRepo _repo = AuthRepo.instance;
  final SessionStore _session = SessionStore();

  NaapUser? _currentUser;
  NaapUser? get currentUser => _currentUser;

  String get _language => LanguageController.instance.isNepali ? 'ne' : 'en';
  String _guardKey(String email) => 'naap_guard_${email.trim().toLowerCase()}';

  NaapUser _toUser(User u, {String? name}) => NaapUser(
        uid: u.uid,
        name: name ?? u.displayName ?? (u.email ?? '').split('@').first,
        email: (u.email ?? '').toLowerCase(),
        emailVerified: u.emailVerified,
      );

  Future<NaapUser> _signedIn(User u, {String? name}) async {
    final user = _toUser(u, name: name);
    _currentUser = user;
    await _session.save(user.email);
    ProfileRepo.instance.saveAccount(name: user.name, email: user.email);
    return user;
  }

  /// Turns Firebase's error codes into the messages the screens show.
  AuthException _translate(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return AuthException('email-taken', AppStrings.emailTaken);
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
      case 'invalid-email':
        return AuthException('wrong-credentials', AppStrings.wrongCredentials);
      case 'too-many-requests':
        return AuthException('locked', AppStrings.tooManyTries(LoginGuard.describe(LoginGuard.lockTime)),
            retryAfter: LoginGuard.lockTime);
      case 'weak-password':
        return AuthException('weak-password', AppStrings.weakPassword);
      case 'network-request-failed':
        return AuthException('offline', AppStrings.needInternet);
      case 'user-disabled':
        return AuthException('disabled', AppStrings.accountDisabled);
      case 'expired-action-code':
      case 'invalid-action-code':
        return AuthException('reset-expired', AppStrings.resetExpired);
      default:
        debugPrint('Firebase auth error ${e.code}: ${e.message}');
        return AuthException(e.code, AppStrings.somethingWentWrong);
    }
  }

  // ---------- US-001 sign up ----------

  Future<NaapUser> signUp({required String name, required String email, required String password}) async {
    try {
      final u = await _repo.createAccount(name: name, email: email, password: password);
      final user = await _signedIn(u, name: name.trim());
      await sendVerificationEmail();
      return user;
    } on FirebaseAuthException catch (e) {
      throw _translate(e);
    }
  }

  // ---------- US-002 Google ----------

  Future<NaapUser> signInWithGoogle() async {
    try {
      final result = await _repo.signInWithGoogle();
      return await _signedIn(result.user, name: result.name);
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        throw AuthException('google-cancelled', AppStrings.googleCancelled);
      }
      debugPrint('Google sign-in error ${e.code}: ${e.description}');
      throw AuthException('google-failed', AppStrings.googleFailed);
    } on FirebaseAuthException catch (e) {
      throw _translate(e);
    }
  }

  // ---------- US-003 log in with lockout ----------

  Future<LoginGuard> _readGuard(SharedPreferences prefs, String email) async {
    final raw = prefs.getString(_guardKey(email));
    if (raw == null) return LoginGuard();
    return LoginGuard.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<NaapUser> logIn({required String email, required String password}) async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now();
    final guard = await _readGuard(prefs, email);

    final wait = guard.remainingLock(now);
    if (wait != null) {
      throw AuthException('locked', AppStrings.tooManyTries(LoginGuard.describe(wait)), retryAfter: wait);
    }

    try {
      final u = await _repo.signIn(email: email, password: password);
      guard.recordSuccess();
      await prefs.setString(_guardKey(email), jsonEncode(guard.toJson()));
      return await _signedIn(u);
    } on FirebaseAuthException catch (e) {
      final error = _translate(e);
      if (error.code == 'wrong-credentials') {
        // Count failures even for unknown emails, so the answer never reveals which emails exist.
        final lockedNow = guard.recordFailure(now);
        await prefs.setString(_guardKey(email), jsonEncode(guard.toJson()));
        if (lockedNow) {
          throw AuthException('locked', AppStrings.tooManyTries(LoginGuard.describe(LoginGuard.lockTime)),
              retryAfter: LoginGuard.lockTime);
        }
      }
      throw error;
    }
  }

  // ---------- US-004 password reset ----------

  /// Firebase emails a link that opens a page to choose a new password. The
  /// link works once and expires after an hour. The screen shows the same
  /// message whether or not the email has an account (no account leak).
  Future<void> sendPasswordReset(String email) async {
    try {
      await _repo.sendPasswordReset(email, languageCode: _language);
    } on FirebaseAuthException catch (e) {
      if (e.code == 'network-request-failed') throw _translate(e);
      // Unknown email and similar: say nothing, so nobody can test which emails exist.
    }
  }

  /// For a reset code typed into the app instead of using the email page.
  Future<void> resetPassword({required String token, required String newPassword}) async {
    try {
      await _repo.confirmPasswordReset(code: token, newPassword: newPassword);
    } on FirebaseAuthException catch (e) {
      throw _translate(e);
    }
  }

  // ---------- US-005 stay logged in ----------

  /// Called by the splash screen. Returns the user when Firebase still has
  /// them signed in and the 30-day session hasn't run out.
  Future<NaapUser?> restoreSession() async {
    final u = await _repo.savedUser();
    if (u == null) return null;
    final email = await _session.readValidEmail();
    if (email == null || email != (u.email ?? '').toLowerCase()) {
      await logOut();
      return null;
    }
    try {
      await _repo.reloadVerified(); // picks up a verification done in the email meanwhile
    } catch (_) {
      // Offline: carry on with what the phone knows.
    }
    _currentUser = _toUser(_repo.currentUser ?? u);
    return _currentUser;
  }

  // ---------- US-006 log out ----------

  Future<void> logOut() async {
    _currentUser = null;
    // Sprint 5: forget the last account's shops, posts, follows, likes,
    // saves and reports kept in memory, so the next account starts clean.
    ShopStore.instance.clear();
    PostStore.instance.clear();
    FollowStore.instance.clear();
    SocialStore.instance.clear();
    SavedStore.instance.clear();
    ReportStore.instance.clear();
    // Sprint 6: size charts and advice, the avatar and the team review flag.
    SizeChartStore.instance.clear();
    SizeAdvice.instance.clear();
    AvatarStore.instance.clear();
    AdminStore.instance.clear();
    await _session.clear();
    await _repo.signOut();
  }

  // ---------- US-007 email verification ----------

  Future<void> sendVerificationEmail() async {
    try {
      await _repo.sendVerificationEmail(languageCode: _language);
    } on FirebaseAuthException catch (e) {
      throw _translate(e);
    }
  }

  /// After tapping the link in the email, the banner calls this to check.
  /// Returns true once Firebase says the email is verified.
  Future<bool> checkEmailVerified() async {
    final verified = await _repo.reloadVerified();
    if (verified && _currentUser != null) _currentUser = _currentUser!.copyWith(emailVerified: true);
    return verified;
  }

  // ---------- US-008 change password ----------

  Future<void> changePassword({required String currentPassword, required String newPassword}) async {
    if (_repo.currentUser?.email == null) throw AuthException('not-signed-in', AppStrings.logInAgain);
    if (!_repo.hasPassword) throw AuthException('google-account', AppStrings.googleNoPassword);
    try {
      await _repo.checkPassword(currentPassword);
    } on FirebaseAuthException catch (e) {
      if (e.code == 'network-request-failed' || e.code == 'too-many-requests') throw _translate(e);
      throw AuthException('wrong-current', AppStrings.wrongCurrentPassword);
    }
    try {
      await _repo.updatePassword(newPassword);
    } on FirebaseAuthException catch (e) {
      throw _translate(e);
    }
  }
}
