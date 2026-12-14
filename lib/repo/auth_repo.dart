import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'firebase_repo.dart';

/// Firebase Authentication calls (US-001 to US-008), and nothing else.
///
/// Every method talks straight to Firebase and lets Firebase's own errors
/// (FirebaseAuthException, GoogleSignInException) through. AuthService turns
/// them into the messages the screens show and adds the app's own rules:
/// the 5-try lockout and the 30-day session.
class AuthRepo {
  AuthRepo._();
  static final AuthRepo instance = AuthRepo._();

  FirebaseAuth get _auth => FirebaseAuth.instance;
  bool _googleReady = false;

  User? get currentUser => _auth.currentUser;

  /// The signed-in account Firebase remembers from last time, if any.
  Future<User?> savedUser() => _auth.authStateChanges().first;

  Future<User> createAccount({required String name, required String email, required String password}) async {
    final cred = await _auth.createUserWithEmailAndPassword(email: email.trim(), password: password);
    final user = cred.user!;
    await user.updateDisplayName(name.trim());
    return user;
  }

  Future<User> signIn({required String email, required String password}) async {
    final cred = await _auth.signInWithEmailAndPassword(email: email.trim(), password: password);
    return cred.user!;
  }

  /// Opens Google's account picker, then signs in to Firebase with that account.
  /// Returns the Firebase user and the name Google gave.
  Future<({User user, String? name})> signInWithGoogle() async {
    if (!_googleReady) {
      // On Android the web client id comes from google-services.json.
      await GoogleSignIn.instance.initialize();
      _googleReady = true;
    }
    final account = await GoogleSignIn.instance.authenticate();
    final idToken = account.authentication.idToken;
    if (idToken == null) {
      throw const GoogleSignInException(code: GoogleSignInExceptionCode.unknownError, description: 'No ID token');
    }
    final cred = await _auth.signInWithCredential(GoogleAuthProvider.credential(idToken: idToken));
    return (user: cred.user!, name: account.displayName);
  }

  /// [languageCode] picks the language of Firebase's email, 'en' or 'ne'.
  Future<void> sendPasswordReset(String email, {required String languageCode}) async {
    await _auth.setLanguageCode(languageCode);
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> confirmPasswordReset({required String code, required String newPassword}) =>
      _auth.confirmPasswordReset(code: code, newPassword: newPassword);

  Future<void> sendVerificationEmail({required String languageCode}) async {
    final user = _auth.currentUser;
    if (user == null || user.emailVerified) return;
    await _auth.setLanguageCode(languageCode);
    await user.sendEmailVerification();
  }

  /// Asks Firebase again whether the email is verified.
  Future<bool> reloadVerified() async {
    final user = _auth.currentUser;
    if (user == null) return false;
    await user.reload();
    return (_auth.currentUser ?? user).emailVerified;
  }

  /// True when the account signs in with a password (not only with Google).
  bool get hasPassword =>
      _auth.currentUser?.providerData.any((p) => p.providerId == EmailAuthProvider.PROVIDER_ID) ?? false;

  /// Checks [currentPassword] with Firebase, then sets [newPassword].
  /// Firebase signs the account out on other phones when the password changes.
  Future<void> checkPassword(String currentPassword) async {
    final user = _auth.currentUser!;
    await user.reauthenticateWithCredential(EmailAuthProvider.credential(email: user.email!, password: currentPassword));
  }

  Future<void> updatePassword(String newPassword) => _auth.currentUser!.updatePassword(newPassword);

  Future<void> signOut() async {
    try {
      if (_googleReady) await GoogleSignIn.instance.signOut();
    } catch (_) {}
    await _auth.signOut();
    FirebaseRepo.reset(); // the next account starts with a clean refresh list
  }
}
