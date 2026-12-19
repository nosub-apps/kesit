import 'package:flutter_test/flutter_test.dart';
import 'package:kesit/settings/domain/app_settings.dart';

void main() {
  group('AppSettings.firstLaunch', () {
    test('cihaz dili Turkce ise Turkce acar', () {
      expect(AppSettings.firstLaunch('tr').language, LanguageChoice.turkish);
    });

    test('cihaz dili Turkce degilse Ingilizce acar', () {
      expect(AppSettings.firstLaunch('de').language, LanguageChoice.english);
      expect(AppSettings.firstLaunch('').language, LanguageChoice.english);
    });

    test('varsayilan tema Sistem', () {
      expect(AppSettings.firstLaunch('tr').theme, ThemeChoice.system);
    });
  });

  test('LanguageChoice.fromCode bilinmeyen kodda Ingilizce doner', () {
    expect(LanguageChoice.fromCode(null), LanguageChoice.english);
    expect(LanguageChoice.fromCode('xx'), LanguageChoice.english);
    expect(LanguageChoice.fromCode('tr'), LanguageChoice.turkish);
  });

  test('copyWith yalnizca verilen alani degistirir', () {
    const s = AppSettings(
      language: LanguageChoice.turkish,
      theme: ThemeChoice.dark,
    );
    final c = s.copyWith(theme: ThemeChoice.light);
    expect(c.language, LanguageChoice.turkish);
    expect(c.theme, ThemeChoice.light);
  });
}
