import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/routing/app_routes.dart';
import '../../core/ui/placeholder_page.dart';

/// Overview of one tournament. A placeholder until tournaments are stored.
class TournamentDetailScreen extends StatelessWidget {
  const TournamentDetailScreen({super.key, required this.tournamentId});

  final String tournamentId;

  @override
  Widget build(BuildContext context) {
    return PlaceholderPage(
      title: 'Tournament',
      icon: Icons.emoji_events_outlined,
      message:
          'Settings, players and rounds of tournament $tournamentId will '
          'show up here.',
      actions: [
        OutlinedButton(
          onPressed: () => context.go(AppRoutes.round(tournamentId, 1)),
          child: const Text('Round 1'),
        ),
      ],
    );
  }
}
