import 'package:material_ui/material_ui.dart';

import 'chess_colors.dart';
import 'spacing.dart';

export 'chess_colors.dart';
export 'spacing.dart';

/// The color the app's Material 3 color schemes are generated from.
const appSeedColor = Color(0xFF3D5A80);

/// The app theme in light mode.
final ThemeData appLightTheme = buildAppTheme(Brightness.light);

/// The app theme in dark mode.
final ThemeData appDarkTheme = buildAppTheme(Brightness.dark);

/// Builds the Material 3 theme for [brightness]: colors from [appSeedColor],
/// compact desktop density, and component themes shared by every screen.
ThemeData buildAppTheme(Brightness brightness) {
  final scheme = ColorScheme.fromSeed(
    seedColor: appSeedColor,
    brightness: brightness,
  );
  final base = ThemeData(colorScheme: scheme);
  final text = base.textTheme;

  const controlShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(Corners.medium)),
  );
  const buttonStyle = ButtonStyle(shape: WidgetStatePropertyAll(controlShape));

  return ThemeData(
    colorScheme: scheme,
    // Mouse and keyboard: smaller controls and tighter lists than on touch.
    visualDensity: VisualDensity.compact,
    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    textTheme: text.copyWith(
      titleLarge: text.titleLarge?.copyWith(fontWeight: FontWeight.w600),
      titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
      titleSmall: text.titleSmall?.copyWith(fontWeight: FontWeight.w600),
    ),
    extensions: [ChessColors.fromScheme(scheme)],
    appBarTheme: AppBarTheme(
      centerTitle: false,
      toolbarHeight: 56,
      backgroundColor: scheme.surface,
      scrolledUnderElevation: 1,
      titleTextStyle: text.titleLarge?.copyWith(
        color: scheme.onSurface,
        fontWeight: FontWeight.w600,
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.all(Radius.circular(Corners.large)),
        side: BorderSide(color: scheme.outlineVariant),
      ),
    ),
    inputDecorationTheme: const InputDecorationThemeData(
      isDense: true,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(Corners.medium)),
      ),
    ),
    filledButtonTheme: const FilledButtonThemeData(style: buttonStyle),
    outlinedButtonTheme: const OutlinedButtonThemeData(style: buttonStyle),
    textButtonTheme: const TextButtonThemeData(style: buttonStyle),
    elevatedButtonTheme: const ElevatedButtonThemeData(style: buttonStyle),
    chipTheme: const ChipThemeData(shape: controlShape),
    dividerTheme: DividerThemeData(
      space: 1,
      thickness: 1,
      color: scheme.outlineVariant,
    ),
    listTileTheme: const ListTileThemeData(dense: true),
    tooltipTheme: const TooltipThemeData(
      waitDuration: Duration(milliseconds: 400),
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      width: 480,
    ),
    dialogTheme: const DialogThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(Corners.large)),
      ),
    ),
  );
}
