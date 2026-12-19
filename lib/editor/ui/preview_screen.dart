import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';
import '../data/pdfrx_engine.dart';
import '../domain/page_ref.dart';
import 'page_tile.dart';

/// Sayfayı okunacak boyutta gösterir; yakınlaştırma ve sayfa geçişi destekler.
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
  late final PageController _controller = PageController(
    initialPage: widget.initialIndex,
  );
  late int _index = widget.initialIndex;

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

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () => _go(-1),
        const SingleActivator(LogicalKeyboardKey.arrowRight): () => _go(1),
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
          body: PageView.builder(
            controller: _controller,
            itemCount: widget.pages.length,
            onPageChanged: (i) => setState(() => _index = i),
            itemBuilder: (context, i) {
              final page = widget.pages[i];
              return InteractiveViewer(
                maxScale: 5,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: PageImage(
                    document: widget.engine.document(page.sourceId),
                    page: page,
                    maximumDpi: 200,
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
