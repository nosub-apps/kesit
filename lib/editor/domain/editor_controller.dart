import 'package:flutter/foundation.dart';

import 'page_range_parser.dart';
import 'page_ref.dart';
import 'page_run.dart';
import 'pdf_engine.dart';
import 'picked_file.dart';

enum EditorError {
  encrypted,
  corrupt,
  tooLarge,
  unreadable,
  nothingToSave,
  buildFailed,
}

class EditorController extends ChangeNotifier {
  EditorController(this._engine);

  /// Android'de dosya bellekte bütün olarak taşındığı için üst sınır gerekiyor.
  static const maxFileBytes = 300 * 1024 * 1024;

  final PdfEngine _engine;
  final List<PageRef> _pages = [];
  final Set<int> _selected = {};
  final Map<int, String> _sourceNames = {};
  int _nextSourceId = 0;
  bool _busy = false;

  List<PageRef> get pages => List.unmodifiable(_pages);
  Set<int> get selected => Set.unmodifiable(_selected);
  bool get busy => _busy;
  bool get hasPages => _pages.isNotEmpty;
  bool get hasSelection => _selected.isNotEmpty;
  String? sourceName(int sourceId) => _sourceNames[sourceId];

  /// Dosyaları sırayla ekler. Açılamayanlar atlanır; her biri için hata döner.
  Future<Map<String, EditorError>> addFiles(List<PickedFile> files) async {
    final failures = <String, EditorError>{};
    _setBusy(true);
    try {
      for (final file in files) {
        final error = await _addFile(file);
        if (error != null) failures[file.name] = error;
      }
    } finally {
      _setBusy(false);
    }
    return failures;
  }

  Future<EditorError?> _addFile(PickedFile file) async {
    if (file.sizeInBytes > maxFileBytes) return EditorError.tooLarge;
    final id = _nextSourceId++;
    try {
      final bytes = await file.readBytes();
      final count = await _engine.open(id, bytes);
      _sourceNames[id] = file.name;
      _pages.addAll([
        for (var i = 0; i < count; i++) PageRef(sourceId: id, pageIndex: i),
      ]);
      notifyListeners();
      return null;
    } on PdfOpenException catch (e) {
      return e.reason == OpenFailure.encrypted
          ? EditorError.encrypted
          : EditorError.corrupt;
    } catch (_) {
      return EditorError.unreadable;
    }
  }

  /// Art arda aynı dosyadan gelen sayfa grupları.
  List<PageRun> get runs {
    final result = <PageRun>[];
    var start = 0;
    for (var i = 1; i <= _pages.length; i++) {
      if (i == _pages.length || _pages[i].sourceId != _pages[start].sourceId) {
        result.add(
          PageRun(
            sourceId: _pages[start].sourceId,
            start: start,
            length: i - start,
          ),
        );
        start = i;
      }
    }
    return result;
  }

  void toggleSelection(int index) {
    if (!_selected.remove(index)) _selected.add(index);
    notifyListeners();
  }

  void selectAll() {
    _selected
      ..clear()
      ..addAll([for (var i = 0; i < _pages.length; i++) i]);
    notifyListeners();
  }

  /// Shift ile tıklama: iki sayfa arasındaki her şeyi seçime ekler.
  void selectRange(int from, int to) {
    final (a, b) = from <= to ? (from, to) : (to, from);
    _selected.addAll([for (var i = a; i <= b; i++) i]);
    notifyListeners();
  }

  /// Bir dosya grubunun bütün sayfalarını seçer; hepsi zaten seçiliyse seçimden çıkarır.
  void toggleRunSelection(PageRun run) {
    final indices = [for (var i = run.start; i < run.end; i++) i];
    if (indices.every(_selected.contains)) {
      _selected.removeAll(indices);
    } else {
      _selected.addAll(indices);
    }
    notifyListeners();
  }

  /// "1-10, 15" biçimindeki sayfaları seçer. Giriş geçersizse false döner, seçim değişmez.
  bool selectByText(String input) {
    final indices = parsePageRanges(input, _pages.length);
    if (indices == null) return false;
    _selected
      ..clear()
      ..addAll(indices);
    notifyListeners();
    return true;
  }

