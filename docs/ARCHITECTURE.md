# Architecture

Status: accepted.

## Stack

Isolani uses Flutter on desktop and mobile.
Riverpod supplies state and dependencies. The [router](NAVIGATION.md)
uses go_router.

## Modules and data flow

Screens read repository providers through [data.dart](../lib/core/data/data.dart).
[Repository interfaces](../lib/core/data/repositories/) expose immutable
Freezed models and streams. [Drift implementations](../lib/core/data/drift/)
map between those models and SQLite rows, hide soft-deleted records and
stamp updates.

Keep tournament rules independent of widgets and storage. Run pairing and
tiebreak calculations locally behind replaceable interfaces.

## Platform boundaries

Use [platform checks](../lib/core/platform.dart) for desktop-only plugins.
[WindowTitleService](../lib/core/ui/window_title.dart) keeps native window
calls out of mobile builds at runtime. The [database connection](../lib/core/data/database/connection.dart)
uses native Drift storage on desktop and mobile.

## Future sync

[SyncEntity](../lib/core/models/sync_entity.dart) carries the metadata for
later synchronization. A backend and conflict resolution remain open work.
