import 'package:material_ui/material_ui.dart';

import '../../models/models.dart';

/// Colors for chess-specific UI that the Material color scheme has no role
/// for: wins, draws and losses, and the white and black pieces.
///
/// Read it with `ChessColors.of(context)`; the app theme always has one.
@immutable
class ChessColors extends ThemeExtension<ChessColors> {
  const ChessColors({
    required this.win,
    required this.onWin,
    required this.draw,
    required this.onDraw,
    required this.loss,
    required this.onLoss,
    required this.whitePiece,
    required this.blackPiece,
    required this.pieceOutline,
  });

  /// Colors that fit [scheme]: win and loss colors are tones from green and
  /// red seeds, so they sit well next to the app colors in both modes.
  factory ChessColors.fromScheme(ColorScheme scheme) {
    final win = ColorScheme.fromSeed(
      seedColor: _winSeed,
      brightness: scheme.brightness,
    );
    final loss = ColorScheme.fromSeed(
      seedColor: _lossSeed,
      brightness: scheme.brightness,
    );
    return ChessColors(
      win: win.primaryContainer,
      onWin: win.onPrimaryContainer,
      draw: scheme.surfaceContainerHighest,
      onDraw: scheme.onSurfaceVariant,
      loss: loss.primaryContainer,
      onLoss: loss.onPrimaryContainer,
      // The pieces keep their real colors in dark mode too; the outline keeps
      // the black piece visible on a dark background.
      whitePiece: const Color(0xFFF7F5F0),
      blackPiece: const Color(0xFF2B2B2B),
      pieceOutline: scheme.outline,
    );
  }

  static const _winSeed = Color(0xFF2E7D32);
  static const _lossSeed = Color(0xFFC62828);

  /// The chess colors of the closest theme.
  static ChessColors of(BuildContext context) =>
      Theme.of(context).extension<ChessColors>() ??
      ChessColors.fromScheme(Theme.of(context).colorScheme);

  final Color win;
  final Color onWin;
  final Color draw;
  final Color onDraw;
  final Color loss;
  final Color onLoss;
  final Color whitePiece;
  final Color blackPiece;
  final Color pieceOutline;

  /// Background for [outcome].
  Color outcome(GameOutcome outcome) => switch (outcome) {
    GameOutcome.win => win,
    GameOutcome.draw => draw,
    GameOutcome.loss => loss,
  };

  /// Text and icon color on [outcome]'s background.
  Color onOutcome(GameOutcome outcome) => switch (outcome) {
    GameOutcome.win => onWin,
    GameOutcome.draw => onDraw,
    GameOutcome.loss => onLoss,
  };

  /// Fill of a [color] piece.
  Color piece(PieceColor color) => switch (color) {
    PieceColor.white => whitePiece,
    PieceColor.black => blackPiece,
  };

  @override
  ChessColors copyWith({
    Color? win,
    Color? onWin,
    Color? draw,
    Color? onDraw,
    Color? loss,
    Color? onLoss,
    Color? whitePiece,
    Color? blackPiece,
    Color? pieceOutline,
  }) => ChessColors(
    win: win ?? this.win,
    onWin: onWin ?? this.onWin,
    draw: draw ?? this.draw,
    onDraw: onDraw ?? this.onDraw,
    loss: loss ?? this.loss,
    onLoss: onLoss ?? this.onLoss,
    whitePiece: whitePiece ?? this.whitePiece,
    blackPiece: blackPiece ?? this.blackPiece,
    pieceOutline: pieceOutline ?? this.pieceOutline,
  );

  @override
  ChessColors lerp(ChessColors? other, double t) {
    if (other == null) return this;
    return ChessColors(
      win: Color.lerp(win, other.win, t)!,
      onWin: Color.lerp(onWin, other.onWin, t)!,
      draw: Color.lerp(draw, other.draw, t)!,
      onDraw: Color.lerp(onDraw, other.onDraw, t)!,
      loss: Color.lerp(loss, other.loss, t)!,
      onLoss: Color.lerp(onLoss, other.onLoss, t)!,
      whitePiece: Color.lerp(whitePiece, other.whitePiece, t)!,
      blackPiece: Color.lerp(blackPiece, other.blackPiece, t)!,
      pieceOutline: Color.lerp(pieceOutline, other.pieceOutline, t)!,
    );
  }
}
