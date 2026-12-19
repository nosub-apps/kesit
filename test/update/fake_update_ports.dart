import 'package:kesit/update/domain/release.dart';
import 'package:kesit/update/domain/update_controller.dart';
import 'package:kesit/update/domain/update_ports.dart';
import 'package:kesit/update/domain/version.dart';

const apkName = 'kesit-1.1.0-android.apk';
final apkHash = 'c' * 64;

Release release({String version = '1.1.0', bool withSums = true}) => Release(
  version: Version.tryParse(version)!,
  pageUrl: Uri.parse('https://example.test/page'),
  assets: [
    ReleaseAsset(apkName, Uri.parse('https://example.test/apk')),
    if (withSums)
      ReleaseAsset('SHA256SUMS.txt', Uri.parse('https://example.test/sums')),
  ],
);

class FakeSource implements ReleaseSource {
  Release? next;
  Object? error;
  String sums = '${'c' * 64}  $apkName\n';
  int calls = 0;

  @override
  Future<Release> latest() async {
    calls++;
    if (error != null) throw error!;
    return next!;
  }

  @override
  Future<String> fetchText(Uri url) async => sums;
}

class FakeDownloader implements PackageDownloader {
  String hash = 'c' * 64;
  Object? error;
  int calls = 0;

  @override
  Future<DownloadedFile> download(
    ReleaseAsset asset,
    void Function(double) onProgress,
  ) async {
    calls++;
    if (error != null) throw error!;
    onProgress(0.5);
    return DownloadedFile('/tmp/${asset.name}', hash);
  }
}

class FakePlatform implements PlatformUpdater {
  FakePlatform({this.packageSuffixes = const ['-android.apk']});

  @override
  final List<String> packageSuffixes;
  InstallResult result = InstallResult.started;
  Object? error;
  final installed = <String>[];
  final opened = <Uri>[];

  @override
  Future<InstallResult> install(String path) async {
    if (error != null) throw error!;
    installed.add(path);
    return result;
  }

  Object? pageError;

  @override
  Future<void> openPage(Uri url) async {
    if (pageError != null) throw pageError!;
    opened.add(url);
  }
}

class FakePreferences implements UpdatePreferenceStore {
  FakePreferences([this.value]);

  bool? value;
  bool failLoad = false;

  @override
  Future<bool?> load() async {
    if (failLoad) throw StateError('okunamadi');
    return value;
  }

  @override
  Future<void> save(bool enabled) async => value = enabled;
}

/// Sürüm bilgisi olmayan derleme: ilk açılış sorusu çıkmaz, ağa çıkılmaz.
UpdateController devBuildUpdates() => UpdateController(
  currentVersion: null,
  source: FakeSource(),
  downloader: FakeDownloader(),
  platform: FakePlatform(),
  preferences: FakePreferences(),
);
