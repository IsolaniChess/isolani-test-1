import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isolani/app.dart';
import 'package:isolani/core/data/data.dart';
import 'package:isolani/core/data/database/app_database.dart';
import 'package:isolani/core/routing/app_router.dart';
import 'package:isolani/core/ui/window_title.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/data/test_database.dart';

class _NoopWindowTitleService implements WindowTitleService {
  @override
  Future<void> setTitle(String title) async {}
}

void main() {
  late AppDatabase db;
  late ProviderContainer container;

  setUp(() => db = openTestDatabase());

  /// Starts the app on the Settings page, backed by the in-memory [db].
  Future<void> pumpSettings(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(1200, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        windowTitleServiceProvider.overrideWithValue(_NoopWindowTitleService()),
      ],
    );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const IsolaniApp(),
      ),
    );
    container.read(appRouterProvider).go('/settings');
    await tester.pumpAndSettle();
  }

  // Unmount and dispose the providers first so the database's stream queries
  // are cancelled, then close the database. Drift finishes closing on a timer,
  // so pump while it does.
  Future<void> tearDownApp(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    container.dispose();
    var closed = false;
    unawaited(db.close().then((_) => closed = true));
    for (var i = 0; !closed && i < 100; i++) {
      await tester.pump(const Duration(milliseconds: 10));
    }
    expect(closed, isTrue, reason: 'database did not close');
  }

  testWidgets('Settings shows developer tools with live counts', (
    tester,
  ) async {
    await pumpSettings(tester);

    expect(find.text('Developer tools'), findsOneWidget);
    expect(
      find.text('Local database: 0 players · 0 tournaments'),
      findsOneWidget,
    );

    await tearDownApp(tester);
  });

  testWidgets('Reset to demo data asks first, then loads demo data', (
    tester,
  ) async {
    await pumpSettings(tester);

    await tester.tap(find.text('Reset to demo data'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(
      find.text('Local database: 0 players · 0 tournaments'),
      findsOneWidget,
    );

    await tester.tap(find.text('Reset to demo data'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();

    expect(
      find.text('Local database: 30 players · 3 tournaments'),
      findsOneWidget,
    );
    expect(find.text('Demo data loaded'), findsOneWidget);

    await tearDownApp(tester);
  });

  testWidgets('opens the widget showcase', (tester) async {
    await pumpSettings(tester);

    await tester.tap(find.text('Widget showcase'));
    // The showcase has spinners that never settle, so pump a fixed time.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(
      container.read(appRouterProvider).state.uri.path,
      AppRoutes.widgetShowcase,
    );
    expect(find.text('Chess widgets', skipOffstage: false), findsOneWidget);

    await tearDownApp(tester);
  });
}
