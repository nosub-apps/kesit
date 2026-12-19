import 'dart:convert';
import 'dart:io';

import '../domain/release.dart';
import '../domain/update_ports.dart';

/// GitHub'a yalnızca son yayımlanmış sürümü sorar; kullanıcı ya da dosya bilgisi gönderilmez.
class GitHubReleaseSource implements ReleaseSource {
  GitHubReleaseSource({Uri? latestUrl, HttpClient? client})
    : _latestUrl = latestUrl ?? defaultLatestUrl,
      _client = client ?? HttpClient()
        ..connectionTimeout = const Duration(seconds: 15)
        ..userAgent = 'Kesit';

  // Elle deneme için başka bir adres verilebilir; yayımlanan sürümlerde boştur.
  static final defaultLatestUrl = Uri.parse(
    const String.fromEnvironment(
      'KESIT_RELEASES_URL',
      defaultValue:
          'https://api.github.com/repos/nosub-apps/kesit/releases/latest',
    ),
  );

  final Uri _latestUrl;
  final HttpClient _client;

  @override
  Future<Release> latest() async {
    final body = await fetchText(_latestUrl);
    final json = jsonDecode(body);
    if (json is! Map<String, Object?>) {
      throw const FormatException('Beklenmeyen sürüm bilgisi');
    }
    return Release.fromGitHubJson(json);
  }

  @override
  Future<String> fetchText(Uri url) async {
    final request = await _client.getUrl(url);
    request.headers.set(
      HttpHeaders.acceptHeader,
      'application/vnd.github+json',
    );
    final response = await request.close().timeout(const Duration(seconds: 30));
    if (response.statusCode != HttpStatus.ok) {
      await response.drain<void>();
      throw HttpException('HTTP ${response.statusCode}', uri: url);
    }
    return response.transform(utf8.decoder).join();
  }
}
