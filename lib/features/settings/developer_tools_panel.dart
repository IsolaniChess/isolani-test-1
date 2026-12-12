import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/data/data.dart';
import '../../core/routing/app_routes.dart';
import '../../core/ui/design_system.dart';

/// Whether developer tools are shown: in debug builds only.
const showDeveloperTools = kDebugMode;

/// Live number of players in the local database.
final playerCountProvider = StreamProvider<int>(
  (ref) => ref
      .watch(playerRepositoryProvider)
      .watchAll()
      .map((players) => players.length),
);

/// Live number of tournaments in the local database.
final tournamentCountProvider = StreamProvider<int>(
  (ref) => ref
      .watch(tournamentRepositoryProvider)
      .watchAll()
      .map((tournaments) => tournaments.length),
);

/// Developer tools: live record counts of the local database, a "Reset to
/// demo data" action and a link to the widget showcase.
///
/// For development only: callers show it only when [showDeveloperTools] is
/// true. It is shown on the Settings page.
class DeveloperToolsPanel extends ConsumerWidget {
  const DeveloperToolsPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final players = ref.watch(playerCountProvider);
    final tournaments = ref.watch(tournamentCountProvider);
    final counts = switch ((players, tournaments)) {
      (AsyncData(value: final p), AsyncData(value: final t)) =>
        '$p players · $t tournaments',
      (AsyncError(:final error), _) ||
      (_, AsyncError(:final error)) => 'Database error: $error',
      _ => 'Opening database…',
    };

    return SectionCard(
      title: 'Developer tools',
      subtitle: 'Local database: $counts',
      child: Wrap(
        spacing: Spacing.s,
        runSpacing: Spacing.s,
        children: [
          AppButton.outlined(
            onPressed: () => _resetToDemoData(context, ref),
            icon: Icons.restart_alt,
            label: 'Reset to demo data',
          ),
          AppButton.outlined(
            onPressed: () => context.go(AppRoutes.widgetShowcase),
            icon: Icons.widgets_outlined,
            label: 'Widget showcase',
          ),
        ],
      ),
    );
  }

  Future<void> _resetToDemoData(BuildContext context, WidgetRef ref) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Reset to demo data?',
      message:
          'This permanently deletes all players and tournaments on this '
          'computer and replaces them with demo data.',
      confirmLabel: 'Reset',
      destructive: true,
    );
    if (!confirmed) return;

    await ref.read(demoDataServiceProvider).resetToDemoData();
    if (!context.mounted) return;
    showAppSnackBar(context, 'Demo data loaded', kind: SnackBarKind.success);
  }
}
