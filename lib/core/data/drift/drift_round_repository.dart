import 'package:drift/drift.dart';

import '../../models/models.dart';
import '../database/app_database.dart';
import '../repositories/round_repository.dart';
import 'drift_repository.dart';
import 'mappers.dart';

/// [RoundRepository] backed by the local drift database.
class DriftRoundRepository extends DriftRepository implements RoundRepository {
  DriftRoundRepository(super.db, {super.clock});

  SimpleSelectStatement<$RoundsTable, RoundRow> _roundById(String id) =>
      db.select(db.rounds)
        ..where((r) => r.id.equals(id) & r.deletedAt.isNull());

  @override
  Stream<List<Round>> watchRounds(String tournamentId) {
    final query = db.select(db.rounds)
      ..where((r) => r.tournamentId.equals(tournamentId) & r.deletedAt.isNull())
      ..orderBy([(r) => OrderingTerm(expression: r.number)]);
    return query.map((row) => row.toModel()).watch();
  }

  @override
  Stream<Round?> watchRound(String id) =>
      _roundById(id).map((row) => row.toModel()).watchSingleOrNull();

  @override
  Future<Round?> getRound(String id) =>
      _roundById(id).map((row) => row.toModel()).getSingleOrNull();

  @override
  Future<Round> saveRound(Round round) async {
    final stored = round.copyWith(updatedAt: now());
    await db.into(db.rounds).insertOnConflictUpdate(stored.toCompanion());
    return stored;
  }

  @override
  Future<void> deleteRound(String id) => db.transaction(() async {
    final at = now();
    await softDelete(db.games, (g) => g.roundId.equals(id), at: at);
    await softDelete(db.rounds, (r) => r.id.equals(id), at: at);
  });

  @override
  Stream<List<Game>> watchGames(String roundId) {
    final query = db.select(db.games)
      ..where((g) => g.roundId.equals(roundId) & g.deletedAt.isNull())
      ..orderBy([
        // Byes (no black player) after the games, then by board.
        (g) => OrderingTerm(expression: g.blackPlayerId.isNull()),
        (g) => OrderingTerm(expression: g.boardNumber),
      ]);
    return query.map((row) => row.toModel()).watch();
  }

  @override
  Future<Game> saveGame(Game game) async {
    final stored = game.copyWith(updatedAt: now());
    await db.into(db.games).insertOnConflictUpdate(stored.toCompanion());
    return stored;
  }

  @override
  Future<(Round, List<Game>)> savePairings(Round round, List<Game> games) {
    for (final game in games) {
      if (game.roundId != round.id) {
        throw ArgumentError.value(
          game.roundId,
          'games',
          'Game ${game.id} belongs to another round than ${round.id}',
        );
      }
    }
    return db.transaction(() async {
      final at = now();
      final keep = {for (final game in games) game.id};
      await softDelete(
        db.games,
        (g) => g.roundId.equals(round.id) & g.id.isNotIn(keep),
        at: at,
      );
      final storedRound = round.copyWith(updatedAt: at);
      final storedGames = [
        for (final game in games) game.copyWith(updatedAt: at),
      ];
      await db
          .into(db.rounds)
          .insertOnConflictUpdate(storedRound.toCompanion());
      await db.batch((batch) {
        batch.insertAllOnConflictUpdate(db.games, [
          for (final game in storedGames) game.toCompanion(),
        ]);
      });
      return (storedRound, storedGames);
    });
  }

  @override
  Future<void> deleteGame(String id) =>
      softDelete(db.games, (g) => g.id.equals(id));
}
