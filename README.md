# Health Project

A Flutter app for tracking food intake and body metrics: a photo food diary, BMI and daily-calorie calculators, a personal profile that feeds those calculators, and an online food search powered by the Edamam API.

| Home | Food diary form |
| --- | --- |
| ![Home screen](docs/screenshots/home.png) | ![Food diary form](docs/screenshots/food-diary-form.png) |

## Features

- **Food diary** — add an entry with a photo taken in-app, food name, calories and a comment; the list lets you edit or delete any entry. Stored locally in SQLite.
- **BMI calculator** — pre-filled from your profile, shows the result to two decimals.
- **Calorie calculator** — Harris–Benedict BMR with five activity levels, giving an estimated daily calorie target.
- **Profile** — name, gender, age, height and weight, shared with both calculators and persisted in its own SQLite database.
- **Food search** — queries the Edamam Food Database and lists matching foods with their calorie content.
- **Analytics (optional)** — a Firebase Analytics event is logged when a diary entry is created.

## Tech stack

| Area | Package / tool |
| --- | --- |
| Framework | Flutter 3.19.1 · Dart 3.3.0 |
| Local storage | `sqflite`, `path` |
| Camera & files | `camera`, `path_provider` |
| Networking | `http` |
| Backend services | `firebase_core`, `firebase_analytics`, `cloud_firestore` |
| Lints / tests | `flutter_lints`, `flutter_test` |

## Project structure

```
lib/
├── main.dart                     # app entry point, routes, Firebase bootstrap
├── data_classes.dart             # FoodDiaryEntry model
├── database_helper.dart          # SQLite access for the food diary
├── drawer.dart                   # shared navigation drawer
├── profiledata_class.dart        # ProfileEntry model
├── profiledatabase_helper.dart   # SQLite access for the profile
└── pages/
    ├── home_page.dart            # four entry points
    ├── food_diary_page.dart      # diary list, edit/delete actions
    ├── create_diary.dart         # new entry form
    ├── edit_diary.dart           # edit existing entry
    ├── take_picture.dart         # camera capture + confirm dialog
    ├── bmi_calculator.dart       # BMI screen
    ├── calorie_calculator.dart   # BMR / daily calorie screen
    ├── profile_page.dart         # profile form
    └── food_list_page.dart       # Edamam food search
```

Routes: `/` (home), `/profile`, `/bmicalculator`, `/caloriecalculator`, `/foodlist`, `/creatediary`.

## Getting started

**Requirements**

- Flutter SDK with Dart 3 (developed against Flutter 3.19.1 / Dart 3.3.0)
- Android SDK for Android builds
- **JDK 17** for the Android build. The project uses Gradle 7.5 with AGP 7.2, which cannot run on JDK 21 — building with a newer JDK fails with `Unsupported class file major version 65`. Point Flutter at JDK 17 if your default is newer:

  ```bash
  flutter config --jdk-dir "C:\path\to\jdk-17"
  ```

  In Android Studio the same setting lives under *Settings → Build, Execution, Deployment → Build Tools → Gradle → Gradle JDK*.

**Run**

```bash
flutter pub get
flutter run                  # picks the connected device/emulator
flutter run -d emulator-5554 # or name the device explicitly
```

**Check quality**

```bash
flutter analyze   # expected: No issues found!
flutter test      # expected: 2 tests passing
```

## Firebase configuration

Firebase is optional at runtime — `main()` wraps `Firebase.initializeApp()` in a `try/catch`, so a missing or broken configuration shows a red banner with the error instead of a blank screen, and the rest of the app keeps working.

- **Android** — `android/app/google-services.json` is included and its `package_name` must match the app's `applicationId` (`com.example.msd_lab_8` in `android/app/build.gradle`).
- **iOS** — no `GoogleService-Info.plist` is present, so the analytics event is skipped there.

## Food search API

`lib/pages/food_list_page.dart` calls `https://api.edamam.com/api/food-database/v2/parser` and reads the Edamam `app_id` / `app_key` from constants in that file. For anything beyond a personal project, move them out of source:

```bash
flutter run --dart-define=EDAMAM_APP_ID=your_id --dart-define=EDAMAM_APP_KEY=your_key
```

and read them with `String.fromEnvironment`. Treat any key committed to history as public and rotate it.

## Data storage

Two independent SQLite databases are created on first launch:

| Database | Table | Columns |
| --- | --- | --- |
| `food_diary.db` | `food_diary` | `id`, `imagePath`, `foodName`, `calories`, `entryDateTime`, `comment` |
| `profile.db` | `profile` | `id`, `name`, `gender`, `age`, `height`, `weight` |

Each database has its own `DataBaseHelper` class (`database_helper.dart` and `profiledatabase_helper.dart`), so import the one matching the table you need.

## Calculations

- **BMI** = weight (kg) ÷ (height (m))², i.e. weight ÷ (height/100)²
- **BMR (Harris–Benedict, revised)**
  - male: 88.362 + 13.397 × weight + 4.799 × height − 5.677 × age
  - female: 447.593 + 9.247 × weight + 3.098 × height − 4.330 × age
- **Daily calories** = BMR × activity factor: sedentary 1.2 · light 1.375 · moderate 1.55 · active 1.725 · very active 1.9

Height is entered in centimetres and weight in kilograms.

## Known limitations

- Photos are written to the temporary directory, so they can be cleared by the OS — using the documents directory would make entries durable.
- Edamam credentials currently live in the source file (see above).
- No accounts or sync: the diary and profile are local per device, and `cloud_firestore` is declared but not yet used.
- The iOS Firebase configuration is missing, so analytics is inactive there.

## Roadmap ideas

- Persist photos in the documents directory and show thumbnails in the list
- Log food-search results straight into the diary
- Charts for calorie intake over the week
- Unit and widget tests covering the database helpers and both calculators

## License

No license file is included yet — add one before distributing or accepting contributions.
