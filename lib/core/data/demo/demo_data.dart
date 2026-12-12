import 'dart:math';

import '../../models/models.dart';

/// A complete, consistent set of demo records, ready to insert.
///
/// All people, clubs and tournaments are fictional.
class DemoData {
  const DemoData({
    required this.players,
    required this.tournaments,
    required this.registrations,
    required this.rounds,
    required this.games,
  });

  final List<Player> players;
  final List<Tournament> tournaments;
  final List<Registration> registrations;
  final List<Round> rounds;
  final List<Game> games;
}

/// Builds demo data for development and demos: 30 fictional players and three
/// tournaments, dated around [now]:
///
/// - **Fjordby Winter Open**: upcoming Swiss, taking registrations.
/// - **Nordvik Rapid Open**: Swiss in progress; two rounds done and round 3
///   partly played.
/// - **Bergli Club Championship**: finished round robin.
///
/// Results are random but weighted by rating; [seed] makes them repeatable.
/// Pairings are a simple rotation schedule, not real Swiss pairings, since the
/// pairing engine comes later.
DemoData buildDemoData({required DateTime now, int seed = 64}) =>
    _DemoDataBuilder(now.toUtc(), Random(seed)).build();

typedef _PlayerSeed = (
  String firstName,
  String lastName,
  int? rating,
  ChessTitle? title,
  String federation,
  int birthYear,
  String? club,
);

const _fjordby = 'Fjordby Sjakklubb';
const _nordvik = 'Nordvik SK';
const _bergli = 'Bergli Sjakkselskap';

// dart format off
const List<_PlayerSeed> _playerSeeds = [
  ('Henrik', 'Solbakken', 2405, ChessTitle.internationalMaster, 'NOR', 1988, _nordvik),
  ('Ingrid', 'Fjellstad', 2318, ChessTitle.womanInternationalMaster, 'NOR', 1991, _fjordby),
  ('Tomasz', 'Lipowski', 2276, ChessTitle.fideMaster, 'POL', 1984, null),
  ('Eirik', 'Haugaland', 2241, ChessTitle.fideMaster, 'NOR', 1985, _fjordby),
  ('Mikael', 'Strandqvist', 2213, ChessTitle.fideMaster, 'SWE', 1993, null),
  ('Sindre', 'Holmeide', 2189, ChessTitle.candidateMaster, 'NOR', 2003, _fjordby),
  ('Sigrid', 'Lundeby', 2156, ChessTitle.womanFideMaster, 'NOR', 1999, _bergli),
  ('Anders', 'Myrvold', 2102, null, 'NOR', 1979, _bergli),
  ('Jussi', 'Peltomaa', 2087, null, 'FIN', 1987, null),
  ('Ana', 'Radenović', 2047, ChessTitle.womanCandidateMaster, 'SRB', 1998, _nordvik),
  ('Lars', 'Grønnevik', 2034, null, 'NOR', 1990, _fjordby),
  ('Tuva', 'Brekkestad', 1987, null, 'NOR', 2006, _nordvik),
  ('Elin', 'Åkerlund', 1965, null, 'SWE', 2001, _bergli),
  ('Lukas', 'Brenneisen', 1928, null, 'GER', 1994, _nordvik),
  ('Jonas', 'Vikanes', 1923, null, 'NOR', 1996, _bergli),
  ('Kari', 'Skogheim', 1876, null, 'NOR', 1972, _fjordby),
  ('Freja', 'Kjærgaard', 1834, null, 'DEN', 2004, null),
  ('Petter', 'Aasgard', 1811, null, 'NOR', 1958, _bergli),
  ('Diego', 'Valdeviso', 1774, null, 'ESP', 1981, _fjordby),
  ('Ole', 'Kvamsdal', 1754, null, 'NOR', 2010, _nordvik),
  ('Mads', 'Østerby', 1712, null, 'DEN', 1969, null),
  ('Hedda', 'Rustad', 1702, null, 'NOR', 2008, _fjordby),
  ('Maja', 'Tveitane', 1642, null, 'NOR', 2012, _bergli),
  ('Aisha', 'Rahimi', 1615, null, 'NOR', 2009, _nordvik),
  ('Emil', 'Bjørkhaug', 1589, null, 'NOR', 2011, _nordvik),
  ('Astrid', 'Elvheim', 1534, null, 'NOR', 1964, _nordvik),
  ('Silje', 'Moldestad', 1456, null, 'NOR', 1983, _bergli),
  ('Nora', 'Storlien', 1398, null, 'NOR', 2014, _nordvik),
  ('Tor', 'Ekremsvik', null, null, 'NOR', 1975, _fjordby),
  ('Vilde', 'Sandnes-Lie', null, null, 'NOR', 2015, _nordvik),
];
// dart format on

