import 'package:material_ui/material_ui.dart';
import 'package:pdfrx/pdfrx.dart';

import '../domain/page_ref.dart';

class PageTile extends StatelessWidget {
  const PageTile({
    super.key,
    required this.document,
    required this.page,
    required this.label,
    required this.previewTooltip,
    required this.selected,
    required this.onTap,
    required this.onPreview,
  });

  final PdfDocument? document;
  final PageRef page;
  final String label;
  final String previewTooltip;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onPreview;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      selected: selected,
      button: true,
      label: label,
      child: InkWell(
        onTap: onTap,
        onDoubleTap: onPreview,
        onLongPress: onPreview,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: selected ? colors.primary : colors.outlineVariant,
              width: selected ? 3 : 1,
            ),
            color: selected
                ? colors.primaryContainer
                : colors.surfaceContainerLow,
          ),
          child: Column(
            children: [
              Expanded(
                child: PageImage(
                  document: document,
                  page: page,
                  maximumDpi: 96,
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.zoom_in, size: 18),
                    visualDensity: VisualDensity.compact,
                    tooltip: previewTooltip,
                    onPressed: onPreview,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Sayfayı kullanıcının verdiği dönüşle çizer.
class PageImage extends StatelessWidget {
  const PageImage({
    super.key,
    required this.document,
    required this.page,
    required this.maximumDpi,
  });

  final PdfDocument? document;
  final PageRef page;
  final double maximumDpi;

  @override
  Widget build(BuildContext context) {
    final original = document?.pages[page.pageIndex].rotation.index ?? 0;
    return PdfPageView(
      document: document,
      pageNumber: page.pageIndex + 1,
      rotationOverride:
          PdfPageRotation.values[(original + page.quarterTurns) & 3],
      maximumDpi: maximumDpi,
    );
  }
}
