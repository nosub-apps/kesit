import 'package:flutter/foundation.dart';

import 'checksums.dart';
import 'release.dart';
import 'update_ports.dart';
import 'version.dart';

enum UpdateError {
  checkFailed,
  downloadFailed,
  checksumMismatch,
  installFailed,
  pageFailed,
}

sealed class UpdateState {
  const UpdateState();
}

/// Gösterilecek bir şey yok.
class UpdateIdle extends UpdateState {
  const UpdateIdle();
}

class UpdateChecking extends UpdateState {
  const UpdateChecking();
}

/// Elle denetlendi, yeni sürüm yok.
class UpdateUpToDate extends UpdateState {
  const UpdateUpToDate();
}

class UpdateAvailable extends UpdateState {
  const UpdateAvailable(this.release);
  final Release release;
}

class UpdateDownloading extends UpdateState {
  const UpdateDownloading(this.release, this.progress);
  final Release release;

  /// Boyut bilinmiyorsa null.
  final double? progress;
}

/// Android, bu uygulamanın paket kurmasına henüz izin vermedi.
class UpdateNeedsPermission extends UpdateState {
  const UpdateNeedsPermission(this.release);
  final Release release;
}

class UpdateInstalling extends UpdateState {
  const UpdateInstalling(this.release);
  final Release release;
}

class UpdateFailed extends UpdateState {
  const UpdateFailed(this.error, [this.release]);
  final UpdateError error;
  final Release? release;
}

class UpdateController extends ChangeNotifier {
  UpdateController({
    required this.currentVersion,
    required this._source,
    required this._downloader,
    required this._platform,
    required this._preferences,
  });

  /// Sürüm akışı dışında derlenen kopyalarda null; bunlar denetim yapmaz.
  final Version? currentVersion;
  final ReleaseSource _source;
  final PackageDownloader _downloader;
  final PlatformUpdater _platform;
  final UpdatePreferenceStore _preferences;

  bool? _enabled;
  UpdateState _state = const UpdateIdle();
  DownloadedFile? _downloaded;
  Version? _downloadedVersion;

  /// Kullanıcı henüz seçmediyse null.
  bool? get enabled => _enabled;
  UpdateState get state => _state;
  bool get canCheck => currentVersion != null;

  /// Bu cihazda güncelleme kurulmaz, indirme sayfası açılır.
  bool get opensDownloadPage => _platform.packageSuffix == null;

  Future<void> load() async {
    try {
      _enabled = await _preferences.load();
    } catch (_) {
      // Okunamayan tercih, sorulmamış sayılır.
      _enabled = null;
    }
    notifyListeners();
  }

  Future<void> setEnabled(bool value) async {
    _enabled = value;
    if (!value) _state = const UpdateIdle();
    notifyListeners();
    try {
      await _preferences.save(value);
    } catch (_) {
      // Kaydedilemezse seçim bu oturumda yine geçerli; sonraki açılışta yeniden sorulur.
    }
    if (value) await check(silent: true);
  }

  Future<void> checkOnStartup() async {
    if (_enabled == true) await check(silent: true);
  }

  /// [silent] açıkken hata ve "güncel" sonucu gösterilmez; açılıştaki denetim kullanıcıyı rahatsız etmez.
  Future<void> check({bool silent = false}) async {
    final current = currentVersion;
    if (current == null || _state is UpdateChecking) return;
    if (_state is UpdateDownloading || _state is UpdateInstalling) return;
    _set(const UpdateChecking());
    try {
      final release = await _source.latest();
      if (release.version > current) {
        _set(UpdateAvailable(release));
      } else {
        _set(silent ? const UpdateIdle() : const UpdateUpToDate());
      }
    } catch (_) {
      _set(
        silent
            ? const UpdateIdle()
            : const UpdateFailed(UpdateError.checkFailed),
      );
    }
  }

  void dismiss() => _set(const UpdateIdle());

  Future<void> update() async {
    final release = switch (_state) {
      UpdateAvailable(:final release) => release,
      UpdateNeedsPermission(:final release) => release,
      UpdateFailed(:final release?) => release,
      _ => null,
    };
    if (release == null) return;

    final suffix = _platform.packageSuffix;
    final asset = suffix == null ? null : release.assetEndingWith(suffix);
    if (asset == null) {
      try {
        await _platform.openPage(release.pageUrl);
      } catch (_) {
        _set(UpdateFailed(UpdateError.pageFailed, release));
      }
      return;
    }

    var file = _downloadedVersion == release.version ? _downloaded : null;
    if (file == null) {
      file = await _downloadVerified(release, asset);
      if (file == null) return;
      _downloaded = file;
      _downloadedVersion = release.version;
    }

    try {
      final result = await _platform.install(file.path);
      _set(
        result == InstallResult.started
            ? UpdateInstalling(release)
            : UpdateNeedsPermission(release),
      );
    } catch (_) {
      _set(UpdateFailed(UpdateError.installFailed, release));
    }
  }

  Future<DownloadedFile?> _downloadVerified(
    Release release,
    ReleaseAsset asset,
  ) async {
    _set(UpdateDownloading(release, null));
    final Map<String, String> sums;
    final DownloadedFile file;
    try {
      final sumsAsset = release.assetEndingWith(Release.checksumsName);
      if (sumsAsset == null) {
        _set(UpdateFailed(UpdateError.checksumMismatch, release));
        return null;
      }
      sums = parseChecksums(await _source.fetchText(sumsAsset.downloadUrl));
      file = await _downloader.download(
        asset,
        (p) => _set(UpdateDownloading(release, p)),
      );
    } catch (_) {
      _set(UpdateFailed(UpdateError.downloadFailed, release));
      return null;
    }
    // Özet eşleşmezse dosya yolda bozulmuş ya da değiştirilmiştir; kurulmaz.
    if (sums[asset.name] != file.sha256.toLowerCase()) {
      _set(UpdateFailed(UpdateError.checksumMismatch, release));
      return null;
    }
    return file;
  }

  void _set(UpdateState next) {
    _state = next;
    notifyListeners();
  }
}
