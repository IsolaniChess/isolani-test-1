import 'package:material_ui/material_ui.dart';

/// Connectivity and sync status, shown at the bottom of the sidebar.
///
/// A placeholder for now: there is no sync yet, so all data stays on this
/// computer. Sync (milestone M4) fills this in.
class SyncStatusIndicator extends StatelessWidget {
  const SyncStatusIndicator({super.key, required this.extended});

  /// Whether to show a text label next to the icon.
  final bool extended;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;
    const label = 'Local only';

    return Tooltip(
      message: 'Data is stored on this computer only. Sync comes later.',
      child: Semantics(
        label: 'Sync status: $label',
        child: ExcludeSemantics(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.cloud_off_outlined, size: 20, color: color),
              if (extended) ...[
                const SizedBox(width: 8),
                Text(
                  label,
                  style: theme.textTheme.labelMedium?.copyWith(color: color),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
