import 'package:freezed_annotation/freezed_annotation.dart';

import 'sync_entity.dart';

part 'round.freezed.dart';
part 'round.g.dart';

/// Where a round is in its life cycle. Moves forward in this order.
enum RoundStatus {
  /// No pairings yet.
  notPaired,

  /// Pairings are made and can still be changed.
  paired,

  /// Games are being played; results are coming in.
  inProgress,

  /// Every game has a result.
  completed,
}

/// One round of a tournament.
///
/// The games of a round refer back to it by [id].
@freezed
abstract class Round with _$Round, SyncEntity {
  @Assert(
    'hasUtcTimestamps(createdAt, updatedAt, deletedAt)',
    'Sync timestamps must be UTC',
  )
  @Assert('number > 0', 'Rounds are numbered from 1')
  factory Round({
    required String id,
    required DateTime createdAt,
    required DateTime updatedAt,
    DateTime? deletedAt,
    required String tournamentId,

    /// Round number, starting at 1.
    required int number,
    @Default(RoundStatus.notPaired) RoundStatus status,
  }) = _Round;

  const Round._();

  factory Round.fromJson(Map<String, dynamic> json) => _$RoundFromJson(json);
}
