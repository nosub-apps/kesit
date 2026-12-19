# Çalışma talimatları

Bu repo NoSub Apps'e ait tek bir uygulamadır. Başlamadan önce standartları oku:
https://raw.githubusercontent.com/nosub-apps/roadmap/main/STANDARTLAR.md

Standartlara ulaşamazsan bile şunlar her zaman geçerlidir:

- Telemetri, analitik, reklam, hesap açma ve ücretli özellik eklenmez.
- Uygulamanın işi gerektirmedikçe ağ bağlantısı kurulmaz.
- Bağımlılık lisansı GPLv3 ile uyumlu olmalıdır.
- Her arayüz metninin Türkçesi ve İngilizcesi dil dosyalarında bulunur, çeviri kelime kelime yapılmaz.
- Açık, Koyu ve Sistem temaları desteklenir, renkler tema dosyasında durur.
- Başka bir ürünün adı, logosu, tasarımı ya da kodu kullanılmaz.
- Şifre, token ve imzalama anahtarı repoya yazılmaz.

Commit mesajları Türkçe, Türkçe karaktersiz, kısa ve sade. Ortak yazar satırı ya da araç imzası eklenmez.

## Yapı

`lib/<özellik>/{domain,data,ui}`: iş mantığı `domain`'de, Flutter arayüzü olmadan test edilir. Renkler yalnızca `lib/theme/app_theme.dart`'ta, metinler `lib/l10n/*.arb`'de.

## Bu uygulama

- Amaç: PDF dosyalarını cihazda birleştirmek, bölmek, sıralamak, döndürmek ve sayfa silmek.
- Kapsam dışı (v1): OCR, imza, sıkıştırma, şifreli PDF açma, PDF içeriğini düzenleme.
- Çalıştırma: `flutter run`
- Test: `./scripts/check_translations.sh && flutter analyze && flutter test`
