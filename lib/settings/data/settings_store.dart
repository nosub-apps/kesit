import '../domain/app_settings.dart';

abstract interface class SettingsStore {
  /// Kayıt yoksa null döner.
  Future<AppSettings?> load();

  Future<void> save(AppSettings settings);
}
