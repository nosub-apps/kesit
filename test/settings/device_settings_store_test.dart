import 'package:flutter_test/flutter_test.dart';
import 'package:kesit/settings/data/device_settings_store.dart';
import 'package:kesit/settings/domain/app_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  setUp(
    () => SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty(),
  );

  test('kayit yoksa null doner', () async {
    expect(await DeviceSettingsStore(SharedPreferencesAsync()).load(), isNull);
  });

  test('kaydedilen ayarlari geri okur', () async {
    final store = DeviceSettingsStore(SharedPreferencesAsync());
    await store.save(
      const AppSettings(
        language: LanguageChoice.turkish,
        theme: ThemeChoice.dark,
      ),
    );
    final loaded = await store.load();
    expect(loaded?.language, LanguageChoice.turkish);
    expect(loaded?.theme, ThemeChoice.dark);
  });

  test('bozuk tema kaydinda Sistem temasina doner', () async {
    final prefs = SharedPreferencesAsync();
    await prefs.setString('language', 'tr');
    await prefs.setString('theme', 'mor');
    expect(
      (await DeviceSettingsStore(prefs).load())?.theme,
      ThemeChoice.system,
    );
  });
}
