import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:isolani/app.dart';

void main() {
  testWidgets('App starts on the placeholder home screen', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: IsolaniApp()));
    await tester.pumpAndSettle();

    expect(find.text('Isolani'), findsOneWidget);
    expect(find.text('Chess tournament management'), findsOneWidget);
  });
}
