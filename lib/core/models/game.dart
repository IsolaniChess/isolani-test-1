import 'package:freezed_annotation/freezed_annotation.dart';

import 'piece_color.dart';
import 'sync_entity.dart';

part 'game.freezed.dart';
part 'game.g.dart';

/// The result of a game between two players.
///
/// A game without a result yet has a null result, not a value of this enum.
enum GameResult {
  /// White won over the board.
  whiteWins('1-0'),

  /// Drawn over the board.
  draw('½-½'),

  /// Black won over the board.
  blackWins('0-1'),

  /// Black did not play; white wins by forfeit.
  whiteWinsByForfeit('+/-'),

  /// White did not play; black wins by forfeit.
  blackWinsByForfeit('-/+'),

  /// Neither player played; both lose.
  doubleForfeit('-/-');

  const GameResult(this.notation);

  /// How the result is written on pairing lists and crosstables.
  final String notation;

  /// Whether the game was played over the board.
  ///
  /// Forfeits are unplayed: they score like wins and losses, but some
  /// tiebreaks and rating reports treat them differently.
  bool get isPlayed => switch (this) {
    whiteWins || draw || blackWins => true,
    whiteWinsByForfeit || blackWinsByForfeit || doubleForfeit => false,
  };

  /// How the game went for the player with [color]. Forfeits count as wins
  /// and losses; a double forfeit is a loss for both players.
  GameOutcome outcomeFor(PieceColor color) => switch (this) {
    draw => GameOutcome.draw,
    doubleForfeit => GameOutcome.loss,
    whiteWins || whiteWinsByForfeit => _winFor(color == PieceColor.white),
    blackWins || blackWinsByForfeit => _winFor(color == PieceColor.black),
  };

  static GameOutcome _winFor(bool won) =>
      won ? GameOutcome.win : GameOutcome.loss;
}

/// How a game went for one player.
enum GameOutcome { win, draw, loss }

/// Why a player sits out a round instead of playing.
enum ByeType {
  /// Given by the pairing because the number of players is odd. Scores the
  /// tournament's bye points.
  pairingAllocated,

  /// Requested by the player; scores a full point.
  fullPoint,

  /// Requested by the player; scores half a point.
  halfPoint,

  /// Requested by the player, or otherwise not paired; scores nothing.
  zeroPoint,
}

/// One pairing in a round: a game on a board, or a bye.
///
/// A game has a white and a black player. A bye has only [whitePlayerId], no
/// [blackPlayerId], and a [byeType] instead of a [result].
@freezed
abstract class Game with _$Game, SyncEntity {
  @Assert(
    'hasUtcTimestamps(createdAt, updatedAt, deletedAt)',
    'Sync timestamps must be UTC',
  )
  @Assert('boardNumber > 0', 'Boards are numbered from 1')
  @Assert(
    '(blackPlayerId == null) == (byeType != null)',
    'A pairing is a bye exactly when it has no black player',
  )
  @Assert('byeType == null || result == null', 'A bye has no game result')
  @Assert('whitePlayerId != blackPlayerId', 'A player cannot play themselves')
  factory Game({
    required String id,
    required DateTime createdAt,
    required DateTime updatedAt,
    DateTime? deletedAt,
    required String roundId,

    /// Board number, starting at 1. Byes come after the last board.
    required int boardNumber,

    /// The player with the white pieces, or the player who has the bye.
    required String whitePlayerId,

    /// The player with the black pieces. Null for a bye.
    String? blackPlayerId,

    /// The kind of bye. Set only when [blackPlayerId] is null.
    ByeType? byeType,

    /// The result, or null while the game is unfinished or for a bye.
    GameResult? result,
  }) = _Game;

  const Game._();

  factory Game.fromJson(Map<String, dynamic> json) => _$GameFromJson(json);

  /// Whether this pairing is a bye rather than a game.
  bool get isBye => blackPlayerId == null;

  /// Whether nothing more needs to be entered for this pairing: the game has a
  /// result, or it is a bye.
  bool get isFinished => isBye || result != null;
}
