import 'package:drift/drift.dart';

import '../../models/models.dart';
import '../repositories/registration_repository.dart';
import 'drift_repository.dart';
import 'mappers.dart';

/// [RegistrationRepository] backed by the local drift database.
class DriftRegistrationRepository extends DriftRepository
    implements RegistrationRepository {
  DriftRegistrationRepository(super.db, {super.clock});

  @override
  Stream<List<Registration>> watchForTournament(String tournamentId) {
    final query = db.select(db.registrations)
      ..where((r) => r.tournamentId.equals(tournamentId) & r.deletedAt.isNull())
      ..orderBy([
        (r) => OrderingTerm(expression: r.startingRank, nulls: NullsOrder.last),
        (r) => OrderingTerm(expression: r.createdAt),
        (r) => OrderingTerm(expression: r.id),
      ]);
    return query.map((row) => row.toModel()).watch();
  }

  @override
  Future<Registration> save(Registration registration) async {
    final stored = registration.copyWith(updatedAt: now());
    await db
        .into(db.registrations)
        .insertOnConflictUpdate(stored.toCompanion());
    return stored;
  }

  @override
  Future<List<Registration>> saveAll(List<Registration> registrations) =>
      db.transaction(() async {
        return [
          for (final registration in registrations) await save(registration),
        ];
      });

  @override
  Future<void> delete(String id) =>
      softDelete(db.registrations, (r) => r.id.equals(id));
}
