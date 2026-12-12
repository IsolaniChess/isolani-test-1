import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app_section.dart';

/// Create something new on the current page, such as a tournament or player.
class NewItemIntent extends Intent {
  const NewItemIntent();
}

/// Search on the current page.
class SearchIntent extends Intent {
  const SearchIntent();
}

/// Open one of the top-level sections.
class GoToSectionIntent extends Intent {
  const GoToSectionIntent(this.section);

  final AppSection section;
}

/// Whether [platform] uses Cmd (instead of Ctrl) for shortcuts.
bool usesCommandKey(TargetPlatform platform) =>
    platform == TargetPlatform.macOS || platform == TargetPlatform.iOS;

/// Shortcut of [key] with the platform's main modifier: Cmd on macOS, Ctrl
/// elsewhere.
SingleActivator primaryShortcut(
  LogicalKeyboardKey key, {
  required TargetPlatform platform,
}) {
  final command = usesCommandKey(platform);
  return SingleActivator(key, control: !command, meta: command);
}

/// Ctrl/Cmd+N.
SingleActivator newItemShortcut(TargetPlatform platform) =>
    primaryShortcut(LogicalKeyboardKey.keyN, platform: platform);

/// Ctrl/Cmd+F.
SingleActivator searchShortcut(TargetPlatform platform) =>
    primaryShortcut(LogicalKeyboardKey.keyF, platform: platform);

/// Ctrl/Cmd plus the section's position in the sidebar (1, 2, …).
SingleActivator sectionShortcut(AppSection section, TargetPlatform platform) =>
    primaryShortcut(_digits[section.index], platform: platform);

const _digits = [
  LogicalKeyboardKey.digit1,
  LogicalKeyboardKey.digit2,
  LogicalKeyboardKey.digit3,
  LogicalKeyboardKey.digit4,
  LogicalKeyboardKey.digit5,
  LogicalKeyboardKey.digit6,
  LogicalKeyboardKey.digit7,
  LogicalKeyboardKey.digit8,
  LogicalKeyboardKey.digit9,
];

/// The app-wide keyboard shortcuts for [platform].
///
/// - Ctrl/Cmd+N: new item ([NewItemIntent])
/// - Ctrl/Cmd+F: search ([SearchIntent])
/// - Ctrl/Cmd+1, 2, …: open a sidebar section ([GoToSectionIntent])
///
/// The shell handles these intents with fallbacks; a page that supports an
/// intent overrides it by wrapping its content in its own [Actions].
Map<ShortcutActivator, Intent> appShortcuts(TargetPlatform platform) => {
  newItemShortcut(platform): const NewItemIntent(),
  searchShortcut(platform): const SearchIntent(),
  for (final section in AppSection.values)
    sectionShortcut(section, platform): GoToSectionIntent(section),
};

/// Human-readable label of a shortcut, such as `Ctrl+N` or `⌘N`.
String shortcutLabel(SingleActivator activator) {
  final key = activator.trigger.keyLabel;
  if (activator.meta) return '⌘$key';
  return [
    if (activator.control) 'Ctrl',
    if (activator.alt) 'Alt',
    if (activator.shift) 'Shift',
    key,
  ].join('+');
}
