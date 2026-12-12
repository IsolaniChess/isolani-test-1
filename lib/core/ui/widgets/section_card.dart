import 'package:material_ui/material_ui.dart';

import '../theme/spacing.dart';

/// A card that groups related content under a title, such as "Players" on a
/// tournament page. Actions sit on the right of the title.
class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    this.title,
    this.subtitle,
    this.actions = const [],
    this.padding = const EdgeInsets.all(Spacing.l),
    required this.child,
  });

  final String? title;
  final String? subtitle;

  /// Buttons next to the title.
  final List<Widget> actions;

  /// Padding around [child].
  final EdgeInsetsGeometry padding;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final title = this.title;
    final subtitle = this.subtitle;
    final hasHeader = title != null || actions.isNotEmpty;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (hasHeader)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Spacing.l,
                Spacing.m,
                Spacing.m,
                0,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (title != null)
                          Text(title, style: theme.textTheme.titleMedium),
                        if (subtitle != null)
                          Text(
                            subtitle,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                  ...actions,
                ],
              ),
            ),
          Padding(padding: padding, child: child),
        ],
      ),
    );
  }
}
