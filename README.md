# Kesit

[English](README.en.md)

PDF dosyalarını birleştiren, sayfalarını ayıran, sıralayan, döndüren ve silen bir araç. Dosyaların hiçbir yere yüklenmez; her şey kendi cihazında yapılır.

<!-- Ekran görüntüsü: ilk sürümden sonra gerçek uygulamadan eklenecek -->

**Ücretsiz · Reklamsız · Hesap istemez · Veri toplamaz**

## İndir

En son sürümü [Releases](https://github.com/nosub-apps/kesit/releases/latest) sayfasından indir.

| Cihazın | İndireceğin dosya |
|---|---|
| Windows | `kesit-SURUM-windows-x64.zip` |
| macOS | `kesit-SURUM-macos.zip` |
| Linux | `kesit-SURUM-linux-x64.tar.gz` |
| Android | `kesit-SURUM-android.apk` |

## Kurulum

### Windows

1. Zip dosyasını indir, sağ tıklayıp **Tümünü ayıkla**'yı seç.
2. Çıkan klasördeki `kesit.exe` dosyasına çift tıkla.
3. "Windows bilgisayarınızı korudu" uyarısı çıkarsa **Ek bilgi**'ye, sonra **Yine de çalıştır**'a tıkla.

### macOS

1. Zip dosyasını indir ve çift tıklayarak aç; `Kesit.app` çıkar.
2. `Kesit.app`'i **Uygulamalar** klasörüne sürükle.
3. İlk açılışta "açılamıyor" uyarısı çıkarsa **Sistem Ayarları → Gizlilik ve Güvenlik**'e git, en altta Kesit için **Yine de Aç**'a tıkla.

### Linux

1. `tar.gz` dosyasını indir ve dosya yöneticisinde sağ tıklayıp **Buraya çıkar**'ı seç.
2. Çıkan klasördeki `kesit` dosyasına çift tıkla.

### Android

1. Telefonundan `apk` dosyasını indir ve dokun.
2. "Bilinmeyen kaynaklardan yükleme" izni istenirse, dosyayı açtığın uygulama (örneğin tarayıcı) için izin ver.
3. **Yükle**'ye dokun.

### Neden uyarı çıkıyor?

Windows ve macOS, ücretli geliştirici sertifikasıyla imzalanmamış uygulamalar için uyarı gösterir. Kesit ücretsiz bir proje olduğu için bu sertifikayı almıyor; uyarı dosyanın zararlı olduğu anlamına gelmez. Android'de de Play Store dışından yüklenen her uygulama için izin istenir.

İndirdiğin dosyanın değişmediğini kontrol etmek için Releases sayfasındaki `SHA256SUMS.txt` listesiyle karşılaştır:

- Windows: dosyanın bulunduğu klasörde PowerShell açıp `Get-FileHash dosya-adı` yaz.
- macOS ve Linux: Terminal'de `shasum -a 256 dosya-adı` yaz.

Çıkan uzun kod listedekiyle aynı olmalı.

## Kullanım

1. **PDF ekle**'ye bas ve bir ya da birkaç dosya seç. Her dosya kendi başlığı altında görünür; uzun dosyalar başlığa tıklayarak açılıp kapanır.
2. Sayfaya dokunarak seç. Shift ile tıklarsan aradaki sayfalar da seçilir. **Seç → Sayfa numarasıyla seç** ile "1-10, 15" gibi yazabilirsin.
3. Seçili sayfaları **Döndür**, **Taşı** (en başa, en sona ya da belirli bir sayfanın önüne) veya **Sil** ile düzenle. Bütün bir dosyayı başlıktaki oklarla yukarı ya da aşağı taşıyabilirsin.
4. Sayfayı okumak için çift tıkla, basılı tut ya da büyüteç simgesine bas.
5. Hiç sayfa seçili değilken **Hepsini tek PDF'te birleştir**, sayfa seçiliyken **… sayfayı yeni PDF olarak kaydet** düğmesini kullan.

Kaydetmek her zaman yeni bir dosya oluşturur; orijinal dosyalarına dokunulmaz.

## Gizlilik

- Topladığı veri: yok.
- İnternet bağlantısı: kullanmaz. Android sürümü internet izni bile istemez.
- Ayarların saklandığı yer: yalnızca senin cihazın.

## Sık sorunlar

| Sorun | Çözüm |
|---|---|
| "Şifreli" hatası | Kesit şifreli PDF'leri açmaz. Şifreyi dosyayı oluşturan uygulamada kaldırıp yeniden ekle. |
| "Açılamadı" hatası | Dosya bozuk olabilir. Başka bir PDF görüntüleyicide açılıyor mu kontrol et. |
| "300 MB'tan büyük" hatası | Bu boyuttaki dosyalar telefonlarda belleği aşabildiği için reddedilir. |

Listede yoksa [issue aç](https://github.com/nosub-apps/kesit/issues/new/choose).

## Kullanılan teknolojiler

| Teknoloji | Neden seçildi |
|---|---|
| Flutter 3.50 | Tek kod tabanından Windows, macOS, Linux ve Android paketi üretir |
| shared_preferences | Dil ve tema seçimini yalnızca cihazda saklar |
| pdfrx (PDFium) | PDF'leri cihazda açar, birleştirir ve döndürür |
| file_picker | Sistemin dosya açma ve kaydetme pencerelerini kullanır |

## Kaynaktan derleme

Gerekenler: [Flutter 3.50.3](https://docs.flutter.dev/get-started/install). Android için JDK 17 ve Android SDK, Linux için `libgtk-3-dev` ve `ninja-build`.

```bash
flutter pub get
./scripts/check_translations.sh
flutter test
flutter run
```

Paket üretmek için: `flutter build linux` (ya da `windows`, `macos`, `apk`).

### Sürüm yayımlama

Sürümler **Actions → Surum → Run workflow** ile başlatılır; sürüm numarası girilir, sonuç taslak Release olur. APK imzası için şu dört secret gerekir: `ANDROID_KEYSTORE_BASE64`, `ANDROID_STORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`. İmzalama anahtarı kaybolursa uygulamanın güncellemesi yayımlanamaz; yedeğini güvenli bir yerde sakla.

## Katkı

[Katkı rehberi](https://github.com/nosub-apps/.github/blob/main/CONTRIBUTING.md)

## Lisans

[GPLv3](LICENSE)
