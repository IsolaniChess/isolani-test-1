import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isolani/core/platform.dart';
import 'package:isolani/core/ui/window_title.dart';

void main() {
  const desktop = [
    TargetPlatform.windows,
    TargetPlatform.macOS,
    TargetPlatform.linux,
  ];
  const mobile = [TargetPlatform.android, TargetPlatform.iOS];

  test('isDesktop is true for Windows, macOS and Linux only', () {
    for (final platform in desktop) {
      expect(isDesktop(platform), isTrue, reason: platform.name);
    }
    for (final platform in [...mobile, TargetPlatform.fuchsia]) {
      expect(isDesktop(platform), isFalse, reason: platform.name);
    }
  });

  test('desktop sets the native window title', () {
    for (final platform in desktop) {
      expect(
        windowTitleServiceFor(platform),
        isA<NativeWindowTitleService>(),
        reason: platform.name,
      );
    }
  });

  test('mobile has no window title and never calls window_manager', () async {
    for (final platform in mobile) {
      final service = windowTitleServiceFor(platform);
      expect(service, isA<NoWindowTitleService>(), reason: platform.name);
      // window_manager has no Android or iOS implementation: these would
      // throw a MissingPluginException if they reached it.
      await initializeWindowTitle(platform);
      await service.setTitle('Spring Open – Isolani');
    }
  });

  test('the provider follows the platform the app runs on', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(
      container.read(windowTitleServiceProvider),
      isA<NoWindowTitleService>(),
    );
    debugDefaultTargetPlatformOverride = null;
  });

  test('windowTitle puts the tournament first', () {
    expect(windowTitle(), 'Isolani');
    expect(windowTitle(tournament: 'Spring Open'), 'Spring Open – Isolani');
  });
}
