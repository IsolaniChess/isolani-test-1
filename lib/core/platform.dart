import 'package:flutter/foundation.dart';

/// Whether [platform] is a desktop OS (Windows, macOS, Linux), as opposed to
/// a mobile one (Android, iOS).
///
/// Use it to guard code that only works on desktop, such as `window_manager`.
/// Pass [defaultTargetPlatform], so tests can override the platform.
bool isDesktop(TargetPlatform platform) => switch (platform) {
  TargetPlatform.windows ||
  TargetPlatform.macOS ||
  TargetPlatform.linux => true,
  TargetPlatform.android ||
  TargetPlatform.iOS ||
  TargetPlatform.fuchsia => false,
};
