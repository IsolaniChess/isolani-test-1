import '../../models/models.dart';

/// Reads and writes the player database.
///
/// Soft-deleted players are left out of every result. Streams emit the
/// current value on listen and again whenever the data changes.
abstract interface class PlayerRepository {
  /// All players, sorted by last name, then first name.
  Stream<List<Player>> watchAll();

  /// The player with [id], or null if there is none or it is deleted.
  Stream<Player?> watch(String id);

  /// The player with [id], or null if there is none or it is deleted.
  Future<Player?> get(String id);

  /// Inserts or updates [player] and returns it as stored, with `updatedAt`
  /// set to now.
  Future<Player> save(Player player);

  /// Soft-deletes the player with [id]. Does nothing if there is none.
  ///
  /// Registrations and games that refer to the player are kept.
  Future<void> delete(String id);
}
