import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:isolani/core/data/database/app_database.dart';
import 'package:isolani/core/models/models.dart';

/// Opens a fresh, empty in-memory database.
AppDatabase openTestDatabase() {
  // Tests open many databases side by side on purpose.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  return AppDatabase(NativeDatabase.memory());
}

/// A clock that stands still until moved, for predictable timestamps.
class FakeClock {
  FakeClock([DateTime? start])
    : _now = start ?? DateTime.utc(2026, 5, 1, 12, 0, 0, 123);

  DateTime _now;

  DateTime call() => _now;

  /// Moves the clock forward by [duration] (default one minute).
  void advance([Duration duration = const Duration(minutes: 1)]) {
    _now = _now.add(duration);
  }
}

/// Builders for valid entities with sensible defaults.
final created = DateTime.utc(2026, 4, 1, 8, 30);

Player testPlayer({
  String? id,
  String firstName = 'Ola',
  String lastName = 'Nordmann',
  int? rating,
}) => Player(
  id: id ?? newId(),
  createdAt: created,
  updatedAt: created,
  firstName: firstName,
  lastName: lastName,
  rating: rating,
);

Tournament testTournament({
  String? id,
  String name = 'Test Open',
  DateTime? startDate,
}) => Tournament(
  id: id ?? newId(),
  createdAt: created,
  updatedAt: created,
  name: name,
  numberOfRounds: 5,
  startDate: startDate,
);

Registration testRegistration(
  Tournament tournament,
  Player player, {
  int? startingRank,
}) => Registration(
  id: newId(),
  createdAt: created,
  updatedAt: created,
  tournamentId: tournament.id,
  playerId: player.id,
  startingRank: startingRank,
);

Round testRound(Tournament tournament, int number) => Round(
  id: newId(),
  createdAt: created,
  updatedAt: created,
  tournamentId: tournament.id,
  number: number,
);

Game testGame(
  Round round,
  int board,
  Player white, [
  Player? black,
  GameResult? result,
]) => Game(
  id: newId(),
  createdAt: created,
  updatedAt: created,
  roundId: round.id,
  boardNumber: board,
  whitePlayerId: white.id,
  blackPlayerId: black?.id,
  byeType: black == null ? ByeType.pairingAllocated : null,
  result: result,
);
