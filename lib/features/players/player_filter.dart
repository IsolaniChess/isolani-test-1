import 'package:flutter/foundation.dart';

import '../../core/models/models.dart';

/// What the player list shows: a name search and optional federation and
/// club filters.
@immutable
class PlayerFilter {
  const PlayerFilter({this.search = '', this.federation, this.club});

  /// Text typed in the search field. Every word must appear in the player's
  /// first or last name, ignoring case, so `carl mag` finds Magnus Carlsen.
  final String search;

  /// Only players of this federation, or all if null.
  final String? federation;

  /// Only players of this club, or all if null.
  final String? club;

  /// No search and no filters: every player is shown.
  static const none = PlayerFilter();

  bool get isActive =>
      search.trim().isNotEmpty || federation != null || club != null;

  PlayerFilter withSearch(String search) =>
      PlayerFilter(search: search, federation: federation, club: club);

  PlayerFilter withFederation(String? federation) =>
      PlayerFilter(search: search, federation: federation, club: club);

  PlayerFilter withClub(String? club) =>
      PlayerFilter(search: search, federation: federation, club: club);

  /// Whether [player] passes the search and filters.
  bool matches(Player player) {
    if (federation != null && player.federation != federation) return false;
    if (club != null && player.club != club) return false;
    final words = _words(search);
    if (words.isEmpty) return true;
    final first = player.firstName.toLowerCase();
    final last = player.lastName.toLowerCase();
    return words.every((w) => first.contains(w) || last.contains(w));
  }

  /// The players that pass, in the order given.
  List<Player> apply(List<Player> players) => isActive
      ? [
          for (final p in players)
            if (matches(p)) p,
        ]
      : players;

  static List<String> _words(String text) => [
    for (final word in text.toLowerCase().split(RegExp(r'[\s,]+')))
      if (word.isNotEmpty) word,
  ];

  @override
  bool operator ==(Object other) =>
      other is PlayerFilter &&
      other.search == search &&
      other.federation == federation &&
      other.club == club;

  @override
  int get hashCode => Object.hash(search, federation, club);
}

/// The federations of [players], each once, sorted.
List<String> federationsOf(Iterable<Player> players) =>
    _distinctSorted(players.map((p) => p.federation));

/// The clubs of [players], each once, sorted ignoring case.
List<String> clubsOf(Iterable<Player> players) =>
    _distinctSorted(players.map((p) => p.club));

List<String> _distinctSorted(Iterable<String?> values) {
  final distinct = {
    for (final v in values)
      if (v != null && v.trim().isNotEmpty) v,
  };
  // Values that differ only in case still get a fixed order.
  return distinct.toList()..sort((a, b) {
    final c = compareIgnoringCase(a, b);
    return c != 0 ? c : a.compareTo(b);
  });
}

/// Orders strings alphabetically, ignoring case.
int compareIgnoringCase(String a, String b) =>
    a.toLowerCase().compareTo(b.toLowerCase());

/// Orders players by last name, then first name, ignoring case.
int comparePlayersByName(Player a, Player b) {
  final c = compareIgnoringCase(a.lastName, b.lastName);
  return c != 0 ? c : compareIgnoringCase(a.firstName, b.firstName);
}

/// Orders players by rating, lowest first; unrated players come before
/// everyone, so they end up last when sorting highest first.
int comparePlayersByRating(Player a, Player b) =>
    (a.rating ?? -1).compareTo(b.rating ?? -1);

/// Orders values that may be missing: present values by [compare], missing
/// ones last.
int compareNullsLast<V>(V? a, V? b, int Function(V a, V b) compare) {
  if (a == null) return b == null ? 0 : 1;
  if (b == null) return -1;
  return compare(a, b);
}
