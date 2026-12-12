import 'package:flutter_test/flutter_test.dart';
import 'package:isolani/core/models/models.dart';

import 'json_round_trip.dart';

void main() {
  final full = Player(
    id: '0195a3c4-7b2e-7d10-9f3a-2b8c4d5e6f70',
    createdAt: created,
    updatedAt: updated,
    deletedAt: deleted,
    firstName: 'Magnhild',
    lastName: 'Testesen',
    rating: 2412,
    title: ChessTitle.womanGrandmaster,
    federation: 'NOR',
    birthYear: 1994,
    club: 'Fjordby Sjakklubb',
    fideId: 1234567,
  );

  test('round-trips through JSON with every field set', () {
    expect(Player.fromJson(throughJsonString(full.toJson())), full);
  });

  test('round-trips through JSON with only required fields', () {
    final minimal = Player(
      id: newId(),
      createdAt: created,
      updatedAt: updated,
      firstName: 'Ola',
      lastName: 'Nordmann',
    );

    expect(Player.fromJson(throughJsonString(minimal.toJson())), minimal);
  });

  test('stores the title by enum name', () {
    expect(full.toJson()['title'], 'womanGrandmaster');
  });

  test('rejects an unknown title', () {
    final json = full.toJson()..['title'] = 'grandWizard';

    expect(() => Player.fromJson(json), throwsArgumentError);
  });

  test('every title round-trips', () {
    for (final title in ChessTitle.values) {
      final player = full.copyWith(title: title);
      expect(Player.fromJson(throughJsonString(player.toJson())), player);
    }
  });

  test('displayName is "Last, First"', () {
    expect(full.displayName, 'Testesen, Magnhild');
  });

  test('title abbreviations', () {
    expect(ChessTitle.grandmaster.abbreviation, 'GM');
    expect(ChessTitle.womanCandidateMaster.abbreviation, 'WCM');
  });
}
