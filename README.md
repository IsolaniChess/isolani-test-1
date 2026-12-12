# Isolani

Chess tournament management for organizers and arbiters. Isolani is a
cross-platform **desktop** app (Windows, macOS, Linux) built with Flutter. It
works fully **offline**, with sync planned for when an internet connection is
available.

## Setup

1. Install the [Flutter SDK](https://docs.flutter.dev/get-started/install)
   (stable channel, 3.50 or newer) and add `flutter/bin` to your `PATH`.
2. Install the toolchain for your desktop platform:
   - **Windows:** Visual Studio 2022 (or Build Tools) with the
     *Desktop development with C++* workload.
   - **macOS:** Xcode and CocoaPods.
   - **Linux:** `clang cmake ninja-build pkg-config libgtk-3-dev`.
3. Check your setup with `flutter doctor`.
4. Fetch dependencies:

   ```sh
   flutter pub get
   ```

## Running

```sh
flutter run -d windows   # or: -d macos, -d linux
```

Other useful commands:

```sh
flutter test             # run tests
flutter analyze          # static analysis
flutter build windows    # release build (or macos / linux)
```

## Architecture

| Concern          | Choice                                              | Why |
| ---------------- | --------------------------------------------------- | --- |
| Platform         | Flutter desktop                                      | One codebase for Windows, macOS and Linux, with native performance and good support for keyboard and mouse use. |
| State management | [Riverpod](https://riverpod.dev)                     | Compile-safe dependency injection and state, easy to test, and does not depend on the widget tree. Repositories and services can be overridden in tests. |
| Routing          | [go_router](https://pub.dev/packages/go_router)      | The official, declarative router. Its URL-style paths and nested shell routes suit a desktop layout with a sidebar and deep links to tournaments and rounds. |
| Local database   | [drift](https://drift.simonbinder.eu) on SQLite      | The local database is the source of truth for offline use. Drift gives type-safe queries, reactive streams for the UI and versioned migrations. Set up in #4. |

Domain data is built to sync later: records use client-generated UUIDs,
created/updated timestamps and soft deletes.

### Folder structure

The code is organized by feature:

```text
lib/
  main.dart            # entry point
  app.dart             # root widget (theme, router)
  core/
    data/              # database, repositories, shared data code
    routing/           # router and route paths
    ui/                # shared widgets and theme
  features/
    home/              # placeholder home screen
    players/
    tournaments/
    rounds/
    standings/
```

Each feature folder holds its own screens, widgets, providers and models.
