import 'package:drift/drift.dart';

import '../../models/models.dart';
import '../database/app_database.dart';

// Maps between drift rows and the domain models. Every column is written on
// save, so a null in the model clears the stored value.

extension PlayerRowToModel on PlayerRow {
  Player toModel() => Player(
    id: id,
    createdAt: createdAt,
    updatedAt: updatedAt,
    deletedAt: deletedAt,
    firstName: firstName,
    lastName: lastName,
    rating: rating,
    title: title,
    federation: federation,
    birthYear: birthYear,
    club: club,
    fideId: fideId,
  );
}

extension PlayerToRow on Player {
  PlayersCompanion toCompanion() => PlayersCompanion(
    id: Value(id),
    createdAt: Value(createdAt),
    updatedAt: Value(updatedAt),
    deletedAt: Value(deletedAt),
    firstName: Value(firstName),
    lastName: Value(lastName),
    rating: Value(rating),
    title: Value(title),
    federation: Value(federation),
    birthYear: Value(birthYear),
    club: Value(club),
    fideId: Value(fideId),
  );
}

extension TournamentRowToModel on TournamentRow {
  Tournament toModel() => Tournament(
    id: id,
    createdAt: createdAt,
    updatedAt: updatedAt,
    deletedAt: deletedAt,
    name: name,
    location: location,
    startDate: startDate,
    endDate: endDate,
    format: format,
    numberOfRounds: numberOfRounds,
    timeControl: timeControl,
    scoring: Scoring(
      win: scoringWin,
      draw: scoringDraw,
      loss: scoringLoss,
      bye: scoringBye,
    ),
    tiebreaks: tiebreaks,
    status: status,
  );
}

extension TournamentToRow on Tournament {
  TournamentsCompanion toCompanion() => TournamentsCompanion(
    id: Value(id),
    createdAt: Value(createdAt),
    updatedAt: Value(updatedAt),
    deletedAt: Value(deletedAt),
    name: Value(name),
    location: Value(location),
    startDate: Value(startDate),
    endDate: Value(endDate),
    format: Value(format),
    numberOfRounds: Value(numberOfRounds),
    timeControl: Value(timeControl),
    scoringWin: Value(scoring.win),
    scoringDraw: Value(scoring.draw),
    scoringLoss: Value(scoring.loss),
    scoringBye: Value(scoring.bye),
    tiebreaks: Value(tiebreaks),
    status: Value(status),
  );
}

extension RegistrationRowToModel on RegistrationRow {
  Registration toModel() => Registration(
    id: id,
    createdAt: createdAt,
    updatedAt: updatedAt,
    deletedAt: deletedAt,
    tournamentId: tournamentId,
    playerId: playerId,
    startingRank: startingRank,
    status: status,
  );
}

extension RegistrationToRow on Registration {
  RegistrationsCompanion toCompanion() => RegistrationsCompanion(
    id: Value(id),
    createdAt: Value(createdAt),
    updatedAt: Value(updatedAt),
    deletedAt: Value(deletedAt),
    tournamentId: Value(tournamentId),
    playerId: Value(playerId),
    startingRank: Value(startingRank),
    status: Value(status),
  );
}

extension RoundRowToModel on RoundRow {
  Round toModel() => Round(
    id: id,
    createdAt: createdAt,
    updatedAt: updatedAt,
    deletedAt: deletedAt,
    tournamentId: tournamentId,
    number: number,
    status: status,
  );
}

extension RoundToRow on Round {
  RoundsCompanion toCompanion() => RoundsCompanion(
    id: Value(id),
    createdAt: Value(createdAt),
    updatedAt: Value(updatedAt),
    deletedAt: Value(deletedAt),
    tournamentId: Value(tournamentId),
    number: Value(number),
    status: Value(status),
  );
}

extension GameRowToModel on GameRow {
  Game toModel() => Game(
    id: id,
    createdAt: createdAt,
    updatedAt: updatedAt,
    deletedAt: deletedAt,
    roundId: roundId,
    boardNumber: boardNumber,
    whitePlayerId: whitePlayerId,
    blackPlayerId: blackPlayerId,
    byeType: byeType,
    result: result,
  );
}

extension GameToRow on Game {
  GamesCompanion toCompanion() => GamesCompanion(
    id: Value(id),
    createdAt: Value(createdAt),
    updatedAt: Value(updatedAt),
    deletedAt: Value(deletedAt),
    roundId: Value(roundId),
    boardNumber: Value(boardNumber),
    whitePlayerId: Value(whitePlayerId),
    blackPlayerId: Value(blackPlayerId),
    byeType: Value(byeType),
    result: Value(result),
  );
}
