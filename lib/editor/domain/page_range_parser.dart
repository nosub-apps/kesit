/// "1-10, 15" gibi kullanıcı girişini 0 tabanlı sayfa indekslerine çevirir.
/// Geçersiz ya da sınır dışı girişte null döner.
Set<int>? parsePageRanges(String input, int pageCount) {
  final result = <int>{};
  final parts = input.split(RegExp(r'[,;\s]+')).where((p) => p.isNotEmpty);
  if (parts.isEmpty) return null;
  for (final part in parts) {
    final match = RegExp(r'^(\d+)(?:-(\d+))?$').firstMatch(part);
    if (match == null) return null;
    final start = int.parse(match.group(1)!);
    final end = int.parse(match.group(2) ?? match.group(1)!);
    if (start < 1 || end > pageCount || start > end) return null;
    for (var i = start; i <= end; i++) {
      result.add(i - 1);
    }
  }
  return result;
}
