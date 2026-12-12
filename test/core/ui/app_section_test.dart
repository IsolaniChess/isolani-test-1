import 'package:flutter_test/flutter_test.dart';
import 'package:isolani/core/ui/app_section.dart';

void main() {
  test('maps locations to their sidebar section', () {
    expect(AppSection.forLocation('/'), AppSection.dashboard);
    expect(AppSection.forLocation('/tournaments'), AppSection.tournaments);
    expect(AppSection.forLocation('/tournaments/abc'), AppSection.tournaments);
    expect(
      AppSection.forLocation('/tournaments/abc/rounds/3'),
      AppSection.tournaments,
    );
    expect(AppSection.forLocation('/players'), AppSection.players);
    expect(AppSection.forLocation('/settings?tab=1'), AppSection.settings);
  });

  test('maps unknown locations to no section', () {
    expect(AppSection.forLocation('/nope'), isNull);
    expect(AppSection.forLocation('/playersx'), isNull);
  });
}
