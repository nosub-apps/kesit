/// Aynı dosyadan gelen, art arda duran sayfa grubu. Ekranda bir dosya bölümü olarak görünür.
class PageRun {
  const PageRun({
    required this.sourceId,
    required this.start,
    required this.length,
  });

  final int sourceId;
  final int start;
  final int length;

  int get end => start + length;

  @override
  bool operator ==(Object other) =>
      other is PageRun &&
      other.sourceId == sourceId &&
      other.start == start &&
      other.length == length;

  @override
  int get hashCode => Object.hash(sourceId, start, length);
}
