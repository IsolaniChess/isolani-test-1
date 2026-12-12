import 'package:flutter_test/flutter_test.dart';
import 'package:isolani/core/models/models.dart';
import 'package:isolani/features/players/player_filter.dart';

import '../../core/data/test_database.dart';

Player _player(
  String first,
  String last, {
  int? rating,
  String? federation,
  String? club,
  ChessTitle? title,
}) => testPlayer(
  firstName: first,
  lastName: last,
  rating: rating,
).copyWith(federation: federation, club: club, title: title);

void main() {
  final carlsen = _player(
    'Magnus',
    'Carlsen',
    rating: 2830,
    federation: 'NOR',
    club: 'Offerspill',
  );
  final tari = _player('Aryan', 'Tari', rating: 2650, federation: 'NOR');
  final caruana = _player(
    'Fabiano',
    'Caruana',
    rating: 2800,
    federation: 'USA',
  );
  final berg = _player('Kari', 'Berg', club: 'offerspill');
  final players = [carlsen, tari, caruana, berg];

  List<String> lastNames(List<Player> players) => [
    for (final p in players) p.lastName,
  ];

  group('PlayerFilter', () {
    test('shows everyone when empty', () {
      expect(PlayerFilter.none.isActive, isFalse);
      expect(PlayerFilter.none.apply(players), same(players));
      expect(const PlayerFilter(search: '   ').isActive, isFalse);
    });

    test('searches first and last names, ignoring case', () {
      expect(lastNames(const PlayerFilter(search: 'CAR').apply(players)), [
        'Carlsen',
        'Caruana',
      ]);
      expect(lastNames(const PlayerFilter(search: 'aryan').apply(players)), [
        'Tari',
      ]);
    });

    test('every word must match, in any order', () {
      expect(
        lastNames(const PlayerFilter(search: 'carl  mag').apply(players)),
        ['Carlsen'],
      );
      expect(
        lastNames(const PlayerFilter(search: 'Carlsen, Magnus').apply(players)),
        ['Carlsen'],
      );
      expect(const PlayerFilter(search: 'carl fab').apply(players), isEmpty);
    });

    test('filters by federation and club', () {
      expect(lastNames(const PlayerFilter(federation: 'NOR').apply(players)), [
        'Carlsen',
        'Tari',
      ]);
      expect(lastNames(const PlayerFilter(club: 'Offerspill').apply(players)), [
        'Carlsen',
      ]);
      expect(
        lastNames(
          const PlayerFilter(search: 'a', federation: 'USA').apply(players),
        ),
        ['Caruana'],
      );
    });

    test('with* methods change one part and keep the rest', () {
      const filter = PlayerFilter(search: 'x', federation: 'NOR', club: 'C');
      expect(
        filter.withSearch('y'),
        const PlayerFilter(search: 'y', federation: 'NOR', club: 'C'),
      );
      expect(
        filter.withFederation(null),
        const PlayerFilter(search: 'x', club: 'C'),
      );
      expect(
        filter.withClub(null),
        const PlayerFilter(search: 'x', federation: 'NOR'),
      );
    });
  });

  test('federationsOf and clubsOf list each value once, sorted', () {
    expect(federationsOf(players), ['NOR', 'USA']);
    expect(clubsOf(players), ['Offerspill', 'offerspill']);
    expect(clubsOf([_player('A', 'B', club: '  ')]), isEmpty);
  });

  group('comparators', () {
    test('name sorts by last name, then first name, ignoring case', () {
      final a = _player('Bjørn', 'berg');
      final b = _player('Anna', 'Berg');
      final c = _player('Ola', 'Aas');
      expect(
        [
          for (final p in [a, b, c]..sort(comparePlayersByName)) p.firstName,
        ],
        ['Ola', 'Anna', 'Bjørn'],
      );
    });

    test('rating puts unrated players lowest', () {
      final sorted = [carlsen, berg, tari]..sort(comparePlayersByRating);
      expect(lastNames(sorted), ['Berg', 'Tari', 'Carlsen']);
    });

    test('compareNullsLast puts missing values last', () {
      final values = <String?>['b', null, 'a']
        ..sort((x, y) => compareNullsLast(x, y, compareIgnoringCase));
      expect(values, ['a', 'b', null]);
    });
  });
}
