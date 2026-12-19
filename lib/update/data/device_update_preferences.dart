import 'package:shared_preferences/shared_preferences.dart';

import '../domain/update_ports.dart';

class DeviceUpdatePreferences implements UpdatePreferenceStore {
  DeviceUpdatePreferences(this._prefs);

  final SharedPreferencesAsync _prefs;

  static const _key = 'checkUpdates';

  @override
  Future<bool?> load() => _prefs.getBool(_key);

  @override
  Future<void> save(bool enabled) => _prefs.setBool(_key, enabled);
}
