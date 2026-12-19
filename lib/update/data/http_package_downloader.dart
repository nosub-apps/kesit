import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:path_provider/path_provider.dart';

import '../domain/release.dart';
import '../domain/update_ports.dart';

/// Paketi geçici klasöre indirir, özeti yazarken hesaplar.
class HttpPackageDownloader implements PackageDownloader {
  HttpPackageDownloader({HttpClient? client, Future<Directory> Function()? dir})
    : _client = client ?? HttpClient()
        ..connectionTimeout = const Duration(seconds: 15)
        ..userAgent = 'Kesit',
      _dir = dir ?? getTemporaryDirectory;

  final HttpClient _client;
  final Future<Directory> Function() _dir;

  @override
  Future<DownloadedFile> download(
    ReleaseAsset asset,
    void Function(double) onProgress,
  ) async {
    final folder = Directory('${(await _dir()).path}/kesit-update');
    await folder.create(recursive: true);
    final file = File('${folder.path}/${asset.name}');

    final request = await _client.getUrl(asset.downloadUrl);
    final response = await request.close();
    if (response.statusCode != HttpStatus.ok) {
      await response.drain<void>();
      throw HttpException(
        'HTTP ${response.statusCode}',
        uri: asset.downloadUrl,
      );
    }

    final total = response.contentLength;
    final digestSink = _DigestSink();
    final hasher = sha256.startChunkedConversion(digestSink);
    final out = file.openWrite();
    var received = 0;
    try {
      await for (final chunk in response) {
        out.add(chunk);
        hasher.add(chunk);
        received += chunk.length;
        if (total > 0) onProgress(received / total);
      }
    } finally {
      await out.close();
    }
    hasher.close();
    if (total > 0 && received != total) {
      throw HttpException('İndirme yarım kaldı', uri: asset.downloadUrl);
    }
    return DownloadedFile(file.path, digestSink.value.toString());
  }
}

class _DigestSink implements Sink<Digest> {
  late Digest value;

  @override
  void add(Digest data) => value = data;

  @override
  void close() {}
}
