import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isolani/core/ui/app_section.dart';
import 'package:isolani/core/ui/app_shortcuts.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('uses Ctrl on Windows and Linux, Cmd on macOS', () {
    for (final platform in [TargetPlatform.windows, TargetPlatform.linux]) {
      final shortcut = newItemShortcut(platform);
      expect(shortcut.control, isTrue);
      expect(shortcut.meta, isFalse);
    }
    final mac = newItemShortcut(TargetPlatform.macOS);
    expect(mac.control, isFalse);
    expect(mac.meta, isTrue);
  });

  test('maps every shortcut to its intent', () {
    final shortcuts = appShortcuts(TargetPlatform.windows);

    // SingleActivator has no value equality, so look entries up by their keys.
    Intent? intentFor(SingleActivator activator) => shortcuts.entries
        .where((entry) {
          final key = entry.key as SingleActivator;
          return key.trigger == activator.trigger &&
              key.control == activator.control &&
              key.meta == activator.meta &&
              key.alt == activator.alt &&
              key.shift == activator.shift;
        })
        .singleOrNull
        ?.value;

    expect(
      intentFor(const SingleActivator(LogicalKeyboardKey.keyN, control: true)),
      isA<NewItemIntent>(),
    );
    expect(
      intentFor(const SingleActivator(LogicalKeyboardKey.keyF, control: true)),
      isA<SearchIntent>(),
    );
    for (final section in AppSection.values) {
      final intent = intentFor(
        sectionShortcut(section, TargetPlatform.windows),
      );
      expect(intent, isA<GoToSectionIntent>());
      expect((intent! as GoToSectionIntent).section, section);
    }
    expect(shortcuts, hasLength(2 + AppSection.values.length));
  });

  test('labels shortcuts', () {
    expect(shortcutLabel(newItemShortcut(TargetPlatform.windows)), 'Ctrl+N');
    expect(shortcutLabel(newItemShortcut(TargetPlatform.macOS)), '⌘N');
    expect(
      shortcutLabel(sectionShortcut(AppSection.players, TargetPlatform.linux)),
      'Ctrl+3',
    );
  });
}
