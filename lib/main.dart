import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/ui/window_title.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NativeWindowTitleService.initialize();
  runApp(const ProviderScope(child: IsolaniApp()));
}
