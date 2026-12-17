# Architecture decision records

Record one significant decision per ADR. Use the next available number,
add a row here and link the supporting issue or PR. Include context,
alternatives, the decision and rationale, consequences and when to revisit it.
Leave unknown history open.

Use `proposed` until an explicit decision makes the record `accepted`.
Keep `rejected` and `superseded` records and link replacements in both
directions. Include the decision date when known. The initial records
capture choices from [AGENTS.md](../../AGENTS.md).

| ADR | Title | Status | Read it when you | Covers |
|---|---|---|---|---|
| [ADR-001](001-framework-and-platform.md) | Flutter target platforms | accepted | Change platforms or toolchain | `pubspec.yaml`, `windows/`, `macos/`, `linux/`, `android/`, `ios/`, `lib/core/platform.dart` |
| [ADR-002](002-sqlite-persistence.md) | Local SQLite persistence | accepted | Change storage, migrations or sync metadata | `lib/core/data/`, `lib/core/models/sync_entity.dart`, `drift_schemas/` |
| [ADR-003](003-domain-logic.md) | Local tournament logic | accepted | Move rules between models, screens and storage | `lib/core/models/`, `lib/features/` |

Return to the [documentation index](../README.md).
