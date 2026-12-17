import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:window_manager/window_manager.dart';

import '../data/tournament_name.dart';
import '../platform.dart';

/// Name of the app, shown in the window title.
const appName = 'Isolani';

/// Sets the title of the native window.
abstract interface class WindowTitleService {
  Future<void> setTitle(String title);
}

/// [WindowTitleService] for desktop windows, using `window_manager`.
///
/// Only works on desktop: call [initializeWindowTitle] before `runApp`.
class NativeWindowTitleService implements WindowTitleService {
  const NativeWindowTitleService();

  @override
  Future<void> setTitle(String title) => windowManager.setTitle(title);
}

/// [WindowTitleService] for platforms without a window title (Android, iOS).
/// It does nothing.
class NoWindowTitleService implements WindowTitleService {
  const NoWindowTitleService();

  @override
  Future<void> setTitle(String title) async {}
}

/// The window title service for [platform]: `window_manager` on desktop,
/// nothing on mobile, where `window_manager` has no implementation.
WindowTitleService windowTitleServiceFor(TargetPlatform platform) =>
    isDesktop(platform)
    ? const NativeWindowTitleService()
    : const NoWindowTitleService();

/// Connects to the native window on desktop; does nothing on mobile. Call it
/// before `runApp`.
Future<void> initializeWindowTitle(TargetPlatform platform) async {
  if (isDesktop(platform)) await windowManager.ensureInitialized();
}

/// The service that sets the native window title. Tests override it.
final windowTitleServiceProvider = Provider<WindowTitleService>(
  (ref) => windowTitleServiceFor(defaultTargetPlatform),
);

/// Window title for the current page: the tournament first, if there is one.
String windowTitle({String? tournament}) =>
    tournament == null ? appName : '$tournament – $appName';

/// Keeps the desktop window and Android task titles in step with the tournament.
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
    if (defaultTargetPlatform == TargetPlatform.android) {
      return Title(
        title: title,
        color: Theme.of(context).colorScheme.primary,
        child: widget.child,
      );
    }
    return widget.child;
  }
}
