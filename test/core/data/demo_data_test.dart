import 'package:flutter_test/flutter_test.dart';
import 'package:isolani/core/data/database/app_database.dart';
import 'package:isolani/core/data/demo/demo_data.dart';
import 'package:isolani/core/data/demo/demo_data_service.dart';
import 'package:isolani/core/data/drift/drift_player_repository.dart';
import 'package:isolani/core/data/drift/drift_registration_repository.dart';
import 'package:isolani/core/data/drift/drift_round_repository.dart';
import 'package:isolani/core/data/drift/drift_tournament_repository.dart';
import 'package:isolani/core/models/models.dart';

import 'test_database.dart';

void main() {
  final now = DateTime.utc(2026, 12, 12, 10, 30);
  final today = DateTime.utc(2026, 12, 12);

  group('buildDemoData', () {
    final data = buildDemoData(now: now);
    Tournament named(String name) =>
        data.tournaments.singleWhere((t) => t.name == name);
    List<Round> roundsOf(Tournament t) =>
        data.rounds.where((r) => r.tournamentId == t.id).toList();
    List<Game> gamesOf(Round r) =>
        data.games.where((g) => g.roundId == r.id).toList();
    List<Registration> registrationsOf(Tournament t) =>
        data.registrations.where((r) => r.tournamentId == t.id).toList();

    test('has 30 players with unique names and ids', () {
      expect(data.players, hasLength(30));
      expect(data.players.map((p) => p.id).toSet(), hasLength(30));
      expect(data.players.map((p) => p.displayName).toSet(), hasLength(30));
    });

    test('has an upcoming, an in-progress and a finished tournament', () {
      expect(data.tournaments.map((t) => t.status), [
        TournamentStatus.registration,
        TournamentStatus.inProgress,
        TournamentStatus.finished,
      ]);

      final upcoming = named('Fjordby Winter Open');
      expect(upcoming.startDate!.isAfter(today), isTrue);
      expect(roundsOf(upcoming), isEmpty);
      expect(registrationsOf(upcoming), hasLength(15));

      final running = named('Nordvik Rapid Open');
      expect(running.startDate, today);

      final finished = named('Bergli Club Championship');
      expect(finished.endDate!.isBefore(today), isTrue);
      expect(finished.format, TournamentFormat.roundRobin);
    });

    test('the in-progress tournament is partway through round 3', () {
      final rounds = roundsOf(named('Nordvik Rapid Open'));
      expect(rounds.map((r) => (r.number, r.status)), [
        (1, RoundStatus.completed),
        (2, RoundStatus.completed),
        (3, RoundStatus.inProgress),
      ]);
      expect(gamesOf(rounds[0]).every((g) => g.isFinished), isTrue);
      expect(gamesOf(rounds[1]).every((g) => g.isFinished), isTrue);
      final round3 = gamesOf(rounds[2]);
      expect(round3.where((g) => g.isFinished), isNotEmpty);
      expect(round3.where((g) => !g.isFinished), isNotEmpty);
    });

    test('the finished round robin has every pair meet exactly once', () {
      final tournament = named('Bergli Club Championship');
      final field = registrationsOf(tournament).map((r) => r.playerId).toSet();
      final rounds = roundsOf(tournament);
      expect(field, hasLength(8));
      expect(rounds, hasLength(tournament.numberOfRounds));
      expect(rounds.every((r) => r.status == RoundStatus.completed), isTrue);

      final meetings = <Set<String>>{};
      for (final round in rounds) {
        for (final game in gamesOf(round)) {
          expect(game.result, isNotNull);
          expect(
            meetings.add({game.whitePlayerId, game.blackPlayerId!}),
            isTrue,
          );
        }
      }
      expect(meetings, hasLength(8 * 7 ~/ 2));
    });

    test('every round pairs each registered player exactly once', () {
      for (final tournament in data.tournaments) {
        final field = registrationsOf(tournament)
            .map((r) => r.playerId)
            .toSet();
        for (final round in roundsOf(tournament)) {
          final games = gamesOf(round);
          final paired = [
            for (final game in games) ...[
              game.whitePlayerId,
              ?game.blackPlayerId,
            ],
          ];
          expect(paired.toSet(), field, reason: 'round ${round.number}');
          expect(paired, hasLength(field.length));
          // Boards 1..n, byes last.
          expect(games.map((g) => g.boardNumber), [
            for (var i = 1; i <= games.length; i++) i,
          ]);
          expect(
            games.skipWhile((g) => !g.isBye).every((g) => g.isBye),
            isTrue,
          );
        }
      }
    });

    test('starting ranks follow rating, except before registration closes', () {
      final byId = {for (final p in data.players) p.id: p};
      for (final tournament in data.tournaments) {
        final registrations = registrationsOf(tournament);
        if (tournament.status == TournamentStatus.registration) {
          expect(
            registrations.map((r) => r.startingRank),
            everyElement(isNull),
          );
          continue;
        }
        final ratings = [
          for (final r
              in registrations
                ..sort((a, b) => a.startingRank!.compareTo(b.startingRank!)))
            byId[r.playerId]!.rating ?? 0,
        ];
        expect(ratings, [...ratings]..sort((a, b) => b.compareTo(a)));
      }
    });

    test('is repeatable for the same seed', () {
      List<GameResult?> results(DemoData d) => [
        for (final game in d.games) game.result,
      ];
      expect(results(buildDemoData(now: now)), results(data));
    });
  });

  group('DriftDemoDataService', () {
    late AppDatabase db;
    late DriftDemoDataService service;

    setUp(() {
      db = openTestDatabase();
      service = DriftDemoDataService(db, clock: () => now);
    });
    tearDown(() => db.close());

    test('replaces existing data with demo data', () async {
      final mine = await DriftPlayerRepository(db)
          .save(testPlayer(lastName: 'Mine'));

      await service.resetToDemoData();

      final players = await DriftPlayerRepository(db).watchAll().first;
      expect(players, hasLength(30));
      expect(players.map((p) => p.id), isNot(contains(mine.id)));
    });

    test('demo data reads back through the repositories', () async {
      await service.resetToDemoData();
      final expected = buildDemoData(now: now);

      final tournaments = await DriftTournamentRepository(db).watchAll().first;
      expect(tournaments.map((t) => t.name), [
        'Fjordby Winter Open',
        'Nordvik Rapid Open',
        'Bergli Club Championship',
      ]);

      var registrationCount = 0;
      var gameCount = 0;
      final rounds = DriftRoundRepository(db);
      for (final tournament in tournaments) {
        registrationCount += (await DriftRegistrationRepository(
          db,
        ).watchForTournament(tournament.id).first).length;
        for (final round in await rounds.watchRounds(tournament.id).first) {
          gameCount += (await rounds.watchGames(round.id).first).length;
        }
      }
      expect(registrationCount, expected.registrations.length);
      expect(gameCount, expected.games.length);
    });

    test('can be run again', () async {
      await service.resetToDemoData();
      await service.resetToDemoData();

      expect(await db.select(db.players).get(), hasLength(30));
      expect(await db.select(db.tournaments).get(), hasLength(3));
    });
  });
}
