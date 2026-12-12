import 'package:flutter_test/flutter_test.dart';
import 'package:isolani/core/models/models.dart';

import 'json_round_trip.dart';

void main() {
  final white = newId();
  final black = newId();

  Game game({GameResult? result}) => Game(
    id: newId(),
    createdAt: created,
    updatedAt: updated,
    roundId: newId(),
    boardNumber: 1,
    whitePlayerId: white,
    blackPlayerId: black,
    result: result,
  );

  Game bye(ByeType type) => Game(
    id: newId(),
    createdAt: created,
    updatedAt: updated,
    roundId: newId(),
    boardNumber: 12,
    whitePlayerId: white,
    byeType: type,
  );

  group('JSON', () {
    test('a game round-trips with every result', () {
      for (final result in GameResult.values) {
        final value = game(result: result);
        expect(Game.fromJson(throughJsonString(value.toJson())), value);
      }
    });

    test('a game without a result round-trips', () {
      final value = game().copyWith(deletedAt: deleted);

      expect(Game.fromJson(throughJsonString(value.toJson())), value);
    });

    test('every kind of bye round-trips', () {
      for (final type in ByeType.values) {
        final value = bye(type);
        expect(Game.fromJson(throughJsonString(value.toJson())), value);
      }
    });

    test('results are stored by enum name, not notation', () {
      expect(game(result: GameResult.draw).toJson()['result'], 'draw');
    });

    test('rejects an unknown result', () {
      final json = game().toJson()..['result'] = '1/2-1/2';

      expect(() => Game.fromJson(json), throwsArgumentError);
    });
  });

  group('GameResult', () {
    test('notation', () {
      expect(GameResult.values.map((r) => r.notation), [
        '1-0',
        '½-½',
        '0-1',
        '+/-',
        '-/+',
        '-/-',
      ]);
    });

    test('only over-the-board results count as played', () {
      expect(GameResult.values.where((r) => r.isPlayed), [
        GameResult.whiteWins,
        GameResult.draw,
        GameResult.blackWins,
      ]);
    });
  });

  group('state', () {
    test('a game without a result is not finished', () {
      expect(game().isBye, isFalse);
      expect(game().isFinished, isFalse);
    });

    test('a game with a result is finished', () {
      expect(game(result: GameResult.blackWins).isFinished, isTrue);
    });

    test('a bye is finished without a result', () {
      final value = bye(ByeType.pairingAllocated);

      expect(value.isBye, isTrue);
      expect(value.isFinished, isTrue);
      expect(value.result, isNull);
    });
  });

  group('invariants', () {
    test('a bye needs a bye type', () {
      expect(() => game().copyWith(blackPlayerId: null), throwsAssertionError);
    });

    test('a game with two players cannot have a bye type', () {
      expect(
        () => game().copyWith(byeType: ByeType.halfPoint),
        throwsAssertionError,
      );
    });

    test('a bye cannot have a game result', () {
      expect(
        () => bye(ByeType.fullPoint).copyWith(result: GameResult.whiteWins),
        throwsAssertionError,
      );
    });

    test('a player cannot play themselves', () {
      expect(() => game().copyWith(blackPlayerId: white), throwsAssertionError);
    });

    test('boards are numbered from 1', () {
      expect(() => game().copyWith(boardNumber: 0), throwsAssertionError);
    });
  });

  group('outcomeFor', () {
    test('wins and losses follow the winner', () {
      for (final result in [
        GameResult.whiteWins,
        GameResult.whiteWinsByForfeit,
      ]) {
        expect(result.outcomeFor(PieceColor.white), GameOutcome.win);
        expect(result.outcomeFor(PieceColor.black), GameOutcome.loss);
      }
      for (final result in [
        GameResult.blackWins,
        GameResult.blackWinsByForfeit,
      ]) {
        expect(result.outcomeFor(PieceColor.white), GameOutcome.loss);
        expect(result.outcomeFor(PieceColor.black), GameOutcome.win);
      }
    });

    test('a draw is a draw for both', () {
      for (final color in PieceColor.values) {
        expect(GameResult.draw.outcomeFor(color), GameOutcome.draw);
      }
    });

    test('a double forfeit is a loss for both', () {
      for (final color in PieceColor.values) {
        expect(GameResult.doubleForfeit.outcomeFor(color), GameOutcome.loss);
      }
    });
  });

  test('PieceColor.opposite', () {
    expect(PieceColor.white.opposite, PieceColor.black);
    expect(PieceColor.black.opposite, PieceColor.white);
  });
}
