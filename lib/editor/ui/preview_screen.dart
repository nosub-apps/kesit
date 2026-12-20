import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';
import '../data/pdfrx_engine.dart';
import '../domain/page_ref.dart';
import 'page_tile.dart';

/// Sayfayı okunacak boyutta gösterir.
///
/// Yakınlaştırma resmi büyütmez, sayfayı yeni boyutta yeniden çizdirir; böylece yazılar keskin kalır.
class PreviewScreen extends StatefulWidget {
  const PreviewScreen({
    super.key,
    required this.pages,
    required this.initialIndex,
    required this.engine,
  });

  final List<PageRef> pages;
  final int initialIndex;
  final PdfrxEngine engine;

  @override
  State<PreviewScreen> createState() => _PreviewScreenState();
}

class _PreviewScreenState extends State<PreviewScreen> {
  static const _minZoom = 1.0;
  static const _maxZoom = 6.0;
  static const _wheelStep = 1.15;
  static const _buttonStep = 1.25;
  static const _keyPan = 80.0;

  late final PageController _controller = PageController(
    initialPage: widget.initialIndex,
  );
  // Görünen sayfanın kaydırması; ok tuşları ve yakınlaştırma odağı bunları kullanır.
  final _vertical = ScrollController();
  final _horizontal = ScrollController();
  late int _index = widget.initialIndex;
  double _zoom = 1;
  Offset? _focal;
  double _zoomAtGestureStart = 1;

  @override
  void dispose() {
    _controller.dispose();
    _vertical.dispose();
    _horizontal.dispose();
    super.dispose();
  }

  void _go(int delta) {
    final next = _index + delta;
    if (next < 0 || next >= widget.pages.length) return;
    _controller.animateToPage(
      next,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
    );
  }

  /// [focal] ekranda yerinde kalacak nokta; verilmezse ekranın ortası.
  void _setZoom(double value, {Offset? focal}) => setState(() {
    _zoom = value.clamp(_minZoom, _maxZoom);
    _focal = focal;
  });

