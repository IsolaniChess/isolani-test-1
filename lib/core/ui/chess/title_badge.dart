import 'package:material_ui/material_ui.dart';

import '../../models/models.dart';
import '../theme/spacing.dart';

/// A player's FIDE title as a small badge, such as `GM`, shown before the
/// name. Hover shows the full title.
class TitleBadge extends StatelessWidget {
  const TitleBadge({super.key, required this.title});

  final ChessTitle title;

  /// Full name of [title], such as "Grandmaster".
  static String fullName(ChessTitle title) => switch (title) {
    ChessTitle.grandmaster => 'Grandmaster',
    ChessTitle.internationalMaster => 'International Master',
    ChessTitle.fideMaster => 'FIDE Master',
    ChessTitle.candidateMaster => 'Candidate Master',
    ChessTitle.womanGrandmaster => 'Woman Grandmaster',
    ChessTitle.womanInternationalMaster => 'Woman International Master',
    ChessTitle.womanFideMaster => 'Woman FIDE Master',
    ChessTitle.womanCandidateMaster => 'Woman Candidate Master',
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final name = fullName(title);

    return Tooltip(
      message: name,
      child: Semantics(
        label: name,
        excludeSemantics: true,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: Spacing.xs + Spacing.xxs,
            vertical: Spacing.xxs / 2,
          ),
          decoration: BoxDecoration(
            color: scheme.tertiaryContainer,
            borderRadius: BorderRadius.circular(Corners.small),
          ),
          child: Text(
            title.abbreviation,
            style: theme.textTheme.labelSmall?.copyWith(
              color: scheme.onTertiaryContainer,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
            ),
          ),
        ),
      ),
    );
  }
}
