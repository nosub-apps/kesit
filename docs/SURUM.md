# Sürüm yayımlama / Publishing a release

Bu belge projeyi yönetenler içindir. / This page is for maintainers.

## Türkçe

1. `CHANGELOG.md`'deki **Yayımlanmadı / Unreleased** başlığını `[1.2.3] - YYYY-AA-GG` yap, üstüne boş bir Unreleased başlığı ekle ve main'e birleştir. Her madde `Türkçe / English` biçiminde olmalı; sürüm notu bu satırlardan iki dilde üretilir.
2. **Actions → Surum → Run workflow**'a gir. Sürüm numarasını ve elle denediğin platformları (örnek: `Linux, Android`) yaz. Denenmeyenler notta "Elle test edilmedi" diye çıkar.
3. Sonuç taslak Release olur: paketler, `SHA256SUMS.txt` ve iki dilde not. Kontrol edip **Publish release**'e bas. Etiket o an oluşur ve uygulama içi güncelleme yeni sürümü görmeye başlar.

APK imzası için şu dört secret gerekir: `ANDROID_KEYSTORE_BASE64`, `ANDROID_STORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`. İmzalama anahtarı kaybolursa uygulamanın güncellemesi yayımlanamaz; yedeğini güvenli bir yerde sakla.

## English

1. In `CHANGELOG.md`, rename **Yayımlanmadı / Unreleased** to `[1.2.3] - YYYY-MM-DD`, add an empty Unreleased heading above it and merge to main. Write every entry as `Türkçe / English`; the release notes are built from those lines in both languages.
2. Open **Actions → Surum → Run workflow**. Enter the version and the platforms you tried by hand (for example `Linux, Android`). The rest are listed as "Not tested by hand" in the notes.
3. You get a draft release with the packages, `SHA256SUMS.txt` and bilingual notes. Check it and click **Publish release**. That creates the tag, and the in-app update starts offering the new version.

Signing the APK needs four secrets: `ANDROID_KEYSTORE_BASE64`, `ANDROID_STORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`. If the signing key is lost, no update can ever be published for the app, so keep a backup somewhere safe.
