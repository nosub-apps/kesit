# Kesit

[English](README.en.md)

PDF dosyalarını birleştiren, sayfalarını ayıran, sıralayan, döndüren ve silen bir araç. Dosyaların hiçbir yere yüklenmez; her şey kendi cihazında yapılır.

![500 sayfalık raporun sonuna 10 sayfalık ek eklenmiş, eklerden 3 sayfa seçili](docs/images/kesit-tr-acik.png)

**Ücretsiz · Reklamsız · Hesap istemez · Veri toplamaz**

## İndir

En son sürümü [Releases](https://github.com/nosub-apps/kesit/releases/latest) sayfasından indir.

| Cihazın | İndireceğin dosya |
|---|---|
| Windows | `kesit-SURUM-windows-x64-setup.exe` |
| macOS | `kesit-SURUM-macos.dmg` |
| Linux | `kesit-SURUM-linux-x86_64.AppImage` |
| Android | `kesit-SURUM-android-arm64-v8a.apk` |

Android'de bu dosya son yıllarda çıkan hemen her telefonda çalışır. Kurulumda "uygulama telefonunla uyumlu değil" uyarısı çıkarsa daha büyük olan `kesit-SURUM-android.apk` dosyasını indir; o her telefonda çalışır.

Kurmadan kullanmak istersen Windows için `windows-x64.zip`, Linux için `linux-x64.tar.gz` dosyası da var: açıp içindeki `kesit` dosyasını çalıştırman yeterli.

## Kurulum

### Windows

1. `setup.exe` dosyasını indir ve çift tıkla.
2. "Windows bilgisayarınızı korudu" uyarısı çıkarsa **Ek bilgi**'ye, sonra **Yine de çalıştır**'a tıkla.
3. Kurulum yalnızca senin hesabına yapılır, yönetici şifresi istemez. **İleri** ile ilerleyip **Bitir**'e tıkla. Kesit Başlat menüsünde yer alır.

Kaldırmak için: **Ayarlar → Uygulamalar → Yüklü uygulamalar**'da Kesit'i bul, **Kaldır**'a tıkla.

### macOS

1. `dmg` dosyasını indir ve çift tıkla. Açılan pencerede Kesit ve Uygulamalar klasörü görünür.
2. Kesit'i Uygulamalar klasörünün üzerine sürükle.
3. İlk açılışta "açılamıyor" uyarısı çıkarsa **Sistem Ayarları → Gizlilik ve Güvenlik**'e git, en altta Kesit için **Yine de Aç**'a tıkla.

### Linux

1. `AppImage` dosyasını indir.
2. Dosya yöneticisinde sağ tıklayıp **Özellikler → İzinler**'e gir, **Programın çalışmasına izin ver** kutusunu işaretle.
3. Dosyaya çift tıkla. Kurulum gerekmez; istersen dosyayı istediğin klasöre taşıyabilirsin.

### Android

1. Telefonundan `apk` dosyasını indir ve dokun.
2. "Bilinmeyen kaynaklardan yükleme" izni istenirse, dosyayı açtığın uygulama (örneğin tarayıcı) için izin ver.
3. **Yükle**'ye dokun.
4. Play Protect uygulamanın engellendiğini söylerse ayrıntıları açıp **Yine de yükle**'ye dokun. Bu uyarı, Google'a kayıtlı olmayan geliştiricilerin her uygulamasında çıkar.

### Neden uyarı çıkıyor?

Windows ve macOS, ücretli geliştirici sertifikasıyla imzalanmamış uygulamalar için uyarı gösterir. Kesit ücretsiz bir proje olduğu için bu sertifikayı almıyor; uyarı dosyanın zararlı olduğu anlamına gelmez. Android'de de Play Store dışından yüklenen her uygulama için izin istenir.

İndirdiğin dosyanın değişmediğini kontrol etmek için Releases sayfasındaki `SHA256SUMS.txt` listesiyle karşılaştır:

- Windows: dosyanın bulunduğu klasörde PowerShell açıp `Get-FileHash dosya-adı` yaz.
- macOS ve Linux: Terminal'de `shasum -a 256 dosya-adı` yaz.

Çıkan uzun kod listedekiyle aynı olmalı.

## Kullanım

1. **PDF ekle**'ye bas ve bir ya da birkaç dosya seç. Her sayfanın altında hangi dosyanın kaçıncı sayfası olduğu yazar. Eklenen dosyalar ipucu yazısının altında adlarıyla listelenir. Bir dosyanın adına tıklarsan sayfaları tek karta toplanır, yeniden tıklayınca açılır. Sadece birkaç dosyayı birleştireceksen her birini karta topla, kartları sürükleyip sırala ve kaydet. Bir dosyanın arasına başka dosyadan sayfa koyduysan, o sayfa da kartın içinde kalır ve kartla birlikte taşınır.
2. Sayfaya dokunarak seç. Shift ile tıklarsan aradaki sayfalar da seçilir. **Seç → Sayfa numarasıyla seç** ile "1-10, 15" gibi yazabilirsin.
3. Seçili sayfaları sürükleyip istediğin yere bırak. Dokunmatik ekranda önce basılı tut. Ayrıca seçili sayfaları **Döndür**, **Taşı** (en başa, en sona ya da belirli bir sayfanın önüne) veya **Sil** ile düzenle.
4. Sayfayı okumak için çift tıkla ya da büyüteç simgesine bas. Bilgisayarda fare tekerleği imlecin olduğu yere yakınlaştırır. Yakınken sayfayı fareyle sürükleyerek ya da ok tuşlarıyla gezersin; Page Up ve Page Down sayfa değiştirir, çift tıklama ekrana sığdırır.
5. Hiç sayfa seçili değilken **Hepsini tek PDF'te birleştir**, sayfa seçiliyken **… sayfayı yeni PDF olarak kaydet** düğmesini kullan.

Kaydetmek her zaman yeni bir dosya oluşturur; orijinal dosyalarına dokunulmaz.

### Güncelleme

**Yeni sürümleri denetle** açıksa, yeni sürüm çıktığında üstte bir bant görünür.

- Android ve kurulum programıyla kurulmuş Windows: **Güncelle**'ye bas, yeni sürüm indirilip kurulur. Android ilk seferde Kesit'e uygulama yükleme izni vermeni ister.
- macOS, Linux ve zip'ten açılan Windows: **İndir**'e bas, indirme sayfası açılır. Yeni dosyayı eskisinin yerine koyman yeterli.

## Gizlilik

- Topladığı veri: yok.
- PDF'lerin: hiçbir yere gönderilmez, her işlem cihazında yapılır.
- Ayarların saklandığı yer: yalnızca senin cihazın.
- İnternet bağlantısı: yalnızca **Yeni sürümleri denetle** açıksa. İlk açılışta sorulur, varsayılan kapalıdır; Ayarlar → Güncellemeler'den değiştirilir.
  - Kesit açılırken `api.github.com` adresine "Kesit'in son sürümü hangisi?" diye sorar. GitHub bu sırada IP adresini, saati ve tarayıcı kimliği olarak yalnızca `Kesit` yazısını görür. Hesap, cihaz ya da dosya bilgisi gönderilmez.
  - **Güncelle**'ye basarsan yeni paket ve `SHA256SUMS.txt` GitHub'dan indirilir. Paket bu listeyle doğrulanmadan kurulmaz.
  - Android'de bu yüzden internet ve "uygulama yükleme" izinleri istenir. Denetim kapalıyken ikisi de kullanılmaz.

## Sık sorunlar

| Sorun | Çözüm |
|---|---|
| "Şifreli" hatası | Kesit şifreli PDF'leri açmaz. Şifreyi dosyayı oluşturan uygulamada kaldırıp yeniden ekle. |
| "Açılamadı" hatası | Dosya bozuk olabilir. Başka bir PDF görüntüleyicide açılıyor mu kontrol et. |
| Linux'ta AppImage açılmıyor | Bazı dağıtımlarda AppImage için ek paket gerekir. Onun yerine `tar.gz` dosyasını indirip açabilirsin. |
| "300 MB'tan büyük" hatası | Bu boyuttaki dosyalar telefonlarda belleği aşabildiği için reddedilir. |

Listede yoksa [issue aç](https://github.com/nosub-apps/kesit/issues/new/choose).

## Kullanılan teknolojiler

| Teknoloji | Neden seçildi |
|---|---|
| Flutter 3.50 | Tek kod tabanından Windows, macOS, Linux ve Android paketi üretir |
| shared_preferences | Dil ve tema seçimini yalnızca cihazda saklar |
| pdfrx (PDFium) | PDF'leri cihazda açar, birleştirir ve döndürür |
| file_picker | Sistemin dosya açma ve kaydetme pencerelerini kullanır |
| Inno Setup, appimagetool | Windows kurulum programını ve Linux AppImage paketini üretir |

## Kaynaktan derleme

Gerekenler: [Flutter 3.50.3](https://docs.flutter.dev/get-started/install). Android için JDK 17 ve Android SDK, Linux için `libgtk-3-dev` ve `ninja-build`.

```bash
flutter pub get
./scripts/check_translations.sh
flutter test
flutter run
```

Paket üretmek için: `flutter build linux` (ya da `windows`, `macos`, `apk`), ardından `packaging/package.sh linux 1.2.3`. Kurulum paketleri `dist/` klasörüne yazılır; Windows'ta [Inno Setup 6](https://jrsoftware.org/isinfo.php), Linux'ta `desktop-file-utils` gerekir.

Sürüm yayımlama adımları proje yöneticileri için [docs/SURUM.md](docs/SURUM.md) dosyasında.

## Katkı

[Katkı rehberi](https://github.com/nosub-apps/.github/blob/main/CONTRIBUTING.md)

## Lisans

[GPLv3](LICENSE)
