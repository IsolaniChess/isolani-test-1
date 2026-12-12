import 'package:material_ui/material_ui.dart';

import '../../core/ui/placeholder_page.dart';

/// Pairings and results of one round. A placeholder until rounds are paired.
class RoundScreen extends StatelessWidget {
  const RoundScreen({
    super.key,
    required this.tournamentId,
    required this.round,
  });

  final String tournamentId;

  /// Round number, counted from 1.
  final int round;

  @override
  Widget build(BuildContext context) {
    return PlaceholderPage(
      title: 'Round $round',
      icon: Icons.grid_on,
      message: 'Pairings and results of round $round will show up here.',
    );
  }
}
