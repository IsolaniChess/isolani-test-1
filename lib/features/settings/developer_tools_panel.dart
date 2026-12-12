import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/data/data.dart';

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

/// Developer tools for the local database: live record counts and a
/// "Reset to demo data" action.
///
/// For development only: callers show it only when [showDeveloperTools] is
/// true. It lives on the placeholder home screen until the Settings page
/// exists (#5).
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

    return Card.outlined(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Developer tools',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 4),
            Text('Local database: $counts'),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => _resetToDemoData(context, ref),
              icon: const Icon(Icons.restart_alt),
              label: const Text('Reset to demo data'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _resetToDemoData(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset to demo data?'),
        content: const Text(
          'This permanently deletes all players and tournaments on this '
          'computer and replaces them with demo data.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    await ref.read(demoDataServiceProvider).resetToDemoData();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Demo data loaded')));
  }
}
