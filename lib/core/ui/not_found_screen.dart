import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../routing/app_routes.dart';
import 'placeholder_page.dart';

/// Shown for a location that matches no page.
class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key, required this.location});

  /// The location that was not found.
  final String location;

  @override
  Widget build(BuildContext context) {
    return PlaceholderPage(
      title: 'Page not found',
      icon: Icons.search_off,
      message: 'There is no page at $location.',
      actions: [
        FilledButton(
          onPressed: () => context.go(AppRoutes.home),
          child: const Text('Go to dashboard'),
        ),
      ],
    );
  }
}
