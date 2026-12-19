import 'dart:async';
import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'editor/data/file_gateway.dart';
import 'editor/data/pdfrx_engine.dart';
import 'settings/data/device_settings_store.dart';
import 'settings/domain/settings_controller.dart';
import 'update/data/device_update_preferences.dart';
import 'update/data/github_release_source.dart';
import 'update/data/http_package_downloader.dart';
import 'update/data/platform_updaters.dart';
import 'update/domain/update_controller.dart';
import 'update/domain/version.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await pdfrxFlutterInitialize();
  final prefs = SharedPreferencesAsync();
  final settings = await SettingsController.load(
    DeviceSettingsStore(prefs),
    PlatformDispatcher.instance.locale.languageCode,
  );
  final updates = UpdateController(
    // Sürüm akışı derlerken verir; kaynaktan derlenen kopyada boştur ve denetim yapılmaz.
    currentVersion: Version.tryParse(
      const String.fromEnvironment('APP_VERSION'),
    ),
    source: GitHubReleaseSource(),
    downloader: HttpPackageDownloader(),
    platform: platformUpdater(),
    preferences: DeviceUpdatePreferences(prefs),
  );
  await updates.load();
  unawaited(updates.checkOnStartup());
  runApp(
    App(
      settings: settings,
      updates: updates,
      engine: PdfrxEngine(),
      files: FileGateway(),
    ),
  );
}
