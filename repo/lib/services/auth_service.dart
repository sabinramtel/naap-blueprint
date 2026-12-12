import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_strings.dart';
import '../models/naap_user.dart';
import '../utils/login_guard.dart';
import 'cloud.dart';
import 'language_controller.dart';
import 'session_store.dart';

/// Error shown to the user. [code] is for tests and logs, [message] is for the screen.
class AuthException implements Exception {
  final String code;
  final String message;
  final Duration? retryAfter;

  const AuthException(this.code, this.message, {this.retryAfter});

  @override
  String toString() => 'AuthException($code): $message';
}

/// Accounts (US-001 to US-008), now on Firebase Authentication.
///
/// The screens call the same methods as in local mode. What changed inside:
/// - Passwords are kept by Firebase, never on the phone or in our database.
/// - Verification and reset emails are really sent by Firebase.
/// - Google sign-in is real (google_sign_in, then a Firebase credential).
/// - A small record in Firestore, users/{uid}, holds the name and email.
///
/// Kept on the phone on purpose:
/// - the 5-tries lockout (US-003), so it works per phone like before;
/// - the 30-day session limit (US-005). Firebase would keep someone signed in
///   forever, so the splash screen signs them out after 30 days.
class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  final SessionStore _session = SessionStore();
  FirebaseAuth get _auth => FirebaseAuth.instance;
  bool _googleReady = false;

  NaapUser? _currentUser;
  NaapUser? get currentUser => _currentUser;

  String _guardKey(String email) => 'naap_guard_${email.trim().toLowerCase()}';

  NaapUser _toUser(User u, {String? name}) => NaapUser(
        uid: u.uid,
        name: name ?? u.displayName ?? (u.email ?? '').split('@').first,
        email: (u.email ?? '').toLowerCase(),
        emailVerified: u.emailVerified,
      );

  /// Saves name and email in users/{uid}, so the account has a home in the database.
  void _saveAccountRecord(NaapUser user) {
    final doc = Cloud.userDoc();
    if (doc == null) return;
    Cloud.write(
      doc.set({'name': user.name, 'email': user.email, 'lastLogin': DateTime.now().millisecondsSinceEpoch},
          SetOptions(merge: true)),
      'account record',
    );
  }

  Future<NaapUser> _signedIn(User u, {String? name}) async {
    final user = _toUser(u, name: name);
    _currentUser = user;
    await _session.save(user.email);
    _saveAccountRecord(user);
    return user;
  }

  /// Turns Firebase's error codes into the messages the screens already show.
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
      final cred = await _auth.createUserWithEmailAndPassword(email: email.trim(), password: password);
      final u = cred.user!;
      await u.updateDisplayName(name.trim());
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
      if (!_googleReady) {
        // On Android the web client id comes from google-services.json.
        await GoogleSignIn.instance.initialize();
        _googleReady = true;
      }
      final account = await GoogleSignIn.instance.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null) throw AuthException('google-failed', AppStrings.googleFailed);
      final cred = await _auth.signInWithCredential(GoogleAuthProvider.credential(idToken: idToken));
      return await _signedIn(cred.user!, name: account.displayName);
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
      final cred = await _auth.signInWithEmailAndPassword(email: email.trim(), password: password);
      guard.recordSuccess();
      await prefs.setString(_guardKey(email), jsonEncode(guard.toJson()));
      return await _signedIn(cred.user!);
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
      await _auth.setLanguageCode(LanguageController.instance.isNepali ? 'ne' : 'en');
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      if (e.code == 'network-request-failed') throw _translate(e);
      // Unknown email and similar: say nothing, so nobody can test which emails exist.
    }
  }

  /// For a reset code typed into the app instead of using the email page.
  Future<void> resetPassword({required String token, required String newPassword}) async {
    try {
      await _auth.confirmPasswordReset(code: token, newPassword: newPassword);
    } on FirebaseAuthException catch (e) {
      throw _translate(e);
    }
  }

  // ---------- US-005 stay logged in ----------

  /// Called by the splash screen. Returns the user when Firebase still has
  /// them signed in and the 30-day session from US-005 hasn't run out.
  Future<NaapUser?> restoreSession() async {
    final u = await _auth.authStateChanges().first;
    if (u == null) return null;
    final email = await _session.readValidEmail();
    if (email == null || email != (u.email ?? '').toLowerCase()) {
      await logOut();
      return null;
    }
    try {
      await u.reload(); // picks up a verification done in the email meanwhile
    } catch (_) {
      // Offline: carry on with what the phone knows.
    }
    _currentUser = _toUser(_auth.currentUser ?? u);
    return _currentUser;
  }

  // ---------- US-006 log out ----------

  Future<void> logOut() async {
    _currentUser = null;
    await _session.clear();
    try {
      if (_googleReady) await GoogleSignIn.instance.signOut();
    } catch (_) {}
    await _auth.signOut();
  }

  // ---------- US-007 email verification ----------

  Future<void> sendVerificationEmail() async {
    final u = _auth.currentUser;
    if (u == null || u.emailVerified) return;
    try {
      await _auth.setLanguageCode(LanguageController.instance.isNepali ? 'ne' : 'en');
      await u.sendEmailVerification();
    } on FirebaseAuthException catch (e) {
      throw _translate(e);
    }
  }

  /// After tapping the link in the email, the banner calls this to check.
  /// Returns true once Firebase says the email is verified.
  Future<bool> checkEmailVerified() async {
    final u = _auth.currentUser;
    if (u == null) return false;
    await u.reload();
    final fresh = _auth.currentUser ?? u;
    if (fresh.emailVerified && _currentUser != null) {
      _currentUser = _currentUser!.copyWith(emailVerified: true);
    }
    return fresh.emailVerified;
  }

  // ---------- US-008 change password ----------

  /// Checks the current password with Firebase first, then sets the new one.
  /// Firebase signs the account out on other phones when the password changes.
  Future<void> changePassword({required String currentPassword, required String newPassword}) async {
    final u = _auth.currentUser;
    if (u == null || u.email == null) throw AuthException('not-signed-in', AppStrings.logInAgain);
    final hasPassword = u.providerData.any((p) => p.providerId == EmailAuthProvider.PROVIDER_ID);
    if (!hasPassword) throw AuthException('google-account', AppStrings.googleNoPassword);
    try {
      await u.reauthenticateWithCredential(EmailAuthProvider.credential(email: u.email!, password: currentPassword));
    } on FirebaseAuthException catch (e) {
      if (e.code == 'network-request-failed' || e.code == 'too-many-requests') throw _translate(e);
      throw AuthException('wrong-current', AppStrings.wrongCurrentPassword);
    }
    try {
      await u.updatePassword(newPassword);
    } on FirebaseAuthException catch (e) {
      throw _translate(e);
    }
  }
}
