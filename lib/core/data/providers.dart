import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'clock.dart';
import 'database/app_database.dart';
import 'database/connection.dart';
import 'demo/demo_data_service.dart';
import 'drift/drift_player_repository.dart';
import 'drift/drift_registration_repository.dart';
import 'drift/drift_round_repository.dart';
import 'drift/drift_tournament_repository.dart';
import 'repositories/player_repository.dart';
import 'repositories/registration_repository.dart';
import 'repositories/round_repository.dart';
import 'repositories/tournament_repository.dart';

/// The clock repositories use for timestamps. Override it in tests to fix the
/// time.
final clockProvider = Provider<Clock>((ref) => systemClock);

/// The local database, opened from the app-data directory on first use and
/// closed when the provider container is disposed.
///
/// Only the repository providers below should read this. In tests, override
/// it with an in-memory database:
///
/// ```dart
/// appDatabaseProvider.overrideWithValue(AppDatabase(NativeDatabase.memory()))
/// ```
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = openAppDatabase();
  ref.onDispose(db.close);
  return db;
});

final playerRepositoryProvider = Provider<PlayerRepository>(
  (ref) => DriftPlayerRepository(
    ref.watch(appDatabaseProvider),
    clock: ref.watch(clockProvider),
  ),
);

final tournamentRepositoryProvider = Provider<TournamentRepository>(
  (ref) => DriftTournamentRepository(
    ref.watch(appDatabaseProvider),
    clock: ref.watch(clockProvider),
  ),
);

final registrationRepositoryProvider = Provider<RegistrationRepository>(
  (ref) => DriftRegistrationRepository(
    ref.watch(appDatabaseProvider),
    clock: ref.watch(clockProvider),
  ),
);

final roundRepositoryProvider = Provider<RoundRepository>(
  (ref) => DriftRoundRepository(
    ref.watch(appDatabaseProvider),
    clock: ref.watch(clockProvider),
  ),
);

final demoDataServiceProvider = Provider<DemoDataService>(
  (ref) => DriftDemoDataService(
    ref.watch(appDatabaseProvider),
    clock: ref.watch(clockProvider),
  ),
);
