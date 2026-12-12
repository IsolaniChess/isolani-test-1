import 'package:material_ui/material_ui.dart';

/// Placeholder home screen shown until the tournament dashboard exists.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Isolani', style: textTheme.displayMedium),
            const SizedBox(height: 8),
            Text(
              'Chess tournament management',
              style: textTheme.titleMedium,
            ),
          ],
        ),
      ),
    );
  }
}
