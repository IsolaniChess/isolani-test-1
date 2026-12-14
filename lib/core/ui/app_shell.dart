import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'app_section.dart';
import 'app_shortcuts.dart';
import 'sync_status_indicator.dart';
import 'widgets/app_snack_bar.dart';
import 'window_title.dart';

/// Windows narrower than this get the compact sidebar.
const sidebarExtendedMinWidth = 1000.0;

/// Windows narrower than this, such as a phone in portrait, get a bottom
/// navigation bar instead of the sidebar.
const bottomNavigationMaxWidth = 600.0;

/// The layout every page sits in: navigation, app-wide keyboard shortcuts and
/// the native window title.
///
/// Navigation is a sidebar, which collapses on windows narrower than
/// [sidebarExtendedMinWidth]. Windows narrower than
/// [bottomNavigationMaxWidth] (phones) get a bottom navigation bar instead.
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
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final bottomNavigation = width < bottomNavigationMaxWidth;
              final extended = width >= sidebarExtendedMinWidth;
              // The page keeps its place in the tree in both layouts, so it
              // keeps its state when the window is resized across them.
              return Scaffold(
                // Pages have their own app bar, which keeps clear of the
                // status bar; this keeps the rest clear of notches and the
                // home indicator on phones and tablets.
                body: SafeArea(
                  top: false,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (!bottomNavigation) ...[
                        _Sidebar(
                          selected: selected,
                          extended: extended,
                          platform: platform,
                        ),
                        const VerticalDivider(width: 1, thickness: 1),
                      ],
                      Expanded(child: child),
                    ],
                  ),
                ),
                // A page outside the sections (not found) has no destination
                // to select; it links back to the dashboard itself.
                bottomNavigationBar: bottomNavigation && selected != null
                    ? _BottomNavigation(selected: selected)
                    : null,
              );
            },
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
    showAppSnackBar(context, '${shortcutLabel(shortcut)}: $message');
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

/// Navigation for narrow windows, such as phones. There is no room for the
/// sync status here; it shows in the sidebar on wider windows.
class _BottomNavigation extends StatelessWidget {
  const _BottomNavigation({required this.selected});

  final AppSection selected;

  @override
  Widget build(BuildContext context) => NavigationBar(
    selectedIndex: selected.index,
    onDestinationSelected: (index) => context.go(AppSection.values[index].path),
    labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
    destinations: [
      for (final section in AppSection.values)
        NavigationDestination(
          icon: Icon(section.icon),
          selectedIcon: Icon(section.selectedIcon),
          label: section.label,
        ),
    ],
  );
}

class _ShortcutTooltip extends StatelessWidget {
  const _ShortcutTooltip({required this.shortcut, required this.child});

  final SingleActivator shortcut;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Tooltip(message: shortcutLabel(shortcut), child: child);
}
