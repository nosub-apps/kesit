import 'page_ref.dart';

/// Izgaradaki bir öğe: tek sayfa ya da toplanmış dosya kartı.
sealed class LayoutItem {
  const LayoutItem();
}

class SinglePage extends LayoutItem {
  const SinglePage(this.index);
  final int index;

  @override
  bool operator ==(Object other) => other is SinglePage && other.index == index;

  @override
  int get hashCode => index.hashCode;
}

/// Tek karta toplanmış dosya: [start] ile [end] (hariç) arasındaki sayfalar.
/// Dosyanın ilk ve son sayfası arasına konmuş başka dosyaların sayfaları da kartın içindedir.
class PageGroup extends LayoutItem {
  const PageGroup({
    required this.sourceId,
    required this.start,
    required this.end,
    required this.foreignCount,
  });

  final int sourceId;
  final int start;
  final int end;

  /// Karttaki, başka dosyalardan gelen sayfa sayısı.
  final int foreignCount;

  int get length => end - start;

  bool contains(int index) => index >= start && index < end;

  @override
  bool operator ==(Object other) =>
      other is PageGroup &&
      other.sourceId == sourceId &&
      other.start == start &&
      other.end == end &&
      other.foreignCount == foreignCount;

  @override
  int get hashCode => Object.hash(sourceId, start, end, foreignCount);
}

/// Bir dosyanın kaç sayfasının başka bir dosyanın kartında durduğu.
class SourceStatus {
  const SourceStatus({
    required this.pageCount,
    required this.insideCount,
    this.hostSourceId,
  });

  final int pageCount;
  final int insideCount;

  /// Sayfalarının çoğunu içine alan kartın dosyası; hiçbiri içeride değilse null.
  final int? hostSourceId;

  bool get allInside => pageCount > 0 && insideCount == pageCount;
}

/// Çalışma alanındaki dosyaların sırası ve toplanmış kartları.
class SourceLayout {
  SourceLayout._(this.sources, this._groups, this._status);

  /// Toplanmış dosyalar, ilk sayfası önde olandan başlayarak sırayla yerleşir. İlk sayfası önde
  /// olan dıştaki sayılır: sonra başlayan dosyanın önceki kartın içinde kalan kısmı o kartta kalır.
  factory SourceLayout.compute(List<PageRef> pages, Set<int> collapsed) {
    final first = <int, int>{};
    final last = <int, int>{};
    final counts = <int, int>{};
    for (var i = 0; i < pages.length; i++) {
      final id = pages[i].sourceId;
      first.putIfAbsent(id, () => i);
      last[id] = i;
      counts[id] = (counts[id] ?? 0) + 1;
    }
    final sources = first.keys.toList()
      ..sort((a, b) => first[a]!.compareTo(first[b]!));

    final groups = <PageGroup>[];
    var coveredUntil = -1;
    for (final id in sources) {
      if (!collapsed.contains(id)) continue;
      final start = first[id]! > coveredUntil ? first[id]! : coveredUntil + 1;
      final end = last[id]! + 1;
      if (start >= end) continue;
      var foreign = 0;
      for (var i = start; i < end; i++) {
        if (pages[i].sourceId != id) foreign++;
      }
      groups.add(
        PageGroup(sourceId: id, start: start, end: end, foreignCount: foreign),
      );
      coveredUntil = end - 1;
    }

    final inside = <int, Map<int, int>>{};
    for (final g in groups) {
      for (var i = g.start; i < g.end; i++) {
        final id = pages[i].sourceId;
        if (id == g.sourceId) continue;
        final hosts = inside.putIfAbsent(id, () => {});
        hosts[g.sourceId] = (hosts[g.sourceId] ?? 0) + 1;
      }
    }
    final status = {
      for (final id in sources)
        id: () {
          final hosts = inside[id] ?? const <int, int>{};
          final insideCount = hosts.values.fold(0, (a, b) => a + b);
          final host = hosts.isEmpty
              ? null
              : hosts.entries.reduce((a, b) => b.value > a.value ? b : a).key;
          return SourceStatus(
            pageCount: counts[id]!,
            insideCount: insideCount,
            hostSourceId: host,
          );
        }(),
    };
    return SourceLayout._(List.unmodifiable(sources), groups, status);
  }

  /// Dosyalar, ilk sayfasının sırasına göre.
  final List<int> sources;
  final List<PageGroup> _groups;
  final Map<int, SourceStatus> _status;

  List<PageGroup> get groups => List.unmodifiable(_groups);

  SourceStatus status(int sourceId) =>
      _status[sourceId] ?? const SourceStatus(pageCount: 0, insideCount: 0);

  PageGroup? groupContaining(int index) {
    for (final g in _groups) {
      if (g.contains(index)) return g;
    }
    return null;
  }

  /// Izgarada gösterilecek sıra: kartın yerinde kart, kalan yerlerde tek sayfa.
  List<LayoutItem> items(int pageCount) {
    final result = <LayoutItem>[];
    var i = 0;
    var g = 0;
    while (i < pageCount) {
      if (g < _groups.length && _groups[g].start == i) {
        result.add(_groups[g]);
        i = _groups[g].end;
        g++;
      } else {
        result.add(SinglePage(i));
        i++;
      }
    }
    return result;
  }
}
