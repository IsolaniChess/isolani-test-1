import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isolani/core/data/data.dart';
import 'package:isolani/core/models/models.dart';
import 'package:isolani/core/ui/app_shortcuts.dart';
import 'package:isolani/core/ui/design_system.dart';
import 'package:isolani/features/players/player_form_dialog.dart';
import 'package:isolani/features/players/players_providers.dart';
import 'package:isolani/features/players/players_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/data/test_database.dart';

Player _player(
  String first,
  String last, {
  int? rating,
  String? federation,
  String? club,
  ChessTitle? title,
}) => testPlayer(
  firstName: first,
  lastName: last,
  rating: rating,
).copyWith(federation: federation, club: club, title: title);

final _players = [
  _player(
    'Aryan',
    'Tari',
    rating: 2650,
    federation: 'NOR',
    title: ChessTitle.grandmaster,
  ),
  _player(
    'Magnus',
    'Carlsen',
    rating: 2830,
    federation: 'NOR',
    club: 'Offerspill',
    title: ChessTitle.grandmaster,
  ),
  _player('Kari', 'Berg', club: 'Bergens'),
  _player('Fabiano', 'Caruana', rating: 2800, federation: 'USA'),
];

/// Display names of the shown rows, top to bottom.
List<String> _shownNames(WidgetTester tester) {
  final names = {for (final p in _players) p.displayName};
  return [
    for (final t in tester.widgetList<Text>(find.byType(Text)))
      if (names.contains(t.data)) t.data!,
  ];
}

