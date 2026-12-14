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
  late DriftTournamentRepository tournaments;

  setUp(() {
    db = openTestDatabase();
    clock = FakeClock();
    tournaments = DriftTournamentRepository(db, clock: clock.call);
  });
  tearDown(() => db.close());

  test('saves and reads back a tournament with every field set', () async {
    final tournament = Tournament(
      id: newId(),
      createdAt: created,
      updatedAt: created,
      name: 'Fjordby Open',
      location: 'Fjordby',
      startDate: DateTime.utc(2027, 3, 5),
      endDate: DateTime.utc(2027, 3, 7),
      format: TournamentFormat.roundRobin,
      numberOfRounds: 9,
      timeControl: '90+30',
      scoring: const Scoring(win: 3, draw: 1, loss: 0, bye: 1),
      tiebreaks: const [Tiebreak.sonnebornBerger, Tiebreak.directEncounter],
      status: TournamentStatus.inProgress,
    );

    final stored = await tournaments.save(tournament);

    expect(stored, tournament.copyWith(updatedAt: clock()));
    expect(await tournaments.get(tournament.id), stored);
  });

  test('saves and reads back a tournament with defaults', () async {
    final stored = await tournaments.save(testTournament());

    expect(await tournaments.get(stored.id), stored);
  });

  test('watchAll lists undated first, then newest start date', () async {
    await tournaments.save(
      testTournament(name: 'Old', startDate: DateTime.utc(2025, 1, 1)),
    );
    await tournaments.save(
      testTournament(name: 'New', startDate: DateTime.utc(2027, 1, 1)),
    );
    await tournaments.save(testTournament(name: 'b draft'));
    await tournaments.save(testTournament(name: 'A draft'));

    final names = (await tournaments.watchAll().first).map((t) => t.name);

    expect(names, ['A draft', 'b draft', 'New', 'Old']);
  });

  test('watch emits updates', () async {
    final tournament = await tournaments.save(testTournament());
    final started = tournament.copyWith(status: TournamentStatus.inProgress);

    final expectation = expectLater(
      tournaments.watch(tournament.id).map((t) => t?.status),
      emitsInOrder([TournamentStatus.draft, TournamentStatus.inProgress]),
    );
    await pumpEventQueue();
    await tournaments.save(started);

    await expectation;
  });

  test('delete is a soft delete', () async {
    final tournament = await tournaments.save(testTournament());

    await tournaments.delete(tournament.id);

    expect(await tournaments.get(tournament.id), isNull);
    expect(await tournaments.watchAll().first, isEmpty);
    expect(await db.select(db.tournaments).get(), hasLength(1));
  });

  group('getForPlayer', () {
    late DriftRegistrationRepository registrations;
    late Player player;

    setUp(() async {
      registrations = DriftRegistrationRepository(db);
      player = await DriftPlayerRepository(db).save(testPlayer());
    });

    test(
      'lists the tournaments the player is registered in, by name',
      () async {
        final b = await tournaments.save(testTournament(name: 'b Cup'));
        final a = await tournaments.save(testTournament(name: 'A Open'));
        await tournaments.save(testTournament(name: 'Not entered'));
        await registrations.save(testRegistration(b, player));
        await registrations.save(
          testRegistration(
            a,
            player,
          ).copyWith(status: RegistrationStatus.withdrawn),
        );

        expect(await tournaments.getForPlayer(player.id), [a, b]);
      },
    );

    test('leaves out deleted registrations and tournaments', () async {
      final deletedTournament = await tournaments.save(testTournament());
      await registrations.save(testRegistration(deletedTournament, player));
      await tournaments.delete(deletedTournament.id);
      final other = await tournaments.save(testTournament());
      final registration = await registrations.save(
        testRegistration(other, player),
      );
      await registrations.delete(registration.id);

      expect(await tournaments.getForPlayer(player.id), isEmpty);
    });

    test('leaves out other players', () async {
      final tournament = await tournaments.save(testTournament());
      final other = await DriftPlayerRepository(db).save(testPlayer());
      await registrations.save(testRegistration(tournament, other));

      expect(await tournaments.getForPlayer(player.id), isEmpty);
    });
  });
}
