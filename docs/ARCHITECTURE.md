# Architecture

Status: accepted. The [current implementation](SLICE.md) describes what runs today.

## Stack

[ADR-001](adr/001-framework-and-platform.md) covers Flutter on desktop and mobile.
Riverpod supplies state and dependencies. The [router](NAVIGATION.md)
uses go_router.

## Modules and data flow

Screens read repository providers through [data.dart](../lib/core/data/data.dart).
[Repository interfaces](../lib/core/data/repositories/) expose immutable
Freezed models and streams. [Drift implementations](../lib/core/data/drift/)
map between those models and SQLite rows, hide soft-deleted records and
stamp updates. See [ADR-002](adr/002-sqlite-persistence.md).

Keep tournament rules independent of widgets and storage. The boundary for
future pairing and tiebreak logic is defined in [ADR-003](adr/003-domain-logic.md).

## Platform boundaries

Use [platform checks](../lib/core/platform.dart) for desktop-only plugins.
[WindowTitleService](../lib/core/ui/window_title.dart) keeps native window
calls out of mobile builds at runtime. The [database connection](../lib/core/data/database/connection.dart)
uses native Drift storage on desktop and mobile.

## Future sync

[SyncEntity](../lib/core/models/sync_entity.dart) carries the metadata for
later synchronization. A backend and conflict resolution remain open work.
