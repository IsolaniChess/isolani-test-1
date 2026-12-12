import 'package:flutter_test/flutter_test.dart';
import 'package:isolani/core/ui/design_system.dart';
import 'package:isolani/features/showcase/widget_showcase_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> pumpShowcase(
    WidgetTester tester, {
    Brightness brightness = Brightness.light,
  }) async {
    tester.view
      ..physicalSize = const Size(1200, 4000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(brightness),
        home: const WidgetShowcaseScreen(),
      ),
    );
  }

  for (final brightness in Brightness.values) {
    testWidgets('renders every section in $brightness mode', (tester) async {
      await pumpShowcase(tester, brightness: brightness);
      expect(tester.takeException(), isNull);
      for (final section in [
        'Colors',
        'Typography',
        'Buttons',
        'Text fields and dropdowns',
        'Chess widgets',
        'Data table',
        'Snackbars and dialogs',
        'Empty, loading and error states',
      ]) {
        expect(find.text(section), findsOneWidget, reason: section);
      }
    });
  }

  testWidgets('previews the widgets in dark mode', (tester) async {
    await pumpShowcase(tester);
    Brightness previewBrightness() =>
        Theme.of(tester.element(find.text('Chess widgets'))).brightness;

    expect(previewBrightness(), Brightness.light);
    await tester.tap(find.text('Dark'));
    await tester.pump();
    expect(previewBrightness(), Brightness.dark);
    await tester.tap(find.text('System'));
    await tester.pump();
    expect(previewBrightness(), Brightness.light);
  });
}