  /// Yakınken oklar sayfa içinde gezdirir, sığdırılmışken sayfa değiştirir.
  void _arrow(int dx, int dy) {
    if (_zoom <= 1) {
      if (dx != 0) _go(dx);
      return;
    }
    for (final (c, d) in [(_horizontal, dx), (_vertical, dy)]) {
      if (d == 0 || !c.hasClients) continue;
      final p = c.position;
      c.jumpTo(
        (p.pixels + d * _keyPan).clamp(p.minScrollExtent, p.maxScrollExtent),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
            _arrow(-1, 0),
        const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
            _arrow(1, 0),
        const SingleActivator(LogicalKeyboardKey.arrowUp): () => _arrow(0, -1),
        const SingleActivator(LogicalKeyboardKey.arrowDown): () => _arrow(0, 1),
        const SingleActivator(LogicalKeyboardKey.pageUp): () => _go(-1),
        const SingleActivator(LogicalKeyboardKey.pageDown): () => _go(1),
        const SingleActivator(LogicalKeyboardKey.equal, control: true): () =>
            _setZoom(_zoom * _buttonStep),
        const SingleActivator(LogicalKeyboardKey.minus, control: true): () =>
            _setZoom(_zoom / _buttonStep),
        const SingleActivator(LogicalKeyboardKey.digit0, control: true): () =>
            _setZoom(1),
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            Navigator.of(context).pop(),
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          appBar: AppBar(
            title: Text(t.previewTitle(_index + 1, widget.pages.length)),
            actions: [
              IconButton(
                icon: const Icon(Icons.zoom_out),
                tooltip: t.previewZoomOut,
                onPressed: _zoom > _minZoom
                    ? () => _setZoom(_zoom / _buttonStep)
                    : null,
              ),
              Center(child: Text('${(_zoom * 100).round()}%')),
              IconButton(
                icon: const Icon(Icons.zoom_in),
                tooltip: t.previewZoomIn,
                onPressed: _zoom < _maxZoom
                    ? () => _setZoom(_zoom * _buttonStep)
                    : null,
              ),
              IconButton(
                icon: const Icon(Icons.fit_screen),
                tooltip: t.previewFit,
                onPressed: _zoom != 1 ? () => _setZoom(1) : null,
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.chevron_left),
                tooltip: t.previousPage,
                onPressed: _index > 0 ? () => _go(-1) : null,
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right),
                tooltip: t.nextPage,
                onPressed: _index < widget.pages.length - 1
                    ? () => _go(1)
                    : null,
              ),
            ],
          ),
          body: GestureDetector(
            onScaleStart: (_) => _zoomAtGestureStart = _zoom,
            onScaleUpdate: (d) {
              if (d.pointerCount > 1) {
                _setZoom(
                  _zoomAtGestureStart * d.scale,
                  focal: d.localFocalPoint,
                );
              }
            },
            child: PageView.builder(
              controller: _controller,
              // Yakınken yatay kaydırma sayfayı gezmek içindir, sayfa değiştirmek için değil.
              physics: _zoom > 1 ? const NeverScrollableScrollPhysics() : null,
              itemCount: widget.pages.length,
              onPageChanged: (i) => setState(() {
                _index = i;
                _zoom = 1;
                _focal = null;
              }),
              itemBuilder: (context, i) {
                final current = i == _index;
                return _PageCanvas(
                  key: ValueKey(i),
                  page: widget.pages[i],
                  engine: widget.engine,
                  zoom: current ? _zoom : 1,
                  focal: current ? _focal : null,
                  vertical: current ? _vertical : null,
                  horizontal: current ? _horizontal : null,
                  onWheel: (zoomIn, at) => _setZoom(
                    zoomIn ? _zoom * _wheelStep : _zoom / _wheelStep,
                    focal: at,
                  ),
                  onDoubleTap: (at) => _setZoom(_zoom > 1 ? 1 : 2.5, focal: at),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// Tek sayfa. Yakınlaştırma değişince [focal] noktasının altındaki yer ekranda aynı yerde kalır.
class _PageCanvas extends StatefulWidget {
  const _PageCanvas({
    super.key,
    required this.page,
    required this.engine,
    required this.zoom,
    required this.focal,
    required this.vertical,
    required this.horizontal,
    required this.onWheel,
    required this.onDoubleTap,
  });

  final PageRef page;
  final PdfrxEngine engine;
  final double zoom;
  final Offset? focal;
  final ScrollController? vertical;
  final ScrollController? horizontal;
  final void Function(bool zoomIn, Offset at) onWheel;
  final void Function(Offset at) onDoubleTap;

  @override
  State<_PageCanvas> createState() => _PageCanvasState();
}

class _PageCanvasState extends State<_PageCanvas> {
  static const _margin = 16.0;

  final _ownVertical = ScrollController();
  final _ownHorizontal = ScrollController();
  ScrollController get _v => widget.vertical ?? _ownVertical;
  ScrollController get _h => widget.horizontal ?? _ownHorizontal;

  // Son çizimdeki sayfa genişliği, sayfanın içerikteki sol üst köşesi ve görünen alan.
  double _width = 0;
  Offset _origin = Offset.zero;
  Size _view = Size.zero;

  // Yakınlaştırmadan önceki durum; yeni çizimden sonra kaydırma buna göre ayarlanır.
  double? _oldWidth;
  Offset _oldOrigin = Offset.zero;
  Offset _oldScroll = Offset.zero;
  Offset _pendingFocal = Offset.zero;

  Offset? _doubleTapAt;
  bool _panning = false;

  @override
  void didUpdateWidget(_PageCanvas old) {
    super.didUpdateWidget(old);
    if (old.zoom == widget.zoom) return;
    _oldWidth = _width;
    _oldOrigin = _origin;
    _oldScroll = Offset(
      _h.hasClients ? _h.offset : 0,
      _v.hasClients ? _v.offset : 0,
    );
    _pendingFocal = widget.focal ?? _view.center(Offset.zero);
    WidgetsBinding.instance.addPostFrameCallback((_) => _keepFocal());
  }

  void _keepFocal() {
    final oldWidth = _oldWidth;
    _oldWidth = null;
    if (oldWidth == null || oldWidth == 0 || !mounted) return;
    final ratio = _width / oldWidth;
    final onPage = _oldScroll + _pendingFocal - _oldOrigin;
    final target = onPage * ratio + _origin - _pendingFocal;
    for (final (c, v) in [(_h, target.dx), (_v, target.dy)]) {
      if (!c.hasClients) continue;
      final p = c.position;
      c.jumpTo(v.clamp(p.minScrollExtent, p.maxScrollExtent));
    }
  }

  /// Fareyle tutup sürükleyince sayfa kayar; dokunmatikte kaydırma zaten parmakla yapılır.
  void _pan(PointerMoveEvent e) {
    if (e.kind != PointerDeviceKind.mouse || e.buttons != kPrimaryButton) {
      return;
    }
    if (!_panning) setState(() => _panning = true);
    for (final (c, d) in [(_h, e.delta.dx), (_v, e.delta.dy)]) {
      if (!c.hasClients) continue;
      final p = c.position;
      c.jumpTo((p.pixels - d).clamp(p.minScrollExtent, p.maxScrollExtent));
    }
  }

  Offset _toView(Offset content) =>
      content -
      Offset(_h.hasClients ? _h.offset : 0, _v.hasClients ? _v.offset : 0);

  @override
  void dispose() {
    _ownVertical.dispose();
    _ownHorizontal.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final document = widget.engine.document(widget.page.sourceId);
    final pdfPage = document?.pages[widget.page.pageIndex];
    var aspect = pdfPage == null ? 0.707 : pdfPage.width / pdfPage.height;
    if (widget.page.quarterTurns.isOdd) aspect = 1 / aspect;

    return LayoutBuilder(
      builder: (context, constraints) {
        _view = constraints.biggest;
        final available = Size(
          constraints.maxWidth - _margin * 2,
          constraints.maxHeight - _margin * 2,
        );
        final fitWidth = available.width / available.height < aspect
            ? available.width
            : available.height * aspect;
        final width = fitWidth * widget.zoom;
        final height = width / aspect;
        final contentWidth = width + _margin * 2 > _view.width
            ? width + _margin * 2
            : _view.width;
        final contentHeight = height + _margin * 2 > _view.height
            ? height + _margin * 2
            : _view.height;
        _width = width;
        _origin = Offset(
          (contentWidth - width) / 2,
          (contentHeight - height) / 2,
        );
        final zoomed = widget.zoom > 1;

        return Scrollbar(
          controller: _v,
          thumbVisibility: zoomed,
          child: SingleChildScrollView(
            controller: _v,
            child: Scrollbar(
              controller: _h,
              thumbVisibility: zoomed,
              notificationPredicate: (n) => n.depth == 0,
              child: SingleChildScrollView(
                controller: _h,
                scrollDirection: Axis.horizontal,
                // Tekerlek olayını kaydırmadan önce burası yakalar: tekerlek yakınlaştırır.
                child: Listener(
                  onPointerSignal: (event) {
                    if (event is! PointerScrollEvent) return;
                    GestureBinding.instance.pointerSignalResolver.register(
                      event,
                      (e) => widget.onWheel(
                        (e as PointerScrollEvent).scrollDelta.dy < 0,
                        _toView(e.localPosition),
                      ),
                    );
                  },
                  onPointerMove: zoomed ? _pan : null,
                  onPointerUp: (_) {
                    if (_panning) setState(() => _panning = false);
                  },
                  child: MouseRegion(
                    cursor: !zoomed
                        ? MouseCursor.defer
                        : _panning
                        ? SystemMouseCursors.grabbing
                        : SystemMouseCursors.grab,
                    child: GestureDetector(
                      onDoubleTapDown: (d) => _doubleTapAt = d.localPosition,
                      onDoubleTap: () => widget.onDoubleTap(
                        _toView(_doubleTapAt ?? Offset.zero),
                      ),
                      child: SizedBox(
                        width: contentWidth,
                        height: contentHeight,
                        child: Stack(
                          children: [
                            Positioned(
                              left: _origin.dx,
                              top: _origin.dy,
                              width: width,
                              height: height,
                              child: PageImage(
                                document: document,
                                page: widget.page,
                                maximumDpi: 600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
