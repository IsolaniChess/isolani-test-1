import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isolani/core/data/database/app_database.dart';
import 'package:isolani/core/data/drift/mappers.dart';
import 'package:isolani/core/models/models.dart';

import 'test_database.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = openTestDatabase());
  tearDown(() => db.close());

  test('creates schema version 1 with every table', () async {
    final version = await db
        .customSelect('PRAGMA user_version')
        .map((row) => row.read<int>('user_version'))
        .getSingle();
    expect(version, 1);
    expect(db.schemaVersion, 1);

    final tables = await db
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type = 'table' "
          "AND name NOT LIKE 'sqlite_%' ORDER BY name",
        )
        .map((row) => row.read<String>('name'))
        .get();
    expect(tables, [
      'games',
      'players',
      'registrations',
      'rounds',
      'tournaments',
    ]);
  });

  test('enforces foreign keys', () async {
    final tournament = testTournament();
    await db.into(db.tournaments).insert(tournament.toCompanion());

    // The player does not exist.
    final orphan = testRegistration(tournament, testPlayer());
    await expectLater(
      db.into(db.registrations).insert(orphan.toCompanion()),
      throwsA(isA<SqliteException>()),
    );
  });

  test('stores timestamps as UTC with sub-second precision', () async {
    final at = DateTime.utc(2026, 12, 31, 23, 59, 59, 999, 123);
    final player = testPlayer().copyWith(createdAt: at, updatedAt: at);
    await db.into(db.players).insert(player.toCompanion());

    final row = await db.select(db.players).getSingle();
    expect(row.createdAt, at);
    expect(row.createdAt.isUtc, isTrue);

    final raw = await db
        .customSelect('SELECT created_at FROM players')
        .map((row) => row.read<String>('created_at'))
        .getSingle();
    expect(raw, '2026-12-31T23:59:59.999123Z');
  });

  test('stores enums and dates as readable text', () async {
    final tournament = testTournament(startDate: DateTime.utc(2027, 1, 9))
        .copyWith(
          tiebreaks: const [Tiebreak.buchholzCut1, Tiebreak.sonnebornBerger],
          status: TournamentStatus.registration,
        );
    await db.into(db.tournaments).insert(tournament.toCompanion());

    final row = await db
        .customSelect(
          'SELECT start_date, tiebreaks, status, format FROM tournaments',
        )
        .getSingle();
    expect(row.data, {
      'start_date': '2027-01-09',
      'tiebreaks': '["buchholzCut1","sonnebornBerger"]',
      'status': 'registration',
      'format': 'swiss',
    });
  });

  test('deleteAllData removes every row', () async {
    final player = testPlayer();
    final tournament = testTournament();
    final round = testRound(tournament, 1);
    await db.into(db.players).insert(player.toCompanion());
    await db.into(db.tournaments).insert(tournament.toCompanion());
    await db
        .into(db.registrations)
        .insert(testRegistration(tournament, player).toCompanion());
    await db.into(db.rounds).insert(round.toCompanion());
    await db.into(db.games).insert(testGame(round, 1, player).toCompanion());

    await db.deleteAllData();

    for (final TableInfo<Table, Object?> table in db.allTables) {
      expect(
        await db.select(table).get(),
        isEmpty,
        reason: table.actualTableName,
      );
    }
  });
}
