/// The data layer: repository interfaces and the providers that supply them.
///
/// Features import this library and depend only on the interfaces; the drift
/// implementations and the database stay behind the providers.
library;

export 'clock.dart';
export 'demo/demo_data_service.dart' show DemoDataService;
export 'providers.dart';
export 'repositories/player_repository.dart';
export 'repositories/registration_repository.dart';
export 'repositories/round_repository.dart';
export 'repositories/tournament_repository.dart';
