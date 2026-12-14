import 'package:material_ui/material_ui.dart';

import '../theme/spacing.dart';

/// A dialog with a title, content and buttons, sized for desktop: never
/// wider than [maxWidth].
class AppDialog extends StatelessWidget {
  const AppDialog({
    super.key,
    required this.title,
    required this.content,
    required this.actions,
    this.leadingAction,
    this.icon,
    this.maxWidth = 480,
  });

  final String title;
  final Widget content;

  /// Buttons at the bottom; the main action goes last.
  final List<Widget> actions;

  /// A button on the left, apart from [actions], such as Delete in an edit
  /// dialog.
  final Widget? leadingAction;

  final IconData? icon;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final icon = this.icon;
    final leadingAction = this.leadingAction;

    return AlertDialog(
      icon: icon == null ? null : Icon(icon),
      title: Text(title),
      content: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: content,
      ),
      actionsPadding: const EdgeInsets.fromLTRB(
        Spacing.xl,
        0,
        Spacing.xl,
        Spacing.l,
      ),
      actionsAlignment: leadingAction == null
          ? null
          : MainAxisAlignment.spaceBetween,
      actions: leadingAction == null
          ? actions
          : [
              leadingAction,
              Row(
                mainAxisSize: MainAxisSize.min,
                spacing: Spacing.s,
                children: actions,
              ),
            ],
    );
  }
}

/// Asks the user to confirm an action. Returns true if they confirmed, false
/// if they cancelled or dismissed the dialog.
///
/// Set [destructive] for actions that delete or discard data: the confirm
/// button is then red.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  String cancelLabel = 'Cancel',
  bool destructive = false,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) {
      final scheme = Theme.of(context).colorScheme;
      return AppDialog(
        icon: destructive ? Icons.warning_amber_rounded : null,
        title: title,
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(cancelLabel),
          ),
          FilledButton(
            autofocus: true,
            style: destructive
                ? FilledButton.styleFrom(
                    backgroundColor: scheme.error,
                    foregroundColor: scheme.onError,
                  )
                : null,
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(confirmLabel),
          ),
        ],
      );
    },
  );
  return confirmed ?? false;
}
