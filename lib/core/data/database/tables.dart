import 'package:drift/drift.dart';

import '../../models/models.dart';
import 'converters.dart';

// Table definitions for the local database. Each table stores one domain model
// from lib/core/models/; the drift repositories map rows to and from those
// models. Row classes are named `*Row` so they don't clash with the models.
//
// Enums are stored as text by enum name, the same as in the models' JSON.
// Uniqueness rules only cover live rows (`deleted_at IS NULL`), so a
// soft-deleted record never blocks a new one.

/// Sync metadata on every table; see `SyncEntity`.
mixin SyncColumns on Table {
  /// Client-generated UUID.
  TextColumn get id => text()();

  /// UTC.
  DateTimeColumn get createdAt => dateTime()();

  /// UTC.
  DateTimeColumn get updatedAt => dateTime()();

  /// Set when the row is soft-deleted (UTC); null while it is live.
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Stores [Player].
@DataClassName('PlayerRow')
class Players extends Table with SyncColumns {
  TextColumn get firstName => text()();
  TextColumn get lastName => text()();
  IntColumn get rating => integer().nullable()();
  TextColumn get title => textEnum<ChessTitle>().nullable()();
  TextColumn get federation => text().nullable()();
  IntColumn get birthYear => integer().nullable()();
  TextColumn get club => text().nullable()();
  IntColumn get fideId => integer().nullable()();
}

/// Stores [Tournament]. Its [Scoring] is flattened into `scoring_*` columns.
@DataClassName('TournamentRow')
class Tournaments extends Table with SyncColumns {
  TextColumn get name => text()();
  TextColumn get location => text().nullable()();
  TextColumn get startDate =>
      text().map(const DateOnlyColumnConverter()).nullable()();
  TextColumn get endDate =>
      text().map(const DateOnlyColumnConverter()).nullable()();
  TextColumn get format => textEnum<TournamentFormat>()();
  IntColumn get numberOfRounds => integer()();
  TextColumn get timeControl => text().nullable()();
  RealColumn get scoringWin => real()();
  RealColumn get scoringDraw => real()();
  RealColumn get scoringLoss => real()();
  RealColumn get scoringBye => real()();
  TextColumn get tiebreaks => text().map(const TiebreakListConverter())();
  TextColumn get status => textEnum<TournamentStatus>()();
}

/// Stores [Registration]. A player has at most one live registration per
/// tournament.
@DataClassName('RegistrationRow')
@TableIndex.sql('''
CREATE UNIQUE INDEX registrations_live_tournament_player
ON registrations (tournament_id, player_id) WHERE deleted_at IS NULL
''')
class Registrations extends Table with SyncColumns {
  TextColumn get tournamentId => text().references(Tournaments, #id)();
  TextColumn get playerId => text().references(Players, #id)();
  IntColumn get startingRank => integer().nullable()();
  TextColumn get status => textEnum<RegistrationStatus>()();
}

/// Stores [Round]. A tournament has at most one live round per number.
@DataClassName('RoundRow')
@TableIndex.sql('''
CREATE UNIQUE INDEX rounds_live_tournament_number
ON rounds (tournament_id, number) WHERE deleted_at IS NULL
''')
class Rounds extends Table with SyncColumns {
  TextColumn get tournamentId => text().references(Tournaments, #id)();
  IntColumn get number => integer()();
  TextColumn get status => textEnum<RoundStatus>()();
}

/// Stores [Game]: the pairings of a round, games and byes.
///
/// Board numbers are deliberately not unique, so boards can be renumbered or
/// swapped one row at a time (manual pairing adjustments).
@DataClassName('GameRow')
@TableIndex(name: 'games_round', columns: {#roundId})
class Games extends Table with SyncColumns {
  TextColumn get roundId => text().references(Rounds, #id)();
  IntColumn get boardNumber => integer()();
  @ReferenceName('whiteGames')
  TextColumn get whitePlayerId => text().references(Players, #id)();
  @ReferenceName('blackGames')
  TextColumn get blackPlayerId => text().nullable().references(Players, #id)();
  TextColumn get byeType => textEnum<ByeType>().nullable()();
  TextColumn get result => textEnum<GameResult>().nullable()();
}
