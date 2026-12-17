import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:isolani/app.dart';
import 'package:isolani/core/data/data.dart';
import 'package:isolani/core/data/tournament_name.dart';
import 'package:isolani/core/routing/app_router.dart';
import 'package:isolani/core/ui/app_shell.dart';
import 'package:isolani/core/ui/app_shortcuts.dart';
import 'package:isolani/core/ui/sync_status_indicator.dart';
import 'package:isolani/core/ui/window_title.dart';
import 'package:material_ui/material_ui.dart';

import 'core/data/test_database.dart';

/// Records the titles set instead of talking to a native window.
class FakeWindowTitleService implements WindowTitleService {
  final titles = <String>[];

  @override
  Future<void> setTitle(String title) async => titles.add(title);
}

void main() {
  late FakeWindowTitleService windowTitles;
  late ProviderContainer container;

  /// Starts the app in a window of [width] × [height] logical pixels.
  Future<void> pumpApp(
    WidgetTester tester, {
    double width = 1200,
    double height = 800,
    String? location,
    Map<String, String> tournamentNames = const {},
  }) async {
    tester.view
      ..physicalSize = Size(width, height)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    windowTitles = FakeWindowTitleService();
    container = ProviderContainer(
      overrides: [
        windowTitleServiceProvider.overrideWithValue(windowTitles),
        // Settings shows the developer tools in debug builds, which read the
        // database: use an in-memory one, never the real app-data file.
        appDatabaseProvider.overrideWith((ref) {
          final db = openTestDatabase();
          ref.onDispose(db.close);
          return db;
        }),
        tournamentNameProvider.overrideWith(
          (ref, id) async => tournamentNames[id],
        ),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const IsolaniApp(),
      ),
    );
    if (location != null) container.read(appRouterProvider).go(location);
    await tester.pumpAndSettle();
  }

  GoRouter router() => container.read(appRouterProvider);

  NavigationRail rail(WidgetTester tester) =>
      tester.widget<NavigationRail>(find.byType(NavigationRail));

  String pageTitle(WidgetTester tester) {
    final appBar = tester.widget<AppBar>(find.byType(AppBar).last);
    return (appBar.title! as Text).data!;
  }

  Future<void> pressShortcut(
    WidgetTester tester,
    LogicalKeyboardKey key, {
    LogicalKeyboardKey modifier = LogicalKeyboardKey.controlLeft,
  }) async {
    await tester.sendKeyDownEvent(modifier);
    await tester.sendKeyEvent(key);
    await tester.sendKeyUpEvent(modifier);
    await tester.pumpAndSettle();
  }

  testWidgets('starts on the dashboard inside the shell', (tester) async {
    await pumpApp(tester);

    expect(pageTitle(tester), 'Dashboard');
    expect(rail(tester).selectedIndex, 0);
    for (final label in ['Dashboard', 'Tournaments', 'Players', 'Settings']) {
      expect(find.text(label), findsWidgets);
    }
    expect(find.byType(SyncStatusIndicator), findsOneWidget);
    expect(windowTitles.titles.last, 'Isolani');
  });

  testWidgets('sidebar navigates between sections', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.byIcon(Icons.people_outline));
    await tester.pumpAndSettle();
    expect(pageTitle(tester), 'Players');
    expect(rail(tester).selectedIndex, 2);

    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    expect(pageTitle(tester), 'Settings');
    expect(router().state.uri.path, '/settings');
  });

  testWidgets('sidebar is extended on wide windows', (tester) async {
    await pumpApp(tester, width: 1200);

    expect(rail(tester).extended, isTrue);
    expect(find.text('Local only'), findsOneWidget);
  });

  testWidgets('sidebar collapses on narrow windows', (tester) async {
    await pumpApp(tester, width: 800);

    expect(rail(tester).extended, isFalse);
    expect(rail(tester).labelType, NavigationRailLabelType.all);
    expect(find.text('Local only'), findsNothing);
    expect(find.byType(SyncStatusIndicator), findsOneWidget);
  });

  group('on a phone-sized window', () {
    Future<void> pumpPhone(WidgetTester tester, {String? location}) =>
        pumpApp(tester, width: 360, height: 740, location: location);

    testWidgets('uses a bottom navigation bar instead of the sidebar', (
      tester,
    ) async {
      await pumpPhone(tester);

      expect(find.byType(NavigationRail), findsNothing);
      final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
      expect(bar.selectedIndex, 0);

      await tester.tap(find.byIcon(Icons.people_outline));
      await tester.pumpAndSettle();
      expect(pageTitle(tester), 'Players');
      expect(
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        2,
      );
    });

    testWidgets('every section fits without overflowing', (tester) async {
      // Layout overflows are reported as test failures.
      for (final location in [
        '/',
        '/tournaments',
        '/tournaments/abc',
        '/tournaments/abc/rounds/1',
        '/players',
        '/settings',
      ]) {
        await pumpPhone(tester, location: location);
        expect(find.byType(NavigationBar), findsOneWidget, reason: location);
      }
    });

    testWidgets('the not-found page has no bottom navigation bar', (
      tester,
    ) async {
      await pumpPhone(tester, location: '/nope');

      expect(pageTitle(tester), 'Page not found');
      expect(find.byType(NavigationBar), findsNothing);
    });

    testWidgets('the page keeps its state when the window narrows', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(1200, 800)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            windowTitleServiceProvider.overrideWithValue(
              FakeWindowTitleService(),
            ),
          ],
          child: const MaterialApp(
            home: AppShell(
              location: '/players',
              child: Material(child: TextField()),
            ),
          ),
        ),
      );
      await tester.enterText(find.byType(TextField), 'Carlsen');
      expect(find.byType(NavigationRail), findsOneWidget);

      tester.view.physicalSize = const Size(360, 740);
      await tester.pumpAndSettle();
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.text('Carlsen'), findsOneWidget);
    });
  });

  testWidgets('opens a round of a tournament by its location', (tester) async {
    await pumpApp(tester, location: '/tournaments/abc/rounds/3');

    expect(pageTitle(tester), 'Round 3');
    expect(rail(tester).selectedIndex, 1);

    // The tournament page sits below the round, so the page can go back.
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(pageTitle(tester), 'Tournament');
    expect(router().state.uri.path, '/tournaments/abc');
  });

  testWidgets('shows a not-found page for unknown locations', (tester) async {
    await pumpApp(tester, location: '/nope');

    expect(pageTitle(tester), 'Page not found');
    expect(find.text('There is no page at /nope.'), findsOneWidget);
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(rail(tester).selectedIndex, isNull);

    await tester.tap(find.text('Go to dashboard'));
    await tester.pumpAndSettle();
    expect(pageTitle(tester), 'Dashboard');
  });

  testWidgets('shows a not-found page for invalid round numbers', (
    tester,
  ) async {
    for (final round in ['x', '0', '-1']) {
      await pumpApp(tester, location: '/tournaments/abc/rounds/$round');
      expect(pageTitle(tester), 'Page not found', reason: round);
    }
  });

  group('window title', () {
    testWidgets('shows the current tournament', (tester) async {
      await pumpApp(
        tester,
        location: '/tournaments/abc/rounds/2',
        tournamentNames: {'abc': 'Spring Open'},
      );
      expect(windowTitles.titles.last, 'Spring Open – Isolani');

      router().go('/players');
      await tester.pumpAndSettle();
      expect(windowTitles.titles.last, 'Isolani');
    });

    testWidgets('Android recent apps follows the current tournament', (
      tester,
    ) async {
      final taskTitle = find.descendant(
        of: find.byType(WindowTitleUpdater),
        matching: find.byType(Title),
      );
      await pumpApp(
        tester,
        location: '/tournaments/abc',
        tournamentNames: {'abc': 'Spring Open'},
      );
      expect(tester.widget<Title>(taskTitle).title, 'Spring Open – Isolani');

      router().go('/players');
      await tester.pumpAndSettle();
      expect(tester.widget<Title>(taskTitle).title, appName);
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));

    testWidgets('falls back to the id when the name is unknown', (
      tester,
    ) async {
      await pumpApp(tester, location: '/tournaments/abc');
      expect(windowTitles.titles.last, 'Tournament abc – Isolani');
    });
  });

  group('keyboard shortcuts', () {
    testWidgets('Ctrl+number opens a section', (tester) async {
      await pumpApp(tester);

      await pressShortcut(tester, LogicalKeyboardKey.digit2);
      expect(pageTitle(tester), 'Tournaments');

      await pressShortcut(tester, LogicalKeyboardKey.digit4);
      expect(pageTitle(tester), 'Settings');

      await pressShortcut(tester, LogicalKeyboardKey.digit1);
      expect(pageTitle(tester), 'Dashboard');
    });

    testWidgets('Cmd+number opens a section on macOS', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      await pumpApp(tester);

      await pressShortcut(
        tester,
        LogicalKeyboardKey.digit3,
        modifier: LogicalKeyboardKey.metaLeft,
      );
      expect(pageTitle(tester), 'Players');
      debugDefaultTargetPlatformOverride = null;
    });

    testWidgets('Ctrl+N and Ctrl+F fall back to a message', (tester) async {
      await pumpApp(tester);

      await pressShortcut(tester, LogicalKeyboardKey.keyN);
      expect(
        find.text('Ctrl+N: Nothing to create on this page yet.'),
        findsOneWidget,
      );

      await pressShortcut(tester, LogicalKeyboardKey.keyF);
      expect(
        find.text('Ctrl+F: Nothing to search on this page yet.'),
        findsOneWidget,
      );
    });

    testWidgets('a page can handle a shortcut itself', (tester) async {
      var created = 0;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            windowTitleServiceProvider.overrideWithValue(
              FakeWindowTitleService(),
            ),
          ],
          child: MaterialApp(
            home: AppShell(
              location: '/tournaments',
              child: Actions(
                actions: {
                  NewItemIntent: CallbackAction<NewItemIntent>(
                    onInvoke: (_) => created++,
                  ),
                },
                child: const Focus(autofocus: true, child: Text('Page')),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await pressShortcut(tester, LogicalKeyboardKey.keyN);
      expect(created, 1);
      expect(find.byType(SnackBar), findsNothing);
    });
  });
}
