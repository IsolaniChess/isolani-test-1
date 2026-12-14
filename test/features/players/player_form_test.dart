import 'package:flutter_test/flutter_test.dart';
import 'package:isolani/core/models/models.dart';
import 'package:isolani/features/players/player_form.dart';

import '../../core/data/test_database.dart';

void main() {
  group('PlayerFieldRules', () {
    test('names are required', () {
      expect(PlayerFieldRules.name('Magnus', field: 'first name'), isNull);
      expect(
        PlayerFieldRules.name('  ', field: 'first name'),
        'Enter a first name',
      );
    });

    test('rating is optional and from 0 to 3000', () {
      for (final ok in ['', '0', '1500', '3000', ' 2830 ']) {
        expect(PlayerFieldRules.rating(ok), isNull, reason: ok);
      }
      for (final bad in ['-1', '3001', 'abc', '12.5']) {
        expect(PlayerFieldRules.rating(bad), isNotNull, reason: bad);
      }
    });

    test('federation is optional and three letters', () {
      for (final ok in ['', 'NOR', 'usa']) {
        expect(PlayerFieldRules.federation(ok), isNull, reason: ok);
      }
      for (final bad in ['NO', 'NORW', 'N0R']) {
        expect(PlayerFieldRules.federation(bad), isNotNull, reason: bad);
      }
    });

    test('birth year is optional and from 1900 to this year', () {
      String? check(String text) =>
          PlayerFieldRules.birthYear(text, currentYear: 2026);

      for (final ok in ['', '1900', '1990', '2026']) {
        expect(check(ok), isNull, reason: ok);
      }
      for (final bad in ['1899', '2027', '90x']) {
        expect(check(bad), isNotNull, reason: bad);
      }
    });

    test('FIDE id is optional and a positive number', () {
      expect(PlayerFieldRules.fideId(''), isNull);
      expect(PlayerFieldRules.fideId('1503014'), isNull);
      expect(PlayerFieldRules.fideId('0'), isNotNull);
      expect(PlayerFieldRules.fideId('abc'), isNotNull);
    });
  });

  group('PlayerFormValues', () {
    final now = DateTime.utc(2026, 5, 1, 12);

    test('a new player gets an id and timestamps', () {
      final player = const PlayerFormValues(
        firstName: ' Magnus ',
        lastName: 'Carlsen',
        rating: '2830',
        title: ChessTitle.grandmaster,
        federation: 'nor',
        birthYear: '1990',
        club: ' Offerspill ',
        fideId: '1503014',
      ).toPlayer(now: now);

      expect(player.id, isNotEmpty);
      expect(player.createdAt, now);
      expect(player.updatedAt, now);
      expect(player.deletedAt, isNull);
      expect(player.firstName, 'Magnus');
      expect(player.lastName, 'Carlsen');
      expect(player.rating, 2830);
      expect(player.title, ChessTitle.grandmaster);
      expect(player.federation, 'NOR');
      expect(player.birthYear, 1990);
      expect(player.club, 'Offerspill');
      expect(player.fideId, 1503014);
    });

    test('empty optional fields become null', () {
      final player = const PlayerFormValues(
        firstName: 'Kari',
        lastName: 'Berg',
        club: '  ',
      ).toPlayer(now: now);

      expect(player.rating, isNull);
      expect(player.title, isNull);
      expect(player.federation, isNull);
      expect(player.birthYear, isNull);
      expect(player.club, isNull);
      expect(player.fideId, isNull);
    });

    test('round-trips a player and keeps its id and creation time', () {
      final original = testPlayer(
        firstName: 'Magnus',
        lastName: 'Carlsen',
        rating: 2830,
      ).copyWith(title: ChessTitle.grandmaster, federation: 'NOR');

      final values = PlayerFormValues.of(original);
      expect(values.rating, '2830');
      expect(values.club, '');

      expect(values.toPlayer(original: original, now: now), original);
    });

    test('editing clears a field that was emptied', () {
      final original = testPlayer(rating: 2000).copyWith(club: 'Offerspill');
      final values = PlayerFormValues.of(original);

      final edited = PlayerFormValues(
        firstName: values.firstName,
        lastName: values.lastName,
      ).toPlayer(original: original, now: now);

      expect(edited.id, original.id);
      expect(edited.rating, isNull);
      expect(edited.club, isNull);
    });
  });
}
