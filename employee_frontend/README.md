# Employee Hub Frontend

Flutter client for the Employee Hub employee directory. It supports JWT login, employee search and filtering, and employee create, edit, and delete flows for administrators.

## Stack

- Flutter and Dart
- Riverpod for state management
- Dio for HTTP requests
- Flutter Secure Storage for tokens
- GoRouter for navigation

## Requirements

- Flutter SDK (Dart SDK `>=3.3.0 <4.0.0`)
- A running Employee Hub backend, by default at `http://127.0.0.1:8000`

## Run locally

From this directory:

```bash
flutter pub get
flutter run
```

For a browser build, run:

```bash
flutter run -d chrome
```

## Backend URL

The API base URL is defined in `lib/core/constants.dart` as `kBaseUrl`.

- Web/desktop on the same computer: use `http://127.0.0.1:8000`.
- Android emulator: normally use `http://10.0.2.2:8000`.
- Physical device: use your computer's LAN IP address and ensure the backend permits that origin.

## Testing

```bash
flutter test
```

## Project structure

```text
lib/
  core/       API client, constants, secure storage, errors
  features/   Authentication and employee-management features
  main.dart   Application entry point
```
