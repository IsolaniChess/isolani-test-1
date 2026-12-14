import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';

import 'app_database.dart';

/// File name of the database, without the `.sqlite` extension.
const databaseName = 'isolani';

/// Opens the app's database file, `isolani.sqlite`, in the OS app-data
/// directory (from `getApplicationSupportDirectory`):
///
/// - Windows: `%APPDATA%\com.staidigital\isolani\` (company and product
///   name from `windows/runner/Runner.rc`)
/// - macOS: `~/Library/Application Support/<bundle id>/`
/// - Linux: `~/.local/share/<application id>/`
/// - Android: the app's private `files/` directory
/// - iOS: `Library/Application Support/` in the app's container
///
/// The file is created on first use. Queries run on a background isolate so
/// they don't block the UI.
AppDatabase openAppDatabase() => AppDatabase(
  driftDatabase(
    name: databaseName,
    native: const DriftNativeOptions(
      databaseDirectory: getApplicationSupportDirectory,
    ),
  ),
);
