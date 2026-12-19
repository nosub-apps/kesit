import 'version.dart';

class ReleaseAsset {
  const ReleaseAsset(this.name, this.downloadUrl);

  final String name;
  final Uri downloadUrl;
}

class Release {
  const Release({
    required this.version,
    required this.pageUrl,
    required this.assets,
  });

  final Version version;
  final Uri pageUrl;
  final List<ReleaseAsset> assets;

  static const checksumsName = 'SHA256SUMS.txt';

  /// GitHub'ın "latest release" yanıtını okur. Beklenen alan yoksa FormatException atar.
  factory Release.fromGitHubJson(Map<String, Object?> json) {
    final tag = json['tag_name'];
    final page = json['html_url'];
    final assets = json['assets'];
    final version = tag is String ? Version.tryParse(tag) : null;
    if (version == null || page is! String || assets is! List) {
      throw const FormatException('Beklenmeyen sürüm bilgisi');
    }
    return Release(
      version: version,
      pageUrl: Uri.parse(page),
      assets: [
        for (final a in assets)
          if (a is Map &&
              a['name'] is String &&
              a['browser_download_url'] is String)
            ReleaseAsset(
              a['name'] as String,
              Uri.parse(a['browser_download_url'] as String),
            ),
      ],
    );
  }

  /// Listede önce gelen ad sonu öncelikli.
  ReleaseAsset? firstAssetEndingWith(List<String> suffixes) {
    for (final s in suffixes) {
      final a = assetEndingWith(s);
      if (a != null) return a;
    }
    return null;
  }

  ReleaseAsset? assetEndingWith(String suffix) {
    for (final a in assets) {
      if (a.name.endsWith(suffix)) return a;
    }
    return null;
  }
}
