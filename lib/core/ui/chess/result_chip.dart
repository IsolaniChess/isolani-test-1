import 'package:material_ui/material_ui.dart';

import '../../models/models.dart';
import '../theme/chess_colors.dart';
import '../theme/spacing.dart';

/// A game result in standard notation: `1-0`, `½-½`, `0-1`, or a forfeit
/// such as `+/-`. A game without a result shows a dash.
///
/// Neutral by default. With [perspective], it is colored by how the game went
/// for that side: green for a win, red for a loss. With [onPressed] it can be
/// clicked, such as to enter or change the result.
class ResultChip extends StatelessWidget {
  const ResultChip({
    super.key,
    required this.result,
    this.perspective,
    this.onPressed,
  });

  /// The result, or null if the game has none yet.
  final GameResult? result;

  /// The side whose outcome sets the color, or null for neutral colors.
  final PieceColor? perspective;

  final VoidCallback? onPressed;

  /// Text shown for an unfinished game.
  static const pendingNotation = '–';

  /// Full description of [result], for tooltips and screen readers.
  static String describe(GameResult? result) => switch (result) {
    null => 'No result yet',
    GameResult.whiteWins => 'White wins',
    GameResult.draw => 'Draw',
    GameResult.blackWins => 'Black wins',
    GameResult.whiteWinsByForfeit => 'White wins by forfeit',
    GameResult.blackWinsByForfeit => 'Black wins by forfeit',
    GameResult.doubleForfeit => 'Both players forfeit',
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final chess = ChessColors.of(context);
    final result = this.result;
    final perspective = this.perspective;
    final outcome = result == null || perspective == null
        ? null
        : result.outcomeFor(perspective);

    final Color background;
    final Color foreground;
    final BorderSide border;
    if (result == null) {
      background = Colors.transparent;
      foreground = theme.colorScheme.onSurfaceVariant;
      border = BorderSide(color: theme.colorScheme.outlineVariant);
    } else if (outcome == null) {
      background = theme.colorScheme.surfaceContainerHighest;
      foreground = theme.colorScheme.onSurface;
      border = BorderSide.none;
    } else {
      background = chess.outcome(outcome);
      foreground = chess.onOutcome(outcome);
      border = BorderSide.none;
    }

    final description = describe(result);
    final onPressed = this.onPressed;
    final notation = result?.notation ?? pendingNotation;

    return Tooltip(
      message: description,
      child: Semantics(
        label: description,
        button: onPressed != null,
        excludeSemantics: true,
        child: Material(
          color: background,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Corners.small),
            side: border,
          ),
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(Corners.small),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 44, minHeight: 24),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: Spacing.s),
                child: Center(
                  widthFactor: 1,
                  child: Text(
                    notation,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: foreground,
                      fontStyle: result != null && !result.isPlayed
                          ? FontStyle.italic
                          : null,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
