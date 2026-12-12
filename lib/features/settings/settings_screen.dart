import 'package:material_ui/material_ui.dart';

import '../../core/ui/placeholder_page.dart';

/// App settings. A placeholder until there is something to set.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderPage(
      title: 'Settings',
      icon: Icons.settings_outlined,
      message: 'App settings will show up here.',
    );
  }
}
