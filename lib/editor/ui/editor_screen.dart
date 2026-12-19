import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../settings/domain/settings_controller.dart';
import '../../settings/ui/settings_screen.dart';
import '../data/file_gateway.dart';
import '../data/pdfrx_engine.dart';
import '../domain/editor_controller.dart';
import '../domain/page_run.dart';
import 'editor_toolbar.dart';
import 'error_messages.dart';
import 'number_dialogs.dart';
import 'page_tile.dart';
import 'preview_screen.dart';
import 'stack_tile.dart';

class EditorScreen extends StatefulWidget {
  const EditorScreen({
    super.key,
    required this.settings,
    required this.engine,
    required this.files,
  });

  final SettingsController settings;
  final PdfrxEngine engine;
  final FileGateway files;

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  /// Birden fazla dosya varken bundan uzun dosyalar kapalı gelir ki diğer dosyalar kaybolmasın.
  static const _autoCollapsePages = 40;
  static const _minTileWidth = 110.0;
  static const _maxTileWidth = 420.0;

  late final EditorController _editor = EditorController(widget.engine);
  final Set<int> _collapsed = {};
  final Set<int> _userToggled = {};
  double _tileWidth = 160;
  int? _lastTapped;

  @override
  void dispose() {
    _editor.dispose();
    super.dispose();
  }

