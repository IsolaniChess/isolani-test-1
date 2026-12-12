import 'package:drift/drift.dart';

import '../clock.dart';
import '../database/app_database.dart';

/// Shared base of the drift repositories: the database, the clock and the
/// soft-delete write path.
///
/// Every write goes through [AppDatabase] here, which is where the sync
/// outbox (#25) will record changes in the same transaction.
abstract class DriftRepository {
  DriftRepository(this.db, {this._clock = systemClock});

  final AppDatabase db;
  final Clock _clock;

  /// The current time in UTC.
  DateTime now() => _clock();

  /// Marks the live rows of [table] that match [where] as deleted, setting
  /// `deletedAt` and `updatedAt` to [at] (default: now).
  Future<void> softDelete<T extends SyncColumns, R>(
    TableInfo<T, R> table,
    Expression<bool> Function(T row) where, {
    DateTime? at,
  }) {
    final timestamp = at ?? now();
    final statement = db.update(table)
      ..where((row) => where(row) & row.deletedAt.isNull());
    return statement.write(
      RawValuesInsertable<R>({
        'deleted_at': Variable<DateTime>(timestamp),
        'updated_at': Variable<DateTime>(timestamp),
      }),
    );
  }
}
