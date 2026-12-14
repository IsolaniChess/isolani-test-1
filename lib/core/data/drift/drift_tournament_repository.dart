import 'package:drift/drift.dart';

import '../../models/models.dart';
import '../database/app_database.dart';
import '../repositories/tournament_repository.dart';
import 'drift_repository.dart';
import 'mappers.dart';

/// [TournamentRepository] backed by the local drift database.
class DriftTournamentRepository extends DriftRepository
    implements TournamentRepository {
  DriftTournamentRepository(super.db, {super.clock});

  SimpleSelectStatement<$TournamentsTable, TournamentRow> _live() =>
      db.select(db.tournaments)..where((t) => t.deletedAt.isNull());

  SimpleSelectStatement<$TournamentsTable, TournamentRow> _byId(String id) =>
      _live()..where((t) => t.id.equals(id));

  @override
  Stream<List<Tournament>> watchAll() {
    final query = _live()
      ..orderBy([
        (t) => OrderingTerm(
          expression: t.startDate,
          mode: OrderingMode.desc,
          nulls: NullsOrder.first,
        ),
        (t) => OrderingTerm(expression: t.name.collate(Collate.noCase)),
      ]);
    return query.map((row) => row.toModel()).watch();
  }

  @override
  Stream<Tournament?> watch(String id) =>
      _byId(id).map((row) => row.toModel()).watchSingleOrNull();

  @override
  Future<Tournament?> get(String id) =>
      _byId(id).map((row) => row.toModel()).getSingleOrNull();

  @override
  Future<List<Tournament>> getForPlayer(String playerId) {
    final tournaments = db.tournaments;
    final registrations = db.registrations;
    // A player has at most one live registration per tournament, so the join
    // gives each tournament once.
    final query =
        db.select(tournaments).join([
            innerJoin(
              registrations,
              registrations.tournamentId.equalsExp(tournaments.id),
            ),
          ])
          ..where(
            tournaments.deletedAt.isNull() &
                registrations.deletedAt.isNull() &
                registrations.playerId.equals(playerId),
          )
          ..orderBy([
            OrderingTerm(expression: tournaments.name.collate(Collate.noCase)),
          ]);
    return query.map((row) => row.readTable(tournaments).toModel()).get();
  }

  @override
  Future<Tournament> save(Tournament tournament) async {
    final stored = tournament.copyWith(updatedAt: now());
    await db.into(db.tournaments).insertOnConflictUpdate(stored.toCompanion());
    return stored;
  }

  @override
  Future<void> delete(String id) =>
      softDelete(db.tournaments, (t) => t.id.equals(id));
}
