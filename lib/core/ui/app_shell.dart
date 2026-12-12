import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'app_section.dart';
import 'app_shortcuts.dart';
import 'sync_status_indicator.dart';
import 'window_title.dart';

/// Windows narrower than this get the compact sidebar.
const sidebarExtendedMinWidth = 1000.0;

/// The desktop layout every page sits in: sidebar navigation, app-wide
/// keyboard shortcuts and the native window title.
class AppShell extends StatelessWidget {
  const AppShell({
    super.key,
    required this.location,
    this.tournamentId,
    required this.child,
  });

  /// Location of the page shown, used to highlight its section.
  final String location;

  /// Id of the tournament being viewed, if any.
  final String? tournamentId;

  /// The page.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final platform = defaultTargetPlatform;
    final shortcuts = appShortcuts(platform);
    final selected = AppSection.forLocation(location);

    return WindowTitleUpdater(
      tournamentId: tournamentId,
      child: Shortcuts(
        shortcuts: shortcuts,
        child: Actions(
          actions: {
            GoToSectionIntent: CallbackAction<GoToSectionIntent>(
              onInvoke: (intent) {
                context.go(intent.section.path);
                return null;
              },
            ),
            NewItemIntent: CallbackAction<NewItemIntent>(
              onInvoke: (intent) => _showUnavailable(
                context,
                newItemShortcut(platform),
                'Nothing to create on this page yet.',
              ),
            ),
            SearchIntent: CallbackAction<SearchIntent>(
              onInvoke: (intent) => _showUnavailable(
                context,
                searchShortcut(platform),
                'Nothing to search on this page yet.',
              ),
            ),
          },
          // Pages sit in routes whose focus scopes are inside this subtree, so
          // the shortcuts work without a focused widget. A page overrides an
          // intent with its own Actions around its content.
          child: Scaffold(
            body: LayoutBuilder(
              builder: (context, constraints) {
                final extended =
                    constraints.maxWidth >= sidebarExtendedMinWidth;
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Sidebar(
                      selected: selected,
                      extended: extended,
                      platform: platform,
                    ),
                    const VerticalDivider(width: 1, thickness: 1),
                    Expanded(child: child),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  /// Fallback for a shortcut that the current page does not handle.
  Object? _showUnavailable(
    BuildContext context,
    SingleActivator shortcut,
    String message,
  ) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${shortcutLabel(shortcut)}: $message'),
          behavior: SnackBarBehavior.floating,
          width: 400,
        ),
      );
    return null;
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({
    required this.selected,
    required this.extended,
    required this.platform,
  });

  final AppSection? selected;
  final bool extended;
  final TargetPlatform platform;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return NavigationRail(
      extended: extended,
      labelType: extended
          ? NavigationRailLabelType.none
          : NavigationRailLabelType.all,
      minExtendedWidth: 220,
      selectedIndex: selected?.index,
      onDestinationSelected: (index) =>
          context.go(AppSection.values[index].path),
      leading: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.grid_view_rounded, color: theme.colorScheme.primary),
            if (extended) ...[
              const SizedBox(width: 8),
              Text(appName, style: theme.textTheme.titleLarge),
            ],
          ],
        ),
      ),
      // Space reserved for the connectivity/sync status.
      trailing: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: SyncStatusIndicator(extended: extended),
      ),
      trailingAtBottom: true,
      destinations: [
        for (final section in AppSection.values)
          NavigationRailDestination(
            icon: _ShortcutTooltip(
              shortcut: sectionShortcut(section, platform),
              child: Icon(section.icon),
            ),
            selectedIcon: _ShortcutTooltip(
              shortcut: sectionShortcut(section, platform),
              child: Icon(section.selectedIcon),
            ),
            label: Text(section.label),
          ),
      ],
    );
  }
}

class _ShortcutTooltip extends StatelessWidget {
  const _ShortcutTooltip({required this.shortcut, required this.child});

  final SingleActivator shortcut;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Tooltip(message: shortcutLabel(shortcut), child: child);
}
