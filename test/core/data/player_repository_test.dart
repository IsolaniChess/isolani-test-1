import 'package:flutter_test/flutter_test.dart';
import 'package:isolani/core/data/database/app_database.dart';
import 'package:isolani/core/data/drift/drift_player_repository.dart';
import 'package:isolani/core/models/models.dart';

import 'test_database.dart';

void main() {
  late AppDatabase db;
  late FakeClock clock;
  late DriftPlayerRepository players;

  setUp(() {
    db = openTestDatabase();
    clock = FakeClock();
    players = DriftPlayerRepository(db, clock: clock.call);
  });
  tearDown(() => db.close());

  test('saves and reads back a player with every field set', () async {
    final player = Player(
      id: newId(),
      createdAt: created,
      updatedAt: created,
      firstName: 'Magnhild',
      lastName: 'Testesen',
      rating: 2412,
      title: ChessTitle.womanGrandmaster,
      federation: 'NOR',
      birthYear: 1994,
      club: 'Fjordby Sjakklubb',
      fideId: 1234567,
    );

    final stored = await players.save(player);

    expect(stored, player.copyWith(updatedAt: clock()));
    expect(await players.get(player.id), stored);
  });

  test('save stamps updatedAt and keeps createdAt', () async {
    final player = await players.save(testPlayer());
    clock.advance();

    final renamed = await players.save(player.copyWith(firstName: 'Kari'));

    expect(renamed.createdAt, created);
    expect(renamed.updatedAt, clock());
    expect((await players.get(player.id))!.firstName, 'Kari');
  });

  test('saving a null clears a stored value', () async {
    final player = await players.save(testPlayer(rating: 1800));

    await players.save(player.copyWith(rating: null));

    expect((await players.get(player.id))!.rating, isNull);
  });

  test('watchAll sorts by last name, then first name, ignoring case', () async {
    await players.save(testPlayer(firstName: 'Ola', lastName: 'nordmann'));
    await players.save(testPlayer(firstName: 'Kari', lastName: 'Nordmann'));
    await players.save(testPlayer(firstName: 'Per', lastName: 'Aas'));

    final names = (await players.watchAll().first).map((p) => p.displayName);

    expect(names, ['Aas, Per', 'Nordmann, Kari', 'nordmann, Ola']);
  });

  test('watchAll emits again when players change', () async {
    final first = testPlayer(lastName: 'A');
    final second = testPlayer(lastName: 'B');
    final lastNames = players.watchAll().map(
      (list) => [for (final p in list) p.lastName],
    );

    final expectation = expectLater(
      lastNames,
      emitsInOrder([
        <String>[],
        ['A'],
        ['A', 'B'],
        ['B'],
      ]),
    );
    await pumpEventQueue();
    await players.save(first);
    await pumpEventQueue();
    await players.save(second);
    await pumpEventQueue();
    await players.delete(first.id);

    await expectation;
  });

  test('delete is a soft delete', () async {
    final player = await players.save(testPlayer());
    clock.advance();

    await players.delete(player.id);

    expect(await players.get(player.id), isNull);
    expect(await players.watchAll().first, isEmpty);

    final row = await db.select(db.players).getSingle();
    expect(row.deletedAt, clock());
    expect(row.updatedAt, clock());
  });

  test('watch emits the player, then null once deleted', () async {
    final player = await players.save(testPlayer());

    final expectation = expectLater(
      players.watch(player.id),
      emitsInOrder([player, null]),
    );
    await pumpEventQueue();
    await players.delete(player.id);

    await expectation;
  });

  test('deleting an unknown or deleted player does nothing', () async {
    final player = await players.save(testPlayer());
    await players.delete(player.id);
    final deletedAt = (await db.select(db.players).getSingle()).deletedAt;
    clock.advance();

    await players.delete(player.id);
    await players.delete(newId());

    expect((await db.select(db.players).getSingle()).deletedAt, deletedAt);
  });
}
