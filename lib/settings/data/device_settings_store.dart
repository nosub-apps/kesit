import 'package:shared_preferences/shared_preferences.dart';

import '../domain/app_settings.dart';
import 'settings_store.dart';

class DeviceSettingsStore implements SettingsStore {
  DeviceSettingsStore(this._prefs);

  final SharedPreferencesAsync _prefs;

  static const _languageKey = 'language';
  static const _themeKey = 'theme';

  @override
  Future<AppSettings?> load() async {
    final language = await _prefs.getString(_languageKey);
    final theme = await _prefs.getString(_themeKey);
    if (language == null || theme == null) return null;
    return AppSettings(
      language: LanguageChoice.fromCode(language),
      theme: ThemeChoice.values.asNameMap()[theme] ?? ThemeChoice.system,
    );
  }

  @override
  Future<void> save(AppSettings settings) async {
    await _prefs.setString(_languageKey, settings.language.code);
    await _prefs.setString(_themeKey, settings.theme.name);
  }
}
