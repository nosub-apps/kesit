import 'package:material_ui/material_ui.dart';
import 'package:pdfrx/pdfrx.dart';

import '../../theme/app_theme.dart';
import '../domain/page_ref.dart';

/// Tek sayfa kartı: küçük resim, çıktıdaki sırası ve hangi dosyanın kaçıncı sayfası olduğu.
class PageTile extends StatelessWidget {
  const PageTile({
    super.key,
    required this.document,
    required this.page,
    required this.label,
    required this.sourceLabel,
    required this.previewTooltip,
    required this.selected,
    required this.onTap,
    required this.onPreview,
    this.onCollapse,
    this.collapseTooltip,
  });

  final PdfDocument? document;
  final PageRef page;
  final String label;
  final String sourceLabel;
  final String previewTooltip;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onPreview;

  /// Uzun bir dosyanın ilk sayfasında dosyayı tekrar katlamak için.
  final VoidCallback? onCollapse;
  final String? collapseTooltip;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final sourceColor = Theme.of(context)
        .extension<SourceColors>()!
        .of(page.sourceId);
    final text = Theme.of(context).textTheme;
    return Semantics(
      selected: selected,
      button: true,
      label: '$label, $sourceLabel',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.fromLTRB(6, 6, 6, 2),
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
                  maximumDpi: 144,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    // Dar karolarda sayfa numarası kesilmesin diye yazı küçülür.
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(label, maxLines: 1, style: text.labelLarge),
                    ),
                  ),
                  if (onCollapse != null)
                    IconButton(
                      icon: const Icon(Icons.unfold_less, size: 18),
                      visualDensity: VisualDensity.compact,
                      tooltip: collapseTooltip,
                      onPressed: onCollapse,
                    ),
                  IconButton(
                    icon: const Icon(Icons.zoom_in, size: 18),
                    visualDensity: VisualDensity.compact,
                    tooltip: previewTooltip,
                    onPressed: onPreview,
                  ),
                ],
              ),
              Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: sourceColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      sourceLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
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
