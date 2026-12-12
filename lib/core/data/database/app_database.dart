import 'package:drift/drift.dart';

import '../../models/models.dart';
import 'converters.dart';
import 'tables.dart';

export 'tables.dart';

part 'app_database.g.dart';

/// The app's local SQLite database: the source of truth while offline.
///
/// Open it with `openAppDatabase` (a file in the OS app-data directory) or,
/// in tests, with an in-memory executor such as `NativeDatabase.memory()`.
/// Screens never use this class directly; they go through the repository
/// interfaces in `lib/core/data/repositories/`.
@DriftDatabase(tables: [Players, Tournaments, Registrations, Rounds, Games])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// The schema version. To change the schema:
  ///
  /// 1. Change the tables and bump this number.
  /// 2. Run `dart run drift_dev make-migrations`. It saves the new schema in
  ///    `drift_schemas/`, generates step-by-step migration helpers and a
  ///    migration test.
  /// 3. Write the migration step in [migration] and make the test pass.
  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      // Schema 1 is the first version, so there is nothing to upgrade from
      // yet. Add `stepByStep(...)` here when schemaVersion goes past 1.
      throw UnsupportedError('No migration from schema $from to $to');
    },
    beforeOpen: (details) async {
      // SQLite leaves foreign key checks off unless asked, per connection.
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  /// Hard-deletes every row in every table, children first.
  ///
  /// Bypasses soft deletes on purpose. Only for development and tests, such as
  /// resetting to demo data; never call it from normal app flows.
  Future<void> deleteAllData() => transaction(() async {
    for (final TableInfo<Table, Object?> table in [
      games,
      rounds,
      registrations,
      tournaments,
      players,
    ]) {
      await delete(table).go();
    }
  });
}
