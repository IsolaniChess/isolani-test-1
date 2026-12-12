import 'dart:convert';

import 'package:drift/drift.dart';

import '../../models/models.dart';

/// Stores a calendar date (no time of day) as `YYYY-MM-DD` text.
///
/// Uses the same format as the models' JSON ([DateOnlyConverter]), so dates
/// read the same in the database, in exports and in sync payloads.
class DateOnlyColumnConverter extends TypeConverter<DateTime, String> {
  const DateOnlyColumnConverter();

  static const _json = DateOnlyConverter();

  @override
  DateTime fromSql(String fromDb) => _json.fromJson(fromDb);

  @override
  String toSql(DateTime value) => _json.toJson(value);
}

/// Stores a tournament's ordered tiebreaks as a JSON array of enum names,
/// such as `["buchholzCut1","sonnebornBerger"]`.
class TiebreakListConverter extends TypeConverter<List<Tiebreak>, String> {
  const TiebreakListConverter();

  @override
  List<Tiebreak> fromSql(String fromDb) => [
    for (final name in jsonDecode(fromDb) as List<dynamic>)
      Tiebreak.values.byName(name as String),
  ];

  @override
  String toSql(List<Tiebreak> value) =>
      jsonEncode([for (final tiebreak in value) tiebreak.name]);
}
