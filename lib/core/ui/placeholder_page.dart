import 'package:material_ui/material_ui.dart';

import 'widgets/state_views.dart';

/// A page whose real content is still to be built: a title bar and a short
/// note in the middle.
class PlaceholderPage extends StatelessWidget {
  const PlaceholderPage({
    super.key,
    required this.title,
    required this.icon,
    required this.message,
    this.actions = const [],
  });

  /// Page title.
  final String title;

  /// Large icon above the message.
  final IconData icon;

  /// What the page will show.
  final String message;

  /// Buttons below the message.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: EmptyState(icon: icon, title: message, actions: actions),
    );
  }
}
