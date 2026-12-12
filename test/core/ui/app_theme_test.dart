import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isolani/app.dart';
import 'package:isolani/core/models/models.dart';
import 'package:isolani/core/ui/theme/app_theme.dart';
import 'package:isolani/core/ui/window_title.dart';
import 'package:material_ui/material_ui.dart';

class _NoopWindowTitleService implements WindowTitleService {
  @override
  Future<void> setTitle(String title) async {}
}

void main() {
  group('buildAppTheme', () {
    for (final brightness in Brightness.values) {
      test('$brightness is Material 3 with compact density', () {
        final theme = buildAppTheme(brightness);
        expect(theme.useMaterial3, isTrue);
        expect(theme.brightness, brightness);
        expect(theme.colorScheme.brightness, brightness);
        expect(theme.visualDensity, VisualDensity.compact);
        expect(theme.inputDecorationTheme.isDense, isTrue);
      });

      test('$brightness has chess colors that differ per outcome', () {
        final chess = buildAppTheme(brightness).extension<ChessColors>();
        expect(chess, isNotNull);
        final backgrounds = GameOutcome.values.map(chess!.outcome).toSet();
        expect(backgrounds, hasLength(GameOutcome.values.length));
        expect(chess.piece(PieceColor.white), isNot(chess.blackPiece));
      });
    }

    test('light and dark schemes come from the same seed', () {
      expect(
        appLightTheme.colorScheme.primary,
        isNot(appDarkTheme.colorScheme.primary),
      );
      expect(appLightTheme.brightness, Brightness.light);
      expect(appDarkTheme.brightness, Brightness.dark);
    });

    test('ChessColors.lerp blends between themes', () {
      final light = appLightTheme.extension<ChessColors>()!;
      final dark = appDarkTheme.extension<ChessColors>()!;
      expect(light.lerp(dark, 0).win, light.win);
      expect(light.lerp(dark, 1).win, dark.win);
      expect(light.lerp(null, 0.5), same(light));
      expect(light.copyWith(win: dark.win).win, dark.win);
    });
  });

  testWidgets('the app follows the OS light or dark setting', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          windowTitleServiceProvider.overrideWithValue(
            _NoopWindowTitleService(),
          ),
        ],
        child: const IsolaniApp(),
      ),
    );
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.system);

    BuildContext context() => tester.element(find.byType(Scaffold).first);
    expect(Theme.of(context()).brightness, Brightness.light);

    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await tester.pumpAndSettle();
    expect(Theme.of(context()).brightness, Brightness.dark);
  });
}