  void clearSelection() {
    _selected.clear();
    notifyListeners();
  }

  void rotateSelected() {
    for (final i in _selected) {
      _pages[i] = _pages[i].rotatedClockwise();
    }
    notifyListeners();
  }

  void deleteSelected() {
    final keep = [
      for (var i = 0; i < _pages.length; i++)
        if (!_selected.contains(i)) _pages[i],
    ];
    _pages
      ..clear()
      ..addAll(keep);
    _selected.clear();
    notifyListeners();
  }

  /// Seçili sayfaları birlikte bir adım öne (-1) ya da arkaya (+1) taşır.
  void moveSelected(int direction) {
    assert(direction == -1 || direction == 1);
    final order = _selected.toList()..sort();
    if (direction == 1) order.setAll(0, order.reversed.toList());
    final edge = direction == -1 ? 0 : _pages.length - 1;
    if (order.isEmpty || order.first == edge) return;
    for (final i in order) {
      final j = i + direction;
      final tmp = _pages[i];
      _pages[i] = _pages[j];
      _pages[j] = tmp;
    }
    final moved = {for (final i in order) i + direction};
    _selected
      ..clear()
      ..addAll(moved);
    notifyListeners();
  }

  /// Seçili sayfaları sıralarını koruyarak [position] numaralı sayfanın önüne taşır.
  /// [position] 1 tabanlıdır; sayfa sayısından büyükse sona taşınır.
  void moveSelectedTo(int position) {
    if (_selected.isEmpty) return;
    final order = _selected.toList()..sort();
    final target = (position - 1).clamp(0, _pages.length);
    final moving = [for (final i in order) _pages[i]];
    final before = order.where((i) => i < target).length;
    final rest = [
      for (var i = 0; i < _pages.length; i++)
        if (!_selected.contains(i)) _pages[i],
    ];
    final insertAt = target - before;
    rest.insertAll(insertAt, moving);
    _pages
      ..clear()
      ..addAll(rest);
    _selected
      ..clear()
      ..addAll([for (var i = 0; i < moving.length; i++) insertAt + i]);
    notifyListeners();
  }

  /// Bir dosya grubunu komşu grubun önüne (-1) ya da arkasına (+1) taşır.
  void moveRun(PageRun run, int direction) {
    final all = runs;
    final index = all.indexOf(run);
    final neighbor = index + direction;
    if (index < 0 || neighbor < 0 || neighbor >= all.length) return;
    final first = direction == -1 ? all[neighbor] : run;
    final second = direction == -1 ? run : all[neighbor];
    final swapped = [
      ..._pages.sublist(second.start, second.end),
      ..._pages.sublist(first.start, first.end),
    ];
    _pages.replaceRange(first.start, second.end, swapped);
    _selected.clear();
    notifyListeners();
  }

  void removeRun(PageRun run) {
    _pages.removeRange(run.start, run.end);
    _selected.clear();
    notifyListeners();
  }

  /// Bütün sayfalardan (birleştirme) ya da yalnızca seçililerden (bölme) yeni PDF üretir.
  Future<(Uint8List?, EditorError?)> buildPdf({
    required bool onlySelected,
  }) async {
    final indices = onlySelected ? (_selected.toList()..sort()) : null;
    final pages = indices == null
        ? _pages
        : [for (final i in indices) _pages[i]];
    if (pages.isEmpty) return (null, EditorError.nothingToSave);
    _setBusy(true);
    try {
      return (await _engine.build(pages), null);
    } catch (_) {
      return (null, EditorError.buildFailed);
    } finally {
      _setBusy(false);
    }
  }

  Future<void> clear() async {
    await _engine.closeAll();
    _pages.clear();
    _selected.clear();
    _sourceNames.clear();
    notifyListeners();
  }

  void _setBusy(bool value) {
    _busy = value;
    notifyListeners();
  }
}
