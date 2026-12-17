# Isolani

Chess tournament management for organizers and arbiters. Isolani is a
cross-platform app built with Flutter, designed for the **desktop** (Windows,
macOS, Linux). It also runs on **Android and iOS** tablets and phones.
The app works **offline**. Sync is planned for later.

For contributors, start with [AGENTS.md](AGENTS.md) and the
[documentation index](docs/README.md).

Review the [breaking changes register](docs/BREAKING_CHANGES.md#unreleased)
when updating a feature branch or preparing a release.

## Setup

1. Install the [Flutter SDK](https://docs.flutter.dev/get-started/install)
   (stable channel, 3.50 or newer) and add `flutter/bin` to your `PATH`.
2. Install the toolchain for the platforms you build for:
   - **Windows:** Visual Studio 2022 (or Build Tools) with the
     *Desktop development with C++* workload.
   - **macOS:** Xcode and CocoaPods.
   - **Linux:** `clang cmake ninja-build pkg-config libgtk-3-dev`.
   - **Android** (from any OS): [Android Studio](https://developer.android.com/studio)
     with the Android SDK and an emulator (or a device), and JDK 17 or newer.
     Android 7.0 (API 24) or newer.
   - **iOS** (macOS only): Xcode with an iOS simulator. iOS 15 or newer.
3. Check your setup with `flutter doctor`.
4. Fetch dependencies:

   ```sh
   flutter pub get
   ```

## Running

```sh
flutter run -d windows   # or: -d macos, -d linux
```

On Android or iOS, start an emulator or simulator (or connect a device) and
run on it:

```sh
flutter emulators                 # list Android emulators and iOS simulators
flutter emulators --launch <id>   # start one
flutter devices                   # find its device id
flutter run -d <device id>
```

Release build:

```sh
flutter build windows    # or: macos, linux
flutter build apk        # Android
flutter build ios --no-codesign   # iOS, on macOS
```

Android release builds are signed with the debug key for now, and iOS builds
are unsigned: signing and store releases are not set up yet.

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
[json_serializable](https://pub.dev/packages/json_serializable), and the
database uses [drift](https://drift.simonbinder.eu). Generated files are not
checked in, so run
this after cloning, after pulling changes to annotated code and after changing
it yourself:

```sh
dart run build_runner build      # once
dart run build_runner watch      # keep regenerating while you work
```

### Continuous integration

[`.github/workflows/ci.yml`](.github/workflows/ci.yml) runs on every pull
request, on pushes to `main` and `dev`, and on demand (Actions → CI → Run
workflow):

1. **Source branch** (pull requests only): fails a pull request into `main`
   that doesn't come from `dev`.
2. **Format, analyze, test** on Ubuntu: `dart format` check, `flutter analyze`,
   `flutter test`, after running code generation. It also checks that the
   database schema dump in `drift_schemas/` is up to date (see
   [Changing the database schema](#changing-the-database-schema)).
3. **Build** a release for each platform on its own runner: Windows,
   Linux, macOS, Android (`flutter build apk`, on Linux) and iOS
   (`flutter build ios --no-codesign`, on macOS) all build on every run.
   This is free because the repo is public; on a private repo, macOS minutes
   count ten times against the free allowance, so the macOS and iOS builds
   would go back to building only for pull requests into `main`.

When upgrading Flutter locally, update `FLUTTER_VERSION` in the workflow in the same PR.

### Branches

- `dev` is the default branch. Each issue gets its own branch,
  `<issue number>-<short-slug>`, which starts from `dev` and merges back into
  it through a pull request. GitHub deletes the branch once it's merged.
- `main` only receives pull requests from `dev`, opened when a set of changes
  is ready to release. A ruleset on `main` requires every CI job above to pass
  (macOS build included) and allows merge commits only, so `dev` and `main`
  keep the same history.

## Architecture

| Concern          | Choice                                              | Why |
| ---------------- | --------------------------------------------------- | --- |
| Platform         | Flutter, desktop first                               | One codebase for Windows, macOS and Linux, with native performance and good support for keyboard and mouse use. The same code also runs on Android and iOS. |
| State management | [Riverpod](https://riverpod.dev)                     | Compile-safe dependency injection and state, easy to test, and does not depend on the widget tree. Repositories and services can be overridden in tests. |
| Routing          | [go_router](https://pub.dev/packages/go_router)      | The official, declarative router. Its URL-style paths and nested shell routes suit a desktop layout with a sidebar and deep links to tournaments and rounds. |
| Local database   | [drift](https://drift.simonbinder.eu) on SQLite      | The local database is the source of truth for offline use. Drift gives type-safe queries, reactive streams for the UI and versioned migrations. See [Local database](#local-database). |

Domain data is built to sync later: records use client-generated UUIDs,
created/updated timestamps in UTC and soft deletes. The shared domain models
(players, tournaments, registrations, rounds, games) are immutable freezed
classes in [`lib/core/models/`](lib/core/models/); each mixes in `SyncEntity`
for that metadata.

### Local database

The SQLite database is the app's source of truth. It lives in the OS app-data
directory as `isolani.sqlite`:

| OS      | Location                                              |
| ------- | ----------------------------------------------------- |
| Windows | `%APPDATA%\com.staidigital\isolani\`                  |
| macOS   | `~/Library/Application Support/<bundle id>/`          |
| Android | the app's private `files/` directory                 |
| iOS     | `Library/Application Support/` in the app's container |
| Linux   | `~/.local/share/<application id>/`                    |

Code lives in [`lib/core/data/`](lib/core/data/):

- `database/`: drift tables (one per domain model) and the `AppDatabase`.
- `repositories/`: the interfaces screens use, such as `PlayerRepository` and
  `TournamentRepository`. They return models from `lib/core/models/`, hide
  soft-deleted records, offer streams that update when data changes, and
  stamp `updatedAt` on save. Deletes are soft deletes.
- `drift/`: the drift implementations of those interfaces.
- `providers.dart`: Riverpod providers for the database and repositories.
  Features import `core/data/data.dart` and use the repository providers only.
- `demo/`: demo data (30 fictional players and three tournaments) and the
  service behind **Reset to demo data**. In debug builds that action is on the
  Settings page.

Tests use an in-memory database: `AppDatabase(NativeDatabase.memory())`,
or override `appDatabaseProvider` with one in widget tests.

#### Changing the database schema

The schema is versioned from the start (`AppDatabase.schemaVersion`, now 1).
To change it:

1. Change the tables in `lib/core/data/database/tables.dart` and bump
   `schemaVersion`.
2. Run `dart run build_runner build`, then `dart run drift_dev make-migrations`.
   This saves the new schema in `drift_schemas/` and generates step-by-step
   migration helpers and a migration test.
3. Follow the [compatibility policy](docs/BREAKING_CHANGES.md). Implement
   and test migrations in `AppDatabase.migration` for supported upgrades.
   For unsupported development versions, document the break and test the
   expected behavior. Keep schema checks passing and commit `drift_schemas/`.

### Folder structure

The code is organized by feature:

```text
lib/
  main.dart            # entry point
  app.dart             # root widget (theme, router)
  core/
    data/              # database, repositories, demo data
    models/            # domain models shared by all features
    routing/           # router and route paths
    ui/                # app shell, shortcuts and shared widgets
  features/
    home/              # dashboard
    settings/          # settings; developer tools (reset to demo data)
    players/
    tournaments/
    rounds/
    standings/
```

Each feature folder holds its own screens, widgets, providers and models.

### Navigation and shortcuts

Every page sits inside the app shell (`lib/core/ui/app_shell.dart`): a
sidebar that collapses on windows narrower than 1000 px, a slot for the sync
status at the bottom of the sidebar, and the native window title, which shows
the tournament being viewed. Windows narrower than 600 px, such as phones,
get a bottom navigation bar instead of the sidebar (without the sync status).
Android and iOS have no window title: `WindowTitleService` does nothing there,
because `window_manager` only works on desktop. Guard other desktop-only code
the same way, with `isDesktop` from `lib/core/platform.dart`. Routes are listed in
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
