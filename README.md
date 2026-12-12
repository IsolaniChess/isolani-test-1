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

Release build:

```sh
flutter build windows    # or: macos, linux
```

## Code quality

Run these before you open a pull request. CI runs the same checks and fails if
any of them fail.

```sh
dart format .                                  # format the code
dart format --output=none --set-exit-if-changed .  # check only, as CI does
flutter analyze                                # lints; infos fail CI too
flutter test                                   # unit and widget tests
```

Lint rules live in [`analysis_options.yaml`](analysis_options.yaml): the
`flutter_lints` recommended set, strict type checks (`strict-casts`,
`strict-inference`, `strict-raw-types`) and extra rules. Generated files
(`*.g.dart`, `*.freezed.dart`) are not analyzed.

### Code generation

Models use [freezed](https://pub.dev/packages/freezed) and
[json_serializable](https://pub.dev/packages/json_serializable); drift and
Riverpod generators will follow. Generated files are not checked in, so run
this after cloning, after pulling changes to annotated code and after changing
it yourself:

```sh
dart run build_runner build      # once
dart run build_runner watch      # keep regenerating while you work
```

### Continuous integration

[`.github/workflows/ci.yml`](.github/workflows/ci.yml) runs on every pull
request, on pushes to `main` and on demand (Actions → CI → Run workflow):

1. **Format, analyze, test** on Ubuntu: `dart format` check, `flutter analyze`,
   `flutter test`, after running code generation.
2. **Build** a release for each desktop platform on its own runner:
   - Windows and Linux on every run.
   - macOS only on pushes to `main` and manual runs, because macOS runner
     minutes cost ten times as much on private repos.

CI uses Flutter 3.50.3 (`FLUTTER_VERSION` in the workflow). When you upgrade
Flutter locally, update that value in the same pull request.

## Architecture

| Concern          | Choice                                              | Why |
| ---------------- | --------------------------------------------------- | --- |
| Platform         | Flutter desktop                                      | One codebase for Windows, macOS and Linux, with native performance and good support for keyboard and mouse use. |
| State management | [Riverpod](https://riverpod.dev)                     | Compile-safe dependency injection and state, easy to test, and does not depend on the widget tree. Repositories and services can be overridden in tests. |
| Routing          | [go_router](https://pub.dev/packages/go_router)      | The official, declarative router. Its URL-style paths and nested shell routes suit a desktop layout with a sidebar and deep links to tournaments and rounds. |
| Local database   | [drift](https://drift.simonbinder.eu) on SQLite      | The local database is the source of truth for offline use. Drift gives type-safe queries, reactive streams for the UI and versioned migrations. Set up in #4. |

Domain data is built to sync later: records use client-generated UUIDs,
created/updated timestamps in UTC and soft deletes. The shared domain models
(players, tournaments, registrations, rounds, games) are immutable freezed
classes in [`lib/core/models/`](lib/core/models/); each mixes in `SyncEntity`
for that metadata.

### Folder structure

The code is organized by feature:

```text
lib/
  main.dart            # entry point
  app.dart             # root widget (theme, router)
  core/
    data/              # database, repositories, shared data code
    models/            # domain models shared by all features
    routing/           # router and route paths
    ui/                # app shell, shortcuts and shared widgets
  features/
    home/              # dashboard
    players/
    tournaments/
    rounds/
    standings/
    settings/
```

Each feature folder holds its own screens, widgets, providers and models.

### Navigation and shortcuts

Every page sits inside the app shell (`lib/core/ui/app_shell.dart`): a
sidebar that collapses on windows narrower than 1000 px, a slot for the sync
status at the bottom of the sidebar, and the native window title, which shows
the tournament being viewed. Routes are listed in
[`lib/core/routing/app_router.dart`](lib/core/routing/app_router.dart); build
locations with the `AppRoutes` helpers, e.g. `AppRoutes.round(id, 3)` for
`/tournaments/<id>/rounds/3`.

| Shortcut (Cmd on macOS) | Action |
| --- | --- |
| Ctrl+1 … Ctrl+4 | Dashboard, Tournaments, Players, Settings |
| Ctrl+N | New item on the current page |
| Ctrl+F | Search on the current page |

The shell handles Ctrl+N and Ctrl+F with a fallback message. A page supports
them by wrapping its content in an `Actions` widget for `NewItemIntent` or
`SearchIntent` (see `lib/core/ui/app_shortcuts.dart`).
