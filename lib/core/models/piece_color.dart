/// The side a player has in a game.
enum PieceColor {
  white,
  black;

  /// The other side.
  PieceColor get opposite => switch (this) {
    white => black,
    black => white,
  };
}