Future<void> _pump(WidgetTester tester, List<Player> players) async {
  tester.view
    ..physicalSize = const Size(1200, 800)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [playersProvider.overrideWith((ref) => Stream.value(players))],
      child: MaterialApp(
        theme: buildAppTheme(Brightness.light),
        home: Shortcuts(
          shortcuts: appShortcuts(TargetPlatform.windows),
          child: const PlayersScreen(),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _pressShortcut(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
  await tester.sendKeyEvent(key);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows an empty state with an add button', (tester) async {
    await _pump(tester, const []);

    expect(find.text('No players yet'), findsOneWidget);
    expect(find.byType(AppDataTable<Player>), findsNothing);
    // One in the app bar, one in the empty state.
    expect(find.widgetWithText(AppButton, 'Add player'), findsNWidgets(2));

    await tester.tap(find.widgetWithText(AppButton, 'Add player').last);
    await tester.pumpAndSettle();
    expect(find.byType(PlayerFormDialog), findsOneWidget);
    expect(find.text('Add player'), findsWidgets);
  });

  testWidgets('lists every player, sorted by name', (tester) async {
    await _pump(tester, _players);

    expect(_shownNames(tester), [
      'Berg, Kari',
      'Carlsen, Magnus',
      'Caruana, Fabiano',
      'Tari, Aryan',
    ]);
    for (final header in ['Name', 'Title', 'Rating', 'Fed', 'Club']) {
      expect(
        find.descendant(
          of: find.byType(AppDataTable<Player>),
          matching: find.text(header),
        ),
        findsOneWidget,
      );
    }
    expect(find.byType(TitleBadge), findsNWidgets(2));
    expect(find.text('2830'), findsOneWidget);
    expect(find.text('–'), findsOneWidget); // Berg is unrated.
    expect(find.text('USA'), findsOneWidget);
    expect(find.text('Offerspill'), findsOneWidget);
    expect(find.text('4 players'), findsOneWidget);
  });

  testWidgets('sorts by rating, highest first, then lowest first', (
    tester,
  ) async {
    await _pump(tester, _players);

    await tester.tap(find.text('Rating'));
    await tester.pump();
    expect(_shownNames(tester), [
      'Carlsen, Magnus',
      'Caruana, Fabiano',
      'Tari, Aryan',
      'Berg, Kari',
    ]);

    await tester.tap(find.text('Rating'));
    await tester.pump();
    expect(_shownNames(tester).first, 'Berg, Kari');

    await tester.tap(find.text('Name'));
    await tester.pump();
    expect(_shownNames(tester).first, 'Berg, Kari');
  });

  testWidgets('searches by name; Escape clears the search', (tester) async {
    await _pump(tester, _players);

    await tester.enterText(find.byType(TextField), 'car');
    await tester.pump();
    expect(_shownNames(tester), ['Carlsen, Magnus', 'Caruana, Fabiano']);
    expect(find.text('2 of 4 players'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(_shownNames(tester), hasLength(4));
    expect(find.text('4 players'), findsOneWidget);
  });

  testWidgets('shows when nothing matches, and clears the filters', (
    tester,
  ) async {
    await _pump(tester, _players);

    await tester.enterText(find.byType(TextField), 'nobody');
    await tester.pump();
    expect(_shownNames(tester), isEmpty);
    expect(find.text('No players match'), findsOneWidget);

    await tester.tap(find.widgetWithText(AppButton, 'Clear filters').last);
    await tester.pump();
    expect(_shownNames(tester), hasLength(4));
    expect(find.text('No players match'), findsNothing);
  });

  testWidgets('filters by federation and club', (tester) async {
    await _pump(tester, _players);

    await tester.tap(find.text('All federations'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('NOR').last);
    await tester.pumpAndSettle();
    expect(_shownNames(tester), ['Carlsen, Magnus', 'Tari, Aryan']);

    await tester.tap(find.text('All clubs'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Offerspill').last);
    await tester.pumpAndSettle();
    expect(_shownNames(tester), ['Carlsen, Magnus']);
    expect(find.text('1 of 4 players'), findsOneWidget);

    await tester.tap(find.widgetWithText(AppButton, 'Clear filters'));
    await tester.pumpAndSettle();
    expect(_shownNames(tester), hasLength(4));
    expect(find.text('All federations'), findsOneWidget);
    expect(find.text('All clubs'), findsOneWidget);
  });

  testWidgets('Ctrl+F focuses the search and Ctrl+N adds a player', (
    tester,
  ) async {
    await _pump(tester, _players);

    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.focusNode!.hasFocus, isFalse);
    await _pressShortcut(tester, LogicalKeyboardKey.keyF);
    expect(field.focusNode!.hasFocus, isTrue);

    await _pressShortcut(tester, LogicalKeyboardKey.keyN);
    expect(find.byType(PlayerFormDialog), findsOneWidget);
  });

  testWidgets('clicking a player opens it for editing', (tester) async {
    await _pump(tester, _players);

    await tester.tap(find.text('Carlsen, Magnus'));
    await tester.pumpAndSettle();

    expect(find.text('Edit player'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Magnus'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Offerspill'), findsOneWidget);
  });

  testWidgets('shows players from the database as they change', (tester) async {
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWith((ref) {
          final db = openTestDatabase();
          ref.onDispose(db.close);
          return db;
        }),
      ],
    );
    addTearDown(container.dispose);
    final repository = container.read(playerRepositoryProvider);
    await repository.save(_players[1]);

    tester.view
      ..physicalSize = const Size(1200, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: buildAppTheme(Brightness.light),
          home: Shortcuts(
            shortcuts: appShortcuts(TargetPlatform.windows),
            child: const PlayersScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(_shownNames(tester), ['Carlsen, Magnus']);

    await tester.runAsync(() => repository.save(_players[0]));
    await tester.pumpAndSettle();
    expect(_shownNames(tester), ['Carlsen, Magnus', 'Tari, Aryan']);
  });

  testWidgets('adds, then deletes a player with undo', (tester) async {
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWith((ref) {
          final db = openTestDatabase();
          ref.onDispose(db.close);
          return db;
        }),
      ],
    );
    addTearDown(container.dispose);

    tester.view
      ..physicalSize = const Size(1200, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: buildAppTheme(Brightness.light),
          home: const PlayersScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(AppButton, 'Add player').first);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'First name *'),
      'Kari',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Last name *'),
      'Berg',
    );
    await tester.tap(find.widgetWithText(AppButton, 'Add player').last);
    await tester.pumpAndSettle();
    expect(find.text('Added Berg, Kari'), findsOneWidget);
    expect(find.text('Berg, Kari'), findsOneWidget);

    await tester.tap(find.text('Berg, Kari'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Deleted Berg, Kari'), findsOneWidget);
    expect(find.text('No players yet'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Berg, Kari'), findsOneWidget);
  });
}