  void _show(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), duration: const Duration(seconds: 6)),
      );
  }

  Future<void> _addFiles() async {
    final t = AppLocalizations.of(context);
    final picked = await widget.files.pickPdfs(t.pickDialogTitle);
    if (picked.isEmpty) return;
    final failures = await _editor.addFiles(picked);
    _autoCollapse();
    if (!mounted || failures.isEmpty) return;
    _show(
      failures.entries
          .map((e) => fileErrorMessage(t, e.value, e.key))
          .join('\n'),
    );
  }

  void _autoCollapse() {
    final runs = _editor.runs;
    if (runs.map((r) => r.sourceId).toSet().length < 2) return;
    setState(() {
      for (final run in runs) {
        if (run.length >= _autoCollapsePages &&
            !_userToggled.contains(run.sourceId)) {
          _collapsed.add(run.sourceId);
        }
      }
    });
  }

  void _toggleCollapsed(int sourceId) => setState(() {
    _userToggled.add(sourceId);
    if (!_collapsed.remove(sourceId)) _collapsed.add(sourceId);
  });

  void _tapPage(int index) {
    final last = _lastTapped;
    if (HardwareKeyboard.instance.isShiftPressed && last != null) {
      _editor.selectRange(last, index);
    } else {
      _editor.toggleSelection(index);
    }
    _lastTapped = index;
  }

  void _preview(int index) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => PreviewScreen(
        pages: _editor.pages,
        initialIndex: index,
        engine: widget.engine,
      ),
    ),
  );

  Future<void> _selectByNumber() async {
    final text = await showSelectByNumberDialog(context, _editor.pages.length);
    if (text != null) _editor.selectByText(text);
  }

  Future<void> _move() async {
    final position = await showMoveDialog(context, _editor.pages.length);
    if (position != null) _editor.moveSelectedTo(position);
  }

  Future<void> _save({required bool onlySelected}) async {
    final t = AppLocalizations.of(context);
    final (bytes, error) = await _editor.buildPdf(onlySelected: onlySelected);
    if (!mounted) return;
    if (error != null) return _show(fileErrorMessage(t, error, ''));
    try {
      final saved = await widget.files.savePdf(
        dialogTitle: t.saveDialogTitle,
        fileName: _suggestedName(),
        bytes: bytes!,
      );
      if (saved && mounted) _show(t.saved);
    } catch (_) {
      if (mounted) _show(t.errorSaveFailed);
    }
  }

  String _suggestedName() {
    final first = _editor.pages.isEmpty
        ? null
        : _editor.sourceName(_editor.pages.first.sourceId);
    final base = (first ?? 'kesit').replaceAll(
      RegExp(r'\.pdf$', caseSensitive: false),
      '',
    );
    // Kaynakla aynı ad önerilmez ki orijinal dosya yanlışlıkla ezilmesin.
    return '$base-kesit.pdf';
  }

  void _zoom(double factor) => setState(
    () =>
        _tileWidth = (_tileWidth * factor).clamp(_minTileWidth, _maxTileWidth),
  );

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: _editor,
      builder: (context, _) {
        final fileCount = _editor.runs.map((r) => r.sourceId).toSet().length;
        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _editor.hasSelection
                      ? t.selectedCount(_editor.selected.length)
                      : t.appTitle,
                ),
                if (_editor.hasPages)
                  Text(
                    t.summary(fileCount, _editor.pages.length),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
              ],
            ),
            actions: [
              if (_editor.hasPages) ...[
                IconButton(
                  icon: const Icon(Icons.zoom_out),
                  tooltip: t.zoomOut,
                  onPressed: _tileWidth > _minTileWidth
                      ? () => _zoom(1 / 1.3)
                      : null,
                ),
                IconButton(
                  icon: const Icon(Icons.zoom_in),
                  tooltip: t.zoomIn,
                  onPressed: _tileWidth < _maxTileWidth
                      ? () => _zoom(1.3)
                      : null,
                ),
                IconButton(
                  icon: const Icon(Icons.restart_alt),
                  tooltip: t.startOver,
                  onPressed: _editor.busy
                      ? null
                      : () {
                          _collapsed.clear();
                          _userToggled.clear();
                          _editor.clear();
                        },
                ),
                const SizedBox(width: 8),
                FilledButton.tonalIcon(
                  icon: const Icon(Icons.add),
                  label: Text(t.addPdf),
                  onPressed: _editor.busy ? null : _addFiles,
                ),
              ],
              IconButton(
                icon: const Icon(Icons.settings),
                tooltip: t.settingsTitle,
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => SettingsScreen(controller: widget.settings),
                  ),
                ),
              ),
            ],
          ),
          bottomNavigationBar: _editor.hasPages
              ? EditorToolbar(
                  editor: _editor,
                  onSelectByNumber: _selectByNumber,
                  onMove: _move,
                  onSave: _save,
                )
              : null,
          body: Stack(
            children: [
              if (_editor.hasPages)
                _pages(t)
              else
                _EmptyState(t: t, onAdd: _editor.busy ? null : _addFiles),
              if (_editor.busy) const LinearProgressIndicator(),
            ],
          ),
        );
      },
    );
  }

  /// Izgaradaki öğeler: tek sayfa ya da katlanmış uzun dosya. Hepsi tek ızgarada akar,
  /// böylece araya sayfa eklemek ekranı parçalamaz.
  List<_GridItem> _items() => [
    for (final run in _editor.runs)
      if (run.length >= _autoCollapsePages && _collapsed.contains(run.sourceId))
        _StackItem(run)
      else
        for (var i = run.start; i < run.end; i++)
          _PageItem(
            i,
            collapsible: run.length >= _autoCollapsePages && i == run.start,
          ),
  ];

  Widget _pages(AppLocalizations t) {
    final items = _items();
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          sliver: SliverToBoxAdapter(
            child: Text(
              t.selectionHint,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
          sliver: SliverGrid.builder(
            gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: _tileWidth,
              childAspectRatio: 0.62,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
            ),
            itemCount: items.length,
            itemBuilder: (context, k) => switch (items[k]) {
              _PageItem(:final index, :final collapsible) => _pageTile(
                t,
                index,
                collapsible,
              ),
              _StackItem(:final run) => _stackTile(t, run),
            },
          ),
        ),
      ],
    );
  }

  Widget _pageTile(AppLocalizations t, int i, bool collapsible) {
    final page = _editor.pages[i];
    return PageTile(
      key: ValueKey(Object.hash(page, i)),
      document: widget.engine.document(page.sourceId),
      page: page,
      label: t.pageLabel(i + 1),
      sourceLabel: t.sourcePage(
        _editor.sourceName(page.sourceId) ?? '',
        page.pageIndex + 1,
      ),
      previewTooltip: t.preview,
      selected: _editor.selected.contains(i),
      onTap: () => _tapPage(i),
      onPreview: () => _preview(i),
      onCollapse: collapsible ? () => _toggleCollapsed(page.sourceId) : null,
      collapseTooltip: t.collapse,
    );
  }

  Widget _stackTile(AppLocalizations t, PageRun run) => StackTile(
    key: ValueKey(('stack', run)),
    document: widget.engine.document(run.sourceId),
    run: run,
    firstPage: _editor.pages[run.start],
    name: _editor.sourceName(run.sourceId) ?? '',
    rangeLabel: t.stackPages(run.length, run.start + 1, run.end),
    expandLabel: t.expand,
    selectLabel: t.selectFilePages,
    allSelected: [for (var i = run.start; i < run.end; i++) i]
        .every(_editor.selected.contains),
    onExpand: () => _toggleCollapsed(run.sourceId),
    onToggleSelection: () => _editor.toggleRunSelection(run),
  );
}

sealed class _GridItem {
  const _GridItem();
}

class _PageItem extends _GridItem {
  const _PageItem(this.index, {required this.collapsible});
  final int index;
  final bool collapsible;
}

class _StackItem extends _GridItem {
  const _StackItem(this.run);
  final PageRun run;
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.t, required this.onAdd});
  final AppLocalizations t;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.picture_as_pdf_outlined,
            size: 64,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 16),
          Text(
            t.emptyTitle,
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(t.emptyBody, textAlign: TextAlign.center),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add),
            label: Text(t.addPdf),
          ),
        ],
      ),
    ),
  );
}
