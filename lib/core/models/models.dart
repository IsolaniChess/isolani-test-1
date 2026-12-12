/// Domain models shared by all features.
///
/// Every stored entity mixes in [SyncEntity]: a client-generated UUID,
/// `createdAt`/`updatedAt` in UTC and a soft-delete `deletedAt`.
library;

import 'sync_entity.dart';

export 'game.dart';
export 'json_converters.dart';
export 'piece_color.dart';
export 'player.dart';
export 'registration.dart';
export 'round.dart';
export 'scoring.dart';
export 'sync_entity.dart';
export 'tournament.dart';
