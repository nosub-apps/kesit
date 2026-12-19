import 'dart:ffi';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../domain/update_ports.dart';

PlatformUpdater platformUpdater() {
  if (Platform.isAndroid) return AndroidUpdater();
  if (Platform.isWindows) return WindowsUpdater();
  return PageOnlyUpdater();
}

/// macOS ve Linux: paket kendiliğinden kurulmaz, indirme sayfası açılır.
class PageOnlyUpdater implements PlatformUpdater {
  @override
  List<String> get packageSuffixes => const [];

  @override
  Future<InstallResult> install(String path) =>
      throw UnsupportedError('Bu platformda kurulum sayfadan yapılır');

  @override
  Future<void> openPage(Uri url) async {
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      throw StateError('Tarayıcı açılamadı');
    }
  }
}

class AndroidUpdater extends PageOnlyUpdater {
  static const _channel = MethodChannel('kesit/update');

  // İşlemciye özel APK küçüktür; yoksa her telefonda çalışan büyük APK kullanılır.
  @override
  List<String> get packageSuffixes => [
    if (_abiNames[Abi.current()] case final abi?) '-android-$abi.apk',
    '-android.apk',
  ];

  static const _abiNames = {
    Abi.androidArm64: 'arm64-v8a',
    Abi.androidArm: 'armeabi-v7a',
    Abi.androidX64: 'x86_64',
  };

  @override
  Future<InstallResult> install(String path) async {
    final result = await _channel.invokeMethod<String>('installApk', {
      'path': path,
    });
    return result == 'started'
        ? InstallResult.started
        : InstallResult.needsPermission;
  }
}

class WindowsUpdater extends PageOnlyUpdater {
  // Kurulum programıyla kurulan kopyada kaldırıcı yanında durur; zip'ten açılanda yoktur.
  static bool get _installedBySetup =>
      File('${File(Platform.resolvedExecutable).parent.path}\\unins000.exe')
          .existsSync();

  @override
  List<String> get packageSuffixes =>
      _installedBySetup ? const ['-windows-x64-setup.exe'] : const [];

  @override
  Future<InstallResult> install(String path) async {
    await Process.start(path, [
      '/SILENT',
      '/SUPPRESSMSGBOXES',
      '/NORESTART',
    ], mode: ProcessStartMode.detached);
    // Kurulum programı dosyaları değiştirebilsin diye uygulama kapanır; kurulum bitince yeniden açar.
    exit(0);
  }
}
