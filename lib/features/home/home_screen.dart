import 'package:material_ui/material_ui.dart';

import '../../core/ui/placeholder_page.dart';

/// Dashboard: the home page. A placeholder until there is data to summarize.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderPage(
      title: 'Dashboard',
      icon: Icons.dashboard_outlined,
      message: 'Your current and upcoming tournaments will show up here.',
    );
  }
}
