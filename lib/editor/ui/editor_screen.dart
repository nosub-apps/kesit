import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../update/domain/update_controller.dart';
import '../../update/ui/update_banner.dart';
import '../../update/ui/update_prompt.dart';
import '../../settings/domain/settings_controller.dart';
import '../../settings/ui/settings_screen.dart';
import '../data/file_gateway.dart';
import '../data/pdfrx_engine.dart';
import '../domain/editor_controller.dart';
import '../domain/source_layout.dart';
import 'editor_toolbar.dart';
import 'error_messages.dart';
import 'number_dialogs.dart';
import 'page_drag.dart';
import 'page_tile.dart';
import 'preview_screen.dart';
import 'source_bar.dart';
import 'stack_tile.dart';

class EditorScreen extends StatefulWidget {
  const EditorScreen({
    super.key,
    required this.settings,
    required this.updates,
    required this.engine,
    required this.files,
  });

  final SettingsController settings;
  final UpdateController updates;
  final PdfrxEngine engine;
  final FileGateway files;

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  static const _minTileWidth = 110.0;
  static const _maxTileWidth = 420.0;

  late final EditorController _editor = EditorController(widget.engine);
  double _tileWidth = 160;
  int? _lastTapped;
  DateTime _lastTapTime = DateTime(0);
  final _scroll = ScrollController();
  Timer? _autoScroll;
  double _autoScrollSpeed = 0;
  bool _clearAfterDrag = false;

  /// Çift tıklama için ayrı bir dinleyici kullanılmaz: o, her tek tıklamayı ikinci tıklama
  /// gelir mi diye bekletiyordu. Tıklama hemen işlenir, kısa sürede ikincisi gelirse önizleme açılır.
  static const _doubleTapWindow = Duration(milliseconds: 350);

