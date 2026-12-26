# Campus-Find

A Flutter-based campus lost-and-found application designed to help students report missing items, browse found items and manage their reports in one place.

## Features in the codebase

- Lost and found item reporting, browsing and item details
- Authentication and account management screens
- My reports, claims, notifications and profile views
- Photo selection and item matching services
- Firebase integration for authentication and data storage

## Technology

Flutter · Dart · Firebase Authentication · Cloud Firestore · Firebase Storage

## Getting started

Install Flutter and use a Firebase project configured for this application. From the repository root:

```bash
flutter pub get
flutter run -d chrome
```

To run on an Android device or emulator, select that target using `flutter devices` and run `flutter run`.

Firebase must be configured appropriately for your own environment. Never commit service-account keys, passwords or other private credentials.

## Project structure

- `lib/screens/` — user-facing application screens
- `lib/services/` — authentication, reports, community and matching logic
- `lib/models/` — data models
- `lib/widgets/` — reusable UI components
- `assets/` — application assets

## Development status

Student project under development. Backend connectivity, permissions, and end-to-end functionality should be verified in your own environment before deployment.
