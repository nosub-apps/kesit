import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kesit/update/data/github_release_source.dart';
import 'package:kesit/update/data/http_package_downloader.dart';
import 'package:kesit/update/domain/release.dart';

void main() {
  late HttpServer server;
  late Uri base;
  final package = List<int>.generate(100000, (i) => i % 251);
  var latestStatus = 200;
  var latestBody = '';
  String? userAgent;

  setUp(() async {
    latestStatus = 200;
    latestBody = jsonEncode({
      'tag_name': 'v1.2.0',
      'html_url': 'https://example.test/page',
      'assets': [
        {'name': 'k.apk', 'browser_download_url': 'BASE/k.apk'},
      ],
    });
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    base = Uri.parse('http://${server.address.address}:${server.port}');
    server.listen((req) async {
      userAgent = req.headers.value(HttpHeaders.userAgentHeader);
      switch (req.uri.path) {
        case '/latest':
          req.response.statusCode = latestStatus;
          req.response.write(latestBody);
        case '/k.apk':
          req.response.contentLength = package.length;
          req.response.add(package);
        case '/sums':
          req.response.write('${'a' * 64}  k.apk\n');
        default:
          req.response.statusCode = 404;
      }
      await req.response.close();
    });
  });

  tearDown(() => server.close(force: true));

  test('son surumu okur ve kimlik olarak yalnizca Kesit gonderir', () async {
    final source = GitHubReleaseSource(latestUrl: base.resolve('/latest'));
    final r = await source.latest();
    expect(r.version.toString(), '1.2.0');
    expect(userAgent, 'Kesit');
    expect(await source.fetchText(base.resolve('/sums')), contains('k.apk'));
  });

  test('200 disi yanitta hata atar', () async {
    latestStatus = 404;
    final source = GitHubReleaseSource(latestUrl: base.resolve('/latest'));
    expect(source.latest(), throwsA(isA<HttpException>()));
  });

  test('bozuk yanitta FormatException atar', () async {
    latestBody = '[1, 2]';
    final source = GitHubReleaseSource(latestUrl: base.resolve('/latest'));
    expect(source.latest(), throwsFormatException);
  });

  test('paketi indirir, ozetini hesaplar, ilerleme bildirir', () async {
    final tmp = await Directory.systemTemp.createTemp('kesit-test');
    addTearDown(() => tmp.delete(recursive: true));
    final downloader = HttpPackageDownloader(dir: () async => tmp);
    final progress = <double>[];
    final file = await downloader.download(
      ReleaseAsset('k.apk', base.resolve('/k.apk')),
      progress.add,
    );
    expect(await File(file.path).readAsBytes(), package);
    expect(file.sha256, sha256.convert(package).toString());
    expect(progress.last, 1.0);
  });

  test('bulunamayan paket icin hata atar', () async {
    final tmp = await Directory.systemTemp.createTemp('kesit-test');
    addTearDown(() => tmp.delete(recursive: true));
    final downloader = HttpPackageDownloader(dir: () async => tmp);
    expect(
      downloader.download(ReleaseAsset('x', base.resolve('/yok')), (_) {}),
      throwsA(isA<HttpException>()),
    );
  });
}
