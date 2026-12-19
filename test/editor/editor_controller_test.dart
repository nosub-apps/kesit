import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:kesit/editor/domain/editor_controller.dart';
import 'package:kesit/editor/domain/page_ref.dart';
import 'package:kesit/editor/domain/page_run.dart';
import 'package:kesit/editor/domain/pdf_engine.dart';
import 'package:kesit/editor/domain/picked_file.dart';

import 'fake_pdf_engine.dart';

PickedFile file(String name, int key, {int size = 10}) => PickedFile(
  name: name,
  sizeInBytes: size,
  readBytes: () async => Uint8List.fromList([key]),
);

Future<EditorController> editorWith(List<int> counts) async {
  final engine = FakePdfEngine(
    pageCounts: {for (var i = 0; i < counts.length; i++) i: counts[i]},
  );
  final c = EditorController(engine);
  await c.addFiles([
    for (var i = 0; i < counts.length; i++) file('f$i.pdf', i),
  ]);
  return c;
}

List<String> labels(EditorController c) => [
  for (final p in c.pages) '${p.sourceId}.${p.pageIndex}',
];

void main() {
  group('dosya ekleme', () {
    test('birden fazla dosyanin sayfalari sirayla eklenir', () async {
      final c = await editorWith([2, 1]);
      expect(labels(c), ['0.0', '0.1', '1.0']);
      expect(c.sourceName(1), 'f1.pdf');
      expect(c.busy, isFalse);
    });

    test('sifreli, bozuk, okunamayan ve cok buyuk dosyalar hata doner, digerleri eklenir', () async {
      final engine = FakePdfEngine(
        pageCounts: {0: 2},
        failures: {1: OpenFailure.encrypted, 2: OpenFailure.corrupt},
      );
      final c = EditorController(engine);
      final failures = await c.addFiles([
        file('ok.pdf', 0),
        file('sifreli.pdf', 1),
        file('bozuk.pdf', 2),
        PickedFile(
          name: 'kayip.pdf',
          sizeInBytes: 1,
          readBytes: () => throw Exception('yok'),
        ),
        file('dev.pdf', 0, size: EditorController.maxFileBytes + 1),
      ]);
      expect(failures, {
        'sifreli.pdf': EditorError.encrypted,
        'bozuk.pdf': EditorError.corrupt,
        'kayip.pdf': EditorError.unreadable,
        'dev.pdf': EditorError.tooLarge,
      });
      expect(c.pages.length, 2);
    });
  });

  group('secim', () {
    test('secip birakma, tumunu secme ve temizleme', () async {
      final c = await editorWith([3]);
      c.toggleSelection(1);
      expect(c.selected, {1});
      c.toggleSelection(1);
      expect(c.hasSelection, isFalse);
      c.selectAll();
      expect(c.selected, {0, 1, 2});
      c.clearSelection();
      expect(c.selected, isEmpty);
    });
  });

  group('duzenleme', () {
    test('dondurme yalnizca secili sayfalari 90 derece cevirir ve 4 donuste basa doner', () async {
      final c = await editorWith([2]);
      c.toggleSelection(0);
      c.rotateSelected();
      expect(c.pages[0].quarterTurns, 1);
      expect(c.pages[1].quarterTurns, 0);
      c
        ..rotateSelected()
        ..rotateSelected()
        ..rotateSelected();
      expect(c.pages[0].quarterTurns, 0);
    });

    test('silme secili sayfalari kaldirir ve secimi temizler', () async {
      final c = await editorWith([3]);
      c
        ..toggleSelection(0)
        ..toggleSelection(2)
        ..deleteSelected();
      expect(labels(c), ['0.1']);
      expect(c.hasSelection, isFalse);
    });

    test('one alma secili sayfalari birlikte tasir ve secimi korur', () async {
      final c = await editorWith([4]);
      c
        ..toggleSelection(2)
        ..toggleSelection(3)
        ..moveSelected(-1);
      expect(labels(c), ['0.0', '0.2', '0.3', '0.1']);
      expect(c.selected, {1, 2});
    });

    test('arkaya alma secili sayfalari birlikte tasir', () async {
      final c = await editorWith([4]);
      c
        ..toggleSelection(0)
        ..toggleSelection(1)
        ..moveSelected(1);
      expect(labels(c), ['0.2', '0.0', '0.1', '0.3']);
      expect(c.selected, {1, 2});
    });

    test('kenardaki sayfa disari tasinmaz', () async {
      final c = await editorWith([2]);
      c
        ..toggleSelection(0)
        ..moveSelected(-1);
      expect(labels(c), ['0.0', '0.1']);
      c
        ..clearSelection()
        ..toggleSelection(1)
        ..moveSelected(1);
      expect(labels(c), ['0.0', '0.1']);
    });
  });

  group('kaydetme', () {
    test('tumu: butun sayfalari mevcut sirasiyla gonderir', () async {
      final engine = FakePdfEngine(pageCounts: {0: 2, 1: 1});
      final c = EditorController(engine);
      await c.addFiles([file('a', 0), file('b', 1)]);
      final (bytes, error) = await c.buildPdf(onlySelected: false);
      expect(error, isNull);
      expect(bytes, isNotNull);
      expect(engine.lastBuilt, [
        const PageRef(sourceId: 0, pageIndex: 0),
        const PageRef(sourceId: 0, pageIndex: 1),
        const PageRef(sourceId: 1, pageIndex: 0),
      ]);
    });

    test(
      'secililer: yalnizca secili sayfalari sirayla gonderir (bolme)',
      () async {
        final engine = FakePdfEngine(pageCounts: {0: 3});
        final c = EditorController(engine);
        await c.addFiles([file('a', 0)]);
        c
          ..toggleSelection(2)
          ..toggleSelection(0);
        await c.buildPdf(onlySelected: true);
        expect(engine.lastBuilt?.map((p) => p.pageIndex), [0, 2]);
      },
    );

    test('sayfa yoksa kaydetme hatasi doner', () async {
      final c = EditorController(FakePdfEngine());
      expect(
        (await c.buildPdf(onlySelected: false)).$2,
        EditorError.nothingToSave,
      );
      expect(
        (await c.buildPdf(onlySelected: true)).$2,
        EditorError.nothingToSave,
      );
    });

    test('olusturma hatasi yakalanir', () async {
      final engine = FakePdfEngine(failBuild: true);
      final c = EditorController(engine);
      await c.addFiles([file('a', 0)]);
      final (bytes, error) = await c.buildPdf(onlySelected: false);
      expect(bytes, isNull);
      expect(error, EditorError.buildFailed);
      expect(c.busy, isFalse);
    });
  });

  group('dosya gruplari', () {
    test('ardisik ayni kaynakli sayfalar tek grup olur', () async {
      final c = await editorWith([3, 2]);
      expect(c.runs, const [
        PageRun(sourceId: 0, start: 0, length: 3),
        PageRun(sourceId: 1, start: 3, length: 2),
      ]);
    });

    test('sayfa tasininca grup bolunur', () async {
      final c = await editorWith([3, 1]);
      c
        ..toggleSelection(3)
        ..moveSelectedTo(2);
      expect(c.runs.map((r) => r.length), [1, 1, 2]);
    });

    test('bos calisma alaninda grup yok', () {
      expect(EditorController(FakePdfEngine()).runs, isEmpty);
    });

    test('grup secimi acilip kapanir', () async {
      final c = await editorWith([2, 2]);
      c.toggleRunSelection(c.runs[1]);
      expect(c.selected, {2, 3});
      c.toggleRunSelection(c.runs[1]);
      expect(c.selected, isEmpty);
    });

    test('grup one ve arkaya tasinir, kenarda tasinmaz', () async {
      final c = await editorWith([2, 1, 1]);
      c.moveRun(c.runs[2], -1);
      expect(labels(c), ['0.0', '0.1', '2.0', '1.0']);
      c.moveRun(c.runs[0], 1);
      expect(labels(c), ['2.0', '0.0', '0.1', '1.0']);
      c.moveRun(c.runs[0], -1);
      expect(labels(c), ['2.0', '0.0', '0.1', '1.0']);
      c.moveRun(c.runs.last, 1);
      expect(labels(c), ['2.0', '0.0', '0.1', '1.0']);
    });

    test('grup kaldirilir', () async {
      final c = await editorWith([2, 1]);
      c.toggleSelection(0);
      c.removeRun(c.runs[0]);
      expect(labels(c), ['1.0']);
      expect(c.hasSelection, isFalse);
    });
  });

  group('aralik secimi', () {
    test('shift ile iki yonde aralik secer', () async {
      final c = await editorWith([6]);
      c.selectRange(1, 3);
      expect(c.selected, {1, 2, 3});
      c.selectRange(5, 4);
      expect(c.selected, {1, 2, 3, 4, 5});
    });

    test('metinle secim gecerliyse secimi degistirir, degilse korur', () async {
      final c = await editorWith([10]);
      expect(c.selectByText('1-3, 7'), isTrue);
      expect(c.selected, {0, 1, 2, 6});
      expect(c.selectByText('20'), isFalse);
      expect(c.selected, {0, 1, 2, 6});
    });
  });

  group('konuma tasima', () {
    test('sondaki sayfalari basa tasir ve secili tutar', () async {
      final c = await editorWith([5]);
      c
        ..toggleSelection(3)
        ..toggleSelection(4)
        ..moveSelectedTo(1);
      expect(labels(c), ['0.3', '0.4', '0.0', '0.1', '0.2']);
      expect(c.selected, {0, 1});
    });

    test('bastaki sayfalari belirtilen sayfanin onune tasir', () async {
      final c = await editorWith([5]);
      c
        ..toggleSelection(0)
        ..toggleSelection(1)
        ..moveSelectedTo(5);
      expect(labels(c), ['0.2', '0.3', '0.0', '0.1', '0.4']);
    });

    test(
      'sayfa sayisindan buyuk konum sona tasir, secim yoksa degismez',
      () async {
        final c = await editorWith([3]);
        c.moveSelectedTo(1);
        expect(labels(c), ['0.0', '0.1', '0.2']);
        c
          ..toggleSelection(0)
          ..moveSelectedTo(99);
        expect(labels(c), ['0.1', '0.2', '0.0']);
      },
    );
  });

  test('bastan baslama her seyi temizler ve belgeleri kapatir', () async {
    final engine = FakePdfEngine();
    final c = EditorController(engine);
    await c.addFiles([file('a', 0)]);
    c.toggleSelection(0);
    await c.clear();
    expect(c.hasPages, isFalse);
    expect(c.hasSelection, isFalse);
    expect(c.sourceName(0), isNull);
    expect(engine.closed, isTrue);
  });

  test('PageRef dondurme degismez nesne dondurur', () {
    const p = PageRef(sourceId: 0, pageIndex: 0, quarterTurns: 3);
    expect(p.rotatedClockwise().quarterTurns, 0);
    expect(p.quarterTurns, 3);
  });
}
