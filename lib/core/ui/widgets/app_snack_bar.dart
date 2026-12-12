import 'package:material_ui/material_ui.dart';

import '../theme/spacing.dart';

/// What a snackbar reports, which sets its icon and color.
enum SnackBarKind { info, success, error }

/// Shows a short message at the bottom of the window, replacing any message
/// that is still showing.
///
/// Pass [actionLabel] and [onAction] to offer an action such as Undo.
void showAppSnackBar(
  BuildContext context,
  String message, {
  SnackBarKind kind = SnackBarKind.info,
  String? actionLabel,
  VoidCallback? onAction,
}) {
  assert(
    (actionLabel == null) == (onAction == null),
    'Pass both actionLabel and onAction, or neither',
  );
  final scheme = Theme.of(context).colorScheme;
  final (icon, background, foreground) = switch (kind) {
    SnackBarKind.info => (null, null, null),
    SnackBarKind.success => (
      Icons.check_circle_outline,
      null,
      scheme.onInverseSurface,
    ),
    SnackBarKind.error => (
      Icons.error_outline,
      scheme.errorContainer,
      scheme.onErrorContainer,
    ),
  };

  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        backgroundColor: background,
        duration: kind == SnackBarKind.error
            ? const Duration(seconds: 8)
            : const Duration(seconds: 4),
        content: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, size: 20, color: foreground),
              const SizedBox(width: Spacing.m),
            ],
            Expanded(
              child: Text(message, style: TextStyle(color: foreground)),
            ),
          ],
        ),
        action: actionLabel == null || onAction == null
            ? null
            : SnackBarAction(label: actionLabel, onPressed: onAction),
      ),
    );
}
