# NAAP backend on Firebase (Sprints 1 to 3)

All Firebase code lives in a new folder, `lib/repo`, next to `lib/services`
and `lib/models`. The repo files are the only place that talks to Firebase.
The services call the repos, and the screens call the services as before.

    lib/
      repo/
        firebase_repo.dart       shared Firestore access, works offline
        auth_repo.dart           Firebase Authentication and Google sign-in
        profile_repo.dart        account record and profile
        team_repo.dart           Help feedback and brand requests
        measurement_repo.dart    current measurements
        scan_repo.dart           scan history (numbers only, no photos)
        notification_repo.dart   notifications
      services/                  call the repos

This folder (`sprints/backend`) has every backend file laid out like our
project. Copy each file into the same place in your own project, then
commit it on your branch.

## Where the data lives

| Data | Firebase |
|---|---|
| Accounts, login, Google login, verify and reset emails | Authentication |
| Profile (name, height, fit, style, brands, language) | Firestore `users/{uid}` |
| Current measurements | Firestore `users/{uid}/people/me` |
| Scan history | Firestore `users/{uid}/people/me/scans` |
| Notifications | Firestore `users/{uid}/notifications` |
| Help feedback and brand requests | Firestore `feedback` and `brandRequests`, read by the team |

Photos never leave the phone, so the project stays on the free Spark plan.
The app keeps working offline and syncs when the phone is back online.

## Who commits what

One commit per file, on your own branch, in this order. The commit messages
are in `sprints/plan.txt` (rows starting with `B|`).

| Sabin (13) | Rujab (7) | Unish (7) |
|---|---|---|
| `pubspec.yaml` | `lib/repo/auth_repo.dart` | `lib/repo/measurement_repo.dart` |
| `android/settings.gradle.kts` | `lib/repo/profile_repo.dart` | `lib/repo/scan_repo.dart` |
| `android/app/build.gradle.kts` | `lib/repo/team_repo.dart` | `lib/repo/notification_repo.dart` |
| `android/app/google-services.json` | `lib/services/auth_service.dart` | `lib/services/measurement_store.dart` |
| `firestore.rules` | `lib/services/profile_store.dart` | `lib/services/scan_history_store.dart` |
| `lib/repo/firebase_repo.dart` | `lib/screens/setup/brand_screen.dart` | `lib/services/notification_store.dart` |
| `firebase.json` | `lib/screens/help_screen.dart` | `lib/widgets/verify_email_banner.dart` |
| `lib/firebase_options.dart` | | |
| `lib/main.dart` | | |
| `lib/models/naap_user.dart` | | |
| `lib/constants/app_strings.dart` | | |
| `lib/screens/forgot_password_screen.dart` | | |

The files need each other to build, so all three pull requests get merged
together. After that, everyone runs `git pull origin main` and
`flutter pub get`.

## Running it

1. Copy the files, then run `flutter pub get`.
2. Run on an Android emulator or phone. Windows desktop and iPhone aren't
   set up for Firebase.
3. Email login works straight away. For Continue with Google, send Sabin
   your computer's SHA-1 key so he can add it in Firebase (Project
   settings, Your apps, Add fingerprint).

   Windows:

       & "C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe" -list -v -keystore "$env:USERPROFILE\.android\debug.keystore" -alias androiddebugkey -storepass android -keypass android

   Mac:

       "/Applications/Android Studio.app/Contents/jbr/Contents/Home/bin/keytool" -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android

Accounts made before Firebase were saved only on the phone, so sign up again.

Sprint 4 goes in after this. Its files in `sprints/sprint-4` already use the
repo folder (`lib/repo/family_repo.dart` is Unish's).
