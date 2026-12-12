import 'package:flutter_test/flutter_test.dart';
import 'package:isolani/core/models/models.dart';

import 'json_round_trip.dart';

void main() {
  group('newId', () {
    test('returns a version 7 UUID', () {
      final id = newId();

      expect(
        id,
        matches(
          RegExp(
            r'^[0-9a-f]{8}-[0-9a-f]{4}-7[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
          ),
        ),
      );
    });

    test('returns a different id each time', () {
      final ids = {for (var i = 0; i < 1000; i++) newId()};

      expect(ids, hasLength(1000));
    });
  });

  group('sync metadata', () {
    Player player({DateTime? deletedAt}) => Player(
      id: newId(),
      createdAt: created,
      updatedAt: updated,
      deletedAt: deletedAt,
      firstName: 'Ada',
      lastName: 'Example',
    );

    test('a record without deletedAt is live', () {
      expect(player().isDeleted, isFalse);
    });

    test('a record with deletedAt is soft-deleted', () {
      expect(player(deletedAt: deleted).isDeleted, isTrue);
    });

    test('soft delete is a copy with deletedAt and updatedAt set', () {
      final live = player();
      final removed = live.copyWith(deletedAt: deleted, updatedAt: deleted);

      expect(removed.isDeleted, isTrue);
      expect(removed.id, live.id);
      expect(live.isDeleted, isFalse, reason: 'models are immutable');
    });

    test('timestamps serialize as UTC ISO 8601 strings', () {
      final json = player(deletedAt: deleted).toJson();

      expect(json['createdAt'], '2026-03-01T09:30:00.000Z');
      expect(json['updatedAt'], '2026-03-02T18:05:12.345Z');
      expect(json['deletedAt'], '2026-03-03T07:00:00.000Z');
    });

    test('timestamps parse back as UTC', () {
      final parsed = Player.fromJson(
        throughJsonString(player(deletedAt: deleted).toJson()),
      );

      expect(parsed.createdAt.isUtc, isTrue);
      expect(parsed.updatedAt.isUtc, isTrue);
      expect(parsed.deletedAt!.isUtc, isTrue);
    });

    test('local timestamps are rejected', () {
      expect(
        () => Player(
          id: newId(),
          createdAt: DateTime(2026, 3, 1),
          updatedAt: updated,
          firstName: 'Ada',
          lastName: 'Example',
        ),
        throwsAssertionError,
      );
      expect(
        () => player(deletedAt: DateTime(2026, 3, 3)),
        throwsAssertionError,
      );
    });
  });

  group('DateOnlyConverter', () {
    const converter = DateOnlyConverter();

    test('writes YYYY-MM-DD', () {
      expect(converter.toJson(DateTime.utc(2026, 7, 4)), '2026-07-04');
      expect(converter.toJson(DateTime(2026, 12, 31, 23, 59)), '2026-12-31');
    });

    test('reads midnight UTC', () {
      expect(converter.fromJson('2026-07-04'), DateTime.utc(2026, 7, 4));
    });
  });
}
