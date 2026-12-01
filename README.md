# Southsea Cinema

A Flutter mobile app for browsing Southsea Cinema films, selecting ticket bookings, reviewing the basket, saving bookings locally, and choosing a persistent light or dark theme.

## Implemented Features

- Browse the available film catalogue loaded from `assets/data/movies.json`.

![A pic of my menu](images/step1_create_fork.png)

- View film details, screening times, age ratings, prices, and poster images.
- Add tickets to the basket.
- Review basket items and remove tickets.
- Complete checkout and save a booking summary using SQLite.
- View saved past bookings.
- Switch between light and dark mode.
- Persist the selected theme using `SharedPreferencesAsync`, including restoration after app restart.
- Navigate between Home, My Basket, and My Settings using the app drawer.

## Supported Platform

The app is currently run and tested on Android. The documentation and project configuration do not describe or promise web, iOS, desktop, cloud, or other platform support.

## Prerequisites

- Flutter SDK
- Android Studio or Android command-line tools
- An Android emulator or Android device
- USB debugging enabled for a physical device

## Install Dependencies

From the project root:

```bash
flutter pub get
```

## Run on Android

![Screenshot of mobile app](images/mobile_app.png)
List available Android devices and emulators:

```bash
flutter devices
```

Start an Android emulator or connect a physical device, then run:

```bash
flutter run
```

To run on a specific Android device:

```bash
flutter run -d <device-id>
```

Replace `<device-id>` with the ID shown by `flutter devices`.

## Run Tests

Run the complete test suite:

```bash
flutter test
```

Run a specific test file:

```bash
flutter test test/widget_test.dart
flutter test test/views/settings_view_test.dart
flutter test test/views/basket_view_test.dart
```

Run static analysis:

```bash
dart analyze
```

## Persistence

Completed ticket bookings are stored locally in SQLite using `CinemaDatabase`. The database stores the booking number, summary, total, and date. Basket items are managed by `BasketRepository` while the app is running.

The selected theme is stored with `SharedPreferencesAsync` under the `isDarkMode` key. Dark mode is the default when no preference has been saved.

## Project Structure

```text
lib/
├── constants.dart
├── main.dart
├── database/
│   └── cinema_db.dart
├── models/
│   ├── booking.dart
│   └── movie.dart
├── repositories/
│   ├── basket_repository.dart
│   └── movie_repository.dart
├── views/
│   ├── basket_view.dart
│   ├── home_view.dart
│   └── settings_view.dart
└── widgets/
    ├── movie_card.dart
    ├── nav_drawer.dart
    └── primary_button.dart

test/
└── Widget, model, repository, database, and view tests

assets/
├── data/movies.json
└── images/
```

## Main Dependencies

- `sqflite` for local SQLite booking persistence
- `shared_preferences` for persisted light/dark mode
- `flutter_test` for widget and unit tests
- `sqflite_common_ffi` for SQLite test support
