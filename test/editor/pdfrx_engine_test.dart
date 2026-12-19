import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:kesit/editor/data/pdfrx_engine.dart';
import 'package:kesit/editor/domain/page_ref.dart';
import 'package:kesit/editor/domain/pdf_engine.dart';
import 'package:pdfrx/pdfrx.dart';

/// Gerçek PDFium ile uçtan uca kontrol.
void main() {
  setUpAll(() async => pdfrxInitialize());

  Future<PdfrxEngine> engineWithAB() async {
    final e = PdfrxEngine();
    expect(await e.open(0, File('test/fixtures/a.pdf').readAsBytesSync()), 3);
    expect(await e.open(1, File('test/fixtures/b.pdf').readAsBytesSync()), 2);
    return e;
  }

  Future<List<(String, int)>> describe(List<int> bytes) async {
    final doc = await PdfDocument.openData(Uint8List.fromList(bytes));
    final out = [
      for (final p in doc.pages)
        ((await p.loadText())?.fullText.trim() ?? '', p.rotation.index),
    ];
    await doc.dispose();
    return out;
  }

  test('birlestirir, siralar, dondurur ve sayfa cikarir', () async {
    final e = await engineWithAB();
    final bytes = await e.build(const [
      PageRef(sourceId: 1, pageIndex: 1),
      PageRef(sourceId: 0, pageIndex: 0, quarterTurns: 1),
      PageRef(sourceId: 0, pageIndex: 1),
      PageRef(sourceId: 1, pageIndex: 0),
    ]);
    expect(await describe(bytes), [('b2', 0), ('a1', 1), ('a2', 0), ('b1', 0)]);
    await e.closeAll();
  });

  test('tek sayfayi ayri dosyaya boler', () async {
    final e = await engineWithAB();
    final bytes = await e.build(const [PageRef(sourceId: 0, pageIndex: 2)]);
    expect(await describe(bytes), [('a3', 0)]);
    await e.closeAll();
  });

  test(
    'sifreli dosyada encrypted, bozuk dosyada corrupt hatasi verir',
    () async {
      final e = PdfrxEngine();
      expect(
        () => e.open(0, File('test/fixtures/encrypted.pdf').readAsBytesSync()),
        throwsA(
          isA<PdfOpenException>().having(
            (x) => x.reason,
            'reason',
            OpenFailure.encrypted,
          ),
        ),
      );
      expect(
        () => e.open(1, File('test/fixtures/corrupt.pdf').readAsBytesSync()),
        throwsA(
          isA<PdfOpenException>().having(
            (x) => x.reason,
            'reason',
            OpenFailure.corrupt,
          ),
        ),
      );
    },
  );
}
