import 'package:uuid/uuid.dart';

/// Sync metadata shared by every stored entity.
///
/// The app is offline-first and syncs with a backend later (M4), so every
/// entity carries what sync needs from day one:
///
/// - [id] is a UUID generated on the client (see [newId]), never an
///   auto-increment integer, so records made offline on different machines
///   never clash.
/// - [createdAt] and [updatedAt] are UTC timestamps. Set [updatedAt] on every
///   change so sync can tell which copy is newer.
/// - [deletedAt] marks a soft delete. Records are never removed, so a deletion
///   can sync like any other change. Hide records where [isDeleted] is true.
mixin SyncEntity {
  /// Client-generated UUID.
  String get id;

  /// When the record was created, in UTC.
  DateTime get createdAt;

  /// When the record was last changed, in UTC.
  DateTime get updatedAt;

  /// When the record was soft-deleted, in UTC, or null if it is live.
  DateTime? get deletedAt;

  /// Whether the record has been soft-deleted.
  bool get isDeleted => deletedAt != null;
}

const _uuid = Uuid();

/// Returns a new client-generated id for an entity.
///
/// Uses UUID version 7, which starts with a timestamp, so ids sort roughly by
/// creation time and index well in SQLite.
String newId() => _uuid.v7();

/// Whether the sync timestamps of an entity are all in UTC.
///
/// Used by the model constructors to assert the UTC convention.
bool hasUtcTimestamps(
  DateTime createdAt,
  DateTime updatedAt,
  DateTime? deletedAt,
) => createdAt.isUtc && updatedAt.isUtc && (deletedAt?.isUtc ?? true);
