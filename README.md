# Sapura TM

**A small Flutter + Firebase task and timesheet manager: create, assign, search, edit and close tasks, with Material 3 light and dark themes.**

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-Auth%20%7C%20Firestore-FFCA28?logo=firebase&logoColor=black)
![Material 3](https://img.shields.io/badge/Material-3-6750A4)
![License](https://img.shields.io/badge/License-MIT-yellow.svg)
![Last commit](https://img.shields.io/github/last-commit/Syf-Almjd/Sapura_TM)

Sapura TM started as a technical-interview exercise for Sapura and was later redesigned and hardened (Material 3, dark mode, Android target-SDK / 16 KB page-size checks in CI). It is a compact example of a Firebase-backed CRUD app with BLoC state management.

## Features

- **Sign in** with Firebase Auth (accounts are provisioned by the owner; there is no public sign-up).
- **Task list** streamed live from Cloud Firestore (collection `timesheet`).
- **Create, edit and delete** tasks. Each task has a project, task description, assignee, start and end date, and a status.
- **Status and assignee pickers** loaded from Firestore (`status`, `users` collections) with built-in fallbacks (`Closed`, `In Process`, `Open` / `admin`).
- **Search** tasks by text.
- **Light and dark theme** following the system setting, indigo accent.

## Screenshots

The screenshots below are rendered by the widget test in `test/screens_render_test.dart` using sample data (no real company data).

| Sign in | Home | Tasks |
|---|---|---|
| <img src="assets/screenshots/1-login-light.jpeg" width="220"> | <img src="assets/screenshots/2-home-light.jpeg" width="220"> | <img src="assets/screenshots/3-tasks-light.jpeg" width="220"> |

| Tasks (dark) | Edit task (dark) |
|---|---|
| <img src="assets/screenshots/4-tasks-dark.jpeg" width="220"> | <img src="assets/screenshots/5-edit-dark.jpeg" width="220"> |

## Tech stack

| Area | Technology |
|---|---|
| Framework | Flutter, Dart `>=3.1.2 <4.0.0` |
| State management | `flutter_bloc` (`RemoteDataCubit`, `NaviCubit`) |
| Backend | `firebase_auth`, `cloud_firestore` (`firebase_core`; `firebase_database` declared) |
| UI | Material 3 theme, `google_fonts`, `animated_custom_dropdown`, `toastification`, `loading_animation_widget` |
| Auth helper | `dart_secure` (the author's package) |
| CI | GitHub Actions: Android debug APK, release AAB, target-SDK and 16 KB alignment checks, emulator launch check |

## Architecture

```mermaid
flowchart LR
    UI["Pages<br/>Login, Home, Tasks, Add, Edit, Search"] --> RC["RemoteDataCubit<br/>add / update / delete / login"]
    UI --> TS["TaskSource (read side)<br/>watchTasks, statuses, users"]
    RC --> Auth["Firebase Auth"]
    RC --> FS[("Cloud Firestore")]
    TS --> FS
    Test["Widget tests"] -. "swap in fake TaskSource" .-> TS
```

Writes go through `RemoteDataCubit`; reads go through the `TaskSource` abstraction so screens can be rendered in tests with fake data and no Firebase.

Task document shape (`timesheet` collection):

```mermaid
classDiagram
    class Task {
        id
        project
        task
        assignedTo
        dateFrom
        dateTo
        status
    }
```

## Project structure

```
lib/
├── main.dart                    # Firebase init, portrait lock
└── src/
    ├── app.dart                 # providers, light/dark MaterialApp
    ├── config/                  # theme, constants, strings, colors
    ├── data/
    │   ├── task_source.dart     # Firestore read side (swappable in tests)
    │   └── remote/              # RemoteDataCubit, firebase_options.dart
    ├── domain/                  # Task / User models, auth gate
    └── presentation/Modules/    # Authentication, Home, Tasks (all, add, update, search)
test/screens_render_test.dart    # renders every screen in light and dark
scripts/launch_check.sh          # emulator smoke test used by CI
.github/workflows/               # Android build check
```

## Getting started

**Prerequisites:** Flutter SDK (stable) and a Firebase project with Email/Password auth and Firestore.

```bash
git clone https://github.com/Syf-Almjd/Sapura_TM.git
cd Sapura_TM
flutter pub get
flutter run
```

### Setup: use your own Firebase project

The repo includes the original Firebase **client** configuration (`lib/src/data/remote/firebase_options.dart`, `android/app/google-services.json`). These are public client identifiers, but you should supply your own:

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

Then create a user in Firebase Auth and, optionally, `status` and `users` collections (documents whose IDs are the option names). Tasks are stored in `timesheet`.

Run the render tests with `flutter test test/screens_render_test.dart`.

## Status

Interview exercise turned polished sample. Not published to a store. Sign-in requires an account created in your own Firebase project.

## Author

**Saif Almajd** - full-stack / Flutter / AI engineer. GitHub: [@Syf-Almjd](https://github.com/Syf-Almjd)

Licensed under the [MIT License](LICENSE).
