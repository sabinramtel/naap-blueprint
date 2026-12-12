# NAAP backend on Firebase (Sprints 1 to 3)

This folder holds every file that connects NAAP to Firebase, laid out exactly
like our project. Copy each file into the same place in your own project
(`lib/services/auth_service.dart` here goes to `lib/services/auth_service.dart`
in yours), then commit it on your branch.

What moves to Firebase:

| Data | Where it lives now |
|---|---|
| Accounts, login, Google login, verify and reset emails | Firebase Authentication |
| Profile (name, height, fit, style, brands, language) | Firestore `users/{uid}` |
| Current measurements | Firestore `users/{uid}/people/me` |
| Scan history (numbers only, no photos) | Firestore `users/{uid}/people/me/scans` |
| Notifications | Firestore `users/{uid}/notifications` |
| Help feedback and brand requests | Firestore `feedback` and `brandRequests`, read by the team |

Photos never leave the phone, so the project stays on the free Spark plan.
The app keeps working offline and syncs when the phone is back online.

## Who commits what

One commit per file, on your own branch. Use the commit message as written.

### Sabin (12)

| File | Commit message |
|---|---|
| `pubspec.yaml` | Backend: add Firebase core, Auth, Firestore and Google sign-in packages |
| `android/settings.gradle.kts` | Backend: add the Google services Gradle plugin |
| `android/app/build.gradle.kts` | Backend: read google-services.json and require Android 7.0 for Firebase |
| `android/app/google-services.json` | Backend: connect the Android app to the NAAP Firebase project |
| `firestore.rules` | Backend: let each person read and write only their own data |
| `lib/services/cloud.dart` | Backend: add shared Firestore helpers that work offline |
| `firebase.json` | Backend: save the FlutterFire settings for the NAAP project |
| `lib/firebase_options.dart` | Backend: add the Firebase settings made by flutterfire configure |
| `lib/main.dart` | Backend: start Firebase when the app opens |
| `lib/models/naap_user.dart` | Backend: keep the Firebase account id on the user |
| `lib/constants/app_strings.dart` | Backend: add English and Nepali text for Firebase sign-in messages |
| `lib/screens/forgot_password_screen.dart` | US-004: send the real reset email from Firebase |

### Rujab (4)

| File | Commit message |
|---|---|
| `lib/services/auth_service.dart` | US-001 to US-008: sign up, log in, Google, reset and verify with Firebase Auth |
| `lib/services/profile_store.dart` | US-011 to US-016: save the profile in Firestore |
| `lib/screens/setup/brand_screen.dart` | US-015: send brand requests to the team in Firestore |
| `lib/screens/help_screen.dart` | US-023: send feedback to the team in Firestore |

### Unish (4)

| File | Commit message |
|---|---|
| `lib/services/measurement_store.dart` | US-017: save current measurements in Firestore |
| `lib/services/scan_history_store.dart` | US-036: save scan history in Firestore |
| `lib/services/notification_store.dart` | US-021: save notifications in Firestore |
| `lib/widgets/verify_email_banner.dart` | US-007: check verification with Firebase after tapping the email link |

These files need each other to build, so all three pull requests get merged
together. After that, everyone runs `git pull origin main` and `flutter pub get`.

## Running it on your computer

1. Copy the files, then run `flutter pub get`.
2. Run on an Android emulator or phone. Windows desktop and iPhone aren't set
   up for Firebase.
3. Email login works straight away. For Continue with Google, send Sabin the
   SHA-1 key of your computer so he can add it in Firebase (Project settings,
   Your apps, Add fingerprint). Get it with:

   Windows:

       & "C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe" -list -v -keystore "$env:USERPROFILE\.android\debug.keystore" -alias androiddebugkey -storepass android -keypass android

   Mac:

       "/Applications/Android Studio.app/Contents/jbr/Contents/Home/bin/keytool" -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android

Accounts made before Firebase were saved only on the phone, so sign up again.

## Sprint 4

Sprint 4 builds on top of this, so the backend goes in first. The Sprint 4
files in `sprints/sprint-4` already use Firebase.
