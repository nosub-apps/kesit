import 'package:flutter/foundation.dart';

import '../data/settings_store.dart';
import 'app_settings.dart';

class SettingsController extends ChangeNotifier {
  SettingsController(this._store, this._settings);

  final SettingsStore _store;
  AppSettings _settings;
  bool _lastSaveFailed = false;

  AppSettings get settings => _settings;
  bool get lastSaveFailed => _lastSaveFailed;

  static Future<SettingsController> load(
    SettingsStore store,
    String deviceLanguageCode,
  ) async {
    AppSettings? saved;
    try {
      saved = await store.load();
    } catch (_) {
      // Okunamayan kayıt uygulamayı açılmaz hale getirmemeli; ilk açılış gibi davranılır.
      saved = null;
    }
    return SettingsController(
      store,
      saved ?? AppSettings.firstLaunch(deviceLanguageCode),
    );
  }

  Future<void> setLanguage(LanguageChoice language) =>
      _update(_settings.copyWith(language: language));

  Future<void> setTheme(ThemeChoice theme) =>
      _update(_settings.copyWith(theme: theme));

  Future<void> _update(AppSettings next) async {
    // Seçim kayıttan önce uygulanır ki kayıt hatası arayüzü bekletmesin.
    _settings = next;
    notifyListeners();
    try {
      await _store.save(next);
      _lastSaveFailed = false;
    } catch (_) {
      _lastSaveFailed = true;
    }
    notifyListeners();
  }
}