  @override
  void initState() {
    super.initState();
    if (widget.updates.canCheck && widget.updates.enabled == null) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => askUpdatePreference(context, widget.updates),
      );
    }
  }

  @override
  void dispose() {
    _autoScroll?.cancel();
    _scroll.dispose();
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
    if (!mounted || failures.isEmpty) return;
    _show(
      failures.entries
          .map((e) => fileErrorMessage(t, e.value, e.key))
          .join('\n'),
    );
  }

  void _tapPage(int index) {
    final now = DateTime.now();
    final isDoubleTap =
        _lastTapped == index && now.difference(_lastTapTime) < _doubleTapWindow;
    _lastTapTime = now;
    if (isDoubleTap) {
      // İlk tıklamanın seçimi geri alınır; çift tıklama yalnızca önizleme içindir.
      _editor.toggleSelection(index);
      _lastTapTime = DateTime(0);
      _preview(index);
      return;
    }
    final last = _lastTapped;
    if (HardwareKeyboard.instance.isShiftPressed && last != null) {
      _editor.selectRange(last, index);
    } else {
      _editor.toggleSelection(index);
    }
    _lastTapped = index;
  }

  void _startDrag(int index) {
    if (!_editor.selected.contains(index)) _editor.selectOnly(index);
  }

  /// Sürüklerken imleç ekranın üst ya da alt kenarına yaklaşınca liste kendiliğinden kayar.
  void _dragUpdate(Offset global) {
    const edge = 80.0;
    const maxSpeed = 24.0;
    final box = context.findRenderObject() as RenderBox;
    final y = box.globalToLocal(global).dy;
    final height = box.size.height;
    if (y < edge + kToolbarHeight) {
      _autoScrollSpeed =
          -maxSpeed * (1 - (y - kToolbarHeight).clamp(0, edge) / edge);
    } else if (y > height - edge - 72) {
      _autoScrollSpeed =
          maxSpeed * (1 - (height - 72 - y).clamp(0, edge) / edge);
    } else {
      _autoScrollSpeed = 0;
    }
    _autoScroll ??= Timer.periodic(const Duration(milliseconds: 16), (_) {
      if (_autoScrollSpeed == 0 || !_scroll.hasClients) return;
      final p = _scroll.position;
      _scroll.jumpTo(
        (p.pixels + _autoScrollSpeed).clamp(
          p.minScrollExtent,
          p.maxScrollExtent,
        ),
      );
    });
  }

  void _endDrag() {
    // Kartı taşımak için seçim kendiliğinden yapıldıysa bırakınca kaldırılır; kullanıcı bir şey seçmemişti.
    if (_clearAfterDrag) {
      _clearAfterDrag = false;
      _editor.clearSelection();
    }
    _autoScroll?.cancel();
    _autoScroll = null;
    _autoScrollSpeed = 0;
  }

  /// [targetIndex] sayfasının önüne ya da arkasına bırakır. Bırakılan yer seçimin içindeyse bir şey olmaz.
  void _drop(int targetIndex, bool before) {
    if (_editor.selected.contains(targetIndex)) return;
    _editor.moveSelectedTo(before ? targetIndex + 1 : targetIndex + 2);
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

  bool get _canZoomIn => _tileWidth < _maxTileWidth;
  bool get _canZoomOut => _tileWidth > _minTileWidth;

  void _startOver() => _editor.clear();

  void _openSettings() => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) =>
          SettingsScreen(controller: widget.settings, updates: widget.updates),
    ),
  );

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
        final narrow = MediaQuery.sizeOf(context).width < 720;
        final fileCount = _editor.layout.sources.length;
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
              if (_editor.hasPages && !narrow) ...[
                IconButton(
                  icon: const Icon(Icons.zoom_out),
                  tooltip: t.zoomOut,
                  onPressed: _canZoomOut ? () => _zoom(1 / 1.3) : null,
                ),
                IconButton(
                  icon: const Icon(Icons.zoom_in),
                  tooltip: t.zoomIn,
                  onPressed: _canZoomIn ? () => _zoom(1.3) : null,
                ),
                IconButton(
                  icon: const Icon(Icons.restart_alt),
                  tooltip: t.startOver,
                  onPressed: _editor.busy ? null : _startOver,
                ),
                const SizedBox(width: 8),
                FilledButton.tonalIcon(
                  icon: const Icon(Icons.add),
                  label: Text(t.addPdf),
                  onPressed: _editor.busy ? null : _addFiles,
                ),
              ],
              if (_editor.hasPages && narrow)
                IconButton(
                  icon: const Icon(Icons.add),
                  tooltip: t.addPdf,
                  onPressed: _editor.busy ? null : _addFiles,
                ),
              if (narrow && _editor.hasPages)
                MenuAnchor(
                  menuChildren: [
                    MenuItemButton(
                      leadingIcon: const Icon(Icons.zoom_in),
                      onPressed: _canZoomIn ? () => _zoom(1.3) : null,
                      child: Text(t.zoomIn),
                    ),
                    MenuItemButton(
                      leadingIcon: const Icon(Icons.zoom_out),
                      onPressed: _canZoomOut ? () => _zoom(1 / 1.3) : null,
                      child: Text(t.zoomOut),
                    ),
                    MenuItemButton(
                      leadingIcon: const Icon(Icons.restart_alt),
                      onPressed: _editor.busy ? null : _startOver,
                      child: Text(t.startOver),
                    ),
                    MenuItemButton(
                      leadingIcon: const Icon(Icons.settings),
                      onPressed: _openSettings,
                      child: Text(t.settingsTitle),
                    ),
                  ],
                  builder: (context, menu, _) => IconButton(
                    icon: const Icon(Icons.more_vert),
                    tooltip: t.moreActions,
                    onPressed: () => menu.isOpen ? menu.close() : menu.open(),
                  ),
                )
              else
                IconButton(
                  icon: const Icon(Icons.settings),
                  tooltip: t.settingsTitle,
                  onPressed: _openSettings,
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
          body: Column(
            children: [
              UpdateBanner(controller: widget.updates),
              Expanded(
                child: Stack(
                  children: [
                    if (_editor.hasPages)
                      _pages(t)
                    else
                      _EmptyState(t: t, onAdd: _editor.busy ? null : _addFiles),
                    if (_editor.busy) const LinearProgressIndicator(),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _pages(AppLocalizations t) {
    final items = _editor.layout.items(_editor.pages.length);
    return CustomScrollView(
      controller: _scroll,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          sliver: SliverToBoxAdapter(
            child: Text(
              DraggablePage.isTouch
                  ? t.selectionHintTouch
                  : t.selectionHintDesktop,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          sliver: SliverToBoxAdapter(child: SourceBar(editor: _editor)),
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
              SinglePage(:final index) => _pageTile(t, index),
              PageGroup() && final group => _stackTile(t, group),
            },
          ),
        ),
      ],
    );
  }

  Widget _pageTile(AppLocalizations t, int i) {
    final page = _editor.pages[i];
    final count = _editor.selected.contains(i) ? _editor.selected.length : 1;
    return PageDropTarget(
      key: ValueKey(('drop', page, i)),
      index: i,
      onDrop: (_, before) => _drop(i, before),
      child: DraggablePage(
        index: i,
        feedbackLabel: t.dragCount(count),
        onDragStarted: () => _startDrag(i),
        onDragUpdate: _dragUpdate,
        onDragEnd: _endDrag,
        child: _plainPageTile(t, i),
      ),
    );
  }

  Widget _plainPageTile(AppLocalizations t, int i) {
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
    );
  }

  /// Kart sürüklenince içindeki bütün sayfalar taşınır; seçili sayfalar karta bırakılınca kartın
  /// önüne ya da arkasına geçer, kartın içine girmez.
  Widget _stackTile(AppLocalizations t, PageGroup group) {
    final indices = [for (var i = group.start; i < group.end; i++) i];
    final allSelected = indices.every(_editor.selected.contains);
    final count = allSelected ? _editor.selected.length : group.length;
    return PageDropTarget(
      key: ValueKey(('drop-stack', group.sourceId, group.start)),
      index: group.start,
      onDrop: (_, before) {
        if (indices.any(_editor.selected.contains)) return;
        _editor.moveSelectedTo(before ? group.start + 1 : group.end + 1);
      },
      child: DraggablePage(
        index: group.start,
        feedbackLabel: t.dragCount(count),
        onDragStarted: () {
          if (allSelected) return;
          _editor.selectGroupOnly(group);
          _clearAfterDrag = true;
        },
        onDragUpdate: _dragUpdate,
        onDragEnd: _endDrag,
        child: StackTile(
          key: ValueKey(('stack', group)),
          document: widget.engine.document(group.sourceId),
          sourceId: group.sourceId,
          firstPage: _editor.pages[group.start],
          name: _editor.sourceName(group.sourceId) ?? '',
          rangeLabel: t.stackPages(group.length, group.start + 1, group.end),
          foreignLabel: group.foreignCount > 0
              ? t.stackForeign(group.foreignCount)
              : null,
          expandLabel: t.expand,
          selectLabel: t.selectFilePages,
          allSelected: allSelected,
          onExpand: () => _editor.toggleSource(group.sourceId),
          onTap: () => _editor.toggleGroupSelection(group),
          onToggleSelection: () => _editor.toggleGroupSelection(group),
        ),
      ),
    );
  }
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
