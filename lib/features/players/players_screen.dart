import 'package:material_ui/material_ui.dart';

import '../../core/ui/placeholder_page.dart';

/// The player database. A placeholder until players can be added.
class PlayersScreen extends StatelessWidget {
  const PlayersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderPage(
      title: 'Players',
      icon: Icons.people_outline,
      message: 'Players you have entered will be listed here.',
    );
  }
}
