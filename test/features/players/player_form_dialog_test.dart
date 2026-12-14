import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isolani/core/data/data.dart';
import 'package:isolani/core/models/models.dart';
import 'package:isolani/core/ui/design_system.dart';
import 'package:isolani/features/players/player_form_dialog.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/data/test_database.dart';

/// The app's data layer on an in-memory database, with a fixed clock.
ProviderContainer _container() {
  final clock = FakeClock();
  final container = ProviderContainer(
    overrides: [
      clockProvider.overrideWithValue(clock.call),
      appDatabaseProvider.overrideWith((ref) {
        final db = openTestDatabase();
        ref.onDispose(db.close);
        return db;
      }),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

/// Opens the form for [player] and returns a function that gives what the
/// dialog returned once it has closed.
Future<PlayerFormResult? Function()> _open(
  WidgetTester tester,
  ProviderContainer container, {
  Player? player,
}) async {
  tester.view
    ..physicalSize = const Size(1200, 800)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  PlayerFormResult? result;
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: buildAppTheme(Brightness.light),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async =>
                  result = await showPlayerFormDialog(context, player: player),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Open'));
  await tester.pumpAndSettle();
  return () => result;
}

Finder _field(String label) => find.widgetWithText(TextField, label);

Future<List<Player>> _players(ProviderContainer container) =>
    container.read(playerRepositoryProvider).watchAll().first;

void main() {
  testWidgets('adds a player', (tester) async {
    final container = _container();
    final result = await _open(tester, container);

    expect(find.text('Add player'), findsWidgets);
    expect(find.text('Delete'), findsNothing);

    await tester.enterText(_field('First name *'), 'Magnus');
    await tester.enterText(_field('Last name *'), 'Carlsen');
    await tester.enterText(_field('Rating'), '2830');
    await tester.enterText(_field('Federation'), 'nor');
    await tester.enterText(_field('Birth year'), '1990');
    await tester.enterText(_field('Club'), 'Offerspill');
    await tester.tap(find.text('No title'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('GM – Grandmaster').last);
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(AppButton, 'Add player'));
    await tester.pumpAndSettle();

    expect(find.byType(PlayerFormDialog), findsNothing);
    final saved = (await tester.runAsync(() => _players(container)))!.single;
    expect(saved.displayName, 'Carlsen, Magnus');
    expect(saved.rating, 2830);
    expect(saved.federation, 'NOR');
    expect(saved.birthYear, 1990);
    expect(saved.club, 'Offerspill');
    expect(saved.title, ChessTitle.grandmaster);
    expect(result(), (action: PlayerFormAction.created, player: saved));
  });

  testWidgets('Enter in a field saves', (tester) async {
    final container = _container();
    final result = await _open(tester, container);

    await tester.enterText(_field('First name *'), 'Kari');
    await tester.enterText(_field('Last name *'), 'Berg');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(result()?.action, PlayerFormAction.created);
    expect(
      (await tester.runAsync(() => _players(container)))!.single.displayName,
      'Berg, Kari',
    );
  });

  testWidgets('shows errors and does not save invalid input', (tester) async {
    final container = _container();
    await _open(tester, container);

    await tester.enterText(_field('Rating'), '3500');
    await tester.enterText(_field('Federation'), 'NO');
    await tester.enterText(_field('Birth year'), '1800');
    await tester.tap(find.widgetWithText(AppButton, 'Add player'));
    await tester.pumpAndSettle();

    expect(find.text('Enter a first name'), findsOneWidget);
    expect(find.text('Enter a last name'), findsOneWidget);
    expect(find.text('Enter a rating from 0 to 3000'), findsOneWidget);
    expect(find.text('Use the three-letter code, such as NOR'), findsOneWidget);
    expect(find.text('Enter a year from 1900 to 2026'), findsOneWidget);
    expect(find.byType(PlayerFormDialog), findsOneWidget);
    expect(await tester.runAsync(() => _players(container)), isEmpty);
  });

  testWidgets('cancel closes without saving', (tester) async {
    final container = _container();
    final result = await _open(tester, container);

    await tester.enterText(_field('First name *'), 'Kari');
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(find.byType(PlayerFormDialog), findsNothing);
    expect(result(), isNull);
    expect(await tester.runAsync(() => _players(container)), isEmpty);
  });

  testWidgets('edits a player', (tester) async {
    final container = _container();
    final original = (await tester.runAsync(
      () => container
          .read(playerRepositoryProvider)
          .save(
            testPlayer(
              firstName: 'Magnus',
              lastName: 'Carlsen',
              rating: 2830,
            ).copyWith(club: 'Offerspill'),
          ),
    ))!;
    final result = await _open(tester, container, player: original);

    expect(find.text('Edit player'), findsOneWidget);
    expect(find.text('2830'), findsOneWidget);

    await tester.enterText(_field('Rating'), '2840');
    await tester.enterText(_field('Club'), '');
    await tester.tap(find.widgetWithText(AppButton, 'Save'));
    await tester.pumpAndSettle();

    final saved = (await tester.runAsync(() => _players(container)))!.single;
    expect(saved.id, original.id);
    expect(saved.createdAt, original.createdAt);
    expect(saved.rating, 2840);
    expect(saved.club, isNull);
    expect(result(), (action: PlayerFormAction.updated, player: saved));
  });

  group('delete', () {
    late ProviderContainer container;
    late Player player;

    Future<void> setUpPlayer(WidgetTester tester) async {
      container = _container();
      player = (await tester.runAsync(
        () => container
            .read(playerRepositoryProvider)
            .save(testPlayer(firstName: 'Kari', lastName: 'Berg')),
      ))!;
    }

    testWidgets('deletes after confirmation', (tester) async {
      await setUpPlayer(tester);
      final result = await _open(tester, container, player: player);

      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(find.text('Delete Berg, Kari?'), findsOneWidget);

      await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
      await tester.pumpAndSettle();

      expect(find.byType(PlayerFormDialog), findsNothing);
      expect(result(), (action: PlayerFormAction.deleted, player: player));
      expect(await tester.runAsync(() => _players(container)), isEmpty);
    });

    testWidgets('keeps the player if the delete is cancelled', (tester) async {
      await setUpPlayer(tester);
      await _open(tester, container, player: player);

      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      // The confirmation sits on top of the form; both have a Cancel button.
      await tester.tap(find.text('Cancel').last);
      await tester.pumpAndSettle();

      expect(find.byType(PlayerFormDialog), findsOneWidget);
      expect(await tester.runAsync(() => _players(container)), [player]);
    });

    testWidgets('is blocked while the player is registered', (tester) async {
      await setUpPlayer(tester);
      await tester.runAsync(() async {
        final tournament = await container
            .read(tournamentRepositoryProvider)
            .save(testTournament(name: 'Fjordby Open'));
        await container
            .read(registrationRepositoryProvider)
            .save(testRegistration(tournament, player));
      });
      await _open(tester, container, player: player);

      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      expect(find.text("Can't delete Berg, Kari"), findsOneWidget);
      expect(find.text('•  Fjordby Open'), findsOneWidget);
      expect(find.text('Delete Berg, Kari?'), findsNothing);

      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(find.byType(PlayerFormDialog), findsOneWidget);
      expect(await tester.runAsync(() => _players(container)), [player]);
    });
  });
}
