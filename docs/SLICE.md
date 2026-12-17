# Current implementation

Status: implemented. Desktop and mobile runners are in the repository.
The [web proposal](FEATURE_PROPOSALS.md#web-client) has no runner or CI build yet.

## Run

Follow [setup](../README.md#setup), run [code generation](../README.md#code-generation),
then [launch or build](../README.md#running) for desktop, Android or iOS.

### Toolchain

| Tool | Source | Check |
|---|---|---|
| Flutter | [CI version](../.github/workflows/ci.yml) | `flutter doctor` |
| Dart and packages | [SDK constraints and dependencies](../pubspec.yaml), [resolved versions](../pubspec.lock) | `flutter pub get` |
| Code generation | [Build configuration](../build.yaml) | `dart run build_runner build` |

## What works

The [app shell](NAVIGATION.md) opens the dashboard. The dashboard, tournament
list, tournament detail and round screens are placeholders.

In Players, search by name, filter by federation or club, and sort by column.
Add a player or select a row to edit one. The [form](../lib/features/players/player_form_dialog.dart)
validates input and asks for confirmation before deletion. A tournament
registration blocks deletion even if the player withdrew. After a soft
delete, Undo restores the player.

Debug builds expose the widget showcase and demo reset in Settings.
Reset replaces local data. Use a disposable database for demos.

## Validation

Follow the [quality checks](../README.md#code-quality). [CI](../.github/workflows/ci.yml)
also checks the schema dump and builds Windows, Linux, macOS, Android and iOS.
See [build instructions](../README.md#running) for mobile signing limits.
The [test suite](../test/) covers models, repositories, player forms, routing,
responsive navigation and platform-specific window titles.
