/// Route paths used across the app.
///
/// Use the helpers to build locations with parameters instead of writing
/// paths by hand, so a route can move without breaking its callers.
abstract final class AppRoutes {
  /// Dashboard (home).
  static const home = '/';

  /// List of tournaments.
  static const tournaments = '/tournaments';

  /// List of players.
  static const players = '/players';

  /// App settings.
  static const settings = '/settings';

  /// Showcase of the shared widgets, for development.
  static const widgetShowcase = '$settings/widgets';

  /// Detail page of the tournament with [id].
  static String tournament(String id) =>
      '$tournaments/${Uri.encodeComponent(id)}';

  /// Page of round [round] (counted from 1) of the tournament with [id].
  static String round(String id, int round) {
    assert(round > 0, 'Rounds are counted from 1');
    return '${tournament(id)}/rounds/$round';
  }
}

/// Path parameter names used by the routes.
abstract final class RouteParams {
  /// The id of a tournament.
  static const tournamentId = 'tournamentId';

  /// The number of a round, counted from 1.
  static const round = 'round';
}
