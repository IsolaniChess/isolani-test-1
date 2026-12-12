import 'package:flutter_test/flutter_test.dart';
import 'package:isolani/core/models/models.dart';

import 'json_round_trip.dart';

void main() {
  final full = Tournament(
    id: newId(),
    createdAt: created,
    updatedAt: updated,
    deletedAt: deleted,
    name: 'Spring Open 2026',
    location: 'Bergen',
    startDate: DateTime.utc(2026, 4, 10),
    endDate: DateTime.utc(2026, 4, 12),
    format: TournamentFormat.roundRobin,
    numberOfRounds: 7,
    timeControl: '90+30',
    scoring: const Scoring(win: 3, draw: 1, loss: 0, bye: 1),
    tiebreaks: const [
      Tiebreak.directEncounter,
      Tiebreak.sonnebornBerger,
      Tiebreak.koya,
    ],
    status: TournamentStatus.inProgress,
  );

  Tournament minimal() => Tournament(
    id: newId(),
    createdAt: created,
    updatedAt: updated,
    name: 'Club night',
    numberOfRounds: 5,
  );

  test('round-trips through JSON with every field set', () {
    expect(Tournament.fromJson(throughJsonString(full.toJson())), full);
  });

  test('round-trips through JSON with only required fields', () {
    final tournament = minimal();

    expect(
      Tournament.fromJson(throughJsonString(tournament.toJson())),
      tournament,
    );
  });

  test('new tournaments are Swiss drafts with classic scoring', () {
    final tournament = minimal();

    expect(tournament.format, TournamentFormat.swiss);
    expect(tournament.status, TournamentStatus.draft);
    expect(tournament.scoring, const Scoring(win: 1, draw: 0.5, loss: 0));
    expect(tournament.tiebreaks, isEmpty);
  });

  test('missing optional fields in JSON get their defaults', () {
    final json = minimal().toJson()
      ..remove('format')
      ..remove('scoring')
      ..remove('tiebreaks')
      ..remove('status');

    final parsed = Tournament.fromJson(json);

    expect(parsed.format, TournamentFormat.swiss);
    expect(parsed.scoring, const Scoring());
    expect(parsed.tiebreaks, isEmpty);
    expect(parsed.status, TournamentStatus.draft);
  });

  test('dates are stored without a time', () {
    final json = full.toJson();

    expect(json['startDate'], '2026-04-10');
    expect(json['endDate'], '2026-04-12');
  });

  test('scoring is stored as a nested map', () {
    expect(full.toJson()['scoring'], {
      'win': 3.0,
      'draw': 1.0,
      'loss': 0.0,
      'bye': 1.0,
    });
  });

  test('tiebreaks keep their order', () {
    expect(full.toJson()['tiebreaks'], [
      'directEncounter',
      'sonnebornBerger',
      'koya',
    ]);
  });

  test('every format, status and tiebreak round-trips', () {
    for (final format in TournamentFormat.values) {
      for (final status in TournamentStatus.values) {
        final tournament = full.copyWith(
          format: format,
          status: status,
          tiebreaks: Tiebreak.values,
        );
        expect(
          Tournament.fromJson(throughJsonString(tournament.toJson())),
          tournament,
        );
      }
    }
  });

  test('tiebreaks cannot be changed in place', () {
    expect(() => full.tiebreaks.add(Tiebreak.buchholz), throwsUnsupportedError);
  });

  test('rejects an unknown status', () {
    final json = full.toJson()..['status'] = 'paused';

    expect(() => Tournament.fromJson(json), throwsArgumentError);
  });

  test('rejects zero rounds', () {
    expect(() => full.copyWith(numberOfRounds: 0), throwsAssertionError);
  });

  test('rejects an end date before the start date', () {
    expect(
      () => full.copyWith(endDate: DateTime.utc(2026, 4, 9)),
      throwsAssertionError,
    );
  });

  test('a one-day tournament is allowed', () {
    final oneDay = full.copyWith(endDate: full.startDate);

    expect(oneDay.endDate, oneDay.startDate);
  });
}
