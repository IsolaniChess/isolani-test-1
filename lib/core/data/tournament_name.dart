import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The name of the tournament with the given id, or `null` if it is unknown.
///
/// Used for the window title. Always `null` for now: once the tournament
/// repository exists (#4), this reads the name from it.
final tournamentNameProvider = FutureProvider.family<String?, String>(
  (ref, id) async => null,
);
