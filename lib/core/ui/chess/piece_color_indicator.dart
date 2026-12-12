import 'package:material_ui/material_ui.dart';

import '../../models/models.dart';
import '../theme/chess_colors.dart';
import '../theme/spacing.dart';

/// A small square in the color of a side: which pieces a player has in a
/// game. Optionally followed by the side's name.
class PieceColorIndicator extends StatelessWidget {
  const PieceColorIndicator({
    super.key,
    required this.color,
    this.size = 14,
    this.showLabel = false,
  });

  final PieceColor color;

  /// Width and height of the square.
  final double size;

  /// Whether to show "White" or "Black" after the square.
  final bool showLabel;

  /// Name of [color], such as "White".
  static String label(PieceColor color) => switch (color) {
    PieceColor.white => 'White',
    PieceColor.black => 'Black',
  };

  @override
  Widget build(BuildContext context) {
    final chess = ChessColors.of(context);
    final label = PieceColorIndicator.label(color);

    final square = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: chess.piece(color),
        border: Border.all(color: chess.pieceOutline),
        borderRadius: BorderRadius.circular(Corners.small / 2),
      ),
    );

    return Semantics(
      label: label,
      excludeSemantics: true,
      child: showLabel
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                square,
                const SizedBox(width: Spacing.s),
                Text(label),
              ],
            )
          : Tooltip(message: label, child: square),
    );
  }
}
