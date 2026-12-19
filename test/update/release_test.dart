import 'package:flutter_test/flutter_test.dart';
import 'package:kesit/update/domain/checksums.dart';
import 'package:kesit/update/domain/release.dart';
import 'package:kesit/update/domain/version.dart';

void main() {
  final json = <String, Object?>{
    'tag_name': 'v1.1.0',
    'html_url': 'https://github.com/nosub-apps/kesit/releases/tag/v1.1.0',
    'assets': [
      {
        'name': 'kesit-1.1.0-android.apk',
        'browser_download_url': 'https://example.test/a.apk',
      },
      {'name': 'eksik-url'},
      {
        'name': 'SHA256SUMS.txt',
        'browser_download_url': 'https://example.test/sums',
      },
    ],
  };

  test('GitHub yanitini okur, eksik paketleri atlar', () {
    final r = Release.fromGitHubJson(json);
    expect(r.version, const Version(1, 1, 0));
    expect(r.assets.map((a) => a.name), [
      'kesit-1.1.0-android.apk',
      'SHA256SUMS.txt',
    ]);
    expect(r.assetEndingWith('-android.apk')!.downloadUrl.host, 'example.test');
    expect(r.assetEndingWith('-setup.exe'), isNull);
    expect(
      r.firstAssetEndingWith(['-android-x86_64.apk', '-android.apk'])!.name,
      'kesit-1.1.0-android.apk',
    );
    expect(r.firstAssetEndingWith([]), isNull);
  });

  test('etiket surum degilse FormatException atar', () {
    expect(
      () => Release.fromGitHubJson({...json, 'tag_name': 'son-hali'}),
      throwsFormatException,
    );
    expect(
      () => Release.fromGitHubJson({...json, 'assets': null}),
      throwsFormatException,
    );
  });

  test('SHA256SUMS satirlarini okur', () {
    final a = 'A' * 64;
    final b = 'b' * 64;
    final sums = parseChecksums(
      '$a  kesit.apk\n$b *kesit setup.exe\nbozuk satir\n',
    );
    expect(sums, {'kesit.apk': 'a' * 64, 'kesit setup.exe': b});
  });
}
