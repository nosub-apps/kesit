/// `sha256sum` çıktısını dosya adı → küçük harfli özet eşlemesine çevirir.
Map<String, String> parseChecksums(String text) {
  final result = <String, String>{};
  final line = RegExp(r'^([0-9a-fA-F]{64})\s+\*?(.+)$');
  for (final raw in text.split('\n')) {
    final m = line.firstMatch(raw.trim());
    if (m != null) result[m[2]!.trim()] = m[1]!.toLowerCase();
  }
  return result;
}
