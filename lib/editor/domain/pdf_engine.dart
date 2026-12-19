import 'dart:typed_data';

import 'page_ref.dart';

enum OpenFailure { encrypted, corrupt }

class PdfOpenException implements Exception {
  const PdfOpenException(this.reason);
  final OpenFailure reason;
}

/// PDF kütüphanesinden bağımsız işlem arayüzü; iş mantığı bunun üzerinden test edilir.
abstract interface class PdfEngine {
  /// Belgeyi açar, sayfa sayısını döner. Açılamazsa [PdfOpenException] fırlatır.
  Future<int> open(int sourceId, Uint8List bytes);

  /// Verilen sayfalardan yeni bir PDF üretir.
  Future<Uint8List> build(List<PageRef> pages);

  Future<void> closeAll();
}
