import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/data/providers.dart';
import '../../core/models/models.dart';

/// Every player in the database, updated whenever a player changes.
final playersProvider = StreamProvider<List<Player>>(
  (ref) => ref.watch(playerRepositoryProvider).watchAll(),
);
