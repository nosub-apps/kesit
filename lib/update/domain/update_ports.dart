import 'release.dart';

/// Son yayımlanmış sürümü ve küçük metin dosyalarını getirir.
abstract interface class ReleaseSource {
  Future<Release> latest();

  Future<String> fetchText(Uri url);
}

class DownloadedFile {
  const DownloadedFile(this.path, this.sha256);

  final String path;
  final String sha256;
}

abstract interface class PackageDownloader {
  /// [onProgress] 0 ile 1 arasında değer alır; boyut bilinmiyorsa çağrılmaz.
  Future<DownloadedFile> download(
    ReleaseAsset asset,
    void Function(double) onProgress,
  );
}

enum InstallResult { started, needsPermission }

/// Bu cihazda güncellemenin nasıl yapılacağını bilir.
abstract interface class PlatformUpdater {
  /// Kendiliğinden kurulabilen paketin ad sonları, tercih sırasıyla; boşsa indirme sayfası açılır.
  List<String> get packageSuffixes;

  Future<InstallResult> install(String path);

  Future<void> openPage(Uri url);
}

abstract interface class UpdatePreferenceStore {
  /// Kullanıcı henüz seçmediyse null döner.
  Future<bool?> load();

  Future<void> save(bool enabled);
}
