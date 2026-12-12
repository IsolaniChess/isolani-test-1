import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/home/home_screen.dart';
import '../../features/players/players_screen.dart';
import '../../features/rounds/round_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/showcase/widget_showcase_screen.dart';
import '../../features/tournaments/tournament_detail_screen.dart';
import '../../features/tournaments/tournaments_screen.dart';
import '../ui/app_shell.dart';
import '../ui/not_found_screen.dart';
import 'app_routes.dart';

export 'app_routes.dart';

/// The app's router: every page sits inside the desktop [AppShell].
final appRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: AppRoutes.home,
    routes: [
      ShellRoute(
        builder: (context, state, child) => AppShell(
          location: state.uri.path,
          tournamentId: state.pathParameters[RouteParams.tournamentId],
          child: child,
        ),
        routes: [
          GoRoute(
            path: AppRoutes.home,
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: AppRoutes.tournaments,
            builder: (context, state) => const TournamentsScreen(),
            routes: [
              GoRoute(
                path: ':${RouteParams.tournamentId}',
                builder: (context, state) => TournamentDetailScreen(
                  tournamentId: state.pathParameters[RouteParams.tournamentId]!,
                ),
                routes: [
                  GoRoute(
                    path: 'rounds/:${RouteParams.round}',
                    builder: (context, state) {
                      final round = int.tryParse(
                        state.pathParameters[RouteParams.round]!,
                      );
                      if (round == null || round < 1) {
                        return NotFoundScreen(location: state.uri.path);
                      }
                      return RoundScreen(
                        tournamentId:
                            state.pathParameters[RouteParams.tournamentId]!,
                        round: round,
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
          GoRoute(
            path: AppRoutes.players,
            builder: (context, state) => const PlayersScreen(),
          ),
          GoRoute(
            path: AppRoutes.settings,
            builder: (context, state) => const SettingsScreen(),
            routes: [
              GoRoute(
                path: 'widgets',
                builder: (context, state) => const WidgetShowcaseScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
    // Unknown locations never reach the shell route, so wrap the page here to
    // keep the navigation around it.
    errorBuilder: (context, state) => AppShell(
      location: state.uri.path,
      child: NotFoundScreen(location: state.uri.path),
    ),
  );
  ref.onDispose(router.dispose);
  return router;
});
