import '../../models/models.dart';

/// Reads and writes tournaments.
///
/// Soft-deleted tournaments are left out of every result. Streams emit the
/// current value on listen and again whenever the data changes.
abstract interface class TournamentRepository {
  /// All tournaments, newest start date first. Tournaments without a start
  /// date come first, then ties are sorted by name.
  Stream<List<Tournament>> watchAll();

  /// The tournament with [id], or null if there is none or it is deleted.
  Stream<Tournament?> watch(String id);

  /// The tournament with [id], or null if there is none or it is deleted.
  Future<Tournament?> get(String id);

  /// Inserts or updates [tournament] and returns it as stored, with
  /// `updatedAt` set to now.
  Future<Tournament> save(Tournament tournament);

  /// Soft-deletes the tournament with [id]. Does nothing if there is none.
  Future<void> delete(String id);
}
