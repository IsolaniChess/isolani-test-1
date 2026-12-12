import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isolani/core/data/database/app_database.dart';
import 'package:isolani/core/data/drift/drift_player_repository.dart';
import 'package:isolani/core/data/drift/drift_registration_repository.dart';
import 'package:isolani/core/data/drift/drift_tournament_repository.dart';
import 'package:isolani/core/models/models.dart';

import 'test_database.dart';

void main() {
  late AppDatabase db;
  late FakeClock clock;
  late DriftRegistrationRepository registrations;
  late Tournament tournament;
  late List<Player> players;

  setUp(() async {
    db = openTestDatabase();
    clock = FakeClock();
    registrations = DriftRegistrationRepository(db, clock: clock.call);
    tournament = await DriftTournamentRepository(db).save(testTournament());
    final playerRepository = DriftPlayerRepository(db);
    players = [
      for (final name in ['A', 'B', 'C', 'D'])
        await playerRepository.save(testPlayer(lastName: name)),
    ];
  });
  tearDown(() => db.close());

  Future<List<String>> registeredLastNames() async {
    final list = await registrations.watchForTournament(tournament.id).first;
    final byId = {for (final p in players) p.id: p.lastName};
    return [for (final r in list) byId[r.playerId]!];
  }

  test('saves and reads back a registration', () async {
    final registration = testRegistration(
      tournament,
      players[0],
      startingRank: 1,
    ).copyWith(status: RegistrationStatus.withdrawn);

    final stored = await registrations.save(registration);

    expect(stored.updatedAt, clock());
    expect(await registrations.watchForTournament(tournament.id).first, [
      stored,
    ]);
  });

  test('lists by starting rank, unranked last in registration order', () async {
    await registrations.save(
      testRegistration(
        tournament,
        players[0],
      ).copyWith(createdAt: DateTime.utc(2026, 4, 2)),
    );
    await registrations.save(
      testRegistration(tournament, players[1], startingRank: 2),
    );
    await registrations.save(
      testRegistration(
        tournament,
        players[2],
      ).copyWith(createdAt: DateTime.utc(2026, 4, 1)),
    );
    await registrations.save(
      testRegistration(tournament, players[3], startingRank: 1),
    );

    expect(await registeredLastNames(), ['D', 'B', 'C', 'A']);
  });

  test('only lists the given tournament', () async {
    final other = await DriftTournamentRepository(db).save(testTournament());
    await registrations.save(testRegistration(other, players[0]));

    expect(await registeredLastNames(), isEmpty);
  });

  test('a player can be registered only once per tournament', () async {
    await registrations.save(testRegistration(tournament, players[0]));

    await expectLater(
      registrations.save(testRegistration(tournament, players[0])),
      throwsA(isA<SqliteException>()),
    );
  });

  test('a player can be registered again after a delete', () async {
    final first = await registrations.save(
      testRegistration(tournament, players[0]),
    );
    await registrations.delete(first.id);

    await registrations.save(testRegistration(tournament, players[0]));

    expect(await registeredLastNames(), ['A']);
  });

  test('saveAll saves everything or nothing', () async {
    final a = await registrations.save(
      testRegistration(tournament, players[0]),
    );
    final b = testRegistration(tournament, players[1]);

    await expectLater(
      registrations.saveAll([
        a.copyWith(startingRank: 2),
        b,
        // Duplicate of b's player: fails the whole batch.
        testRegistration(tournament, players[1]),
      ]),
      throwsA(isA<SqliteException>()),
    );
    expect(await registeredLastNames(), ['A']);
    expect(
      (await registrations.watchForTournament(tournament.id).first)
          .single
          .startingRank,
      isNull,
    );

    final saved = await registrations.saveAll([
      a.copyWith(startingRank: 2),
      b.copyWith(startingRank: 1),
    ]);
    expect(saved.map((r) => r.updatedAt), everyElement(clock()));
    expect(await registeredLastNames(), ['B', 'A']);
  });

  test('delete is a soft delete', () async {
    final registration = await registrations.save(
      testRegistration(tournament, players[0]),
    );

    await registrations.delete(registration.id);

    expect(await registeredLastNames(), isEmpty);
    expect(await db.select(db.registrations).get(), hasLength(1));
  });
}
