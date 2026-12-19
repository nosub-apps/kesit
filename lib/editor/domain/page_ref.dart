/// Çalışma alanındaki tek bir sayfa: hangi kaynaktan, kaçıncı sayfa, ne kadar döndürüldü.
class PageRef {
  const PageRef({
    required this.sourceId,
    required this.pageIndex,
    this.quarterTurns = 0,
  });

  final int sourceId;
  final int pageIndex;

  /// Saat yönünde 90 derecelik dönüş sayısı, 0-3.
  final int quarterTurns;

  PageRef rotatedClockwise() => PageRef(
    sourceId: sourceId,
    pageIndex: pageIndex,
    quarterTurns: (quarterTurns + 1) % 4,
  );

  @override
  bool operator ==(Object other) =>
      other is PageRef &&
      other.sourceId == sourceId &&
      other.pageIndex == pageIndex &&
      other.quarterTurns == quarterTurns;

  @override
  int get hashCode => Object.hash(sourceId, pageIndex, quarterTurns);
}
