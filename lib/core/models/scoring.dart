import 'package:freezed_annotation/freezed_annotation.dart';

part 'scoring.freezed.dart';
part 'scoring.g.dart';

/// Points awarded for each kind of result in a tournament.
///
/// Stored as part of a `Tournament`. Defaults to classic
/// scoring (1, ½, 0) with a full point for a pairing-allocated bye. Forfeit
/// wins and losses score as wins and losses.
@freezed
abstract class Scoring with _$Scoring {
  const factory Scoring({
    @Default(1.0) double win,
    @Default(0.5) double draw,
    @Default(0.0) double loss,

    /// Points for a bye given by the pairing (odd number of players).
    @Default(1.0) double bye,
  }) = _Scoring;

  factory Scoring.fromJson(Map<String, dynamic> json) =>
      _$ScoringFromJson(json);
}
