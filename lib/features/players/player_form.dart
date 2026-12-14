import 'package:flutter/foundation.dart';

import '../../core/models/models.dart';

/// Rules for the fields of the player form.
///
/// Each validator takes the text as typed and returns an error message, or
/// null if the value is fine. Empty optional fields are fine.
abstract final class PlayerFieldRules {
  static const minRating = 0;
  static const maxRating = 3000;

  /// Earliest birth year accepted; anything older is almost certainly a typo.
  static const minBirthYear = 1900;

  static String? name(String text, {required String field}) =>
      text.trim().isEmpty ? 'Enter a $field' : null;

  static String? rating(String text) {
    final value = text.trim();
    if (value.isEmpty) return null;
    final rating = int.tryParse(value);
    if (rating == null || rating < minRating || rating > maxRating) {
      return 'Enter a rating from $minRating to $maxRating';
    }
    return null;
  }

  /// A three-letter FIDE federation code, such as `NOR`.
  static String? federation(String text) {
    final value = text.trim();
    if (value.isEmpty) return null;
    return RegExp(r'^[A-Za-z]{3}$').hasMatch(value)
        ? null
        : 'Use the three-letter code, such as NOR';
  }

  static String? birthYear(String text, {required int currentYear}) {
    final value = text.trim();
    if (value.isEmpty) return null;
    final year = int.tryParse(value);
    if (year == null || year < minBirthYear || year > currentYear) {
      return 'Enter a year from $minBirthYear to $currentYear';
    }
    return null;
  }

  static String? fideId(String text) {
    final value = text.trim();
    if (value.isEmpty) return null;
    final id = int.tryParse(value);
    return id == null || id <= 0 ? 'Enter the number only' : null;
  }
}

/// The values in the player form, as typed.
///
/// Turns a [Player] into form values ([PlayerFormValues.of]) and back
/// ([toPlayer]).
@immutable
class PlayerFormValues {
  const PlayerFormValues({
    this.firstName = '',
    this.lastName = '',
    this.rating = '',
    this.title,
    this.federation = '',
    this.birthYear = '',
    this.club = '',
    this.fideId = '',
  });

  /// The values of [player], or empty values for a new player.
  factory PlayerFormValues.of(Player? player) => player == null
      ? const PlayerFormValues()
      : PlayerFormValues(
          firstName: player.firstName,
          lastName: player.lastName,
          rating: player.rating?.toString() ?? '',
          title: player.title,
          federation: player.federation ?? '',
          birthYear: player.birthYear?.toString() ?? '',
          club: player.club ?? '',
          fideId: player.fideId?.toString() ?? '',
        );

  final String firstName;
  final String lastName;
  final String rating;
  final ChessTitle? title;
  final String federation;
  final String birthYear;
  final String club;
  final String fideId;

  /// The player with these values: [original] with its fields replaced, or a
  /// new player created at [now] (UTC) if [original] is null.
  ///
  /// Text is trimmed, empty optional fields become null and the federation
  /// is upper-cased. Check the values with [PlayerFieldRules] first.
  Player toPlayer({Player? original, required DateTime now}) {
    final base =
        original ??
        Player(
          id: newId(),
          createdAt: now,
          updatedAt: now,
          firstName: '',
          lastName: '',
        );
    return base.copyWith(
      firstName: firstName.trim(),
      lastName: lastName.trim(),
      rating: _int(rating),
      title: title,
      federation: _text(federation)?.toUpperCase(),
      birthYear: _int(birthYear),
      club: _text(club),
      fideId: _int(fideId),
    );
  }

  static String? _text(String value) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  static int? _int(String value) => int.tryParse(value.trim());
}