class _DemoDataBuilder {
  _DemoDataBuilder(this.now, this.random)
    : today = DateTime.utc(now.year, now.month, now.day);

  final DateTime now;
  final DateTime today;
  final Random random;

  final players = <Player>[];
  final tournaments = <Tournament>[];
  final registrations = <Registration>[];
  final rounds = <Round>[];
  final games = <Game>[];

  DemoData build() {
    for (final (first, last, rating, title, federation, born, club)
        in _playerSeeds) {
      players.add(
        Player(
          id: newId(),
          createdAt: now,
          updatedAt: now,
          firstName: first,
          lastName: last,
          rating: rating,
          title: title,
          federation: federation,
          birthYear: born,
          club: club,
        ),
      );
    }

    _upcoming();
    _inProgress();
    _finished();

    return DemoData(
      players: players,
      tournaments: tournaments,
      registrations: registrations,
      rounds: rounds,
      games: games,
    );
  }

  void _upcoming() {
    final start = today.add(const Duration(days: 24));
    final tournament = _tournament(
      name: 'Fjordby Winter Open',
      location: 'Fjordby kulturhus',
      startDate: start,
      endDate: start.add(const Duration(days: 4)),
      numberOfRounds: 7,
      timeControl: '90+30',
      tiebreaks: const [
        Tiebreak.buchholzCut1,
        Tiebreak.buchholz,
        Tiebreak.sonnebornBerger,
      ],
      status: TournamentStatus.registration,
    );
    // Every other player, so the field overlaps the other tournaments. The
    // starting list is made when registration closes, so no ranks yet.
    _register(tournament, [
      for (var i = 0; i < players.length; i += 2) players[i],
    ], withRanks: false);
  }

  void _inProgress() {
    final tournament = _tournament(
      name: 'Nordvik Rapid Open',
      location: 'Nordvik skole',
      startDate: today,
      endDate: today,
      numberOfRounds: 5,
      timeControl: '15+10',
      tiebreaks: const [
        Tiebreak.buchholzCut1,
        Tiebreak.buchholz,
        Tiebreak.progressiveScore,
      ],
      status: TournamentStatus.inProgress,
    );
    // An odd field, so every round has a bye.
    final field = _register(tournament, players.sublist(3, 24));
    final schedule = _rotationSchedule(field);

    for (var number = 1; number <= 3; number++) {
      final done = number < 3;
      final round = _round(
        tournament,
        number,
        done ? RoundStatus.completed : RoundStatus.inProgress,
      );
      final pairs = schedule[number - 1];
      final boards = pairs.where((pair) => pair.$2 != null).length;
      _pairRound(
        round,
        pairs,
        // Round 3 is underway: the top 60% of boards have finished.
        hasResult: (board) => done || board <= (boards * 0.6).round(),
        // One forfeit for variety.
        forfeitBoard: number == 2 ? boards : null,
      );
    }
  }

  void _finished() {
    final start = today.subtract(const Duration(days: 70));
    final tournament = _tournament(
      name: 'Bergli Club Championship',
      location: 'Bergli bibliotek',
      startDate: start,
      // One round a week.
      endDate: start.add(const Duration(days: 42)),
      format: TournamentFormat.roundRobin,
      numberOfRounds: 7,
      timeControl: '90+30',
      tiebreaks: const [
        Tiebreak.sonnebornBerger,
        Tiebreak.directEncounter,
        Tiebreak.numberOfWins,
      ],
      status: TournamentStatus.finished,
    );
    // The seven club members plus one guest: eight players, seven rounds.
    final field = _register(tournament, [
      for (final player in players)
        if (player.club == _bergli) player,
      players[0],
    ]);
    final schedule = _rotationSchedule(field);

    for (var number = 1; number <= tournament.numberOfRounds; number++) {
      final round = _round(tournament, number, RoundStatus.completed);
      _pairRound(round, schedule[number - 1], hasResult: (_) => true);
    }
  }

