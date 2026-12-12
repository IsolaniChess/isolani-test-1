import 'package:freezed_annotation/freezed_annotation.dart';

import 'sync_entity.dart';

part 'player.freezed.dart';
part 'player.g.dart';

/// A chess title awarded by FIDE.
enum ChessTitle {
  grandmaster('GM'),
  internationalMaster('IM'),
  fideMaster('FM'),
  candidateMaster('CM'),
  womanGrandmaster('WGM'),
  womanInternationalMaster('WIM'),
  womanFideMaster('WFM'),
  womanCandidateMaster('WCM');

  const ChessTitle(this.abbreviation);

  /// Short form shown in lists and pairings, such as `GM`.
  final String abbreviation;
}

/// A person who can be registered to tournaments.
///
/// Players live in the app's player database, independent of any tournament;
/// a `Registration` links a player to a tournament. Only [firstName] and
/// [lastName] are required, so a player can be added quickly at the venue.
@freezed
abstract class Player with _$Player, SyncEntity {
  @Assert(
    'hasUtcTimestamps(createdAt, updatedAt, deletedAt)',
    'Sync timestamps must be UTC',
  )
  factory Player({
    required String id,
    required DateTime createdAt,
    required DateTime updatedAt,
    DateTime? deletedAt,
    required String firstName,
    required String lastName,

    /// Rating, entered by hand for now. Null if the player is unrated.
    int? rating,
    ChessTitle? title,

    /// Three-letter FIDE federation code, such as `NOR`.
    String? federation,
    int? birthYear,
    String? club,

    /// FIDE id, if the player has one.
    int? fideId,
  }) = _Player;

  const Player._();

  factory Player.fromJson(Map<String, dynamic> json) => _$PlayerFromJson(json);

  /// Name in the `Last, First` form used on pairing and standings lists.
  String get displayName => '$lastName, $firstName';
}
