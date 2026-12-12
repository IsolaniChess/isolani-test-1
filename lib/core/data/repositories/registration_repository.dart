import '../../models/models.dart';

/// Reads and writes registrations: which players take part in a tournament.
///
/// Soft-deleted registrations are left out of every result. Streams emit the
/// current value on listen and again whenever the data changes.
abstract interface class RegistrationRepository {
  /// The registrations of a tournament, in starting-list order. Those without
  /// a starting rank come last, in the order they were registered.
  Stream<List<Registration>> watchForTournament(String tournamentId);

  /// Inserts or updates [registration] and returns it as stored, with
  /// `updatedAt` set to now.
  ///
  /// Throws if the player already has another live registration in the same
  /// tournament.
  Future<Registration> save(Registration registration);

  /// Inserts or updates several registrations in one transaction, such as a
  /// reordered starting list. Either all are saved or none.
  Future<List<Registration>> saveAll(List<Registration> registrations);

  /// Soft-deletes the registration with [id]. Does nothing if there is none.
  ///
  /// To take a player out of a running tournament but keep their games,
  /// withdraw them instead (`RegistrationStatus.withdrawn`).
  Future<void> delete(String id);
}
