import 'dart:typed_data';

import 'package:pdfrx/pdfrx.dart';

import '../domain/page_ref.dart';
import '../domain/pdf_engine.dart';

class PdfrxEngine implements PdfEngine {
  final Map<int, PdfDocument> _documents = {};

  /// Küçük resimler için açık belgeye erişim.
  PdfDocument? document(int sourceId) => _documents[sourceId];

  @override
  Future<int> open(int sourceId, Uint8List bytes) async {
    try {
      final doc = await PdfDocument.openData(
        bytes,
        sourceName: 'source-$sourceId',
        // Şifre sorulmaz: v1 kapsamında şifreli dosya anlaşılır bir hatayla reddedilir.
        passwordProvider: () => null,
        firstAttemptByEmptyPassword: true,
      );
      _documents[sourceId] = doc;
      return doc.pages.length;
    } on PdfPasswordException {
      throw const PdfOpenException(OpenFailure.encrypted);
    } on PdfException {
      throw const PdfOpenException(OpenFailure.corrupt);
    }
  }

  @override
  Future<Uint8List> build(List<PageRef> pages) async {
    final out = await PdfDocument.createNew(sourceName: 'kesit-output');
    try {
      out.pages = [
        for (final ref in pages)
          _documents[ref.sourceId]!.pages[ref.pageIndex].rotatedBy(
            PdfPageRotation.values[ref.quarterTurns],
          ),
      ];
      return await out.encodePdf();
    } finally {
      await out.dispose();
    }
  }

  @override
  Future<void> closeAll() async {
    for (final doc in _documents.values) {
      await doc.dispose();
    }
    _documents.clear();
  }
}
