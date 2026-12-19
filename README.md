<div align="center">

# NAAP · नाप

### Know your size. See the fit. Shop from the people who make it.

**Neural Avatar & Apparel Proportion**

NAAP turns two phone photos into your body measurements, recommends the size that fits you,
and lets you follow local shops and try their clothes before you buy.
*Naap* (नाप) is Nepali for "measurement".

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.5-0175C2?logo=dart&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-Auth%20%7C%20Firestore-FFCA28?logo=firebase&logoColor=black)
![ML Kit](https://img.shields.io/badge/Google%20ML%20Kit-pose%20detection-4285F4?logo=google&logoColor=white)
![Platform](https://img.shields.io/badge/platform-Android-3DDC84?logo=android&logoColor=white)
![Languages](https://img.shields.io/badge/languages-English%20%7C%20नेपाली-8A2BE2)
![Sprint](https://img.shields.io/badge/sprint-5%20of%209-orange)

</div>

---

## Why NAAP

Buying clothes online in Nepal is a guess. Sizes change from brand to brand, most shops sell
through social media posts with no size chart, and a wrong size means a slow and costly return.

NAAP fixes the guess at both ends:

- **Shoppers** scan their body once with the phone camera. From then on, every product shows
  the size that fits them, area by area, before they buy.
- **Shops** post their products the way they already do on social media, but each garment is
  measured on a sheet of A4 paper, so shoppers get real numbers instead of S, M and L.

Everything works in English and Nepali.

## How it works

```mermaid
flowchart LR
    A["Two photos<br/>front and side"] --> B["ML Kit finds<br/>body points<br/>on the phone"]
    B --> C["Body<br/>measurements<br/>in cm or inches"]
    C --> D["Size advice<br/>on every post"]
    E["Shop measures<br/>the garment<br/>on A4 paper"] --> D
    D --> F["Fit map<br/>and try-on"]
    F --> G["Buy the<br/>right size"]
```

1. **Scan.** Stand in front of the phone for a front and a side photo. Google ML Kit finds the
   body points on the phone itself, so the photos are never uploaded.
2. **Measure.** NAAP works out your chest, waist, hips, shoulders, inseam and sleeve from those points and your
   height, then saves them to your profile.
3. **Follow shops.** The Home feed shows posts from shops you follow first, then everything else.
4. **Check the fit.** Each garment's measurements are compared with yours, area by area:
   Tight, Snug, Good fit or Loose.
5. **Try it on.** See the outfit on your 3D avatar, or on a photo of yourself, before you buy.

## Features

| Module | What you can do | Status |
|---|---|---|
| Account and sign-in | Email and Google sign-in, email verification, stay logged in, password reset | Built |
| Onboarding and profile | Language, profile photo, date of birth, height, fit and style preferences, favourite brands | Built |
| Home and navigation | Size cards, offers banner, "Picked for you", notifications, five swipeable tabs, offline mode | Built |
| Body scan | Guided front and side photos, live body outline, lighting and phone angle checks, countdown, retake | Built |
| Measurements | All measurements on one screen, cm and inch switch, hand edits, family profiles, share with a tailor, progress chart | Built |
| Shoe size | Foot on an A4 sheet against a wall gives foot length and EU, UK and US sizes, including children's sizes | Built |
| Shops and posts | Register a shop with PAN and phone checks, post products with photos, sizes, fabric and care, stock per size, verified badge | In progress |
| Social feed | Follow shops, like, comment, save items and see when their price drops, share a post link, report a post or shop | In progress |
| Dark mode | Light, dark or automatic, with every colour checked for WCAG AA contrast | In progress |
| Size recommendation | Your size on every product, fit for each body area, brand size charts, advice that follows your preferred fit | Sprint 6 |
| 3D avatar | A faceless 3D avatar built from your measurements that you can turn, pose and delete | Sprint 6 |
| Virtual try-on | Fit map on your avatar, size switcher, saved looks, and an AI picture of you wearing the garment | Sprints 7 and 9 |
| Bag and checkout | Bag, order summary and checkout | Sprint 7 |
| Catalogue and search | Search and filters, with your size shown on every product card | Sprints 6 and 8 |
| Privacy and data | Download or delete your data, photo consent, clear AI labels | Sprint 9 |

## Built for speed on everyday phones

NAAP targets mid-range Android phones on patchy mobile data, so every part of the app follows a
few rules:

- **Phone first, server second.** Reads come from Firestore's copy on the phone, and the server
  is checked once per session in the background. No button waits on the network.
- **The right data structure.** Follows, likes, saved items and hidden posts live in a `Set` for
  O(1) checks. Shops, posts and profiles are kept in a `Map` by id, so a second read is O(1).
- **Load only what is on screen.** The feed loads 10 posts at a time with Firestore cursors, and
  photos are decoded at the size they are shown, not at full camera size.
- **Small photos.** Product photos are resized to 800 px and compressed to under 230 KB, which
  keeps the app on Firebase's free plan.

## Privacy by design

- Body scan photos are read on the phone and never uploaded.
- The 3D avatar has no face and stores no photo, so it can't be used to identify anyone.
- A photo used for virtual try-on is deleted after use unless you save the look, and every AI
  picture is labelled AI-generated.
- Firestore security rules let each person read and change only their own data. Shop counters
  such as followers and likes can only move up or down by one at a time.

## Tech stack

| Layer | Tools |
|---|---|
| App | Flutter, Dart 3.5, Material 3 |
| Accounts | Firebase Authentication, Google Sign-In |
| Data | Cloud Firestore with offline persistence and security rules |
| On-device AI | Google ML Kit pose detection |
| Camera and sensors | `camera`, `sensors_plus` for phone angle, `permission_handler` |
| Sharing | `share_plus` for tailors and post links |
| Secure storage | `flutter_secure_storage` for the login session |
| Planned | `flutter_3d_controller` for the 3D avatar, Google Vertex AI for photo try-on |

## Project structure

```
lib/
├── constants/   colours, text in English and Nepali, sizes
├── data/        measurement guides and fixed lists
├── models/      user, measurements, family member, shop, post, comment
├── repo/        Firestore reads and writes, one file per collection
├── services/    in-memory stores the screens listen to (shops, posts, feed, follows, likes)
├── screens/     every screen, grouped into scan/, setup/, shop/ and tabs/
├── utils/       pure logic: measurement maths, foot and garment geometry, validators
└── widgets/     reusable pieces, grouped into measure/, scan/ and social/
test/            unit tests for the maths, validators, models and colour contrast
```

```mermaid
flowchart TD
    S["Screens and widgets"] --> V["Services<br/>in-memory stores"]
    V --> R["Repo<br/>Firestore access"]
    R --> C[("Phone copy<br/>offline cache")]
    R --> F[("Cloud Firestore")]
    U["Utils<br/>pure Dart logic"] --> S
    U --> V
```

Screens never talk to Firestore directly. They ask a service, the service answers from memory
when it can, and only the repo layer knows about the database. The maths in `utils/` has no
Flutter code at all, which keeps it fast to test.

## Getting started

**You need** Flutter 3.x with Dart 3.5 or later, Android Studio, and an Android phone or
emulator.

```bash
git clone https://github.com/sabinramtel/NAAP.git
cd NAAP
flutter pub get
flutter run
```

The app connects to the team's Firebase project through `lib/firebase_options.dart`. To use your
own project instead, run `flutterfire configure`, then upload the database rules and index:

```bash
firebase deploy --only firestore
```

Run the tests with:

```bash
flutter test
```

## How we work

NAAP is built in nine one-week sprints from a backlog of **121 user stories (443 story points)**,
each with Given, When, Then acceptance criteria.

| Sprint | Focus | Stories |
|---|---|---|
| 1 | Accounts, sign-in and onboarding | US-001 to US-012 |
| 2 | Profile setup, Home and navigation | US-013 to US-027 |
| 3 | Body scan | US-028 to US-037 |
| 4 | Measurements, family profiles and shoe size | US-038 to US-045 |
| 5 | Shops, posts, social feed and dark mode | US-046 to US-061 |
| 6 | Size recommendation and 3D avatar | US-062 to US-075 |
| 7 | Virtual try-on, bag and checkout | US-076 to US-090 |
| 8 | Catalogue, search and business tools | US-091 to US-106 |
| 9 | Privacy, photo try-on and final polish | US-107 to US-121 |

- Every member works on their own branch and commits **one file per commit**, with the story
  number in the message.
- Work is merged through pull requests into `development`, and `development` is merged into
  `main` at the end of each sprint.
- Progress is reviewed at a project consultation every Friday.

## Team

| Member | Role | GitHub |
|---|---|---|
| Sabin Nepali | AI and backend developer | [@sabinramtel](https://github.com/sabinramtel) |
| Rujab Jamkatel | Flutter developer | [@rujabjamkatel123-lgtm](https://github.com/rujabjamkatel123-lgtm) |
| Unish Thapa | UI/UX designer | [@Unish-Thapa](https://github.com/Unish-Thapa) |

---

<div align="center">

Built for **ST5005CMD Software Engineering** at Softwarica College of IT & E-commerce, Kathmandu.

This is a student project. The size advice is a guide, not a guarantee.

</div>
