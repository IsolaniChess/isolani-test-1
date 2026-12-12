import '../../models/models.dart';

/// Reads and writes the rounds of tournaments and their pairings (games and
/// byes).
///
/// Soft-deleted rounds and games are left out of every result. Streams emit
/// the current value on listen and again whenever the data changes.
abstract interface class RoundRepository {
  /// The rounds of a tournament, by round number.
  Stream<List<Round>> watchRounds(String tournamentId);

  /// The round with [id], or null if there is none or it is deleted.
  Stream<Round?> watchRound(String id);

  /// The round with [id], or null if there is none or it is deleted.
  Future<Round?> getRound(String id);

  /// Inserts or updates [round] and returns it as stored, with `updatedAt`
  /// set to now.
  ///
  /// Throws if the tournament already has another live round with the same
  /// number.
  Future<Round> saveRound(Round round);

  /// Soft-deletes the round with [id] and all its games. Does nothing if there
  /// is none.
  Future<void> deleteRound(String id);

  /// The pairings of a round, by board number. Byes come after the last board.
  Stream<List<Game>> watchGames(String roundId);

  /// Inserts or updates [game] and returns it as stored, with `updatedAt` set
  /// to now. Use this to enter a result.
  Future<Game> saveGame(Game game);

  /// Saves [round] and replaces its pairings with [games], in one
  /// transaction, as pairing or re-pairing a round does. Live games of the
  /// round that are not in [games] are soft-deleted. Either everything is
  /// saved or nothing.
  ///
  /// Every game in [games] must belong to [round].
  Future<(Round, List<Game>)> savePairings(Round round, List<Game> games);

  /// Soft-deletes the game with [id]. Does nothing if there is none.
  Future<void> deleteGame(String id);
}
