import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:window_manager/window_manager.dart';

import '../data/tournament_name.dart';

/// Name of the app, shown in the window title.
const appName = 'Isolani';

/// Sets the title of the native window.
abstract interface class WindowTitleService {
  Future<void> setTitle(String title);
}

/// [WindowTitleService] for desktop windows, using `window_manager`.
///
/// Call [initialize] before `runApp`.
class NativeWindowTitleService implements WindowTitleService {
  const NativeWindowTitleService();

  /// Connects to the native window.
  static Future<void> initialize() => windowManager.ensureInitialized();

  @override
  Future<void> setTitle(String title) => windowManager.setTitle(title);
}

/// The service that sets the native window title. Tests override it.
final windowTitleServiceProvider = Provider<WindowTitleService>(
  (ref) => const NativeWindowTitleService(),
);

/// Window title for the current page: the tournament first, if there is one.
String windowTitle({String? tournament}) =>
    tournament == null ? appName : '$tournament – $appName';

/// Keeps the native window title in step with the tournament being viewed.
class WindowTitleUpdater extends ConsumerStatefulWidget {
  const WindowTitleUpdater({
    super.key,
    required this.tournamentId,
    required this.child,
  });

  /// Id of the tournament being viewed, if any.
  final String? tournamentId;

  final Widget child;

  @override
  ConsumerState<WindowTitleUpdater> createState() => _WindowTitleUpdaterState();
}

class _WindowTitleUpdaterState extends ConsumerState<WindowTitleUpdater> {
  String? _applied;

  @override
  Widget build(BuildContext context) {
    final id = widget.tournamentId;
    final String? tournament;
    if (id == null) {
      tournament = null;
    } else {
      // Until the name has loaded, or if it is unknown, fall back to the id.
      final name = ref.watch(tournamentNameProvider(id)).value;
      tournament = name ?? 'Tournament $id';
    }
    final title = windowTitle(tournament: tournament);
    if (title != _applied) {
      _applied = title;
      unawaited(ref.read(windowTitleServiceProvider).setTitle(title));
    }
    return widget.child;
  }
}
