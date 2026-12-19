import 'dart:typed_data';

import 'package:kesit/editor/domain/page_ref.dart';
import 'package:kesit/editor/domain/pdf_engine.dart';

class FakePdfEngine implements PdfEngine {
  FakePdfEngine({
    this.pageCounts = const {},
    this.failures = const {},
    this.failBuild = false,
  });

  /// Dosya içeriğinin ilk baytına göre sayfa sayısı.
  final Map<int, int> pageCounts;
  final Map<int, OpenFailure> failures;
  bool failBuild;
  List<PageRef>? lastBuilt;
  bool closed = false;

  @override
  Future<int> open(int sourceId, Uint8List bytes) async {
    final key = bytes.first;
    if (failures.containsKey(key)) throw PdfOpenException(failures[key]!);
    return pageCounts[key] ?? 1;
  }

  @override
  Future<Uint8List> build(List<PageRef> pages) async {
    if (failBuild) throw Exception('build');
    lastBuilt = pages;
    return Uint8List.fromList([pages.length]);
  }

  @override
  Future<void> closeAll() async => closed = true;
}
