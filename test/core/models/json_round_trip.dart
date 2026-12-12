import 'dart:convert';

/// Serializes [json] to a JSON string and back, as storing or syncing would.
Map<String, dynamic> throughJsonString(Map<String, dynamic> json) =>
    jsonDecode(jsonEncode(json)) as Map<String, dynamic>;

/// Fixed UTC timestamps for test entities.
final created = DateTime.utc(2026, 3, 1, 9, 30);
final updated = DateTime.utc(2026, 3, 2, 18, 5, 12, 345);
final deleted = DateTime.utc(2026, 3, 3, 7);
