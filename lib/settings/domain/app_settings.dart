enum ThemeChoice { light, dark, system }

enum LanguageChoice {
  turkish('tr'),
  english('en');

  const LanguageChoice(this.code);
  final String code;

  static LanguageChoice fromCode(String? code) => LanguageChoice.values
      .firstWhere((l) => l.code == code, orElse: () => english);
}

class AppSettings {
  const AppSettings({required this.language, required this.theme});

  final LanguageChoice language;
  final ThemeChoice theme;

  /// İlk açılışta cihaz dili Türkçe değilse İngilizce kullanılır.
  factory AppSettings.firstLaunch(String deviceLanguageCode) => AppSettings(
    language: LanguageChoice.fromCode(deviceLanguageCode),
    theme: ThemeChoice.system,
  );

  AppSettings copyWith({LanguageChoice? language, ThemeChoice? theme}) =>
      AppSettings(
        language: language ?? this.language,
        theme: theme ?? this.theme,
      );
}
