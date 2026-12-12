import 'package:flutter_test/flutter_test.dart';
import 'package:isolani/core/models/models.dart';

import 'json_round_trip.dart';

void main() {
  group('Registration', () {
    final registration = Registration(
      id: newId(),
      createdAt: created,
      updatedAt: updated,
      tournamentId: newId(),
      playerId: newId(),
      startingRank: 3,
      status: RegistrationStatus.withdrawn,
    );

    test('round-trips through JSON', () {
      for (final status in RegistrationStatus.values) {
        final value = registration.copyWith(status: status, deletedAt: deleted);
        expect(Registration.fromJson(throughJsonString(value.toJson())), value);
      }
    });

    test('round-trips without a starting rank', () {
      final value = registration.copyWith(startingRank: null);

      expect(Registration.fromJson(throughJsonString(value.toJson())), value);
    });

    test('is active by default', () {
      final json = registration.toJson()..remove('status');

      expect(Registration.fromJson(json).status, RegistrationStatus.active);
    });

    test('rejects a starting rank below 1', () {
      expect(
        () => registration.copyWith(startingRank: 0),
        throwsAssertionError,
      );
    });
  });

  group('Round', () {
    final round = Round(
      id: newId(),
      createdAt: created,
      updatedAt: updated,
      tournamentId: newId(),
      number: 4,
    );

    test('round-trips through JSON in every status', () {
      for (final status in RoundStatus.values) {
        final value = round.copyWith(status: status, deletedAt: deleted);
        expect(Round.fromJson(throughJsonString(value.toJson())), value);
      }
    });

    test('starts not paired', () {
      expect(round.status, RoundStatus.notPaired);
      expect(round.toJson()['status'], 'notPaired');
    });

    test('rejects round number 0', () {
      expect(() => round.copyWith(number: 0), throwsAssertionError);
    });
  });
}
