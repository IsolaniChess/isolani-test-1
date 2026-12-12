/// Spacing scale for padding, gaps and margins, in logical pixels.
///
/// Use these instead of literal numbers so layouts stay consistent:
/// [s] between related items, [l] around content, [xl] between sections.
abstract final class Spacing {
  static const double xxs = 2;
  static const double xs = 4;
  static const double s = 8;
  static const double m = 12;
  static const double l = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

/// Corner radii, in logical pixels.
abstract final class Corners {
  /// Badges and other small marks.
  static const double small = 4;

  /// Buttons, text fields, chips.
  static const double medium = 8;

  /// Cards and panels.
  static const double large = 12;
}
