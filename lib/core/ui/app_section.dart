import 'package:material_ui/material_ui.dart';

import '../routing/app_routes.dart';

/// The top-level sections shown in the sidebar, in sidebar order.
enum AppSection {
  dashboard(
    label: 'Dashboard',
    path: AppRoutes.home,
    icon: Icons.dashboard_outlined,
    selectedIcon: Icons.dashboard,
  ),
  tournaments(
    label: 'Tournaments',
    path: AppRoutes.tournaments,
    icon: Icons.emoji_events_outlined,
    selectedIcon: Icons.emoji_events,
  ),
  players(
    label: 'Players',
    path: AppRoutes.players,
    icon: Icons.people_outline,
    selectedIcon: Icons.people,
  ),
  settings(
    label: 'Settings',
    path: AppRoutes.settings,
    icon: Icons.settings_outlined,
    selectedIcon: Icons.settings,
  );

  const AppSection({
    required this.label,
    required this.path,
    required this.icon,
    required this.selectedIcon,
  });

  /// Name shown in the sidebar.
  final String label;

  /// Location the section opens at.
  final String path;

  /// Sidebar icon.
  final IconData icon;

  /// Sidebar icon while the section is selected.
  final IconData selectedIcon;

  /// The section that [location] belongs to, or `null` if it belongs to none
  /// (such as an unknown page).
  static AppSection? forLocation(String location) {
    final path = Uri.parse(location).path;
    if (path == AppRoutes.home) return dashboard;
    for (final section in values) {
      if (section == dashboard) continue;
      if (path == section.path || path.startsWith('${section.path}/')) {
        return section;
      }
    }
    return null;
  }
}
