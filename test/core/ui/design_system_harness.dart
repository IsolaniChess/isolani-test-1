import 'package:flutter_test/flutter_test.dart';
import 'package:isolani/core/ui/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Pumps [child] on a page of the app theme in [brightness].
Future<void> pumpInApp(
  WidgetTester tester,
  Widget child, {
  Brightness brightness = Brightness.light,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: buildAppTheme(brightness),
      home: Scaffold(body: child),
    ),
  );
}
