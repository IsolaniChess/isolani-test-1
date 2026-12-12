import 'package:flutter_test/flutter_test.dart';
import 'package:isolani/core/models/models.dart';
import 'package:isolani/core/ui/design_system.dart';
import 'package:material_ui/material_ui.dart';

import 'design_system_harness.dart';

void main() {
  group('ResultChip', () {
    Color background(WidgetTester tester) => tester
        .widget<Material>(
          find.descendant(
            of: find.byType(ResultChip),
            matching: find.byType(Material),
          ),
        )
        .color!;

    testWidgets('shows the notation of each result', (tester) async {
      await pumpInApp(
        tester,
        Wrap(
          children: [
            for (final result in GameResult.values) ResultChip(result: result),
          ],
        ),
      );
      for (final result in GameResult.values) {
        expect(find.text(result.notation), findsOneWidget);
      }
      expect(find.text('½-½'), findsOneWidget);
    });

    testWidgets('shows a dash for a game without a result', (tester) async {
      await pumpInApp(tester, const ResultChip(result: null));
      expect(find.text(ResultChip.pendingNotation), findsOneWidget);
      expect(find.bySemanticsLabel('No result yet'), findsOneWidget);
    });

    testWidgets('is described in full for screen readers', (tester) async {
      await pumpInApp(
        tester,
        const ResultChip(result: GameResult.whiteWinsByForfeit),
      );
      expect(find.bySemanticsLabel('White wins by forfeit'), findsOneWidget);
    });

    testWidgets('is colored by outcome from a perspective', (tester) async {
      final chess = appLightTheme.extension<ChessColors>()!;

      await pumpInApp(
        tester,
        const ResultChip(
          result: GameResult.whiteWins,
          perspective: PieceColor.white,
        ),
      );
      expect(background(tester), chess.win);

      await pumpInApp(
        tester,
        const ResultChip(
          result: GameResult.whiteWins,
          perspective: PieceColor.black,
        ),
      );
      expect(background(tester), chess.loss);

      await pumpInApp(
        tester,
        const ResultChip(
          result: GameResult.draw,
          perspective: PieceColor.black,
        ),
      );
      expect(background(tester), chess.draw);
    });

    testWidgets('can be pressed', (tester) async {
      var presses = 0;
      await pumpInApp(
        tester,
        ResultChip(result: null, onPressed: () => presses++),
      );
      await tester.tap(find.byType(ResultChip));
      expect(presses, 1);
    });

    test('describes every result', () {
      final descriptions = {
        for (final result in GameResult.values) ResultChip.describe(result),
      };
      expect(descriptions, hasLength(GameResult.values.length));
    });
  });

  group('PieceColorIndicator', () {
    testWidgets('fills the square with the piece color', (tester) async {
      final chess = appLightTheme.extension<ChessColors>()!;
      await pumpInApp(
        tester,
        const Row(
          children: [
            PieceColorIndicator(color: PieceColor.white),
            PieceColorIndicator(color: PieceColor.black),
          ],
        ),
      );
      final fills = tester
          .widgetList<Container>(find.byType(Container))
          .map((c) => (c.decoration! as BoxDecoration).color)
          .toList();
      expect(fills, [chess.whitePiece, chess.blackPiece]);
      expect(find.bySemanticsLabel('White'), findsOneWidget);
      expect(find.bySemanticsLabel('Black'), findsOneWidget);
    });

    testWidgets('can show the side name', (tester) async {
      await pumpInApp(
        tester,
        const PieceColorIndicator(color: PieceColor.black, showLabel: true),
      );
      expect(find.text('Black'), findsOneWidget);
    });
  });

  group('TitleBadge', () {
    testWidgets('shows the abbreviation, full name on hover', (tester) async {
      await pumpInApp(
        tester,
        const TitleBadge(title: ChessTitle.womanInternationalMaster),
      );
      expect(find.text('WIM'), findsOneWidget);
      expect(find.byTooltip('Woman International Master'), findsOneWidget);
    });

    test('names every title', () {
      final names = ChessTitle.values.map(TitleBadge.fullName).toSet();
      expect(names, hasLength(ChessTitle.values.length));
    });
  });
}
