import 'package:flutter_test/flutter_test.dart';
import 'package:kesit/settings/domain/app_settings.dart';
import 'package:kesit/settings/domain/settings_controller.dart';

import 'fake_settings_store.dart';

void main() {
  test('kayit yoksa ilk acilis ayarlarini kullanir', () async {
    final c = await SettingsController.load(FakeSettingsStore(), 'tr');
    expect(c.settings.language, LanguageChoice.turkish);
    expect(c.settings.theme, ThemeChoice.system);
  });

  test('kayitli ayarlari yukler', () async {
    final store = FakeSettingsStore(
      stored: const AppSettings(
        language: LanguageChoice.english,
        theme: ThemeChoice.dark,
      ),
    );
    final c = await SettingsController.load(store, 'tr');
    expect(c.settings.language, LanguageChoice.english);
    expect(c.settings.theme, ThemeChoice.dark);
  });

  test('kayit okunamazsa ilk acilis gibi davranir', () async {
    final c = await SettingsController.load(
      FakeSettingsStore(failLoad: true),
      'en',
    );
    expect(c.settings.language, LanguageChoice.english);
  });

  test(
    'secim hemen uygulanir, kaydedilir ve dinleyiciler haberdar edilir',
    () async {
      final store = FakeSettingsStore();
      final c = await SettingsController.load(store, 'en');
      var notified = 0;
      c.addListener(() => notified++);

      await c.setLanguage(LanguageChoice.turkish);
      await c.setTheme(ThemeChoice.dark);

      expect(c.settings.language, LanguageChoice.turkish);
      expect(store.stored?.theme, ThemeChoice.dark);
      expect(store.stored?.language, LanguageChoice.turkish);
      expect(notified, greaterThan(0));
      expect(c.lastSaveFailed, isFalse);
    },
  );

  test('kayit hatasinda secim gecerli kalir ve hata bildirilir', () async {
    final store = FakeSettingsStore(failSave: true);
    final c = await SettingsController.load(store, 'en');
    await c.setTheme(ThemeChoice.light);
    expect(c.settings.theme, ThemeChoice.light);
    expect(c.lastSaveFailed, isTrue);

    store.failSave = false;
    await c.setTheme(ThemeChoice.dark);
    expect(c.lastSaveFailed, isFalse);
  });
}
