# Sürüm yayımlama / Publishing a release

Bu belge projeyi yönetenler içindir. / This page is for maintainers.

## Türkçe

Sürümler **Actions → Surum → Run workflow** ile başlatılır; sürüm numarası girilir, sonuç taslak Release olur. APK imzası için şu dört secret gerekir: `ANDROID_KEYSTORE_BASE64`, `ANDROID_STORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`. İmzalama anahtarı kaybolursa uygulamanın güncellemesi yayımlanamaz; yedeğini güvenli bir yerde sakla.

## English

Start a release from **Actions → Surum → Run workflow** and enter the version number. The result is a draft release. Signing the APK needs four secrets: `ANDROID_KEYSTORE_BASE64`, `ANDROID_STORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`. If the signing key is lost, no update can ever be published for the app, so keep a backup somewhere safe.
