# Health Project

**A Flutter health-tracking app for logging meals and monitoring body metrics — photo food diary, BMI and daily-calorie calculators, a persisted user profile, and online food search.**

![Flutter](https://img.shields.io/badge/Flutter-3.19.1-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.3.0-0175C2?logo=dart&logoColor=white)
![Analyzer](https://img.shields.io/badge/flutter__analyze-0%20issues-brightgreen)
![Tests](https://img.shields.io/badge/widget%20tests-2%20passing-brightgreen)

| | |
| --- | --- |
| **Role** | Sole developer — architecture, implementation, refactoring, testing |
| **Scope** | 9 screens · 15 Dart files · ~1,700 lines · SQLite persistence, camera capture, REST integration |
| **Stack** | Flutter · Dart · sqflite · camera · http · Firebase (Core, Analytics, Firestore) |
| **Quality gate** | `flutter analyze` clean (0 issues) · `flutter test` passing |

| Home | Food diary form |
| --- | --- |
| ![Home screen](docs/screenshots/home.png) | ![Food diary form](docs/screenshots/food-diary-form.png) |

## Overview

Health Project is a mobile app that keeps a photo-illustrated food diary and turns the user's body measurements into actionable numbers: body-mass index and an estimated daily calorie target. Entries are stored on-device in SQLite, the profile drives the calculators automatically, and meals can be looked up against the Edamam food database instead of being typed from memory.

## Engineering highlights

- **Built a 9-screen app end to end**, from navigation shell and shared drawer through form validation, CRUD flows and camera capture, backed by two independent SQLite databases.
- **Drove static analysis from 82 findings to zero** — renamed files to `lower_case_with_underscores`, replaced `print` with `debugPrint`, adopted `const` constructors, added missing `Key` parameters, corrected private-type exposure in `createState`, and guarded `BuildContext` use across async gaps.
- **Fixed a crash on the main user path**: the food diary screen declared a `late final FirebaseAnalytics` field that was never initialised, so opening a new entry threw `LateInitializationError`. Replaced it with a lazily resolved, exception-guarded client.
- **Made startup fail-safe**: `Firebase.initializeApp()` no longer blocks `runApp()`. An initialisation failure now renders the UI with a visible error banner instead of a blank screen — the app degrades gracefully offline, on desktop/web, or with missing configuration.
- **Diagnosed a build-blocking toolchain conflict** (Gradle 7.5 / AGP 7.2 cannot run on JDK 21 → `Unsupported class file major version 65`), isolated it to the Gradle JDK setting, and documented the JDK 17 requirement for reproducible builds.
- **Introduced widget tests** covering the home screen's four entry points and the startup-error fallback, giving the UI a regression baseline.
- **Integrated a third-party REST API** (Edamam Food Database) with typed response parsing and explicit loading / empty / error states.

## Features

- **Food diary** — capture a photo in-app, record food name, calories and a comment; browse entries in a scrolling list and edit or delete any item.
- **BMI calculator** — pre-filled from the saved profile, output to two decimals with input validation.
- **Calorie calculator** — Harris–Benedict BMR combined with five activity levels to estimate a daily calorie target.
- **Profile** — name, gender, age, height and weight, persisted and reused by both calculators.
- **Food search** — query the Edamam database and list matching foods with calorie values.
- **Analytics** — Firebase Analytics event on diary creation, strictly optional at runtime.

## Architecture

Presentation, models and persistence are kept apart: screens never touch `sqflite` directly, they go through a data-access helper that serialises models to and from maps.

```mermaid
flowchart LR
    UI["Screens<br/>lib/pages"] --> FD["Food diary helper"]
    UI --> PR["Profile helper"]
    FD --> DB1[("food_diary.db")]
    PR --> DB2[("profile.db")]
    UI --> FB["Firebase<br/>Analytics / Firestore"]
    UI --> API["Edamam Food API"]
```

```
lib/
├── main.dart                     # bootstrap, routes, Firebase guard
├── data_classes.dart             # FoodDiaryEntry model
├── database_helper.dart          # SQLite access — food diary
├── drawer.dart                   # shared navigation drawer
├── profiledata_class.dart        # ProfileEntry model
├── profiledatabase_helper.dart   # SQLite access — profile
└── pages/                        # one widget per screen
    ├── home_page.dart
    ├── food_diary_page.dart
    ├── create_diary.dart
    ├── edit_diary.dart
    ├── take_picture.dart
    ├── bmi_calculator.dart
    ├── calorie_calculator.dart
    ├── profile_page.dart
    └── food_list_page.dart
```

Routes: `/` · `/profile` · `/bmicalculator` · `/caloriecalculator` · `/foodlist` · `/creatediary`.

Each table owns a separate database and helper (`food_diary.db` / `profile.db`), so diary volume never affects profile reads, and the two models stay independent.

## Technical challenges

| Problem | Diagnosis | Resolution |
| --- | --- | --- |
| Diary screen crashed when creating an entry | `late final FirebaseAnalytics` never assigned → `LateInitializationError` | Lazy `FirebaseAnalytics.instance` inside `try/catch`; navigation no longer depends on analytics |
| App showed a blank screen when Firebase was unavailable | `await Firebase.initializeApp()` ran before `runApp()`, so a throw left nothing rendered | Guarded bootstrap plus an error banner, verified by a widget test |
| Android build failed immediately | Gradle 7.5 / AGP 7.2 cannot run on JDK 21 (`major version 65`) | Pinned the build to JDK 17 and documented it as a prerequisite |
| 82 analyzer findings across the codebase | Mixed lint categories: naming, const-ness, async context, unused code | Automated `dart fix` pass for mechanical fixes, manual work for naming and async, ending at 0 |

## Quality

```bash
flutter analyze   # No issues found!
flutter test      # 2 tests passing
```

Lints come from `flutter_lints` via `analysis_options.yaml`; the test suite covers the home screen contract and the Firebase-failure fallback path.

## Tech stack

| Area | Choice |
| --- | --- |
| Language / SDK | Dart 3.3.0, Flutter 3.19.1 |
| State & navigation | `StatefulWidget` + `Navigator` named routes |
| Persistence | `sqflite` (SQLite), `path` |
| Camera & files | `camera`, `path_provider` |
| Networking | `http`, Edamam Food Database API |
| Backend services | `firebase_core`, `firebase_analytics`, `cloud_firestore` |
| Tooling | `flutter_lints`, `flutter_test`, Gradle 7.5 / AGP 7.2, JDK 17 |

## Getting started

```bash
flutter pub get
flutter run                  # connected device or emulator
flutter run -d emulator-5554 # or target a device explicitly
```

**Requirements**: Flutter with Dart 3, Android SDK, and **JDK 17** for the Android build.

> Gradle 7.5 cannot run on JDK 21+. If the build fails with `Unsupported class file major version 65`, point the build at JDK 17:
> `flutter config --jdk-dir "C:\path\to\jdk-17"` — in Android Studio: *Settings → Build, Execution, Deployment → Build Tools → Gradle → Gradle JDK*.

## Configuration

**Firebase** — optional. `android/app/google-services.json` is present and its `package_name` must match the `applicationId` (`com.example.msd_lab_8`). No `GoogleService-Info.plist` ships for iOS, so analytics is simply skipped there.

**Edamam** — the food search reads `app_id` / `app_key` from constants in `lib/pages/food_list_page.dart`. For a shared or public deployment, inject them instead:

```bash
flutter run --dart-define=EDAMAM_APP_ID=your_id --dart-define=EDAMAM_APP_KEY=your_key
```

## Calculations

- **BMI** = weight ÷ (height/100)² — weight in kilograms, height in centimetres
- **BMR (Harris–Benedict, revised)**
  - male: 88.362 + 13.397 × weight + 4.799 × height − 5.677 × age
  - female: 447.593 + 9.247 × weight + 3.098 × height − 4.330 × age
- **Daily calories** = BMR × activity factor: 1.2 sedentary · 1.375 light · 1.55 moderate · 1.725 active · 1.9 very active

## Roadmap

- Persist photos in the documents directory so entries survive OS cache cleanup
- Log a food-search result straight into the diary
- Weekly calorie trend charts
- Expand tests to cover both database helpers and the calculators
- Credentials via `--dart-define` only, with keys rotated out of history

## Limitations

- Photos currently live in the temporary directory and can be cleared by the OS.
- No accounts or cloud sync — data is local to the device; `cloud_firestore` is declared but not yet wired up.
- iOS Firebase configuration is not included.

## License

No license file is included yet — add one before distributing or accepting contributions.