  Tournament _tournament({
    required String name,
    required String location,
    required DateTime startDate,
    required DateTime endDate,
    TournamentFormat format = TournamentFormat.swiss,
    required int numberOfRounds,
    required String timeControl,
    required List<Tiebreak> tiebreaks,
    required TournamentStatus status,
  }) {
    final tournament = Tournament(
      id: newId(),
      createdAt: now,
      updatedAt: now,
      name: name,
      location: location,
      startDate: startDate,
      endDate: endDate,
      format: format,
      numberOfRounds: numberOfRounds,
      timeControl: timeControl,
      tiebreaks: tiebreaks,
      status: status,
    );
    tournaments.add(tournament);
    return tournament;
  }

  /// Registers [field] to [tournament] and returns it in starting-list order:
  /// by rating, unrated last, then by name.
  List<Player> _register(
    Tournament tournament,
    List<Player> field, {
    bool withRanks = true,
  }) {
    final sorted = [...field]
      ..sort((a, b) {
        final byRating = (b.rating ?? 0).compareTo(a.rating ?? 0);
        return byRating != 0
            ? byRating
            : a.displayName.compareTo(b.displayName);
      });
    for (final (index, player) in sorted.indexed) {
      registrations.add(
        Registration(
          id: newId(),
          createdAt: now,
          updatedAt: now,
          tournamentId: tournament.id,
          playerId: player.id,
          startingRank: withRanks ? index + 1 : null,
        ),
      );
    }
    return sorted;
  }

  Round _round(Tournament tournament, int number, RoundStatus status) {
    final round = Round(
      id: newId(),
      createdAt: now,
      updatedAt: now,
      tournamentId: tournament.id,
      number: number,
      status: status,
    );
    rounds.add(round);
    return round;
  }

  /// Adds the games of one round. Games take boards 1, 2, ... in order, and
  /// the bye, if any, comes after the last board.
  void _pairRound(
    Round round,
    List<(Player, Player?)> pairs, {
    required bool Function(int board) hasResult,
    int? forfeitBoard,
  }) {
    var board = 0;
    for (final (white, black) in pairs.where((pair) => pair.$2 != null)) {
      board++;
      games.add(
        Game(
          id: newId(),
          createdAt: now,
          updatedAt: now,
          roundId: round.id,
          boardNumber: board,
          whitePlayerId: white.id,
          blackPlayerId: black!.id,
          result: board == forfeitBoard
              ? GameResult.whiteWinsByForfeit
              : hasResult(board)
              ? _randomResult(white, black)
              : null,
        ),
      );
    }
    for (final (player, _) in pairs.where((pair) => pair.$2 == null)) {
      board++;
      games.add(
        Game(
          id: newId(),
          createdAt: now,
          updatedAt: now,
          roundId: round.id,
          boardNumber: board,
          whitePlayerId: player.id,
          byeType: ByeType.pairingAllocated,
        ),
      );
    }
  }

  /// A result drawn at random, weighted by the rating difference (unrated
  /// players count as 1000).
  GameResult _randomResult(Player white, Player black) {
    const drawChance = 0.3;
    final difference = (black.rating ?? 1000) - (white.rating ?? 1000);
    final expected = 1 / (1 + pow(10, difference / 400));
    final roll = random.nextDouble();
    if (roll < (1 - drawChance) * expected) return GameResult.whiteWins;
    if (roll < (1 - drawChance) * expected + drawChance) {
      return GameResult.draw;
    }
    return GameResult.blackWins;
  }
}

/// Pairs every player against every other with the circle method: one list
/// of `(white, black)` pairs per round, `n - 1` rounds for `n` players (`n`
/// rounds if `n` is odd). A null black player means a bye.
///
/// With an odd field the bye starts with the lowest seed and moves up.
List<List<(Player, Player?)>> _rotationSchedule(List<Player> seeded) {
  // The bye is the fixed seat, so it rotates through the players.
  final seats = <Player?>[if (seeded.length.isOdd) null, ...seeded];
  final roundCount = seats.length - 1;
  final half = seats.length ~/ 2;
  final schedule = <List<(Player, Player?)>>[];

  for (var round = 0; round < roundCount; round++) {
    final pairs = <(Player, Player?)>[];
    for (var i = 0; i < half; i++) {
      var white = seats[i];
      var black = seats[seats.length - 1 - i];
      // Alternate colours from round to round.
      if ((round + i).isOdd) (white, black) = (black, white);
      if (white == null) {
        pairs.add((black!, null));
      } else {
        pairs.add((white, black));
      }
    }
    schedule.add(pairs);
    // Keep seat 0 fixed and rotate the others one step.
    seats.insert(1, seats.removeLast());
  }
  return schedule;
}
