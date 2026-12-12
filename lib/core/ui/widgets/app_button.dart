import 'package:material_ui/material_ui.dart';

/// The kinds of [AppButton], from most to least emphasis.
enum AppButtonVariant {
  /// The main action of a page or dialog. At most one per area.
  filled,

  /// A secondary action that still needs to stand out.
  tonal,

  /// A secondary action.
  outlined,

  /// A low-emphasis action, such as Cancel.
  text,

  /// An action that deletes or discards something.
  destructive,
}

/// A button with an optional icon, tooltip and busy state.
///
/// Wraps the Material buttons so every screen uses the same variants. While
/// [busy], it shows a spinner in place of the icon and cannot be pressed.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.tooltip,
    this.busy = false,
    this.variant = AppButtonVariant.filled,
  });

  const AppButton.tonal({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.tooltip,
    this.busy = false,
  }) : variant = AppButtonVariant.tonal;

  const AppButton.outlined({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.tooltip,
    this.busy = false,
  }) : variant = AppButtonVariant.outlined;

  const AppButton.text({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.tooltip,
    this.busy = false,
  }) : variant = AppButtonVariant.text;

  const AppButton.destructive({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.tooltip,
    this.busy = false,
  }) : variant = AppButtonVariant.destructive;

  final String label;

  /// Called when pressed. Null disables the button.
  final VoidCallback? onPressed;

  final IconData? icon;

  /// Shown on hover, such as the keyboard shortcut.
  final String? tooltip;

  /// Whether the action is running: shows a spinner and disables the button.
  final bool busy;

  final AppButtonVariant variant;

  @override
  Widget build(BuildContext context) {
    final onPressed = busy ? null : this.onPressed;
    final Widget? leading = busy
        ? const SizedBox.square(
            dimension: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : icon == null
        ? null
        : Icon(icon);
    final child = Text(label);

    final Widget button = switch (variant) {
      AppButtonVariant.filled =>
        leading == null
            ? FilledButton(onPressed: onPressed, child: child)
            : FilledButton.icon(
                onPressed: onPressed,
                icon: leading,
                label: child,
              ),
      AppButtonVariant.tonal =>
        leading == null
            ? FilledButton.tonal(onPressed: onPressed, child: child)
            : FilledButton.tonalIcon(
                onPressed: onPressed,
                icon: leading,
                label: child,
              ),
      AppButtonVariant.destructive => _destructive(
        context,
        onPressed,
        leading,
        child,
      ),
      AppButtonVariant.outlined =>
        leading == null
            ? OutlinedButton(onPressed: onPressed, child: child)
            : OutlinedButton.icon(
                onPressed: onPressed,
                icon: leading,
                label: child,
              ),
      AppButtonVariant.text =>
        leading == null
            ? TextButton(onPressed: onPressed, child: child)
            : TextButton.icon(
                onPressed: onPressed,
                icon: leading,
                label: child,
              ),
    };

    final tooltip = this.tooltip;
    if (tooltip == null) return button;
    return Tooltip(message: tooltip, child: button);
  }

  Widget _destructive(
    BuildContext context,
    VoidCallback? onPressed,
    Widget? leading,
    Widget child,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final style = FilledButton.styleFrom(
      backgroundColor: scheme.error,
      foregroundColor: scheme.onError,
    );
    return leading == null
        ? FilledButton(onPressed: onPressed, style: style, child: child)
        : FilledButton.icon(
            onPressed: onPressed,
            style: style,
            icon: leading,
            label: child,
          );
  }
}
