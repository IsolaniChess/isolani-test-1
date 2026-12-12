import 'package:drift/drift.dart';

import '../../models/models.dart';
import '../database/app_database.dart';
import '../repositories/player_repository.dart';
import 'drift_repository.dart';
import 'mappers.dart';

/// [PlayerRepository] backed by the local drift database.
class DriftPlayerRepository extends DriftRepository
    implements PlayerRepository {
  DriftPlayerRepository(super.db, {super.clock});

  SimpleSelectStatement<$PlayersTable, PlayerRow> _live() =>
      db.select(db.players)..where((p) => p.deletedAt.isNull());

  SimpleSelectStatement<$PlayersTable, PlayerRow> _byId(String id) =>
      _live()..where((p) => p.id.equals(id));

  @override
  Stream<List<Player>> watchAll() {
    final query = _live()
      ..orderBy([
        (p) => OrderingTerm(expression: p.lastName.collate(Collate.noCase)),
        (p) => OrderingTerm(expression: p.firstName.collate(Collate.noCase)),
      ]);
    return query.map((row) => row.toModel()).watch();
  }

  @override
  Stream<Player?> watch(String id) =>
      _byId(id).map((row) => row.toModel()).watchSingleOrNull();

  @override
  Future<Player?> get(String id) =>
      _byId(id).map((row) => row.toModel()).getSingleOrNull();

  @override
  Future<Player> save(Player player) async {
    final stored = player.copyWith(updatedAt: now());
    await db.into(db.players).insertOnConflictUpdate(stored.toCompanion());
    return stored;
  }

  @override
  Future<void> delete(String id) =>
      softDelete(db.players, (p) => p.id.equals(id));
}
