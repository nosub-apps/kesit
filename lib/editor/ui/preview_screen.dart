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

  late final PageController _controller = PageController(
    initialPage: widget.initialIndex,
  );
  late int _index = widget.initialIndex;
  double _zoom = 1;
  double _zoomAtGestureStart = 1;

  @override
  void dispose() {
    _controller.dispose();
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

  void _setZoom(double value) =>
      setState(() => _zoom = value.clamp(_minZoom, _maxZoom));

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () => _go(-1),
        const SingleActivator(LogicalKeyboardKey.arrowRight): () => _go(1),
        const SingleActivator(LogicalKeyboardKey.equal, control: true): () =>
            _setZoom(_zoom * 1.25),
        const SingleActivator(LogicalKeyboardKey.minus, control: true): () =>
            _setZoom(_zoom / 1.25),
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
                    ? () => _setZoom(_zoom / 1.25)
                    : null,
              ),
              Center(child: Text('${(_zoom * 100).round()}%')),
              IconButton(
                icon: const Icon(Icons.zoom_in),
                tooltip: t.previewZoomIn,
                onPressed: _zoom < _maxZoom
                    ? () => _setZoom(_zoom * 1.25)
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
          body: Listener(
            // Ctrl + tekerlek yakınlaştırır; tekerlek tek başına kaydırır.
            onPointerSignal: (event) {
              if (event is PointerScrollEvent &&
                  HardwareKeyboard.instance.isControlPressed) {
                _setZoom(event.scrollDelta.dy < 0 ? _zoom * 1.1 : _zoom / 1.1);
              }
            },
            child: GestureDetector(
              onScaleStart: (_) => _zoomAtGestureStart = _zoom,
              onScaleUpdate: (d) {
                if (d.pointerCount > 1) _setZoom(_zoomAtGestureStart * d.scale);
              },
              child: PageView.builder(
                controller: _controller,
                // Yakınken yatay kaydırma sayfayı gezmek içindir, sayfa değiştirmek için değil.
                physics: _zoom > 1
                    ? const NeverScrollableScrollPhysics()
                    : null,
                itemCount: widget.pages.length,
                onPageChanged: (i) => setState(() {
                  _index = i;
                  _zoom = 1;
                }),
                itemBuilder: (context, i) => _PageCanvas(
                  page: widget.pages[i],
                  engine: widget.engine,
                  zoom: i == _index ? _zoom : 1,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PageCanvas extends StatefulWidget {
  const _PageCanvas({
    required this.page,
    required this.engine,
    required this.zoom,
  });

  final PageRef page;
  final PdfrxEngine engine;
  final double zoom;

  @override
  State<_PageCanvas> createState() => _PageCanvasState();
}

class _PageCanvasState extends State<_PageCanvas> {
  final _vertical = ScrollController();
  final _horizontal = ScrollController();

  @override
  void dispose() {
    _vertical.dispose();
    _horizontal.dispose();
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
        const margin = 16.0;
        final available = Size(
          constraints.maxWidth - margin * 2,
          constraints.maxHeight - margin * 2,
        );
        final fitWidth = available.width / available.height < aspect
            ? available.width
            : available.height * aspect;
        final width = fitWidth * widget.zoom;
        final height = width / aspect;
        return Scrollbar(
          controller: _vertical,
          child: SingleChildScrollView(
            controller: _vertical,
            child: Scrollbar(
              controller: _horizontal,
              notificationPredicate: (n) => n.depth == 0,
              child: SingleChildScrollView(
                controller: _horizontal,
                scrollDirection: Axis.horizontal,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: constraints.maxWidth,
                    minHeight: constraints.maxHeight,
                  ),
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(margin),
                      child: SizedBox(
                        width: width,
                        height: height,
                        child: PageImage(
                          document: document,
                          page: widget.page,
                          maximumDpi: 600,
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
