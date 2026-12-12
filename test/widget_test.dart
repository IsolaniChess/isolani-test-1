import 'dart:async';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isolani/app.dart';
import 'package:isolani/core/data/data.dart';
import 'package:isolani/core/data/database/app_database.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    db = AppDatabase(NativeDatabase.memory());
  });

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: const IsolaniApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  // Unmount first so the database's stream queries are cancelled, then close
  // the database. Drift finishes closing on a timer, so pump while it does.
  Future<void> tearDownApp(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    var closed = false;
    unawaited(db.close().then((_) => closed = true));
    for (var i = 0; !closed && i < 100; i++) {
      await tester.pump(const Duration(milliseconds: 10));
    }
    expect(closed, isTrue, reason: 'database did not close');
  }

  testWidgets('App starts on the placeholder home screen', (tester) async {
    await pumpApp(tester);

    expect(find.text('Isolani'), findsOneWidget);
    expect(find.text('Chess tournament management'), findsOneWidget);
    expect(
      find.text('Local database: 0 players · 0 tournaments'),
      findsOneWidget,
    );

    await tearDownApp(tester);
  });

  testWidgets('Reset to demo data asks first, then loads demo data', (
    tester,
  ) async {
    await pumpApp(tester);

    await tester.tap(find.text('Reset to demo data'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(
      find.text('Local database: 0 players · 0 tournaments'),
      findsOneWidget,
    );

    await tester.tap(find.text('Reset to demo data'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();

    expect(
      find.text('Local database: 30 players · 3 tournaments'),
      findsOneWidget,
    );
    expect(find.text('Demo data loaded'), findsOneWidget);

    await tearDownApp(tester);
  });
}
