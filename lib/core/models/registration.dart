import 'package:freezed_annotation/freezed_annotation.dart';

import 'sync_entity.dart';

part 'registration.freezed.dart';
part 'registration.g.dart';

/// Whether a registered player is still taking part.
enum RegistrationStatus {
  /// Playing; included when the next round is paired.
  active,

  /// Left the tournament; not paired again, but earlier games still count.
  withdrawn,
}

/// A player's entry in a tournament.
///
/// Links a `Player` to a `Tournament`. A player can be registered to a
/// tournament at most once.
@freezed
abstract class Registration with _$Registration, SyncEntity {
  @Assert(
    'hasUtcTimestamps(createdAt, updatedAt, deletedAt)',
    'Sync timestamps must be UTC',
  )
  @Assert(
    'startingRank == null || startingRank > 0',
    'Starting ranks start at 1',
  )
  factory Registration({
    required String id,
    required DateTime createdAt,
    required DateTime updatedAt,
    DateTime? deletedAt,
    required String tournamentId,
    required String playerId,

    /// Position in the starting list (1 is the top seed), usually by rating.
    /// Null until the starting list is made.
    int? startingRank,
    @Default(RegistrationStatus.active) RegistrationStatus status,
  }) = _Registration;

  const Registration._();

  factory Registration.fromJson(Map<String, dynamic> json) =>
      _$RegistrationFromJson(json);
}
