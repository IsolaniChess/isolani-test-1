import 'package:json_annotation/json_annotation.dart';

/// Serializes a calendar date (no time of day) as `YYYY-MM-DD`.
///
/// Dates such as a tournament's start date are the same wherever the app runs,
/// so they are stored without a time or time zone. Parsed dates are midnight
/// UTC; only the year, month and day are meaningful.
class DateOnlyConverter implements JsonConverter<DateTime, String> {
  const DateOnlyConverter();

  @override
  DateTime fromJson(String json) {
    final date = DateTime.parse(json);
    return DateTime.utc(date.year, date.month, date.day);
  }

  @override
  String toJson(DateTime object) {
    final year = object.year.toString().padLeft(4, '0');
    final month = object.month.toString().padLeft(2, '0');
    final day = object.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }
}
