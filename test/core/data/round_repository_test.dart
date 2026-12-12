import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isolani/core/data/database/app_database.dart';
import 'package:isolani/core/data/drift/drift_player_repository.dart';
import 'package:isolani/core/data/drift/drift_round_repository.dart';
import 'package:isolani/core/data/drift/drift_tournament_repository.dart';
import 'package:isolani/core/models/models.dart';

import 'test_database.dart';

void main() {
  late AppDatabase db;
  late FakeClock clock;
  late DriftRoundRepository rounds;
  late Tournament tournament;
  late List<Player> p;

  setUp(() async {
    db = openTestDatabase();
    clock = FakeClock();
    rounds = DriftRoundRepository(db, clock: clock.call);
    tournament = await DriftTournamentRepository(db).save(testTournament());
    final players = DriftPlayerRepository(db);
    p = [for (var i = 0; i < 5; i++) await players.save(testPlayer())];
  });
  tearDown(() => db.close());

  group('rounds', () {
    test('saves and reads back a round', () async {
      final round = testRound(
        tournament,
        1,
      ).copyWith(status: RoundStatus.inProgress);

      final stored = await rounds.saveRound(round);

      expect(stored, round.copyWith(updatedAt: clock()));
      expect(await rounds.getRound(round.id), stored);
    });

    test('lists the rounds of a tournament by number', () async {
      await rounds.saveRound(testRound(tournament, 2));
      await rounds.saveRound(testRound(tournament, 1));
      final other = await DriftTournamentRepository(db).save(testTournament());
      await rounds.saveRound(testRound(other, 3));

      final numbers = (await rounds.watchRounds(tournament.id).first).map(
        (r) => r.number,
      );

      expect(numbers, [1, 2]);
    });

    test('round numbers are unique per tournament', () async {
      await rounds.saveRound(testRound(tournament, 1));

      await expectLater(
        rounds.saveRound(testRound(tournament, 1)),
        throwsA(isA<SqliteException>()),
      );
    });

    test('deleteRound soft-deletes the round and its games', () async {
      final round = await rounds.saveRound(testRound(tournament, 1));
      await rounds.saveGame(testGame(round, 1, p[0], p[1]));
      clock.advance();

      await rounds.deleteRound(round.id);

      expect(await rounds.getRound(round.id), isNull);
      expect(await rounds.watchGames(round.id).first, isEmpty);
      final gameRow = await db.select(db.games).getSingle();
      expect(gameRow.deletedAt, clock());
    });
  });

  group('games', () {
    late Round round;

    setUp(() async => round = await rounds.saveRound(testRound(tournament, 1)));

    test('saves and reads back games and byes', () async {
      final game = testGame(round, 1, p[0], p[1], GameResult.draw);
      final bye = testGame(round, 2, p[2]);

      await rounds.saveGame(game);
      await rounds.saveGame(bye);

      expect(await rounds.watchGames(round.id).first, [
        game.copyWith(updatedAt: clock()),
        bye.copyWith(updatedAt: clock()),
      ]);
    });

    test('lists games by board with byes last', () async {
      await rounds.saveGame(testGame(round, 1, p[4]));
      await rounds.saveGame(testGame(round, 3, p[0], p[1]));
      await rounds.saveGame(testGame(round, 2, p[2], p[3]));

      final boards = (await rounds.watchGames(round.id).first).map(
        (g) => (g.boardNumber, g.isBye),
      );

      expect(boards, [(2, false), (3, false), (1, true)]);
    });

    test('entering a result updates the stream', () async {
      final game = await rounds.saveGame(testGame(round, 1, p[0], p[1]));

      final expectation = expectLater(
        rounds.watchGames(round.id).map((games) => games.single.result),
        emitsInOrder([null, GameResult.whiteWins]),
      );
      await pumpEventQueue();
      await rounds.saveGame(game.copyWith(result: GameResult.whiteWins));

      await expectation;
    });

    test('deleteGame is a soft delete', () async {
      final game = await rounds.saveGame(testGame(round, 1, p[0], p[1]));

      await rounds.deleteGame(game.id);

      expect(await rounds.watchGames(round.id).first, isEmpty);
      expect(await db.select(db.games).get(), hasLength(1));
    });
  });

  group('savePairings', () {
    test('saves a new round with its games', () async {
      final round = testRound(
        tournament,
        1,
      ).copyWith(status: RoundStatus.paired);
      final games = [
        testGame(round, 1, p[0], p[1]),
        testGame(round, 2, p[2], p[3]),
        testGame(round, 3, p[4]),
      ];

      final (storedRound, storedGames) = await rounds.savePairings(
        round,
        games,
      );

      expect(storedRound, round.copyWith(updatedAt: clock()));
      expect(await rounds.getRound(round.id), storedRound);
      expect(await rounds.watchGames(round.id).first, storedGames);
      expect(storedGames.map((g) => g.updatedAt), everyElement(clock()));
    });

    test('re-pairing replaces the old games', () async {
      final round = testRound(tournament, 1);
      final kept = testGame(round, 1, p[0], p[1]);
      final dropped = testGame(round, 2, p[2], p[3]);
      await rounds.savePairings(round, [kept, dropped]);

      final added = testGame(round, 2, p[2], p[4]);
      await rounds.savePairings(round, [kept, added]);

      final ids = (await rounds.watchGames(round.id).first).map((g) => g.id);
      expect(ids, [kept.id, added.id]);
    });

    test('saves nothing if a game fails', () async {
      final round = testRound(tournament, 1);
      // A player that does not exist breaks the foreign key.
      final broken = testGame(round, 2, testPlayer(), p[1]);

      await expectLater(
        rounds.savePairings(round, [testGame(round, 1, p[2], p[3]), broken]),
        throwsA(isA<SqliteException>()),
      );

      expect(await rounds.getRound(round.id), isNull);
      expect(await db.select(db.games).get(), isEmpty);
    });

    test('rejects games of another round', () async {
      final round = testRound(tournament, 1);
      final otherRound = testRound(tournament, 2);

      expect(
        () => rounds.savePairings(round, [testGame(otherRound, 1, p[0])]),
        throwsArgumentError,
      );
    });
  });
}
