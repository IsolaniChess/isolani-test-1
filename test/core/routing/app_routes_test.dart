import 'package:flutter_test/flutter_test.dart';
import 'package:isolani/core/routing/app_routes.dart';

void main() {
  test('builds tournament and round locations', () {
    expect(AppRoutes.tournament('abc'), '/tournaments/abc');
    expect(AppRoutes.round('abc', 3), '/tournaments/abc/rounds/3');
  });

  test('encodes ids', () {
    expect(AppRoutes.tournament('a b/c'), '/tournaments/a%20b%2Fc');
  });

  test('rejects round numbers below 1', () {
    expect(() => AppRoutes.round('abc', 0), throwsAssertionError);
  });
}
