# Repository structure

Status: accepted. Keep feature-specific code together and share common code through core.

## Layout

| Path | Contents |
|---|---|
| [lib/main.dart](../lib/main.dart) and [lib/app.dart](../lib/app.dart) | Entry point and root widget |
| [lib/features/](../lib/features/) | Screens, state and logic by feature |
| [lib/core/models/](../lib/core/models/) | Shared domain types |
| [lib/core/data/](../lib/core/data/) | Database, repositories, providers and demo data |
| [lib/core/routing/](../lib/core/routing/) and [lib/core/ui/](../lib/core/ui/) | Routes, shell, shortcuts and shared widgets |
| [test/](../test/) | Unit, database and widget tests |
| [drift_schemas/](../drift_schemas/) | Versioned database schemas |
| [windows/](../windows/), [macos/](../macos/), [linux/](../linux/) | Desktop runners |
| [android/](../android/), [ios/](../ios/) | Mobile runners |
| [docs/](README.md) | Documentation and [decisions](adr/README.md) |
| [.github/](../.github/) | CI workflow and Flutter setup action |

## What Git tracks

Commit source, tests, fictional fixtures, configuration, documentation,
[pubspec.lock](../pubspec.lock) and schema snapshots. Follow the
[migration instructions](../README.md#changing-the-database-schema) for schema changes.

Keep personal databases, player records, secrets, local settings, caches,
build output and generated `*.g.dart` and `*.freezed.dart` files out of Git.
See [.gitignore](../.gitignore).
