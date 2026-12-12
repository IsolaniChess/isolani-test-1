import '../clock.dart';
import '../database/app_database.dart';
import '../drift/mappers.dart';
import 'demo_data.dart';

/// Replaces all local data with demo data. For development and demos only.
abstract interface class DemoDataService {
  /// Deletes everything in the local database and inserts a fresh set of demo
  /// data (see [buildDemoData]).
  ///
  /// This is a hard delete: it cannot be undone and does not sync.
  Future<void> resetToDemoData();
}

/// [DemoDataService] for the local drift database.
class DriftDemoDataService implements DemoDataService {
  DriftDemoDataService(this._db, {this._clock = systemClock});

  final AppDatabase _db;
  final Clock _clock;

  @override
  Future<void> resetToDemoData() {
    final data = buildDemoData(now: _clock());
    return _db.transaction(() async {
      await _db.deleteAllData();
      await _db.batch((batch) {
        batch
          ..insertAll(_db.players, [
            for (final player in data.players) player.toCompanion(),
          ])
          ..insertAll(_db.tournaments, [
            for (final tournament in data.tournaments) tournament.toCompanion(),
          ])
          ..insertAll(_db.registrations, [
            for (final registration in data.registrations)
              registration.toCompanion(),
          ])
          ..insertAll(_db.rounds, [
            for (final round in data.rounds) round.toCompanion(),
          ])
          ..insertAll(_db.games, [
            for (final game in data.games) game.toCompanion(),
          ]);
      });
    });
  }
}
