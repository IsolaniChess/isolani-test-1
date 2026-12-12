import 'package:freezed_annotation/freezed_annotation.dart';

import 'json_converters.dart';
import 'scoring.dart';
import 'sync_entity.dart';

part 'tournament.freezed.dart';
part 'tournament.g.dart';

/// How players are paired against each other.
enum TournamentFormat {
  /// Players with similar scores meet; nobody is knocked out.
  swiss,

  /// Every player meets every other player.
  roundRobin,

  /// Losers are eliminated each round.
  knockout,
}

/// Where a tournament is in its life cycle.
///
/// Moves forward in this order; [finished] is final.
enum TournamentStatus {
  /// Being set up; not yet open for registration.
  draft,

  /// Taking registrations; no round has been paired.
  registration,

  /// At least one round has been paired.
  inProgress,

  /// All rounds are completed.
  finished,
}

/// A tiebreak used to order players with the same score.
///
/// A tournament applies its tiebreaks in order until the tie is broken. The
/// calculations themselves live behind a separate interface.
enum Tiebreak {
  /// Sum of the opponents' scores.
  buchholz('Buchholz'),

  /// Buchholz without the lowest opponent score.
  buchholzCut1('Buchholz Cut 1'),

  /// Buchholz without the highest and lowest opponent scores.
  medianBuchholz('Median Buchholz'),

  /// Sum of the scores of beaten opponents plus half of those drawn with.
  sonnebornBerger('Sonneborn-Berger'),

  /// Sum of the running score after each round.
  progressiveScore('Progressive score'),

  /// Result between the tied players.
  directEncounter('Direct encounter'),

  /// Number of games won.
  numberOfWins('Number of wins'),

  /// Number of games played with the black pieces.
  gamesWithBlack('Games with black'),

  /// Average rating of the opponents.
  averageRatingOfOpponents('Average rating of opponents'),

  /// Points scored against opponents with at least half the possible points
  /// (round robin).
  koya('Koya');

  const Tiebreak(this.label);

  /// Name shown in the UI.
  final String label;
}

/// A chess tournament: its settings and where it is in its life cycle.
///
/// Players take part through registrations; rounds and games refer back to the
/// tournament by [id].
@freezed
abstract class Tournament with _$Tournament, SyncEntity {
  @Assert(
    'hasUtcTimestamps(createdAt, updatedAt, deletedAt)',
    'Sync timestamps must be UTC',
  )
  @Assert('numberOfRounds > 0', 'A tournament needs at least one round')
  @Assert(
    'startDate == null || endDate == null || !endDate.isBefore(startDate)',
    'The end date cannot be before the start date',
  )
  factory Tournament({
    required String id,
    required DateTime createdAt,
    required DateTime updatedAt,
    DateTime? deletedAt,
    required String name,

    /// Venue or city.
    String? location,

    /// First day of play (date only).
    @DateOnlyConverter() DateTime? startDate,

    /// Last day of play (date only).
    @DateOnlyConverter() DateTime? endDate,
    @Default(TournamentFormat.swiss) TournamentFormat format,
    required int numberOfRounds,

    /// Time control as written by the organizer, such as `90+30`.
    String? timeControl,
    @Default(Scoring()) Scoring scoring,

    /// Tiebreaks in the order they are applied.
    @Default(<Tiebreak>[]) List<Tiebreak> tiebreaks,
    @Default(TournamentStatus.draft) TournamentStatus status,
  }) = _Tournament;

  const Tournament._();

  factory Tournament.fromJson(Map<String, dynamic> json) =>
      _$TournamentFromJson(json);
}
