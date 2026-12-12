import 'package:material_ui/material_ui.dart';

import '../../core/ui/placeholder_page.dart';

/// List of tournaments. A placeholder until tournaments can be created.
class TournamentsScreen extends StatelessWidget {
  const TournamentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderPage(
      title: 'Tournaments',
      icon: Icons.emoji_events_outlined,
      message: 'Your tournaments will be listed here.',
    );
  }
}
