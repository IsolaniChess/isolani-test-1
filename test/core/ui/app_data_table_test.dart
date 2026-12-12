import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isolani/core/ui/design_system.dart';
import 'package:material_ui/material_ui.dart';

import 'design_system_harness.dart';

typedef _Row = ({String name, int rating});

const _rows = <_Row>[
  (name: 'Berg', rating: 2100),
  (name: 'Aas', rating: 1800),
  (name: 'Dahl', rating: 2400),
  (name: 'Lie', rating: 1800),
];

final _columns = <AppTableColumn<_Row>>[
  AppTableColumn.text(
    label: 'Name',
    text: (r) => r.name,
    compare: (a, b) => a.name.compareTo(b.name),
  ),
  AppTableColumn.text(
    label: 'Rating',
    width: 100,
    numeric: true,
    text: (r) => '${r.rating}',
    compare: (a, b) => a.rating.compareTo(b.rating),
  ),
];

/// Names in the order they are shown.
List<String> _shownNames(WidgetTester tester) {
  final names = {for (final r in _rows) r.name};
  final texts = tester.widgetList<Text>(find.byType(Text)).toList();
  final shown = [
    for (final t in texts)
      if (names.contains(t.data)) t.data!,
  ];
  // Text widgets are found in tree order, which is the row order.
  return shown;
}

void main() {
  testWidgets('shows the rows in the given order', (tester) async {
    await pumpInApp(tester, AppDataTable(columns: _columns, rows: _rows));
    expect(_shownNames(tester), ['Berg', 'Aas', 'Dahl', 'Lie']);
    expect(find.text('Name'), findsOneWidget);
    expect(find.text('Rating'), findsOneWidget);
  });

  testWidgets('clicking a header sorts, clicking again reverses', (
    tester,
  ) async {
    await pumpInApp(tester, AppDataTable(columns: _columns, rows: _rows));

    await tester.tap(find.text('Name'));
    await tester.pump();
    expect(_shownNames(tester), ['Aas', 'Berg', 'Dahl', 'Lie']);
    expect(find.byIcon(Icons.arrow_upward), findsOneWidget);

    await tester.tap(find.text('Name'));
    await tester.pump();
    expect(_shownNames(tester), ['Lie', 'Dahl', 'Berg', 'Aas']);
    expect(find.byIcon(Icons.arrow_downward), findsOneWidget);
  });

  testWidgets('sorting keeps the given order on ties', (tester) async {
    await pumpInApp(
      tester,
      AppDataTable(columns: _columns, rows: _rows, initialSortColumn: 1),
    );
    expect(_shownNames(tester), ['Aas', 'Lie', 'Berg', 'Dahl']);
  });

  testWidgets('a descendingFirst column sorts descending on first click', (
    tester,
  ) async {
    await pumpInApp(
      tester,
      AppDataTable<_Row>(
        rows: _rows,
        columns: [
          _columns[0],
          AppTableColumn<_Row>.text(
            label: 'Rating',
            numeric: true,
            text: (r) => '${r.rating}',
            compare: (a, b) => a.rating.compareTo(b.rating),
            descendingFirst: true,
          ),
        ],
      ),
    );

    await tester.tap(find.text('Rating'));
    await tester.pump();
    expect(_shownNames(tester), ['Dahl', 'Berg', 'Aas', 'Lie']);
    expect(find.byIcon(Icons.arrow_downward), findsOneWidget);

    await tester.tap(find.text('Rating'));
    await tester.pump();
    expect(_shownNames(tester), ['Aas', 'Lie', 'Berg', 'Dahl']);
  });

  testWidgets('re-sorts when the rows change', (tester) async {
    await pumpInApp(
      tester,
      AppDataTable(columns: _columns, rows: _rows, initialSortColumn: 0),
    );
    await pumpInApp(
      tester,
      AppDataTable(
        columns: _columns,
        rows: [..._rows.take(2), (name: 'Ask', rating: 1500)],
        initialSortColumn: 0,
      ),
    );
    final texts = tester
        .widgetList<Text>(find.byType(Text))
        .map((t) => t.data)
        .where((d) => d == 'Aas' || d == 'Ask' || d == 'Berg')
        .toList();
    expect(texts, ['Aas', 'Ask', 'Berg']);
  });

  testWidgets('reports row taps and shows selection', (tester) async {
    _Row? tapped;
    await pumpInApp(
      tester,
      AppDataTable(
        columns: _columns,
        rows: _rows,
        onRowTap: (r) => tapped = r,
        isSelected: (r) => r.name == 'Dahl',
      ),
    );

    await tester.tap(find.text('Aas'));
    expect(tapped?.name, 'Aas');

    final selectedRow = find
        .ancestor(of: find.text('Dahl'), matching: find.byType(Material))
        .first;
    expect(
      tester.widget<Material>(selectedRow).color,
      appLightTheme.colorScheme.secondaryContainer,
    );
  });

  testWidgets('highlights a row on hover', (tester) async {
    await pumpInApp(tester, AppDataTable(columns: _columns, rows: _rows));
    Color? rowColor() => tester
        .widget<Material>(
          find
              .ancestor(of: find.text('Berg'), matching: find.byType(Material))
              .first,
        )
        .color;

    expect(rowColor(), Colors.transparent);

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(find.text('Berg')));
    await tester.pump();

    expect(rowColor(), isNot(Colors.transparent));
  });

  testWidgets('shows the empty widget when there are no rows', (tester) async {
    await pumpInApp(
      tester,
      AppDataTable(
        columns: _columns,
        rows: const [],
        empty: const Text('No players yet'),
      ),
    );
    expect(find.text('No players yet'), findsOneWidget);
    expect(find.text('Name'), findsOneWidget);
  });

  testWidgets('scrolls sideways when the columns do not fit', (tester) async {
    await pumpInApp(
      tester,
      SizedBox(
        width: 150,
        child: AppDataTable(columns: _columns, rows: _rows),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(
      find.byWidgetPredicate(
        (w) =>
            w is SingleChildScrollView && w.scrollDirection == Axis.horizontal,
      ),
      findsOneWidget,
    );
  });

  testWidgets('builds only the rows on screen', (tester) async {
    final many = [
      for (var i = 0; i < 5000; i++) (name: 'Player $i', rating: 1000 + i),
    ];
    await pumpInApp(tester, AppDataTable(columns: _columns, rows: many));
    expect(find.text('Player 0'), findsOneWidget);
    expect(find.text('Player 4999'), findsNothing);
    expect(
      find.byType(Text).evaluate().length,
      lessThan(200),
      reason: 'rows off screen should not be built',
    );
  });
}
