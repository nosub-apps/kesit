import 'package:flutter_test/flutter_test.dart';
import 'package:kesit/update/domain/update_controller.dart';
import 'package:kesit/update/domain/update_ports.dart';
import 'package:kesit/update/domain/version.dart';

import 'fake_update_ports.dart';

void main() {
  late FakeSource source;
  late FakeDownloader downloader;
  late FakePlatform platform;
  late FakePreferences prefs;

  UpdateController make({
    Version? current = const Version(1, 0, 0),
    FakePlatform? p,
  }) => UpdateController(
    currentVersion: current,
    source: source,
    downloader: downloader,
    platform: p ?? platform,
    preferences: prefs,
  );

  setUp(() {
    source = FakeSource()..next = release();
    downloader = FakeDownloader();
    platform = FakePlatform();
    prefs = FakePreferences();
  });

  group('tercih', () {
    test('hic secilmediyse null, acilista denetlenmez', () async {
      final c = make();
      await c.load();
      expect(c.enabled, isNull);
      await c.checkOnStartup();
      expect(source.calls, 0);
    });

    test('okunamayan tercih secilmemis sayilir', () async {
      prefs.failLoad = true;
      final c = make();
      await c.load();
      expect(c.enabled, isNull);
    });

    test('acilinca kaydedilir ve hemen denetlenir', () async {
      final c = make();
      await c.setEnabled(true);
      expect(prefs.value, isTrue);
      expect(c.state, isA<UpdateAvailable>());
    });

    test('kapatilinca bant kalkar', () async {
      final c = make();
      await c.setEnabled(true);
      await c.setEnabled(false);
      expect(prefs.value, isFalse);
      expect(c.state, isA<UpdateIdle>());
    });
  });

  group('denetim', () {
    test('acikken acilista yeni surumu bulur', () async {
      prefs.value = true;
      final c = make();
      await c.load();
      await c.checkOnStartup();
      expect(
        (c.state as UpdateAvailable).release.version,
        const Version(1, 1, 0),
      );
    });

    test('ayni ya da eski surumde sessiz denetim bir sey gostermez', () async {
      source.next = release(version: '1.0.0');
      final c = make();
      await c.check(silent: true);
      expect(c.state, isA<UpdateIdle>());
    });

    test('elle denetimde guncel oldugunu soyler', () async {
      source.next = release(version: '0.9.9');
      final c = make();
      await c.check();
      expect(c.state, isA<UpdateUpToDate>());
    });

    test('ag hatasi sessizde gizlenir, elle denetimde gosterilir', () async {
      source.error = StateError('ag yok');
      final c = make();
      await c.check(silent: true);
      expect(c.state, isA<UpdateIdle>());
      await c.check();
      expect((c.state as UpdateFailed).error, UpdateError.checkFailed);
    });

    test('surum bilgisi olmayan derleme denetim yapmaz', () async {
      final c = make(current: null);
      expect(c.canCheck, isFalse);
      await c.check();
      expect(source.calls, 0);
    });

    test('dismiss bandi kapatir', () async {
      final c = make();
      await c.check();
      c.dismiss();
      expect(c.state, isA<UpdateIdle>());
    });
  });

  group('guncelleme', () {
    test('ozet dogruysa indirip kurar', () async {
      final c = make();
      await c.check();
      final seen = <double>[];
      c.addListener(() {
        if (c.state case UpdateDownloading(:final progress?)) {
          seen.add(progress);
        }
      });
      await c.update();
      expect(seen, [0.5]);
      expect(platform.installed, ['/tmp/$apkName']);
      expect(c.state, isA<UpdateInstalling>());
    });

    test('ozet tutmazsa kurmaz', () async {
      downloader.hash = 'd' * 64;
      final c = make();
      await c.check();
      await c.update();
      expect(platform.installed, isEmpty);
      expect((c.state as UpdateFailed).error, UpdateError.checksumMismatch);
    });

    test('ozet listesi yoksa kurmaz', () async {
      source.next = release(withSums: false);
      final c = make();
      await c.check();
      await c.update();
      expect(downloader.calls, 0);
      expect((c.state as UpdateFailed).error, UpdateError.checksumMismatch);
    });

    test('indirme hatasi tekrar denenebilir', () async {
      downloader.error = StateError('kesildi');
      final c = make();
      await c.check();
      await c.update();
      expect((c.state as UpdateFailed).error, UpdateError.downloadFailed);
      downloader.error = null;
      await c.update();
      expect(c.state, isA<UpdateInstalling>());
    });

    test(
      'izin gerekince bekler, izin sonrasi yeniden indirmeden kurar',
      () async {
        platform.result = InstallResult.needsPermission;
        final c = make();
        await c.check();
        await c.update();
        expect(c.state, isA<UpdateNeedsPermission>());
        platform.result = InstallResult.started;
        await c.update();
        expect(downloader.calls, 1);
        expect(c.state, isA<UpdateInstalling>());
      },
    );

    test('kurulum hatasi gosterilir', () async {
      platform.error = StateError('acilmadi');
      final c = make();
      await c.check();
      await c.update();
      expect((c.state as UpdateFailed).error, UpdateError.installFailed);
    });

    test(
      'kendiliginden kurulamayan platformda indirme sayfasini acar',
      () async {
        final p = FakePlatform(packageSuffixes: const []);
        final c = make(p: p);
        await c.check();
        await c.update();
        expect(p.opened, [Uri.parse('https://example.test/page')]);
        expect(downloader.calls, 0);
      },
    );

    test('tarayici acilamazsa hata gosterilir', () async {
      final p = FakePlatform(packageSuffixes: const [])
        ..pageError = StateError('yok');
      final c = make(p: p);
      await c.check();
      await c.update();
      expect((c.state as UpdateFailed).error, UpdateError.pageFailed);
    });

    test('islemciye ozel paket varsa onu, yoksa genel paketi secer', () async {
      final p = FakePlatform(
        packageSuffixes: const ['-android-arm64-v8a.apk', '-android.apk'],
      );
      final c = make(p: p);
      await c.check();
      await c.update();
      expect(p.installed, ['/tmp/$apkName']);
    });

    test('paket yoksa indirme sayfasini acar', () async {
      final p = FakePlatform(packageSuffixes: const ['-setup.exe']);
      final c = make(p: p);
      await c.check();
      await c.update();
      expect(p.opened, hasLength(1));
    });

    test('yeni surum yokken update bir sey yapmaz', () async {
      final c = make();
      await c.update();
      expect(downloader.calls, 0);
      expect(platform.opened, isEmpty);
    });
  });
}
