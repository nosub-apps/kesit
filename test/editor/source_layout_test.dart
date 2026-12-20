import 'package:flutter_test/flutter_test.dart';
import 'package:kesit/editor/domain/page_ref.dart';
import 'package:kesit/editor/domain/source_layout.dart';

/// "A1 B1 A2" gibi bir diziden sayfa listesi kurar; harf dosyayı, sayı sayfayı gösterir.
List<PageRef> pages(String spec) => [
  for (final t in spec.split(' '))
    PageRef(
      sourceId: t.codeUnitAt(0) - 'A'.codeUnitAt(0),
      pageIndex: int.parse(t.substring(1)) - 1,
    ),
];

const a = 0, b = 1, c = 2;

void main() {
  test('dosyalar ilk sayfalarinin sirasiyla listelenir', () {
    final l = SourceLayout.compute(pages('B1 A1 B2 C1'), {});
    expect(l.sources, [b, a, c]);
    expect(l.groups, isEmpty);
    expect(l.items(4), [for (var i = 0; i < 4; i++) SinglePage(i)]);
  });

  test('karismamis iki dosya iki kart olur', () {
    final p = pages('A1 A2 A3 B1 B2');
    final l = SourceLayout.compute(p, {a, b});
    expect(l.items(p.length), const [
      PageGroup(sourceId: a, start: 0, end: 3, foreignCount: 0),
      PageGroup(sourceId: b, start: 3, end: 5, foreignCount: 0),
    ]);
  });

  test('A arasina konan B sayfasi A kartinda kalir, B kalanini toplar', () {
    final p = pages('A1 A2 B3 A3 A4 B1 B2 B4');
    final l = SourceLayout.compute(p, {a, b});
    expect(l.groups, const [
      PageGroup(sourceId: a, start: 0, end: 5, foreignCount: 1),
      PageGroup(sourceId: b, start: 5, end: 8, foreignCount: 0),
    ]);
    final s = l.status(b);
    expect((s.pageCount, s.insideCount, s.hostSourceId), (4, 1, a));
    expect(s.allInside, isFalse);
    expect(l.status(a).insideCount, 0);
  });

  test('A acikken B toplanirsa aradaki A sayfalari B kartina girer', () {
    final p = pages('A1 B1 A2 B2 A3');
    final l = SourceLayout.compute(p, {b});
    expect(l.items(p.length), const [
      SinglePage(0),
      PageGroup(sourceId: b, start: 1, end: 4, foreignCount: 1),
      SinglePage(4),
    ]);
  });

  test('A son sayfasi sona tasininca B tamamen A icinde sayilir', () {
    final p = pages('A1 A2 B1 B2 A3');
    final l = SourceLayout.compute(p, {a, b});
    expect(l.groups.single.sourceId, a);
    expect(l.groups.single.foreignCount, 2);
    expect(l.status(b).allInside, isTrue);
    expect(l.status(b).hostSourceId, a);
  });

  test('ic ice: C, B icinde, B, A icinde', () {
    final p = pages('A1 B1 C1 B2 A2');
    final both = SourceLayout.compute(p, {b});
    expect(
      both.groups.single,
      const PageGroup(sourceId: b, start: 1, end: 4, foreignCount: 1),
    );
    expect(both.status(c).hostSourceId, b);

    final all = SourceLayout.compute(p, {a, b, c});
    expect(all.groups.single.sourceId, a);
    expect(all.status(b).allInside, isTrue);
    expect(all.status(c).allInside, isTrue);
  });

  test('orgu gibi karisinca ilk baslayan distaki sayilir', () {
    final p = pages('A1 B1 A2 B2');
    final l = SourceLayout.compute(p, {a, b});
    expect(l.groups, const [
      PageGroup(sourceId: a, start: 0, end: 3, foreignCount: 1),
      PageGroup(sourceId: b, start: 3, end: 4, foreignCount: 0),
    ]);
    expect(l.status(b).insideCount, 1);
  });

  test('groupContaining kartin sayfasini bulur', () {
    final p = pages('A1 A2 B1');
    final l = SourceLayout.compute(p, {a});
    expect(l.groupContaining(1)!.sourceId, a);
    expect(l.groupContaining(2), isNull);
  });

  test('bos liste', () {
    final l = SourceLayout.compute(const [], {a});
    expect(l.sources, isEmpty);
    expect(l.items(0), isEmpty);
    expect(l.status(a).pageCount, 0);
  });
}
