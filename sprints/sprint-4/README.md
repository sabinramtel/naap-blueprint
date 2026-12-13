# Sprint 4: Measurements (US-038 to US-045)

Every Sprint 4 file is in this folder, laid out like our project. Copy each
file into the same place in your own project (`lib/screens/progress_screen.dart`
here goes to `lib/screens/progress_screen.dart` in yours), then commit it on
your branch, one commit per file, with the message in the table.

The backend (`sprints/backend`) goes in first. These files already use it:
family members are saved in Firestore through `lib/repo/family_repo.dart`.

Sabin does the backend: `lib/repo`, `lib/services`, `pubspec.yaml` and
`app_strings.dart`. Rujab and Unish do the frontend: screens, widgets,
models, utils and their tests.

New folders this sprint: `lib/widgets/measure/` and `lib/data/` (if you
don't have it yet). Create them before copying.

## Stories

| Story | What | Owner |
|---|---|---|
| US-038 | My measurements screen with height, scan date, estimate note and empty state | Unish |
| US-039 | cm and inches switch, remembered, exact when switching back | Unish (switch), Sabin (remembering) |
| US-040 | Correct a value by hand, marked "Edited", with a range check | Rujab |
| US-041 | How each measurement is taken, with a picture, in English and Nepali | Rujab |
| US-042 | Share chosen measurements with a tailor as text | Unish |
| US-043 | Family profiles and choosing who you're shopping for | Unish (screens), Sabin (saving) |
| US-044 | Progress chart across scans | Rujab |
| US-045 | Shoe size from a photo of the foot on A4 paper | Rujab |

## Sabin (8 files, backend)

| File | Folder in your project | Commit message |
|---|---|---|
| pubspec.yaml | project root | Add share_plus for sending measurements to a tailor |
| app_strings.dart | lib/constants/ | US-038 to US-045: add English and Nepali text for measurements |
| scan_flow.dart | lib/services/ | US-043: use a family member's height when scanning them |
| unit_store.dart | lib/services/ | US-039: remember the chosen unit |
| family_repo.dart | lib/repo/ | US-043: save family members in Firestore |
| family_store.dart | lib/services/ | US-043: save family profiles and who you are shopping for |
| measurement_store.dart | lib/services/ | US-043: keep measurements for each family member |
| scan_history_store.dart | lib/services/ | US-043: keep scan history for each family member |

## Unish (14 files, frontend)

| File | Folder in your project | Commit message |
|---|---|---|
| body_measure.dart | lib/models/ | US-038: list the seven measurements with their realistic ranges |
| measurements_screen.dart | lib/screens/ | US-038: show all measurements with scan date, estimate note and empty state |
| tailor_message.dart | lib/utils/ | US-042: build the text message for a tailor |
| tailor_message_test.dart | test/ | US-042: test the tailor message |
| tailor_share_sheet.dart | lib/widgets/measure/ | US-042: choose measurements and share them as text |
| length_units.dart | lib/utils/ | US-039: convert between cm and inches with an exact round trip |
| length_units_test.dart | test/ | US-039: test cm and inch conversion |
| unit_toggle.dart | lib/widgets/measure/ | US-039: add cm and in switch |
| family_member.dart | lib/models/ | US-043: add family member model |
| family_member_test.dart | test/ | US-043: test the family member model |
| family_screen.dart | lib/screens/ | US-043: add family profiles screen |
| shopping_for_chip.dart | lib/widgets/ | US-043: choose who you are shopping for |
| home_screen.dart | lib/screens/ | US-043: show who you are shopping for on Home |
| profile_tab.dart | lib/screens/tabs/ | US-038 and US-043: open My measurements and Family profiles from Profile |

## Rujab (10 files, frontend)

| File | Folder in your project | Commit message |
|---|---|---|
| measurements.dart | lib/models/ | US-040: mark values corrected by hand |
| edit_measurement_sheet.dart | lib/widgets/measure/ | US-040: correct a measurement with a range check |
| measure_guides.dart | lib/data/ | US-041: add tape instructions in English and Nepali |
| measure_info_sheet.dart | lib/widgets/measure/ | US-041: show where each measurement is taken |
| progress_series.dart | lib/utils/ | US-044: work out chart points from scan history |
| progress_series_test.dart | test/ | US-044: test the chart points |
| progress_screen.dart | lib/screens/ | US-044: add progress line chart |
| foot_geometry.dart | lib/utils/ | US-045: measure foot length on A4 paper and work out shoe sizes |
| foot_geometry_test.dart | test/ | US-045: test foot length and shoe sizes |
| foot_scan_screen.dart | lib/screens/ | US-045: add shoe size screen |

## After copying

1. Run `flutter pub get` (Sprint 4 adds the share_plus package).
2. The screens use each other's files, so the app only builds once all three
   people's Sprint 4 files are together. Merge the three pull requests
   together, then everyone runs `git pull origin main`.
