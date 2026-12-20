import 'package:material_ui/material_ui.dart';
import 'package:pdfrx/pdfrx.dart';

import '../../theme/app_theme.dart';
import '../domain/page_ref.dart';
import 'page_tile.dart';

/// Toplanmış dosya: tek kartta ilk sayfa, dosya adı ve sayfa aralığı. Tıklayınca seçilir, sürüklenince
/// içindeki bütün sayfalar birlikte taşınır.
class StackTile extends StatelessWidget {
  const StackTile({
    super.key,
    required this.document,
    required this.sourceId,
    required this.firstPage,
    required this.name,
    required this.rangeLabel,
    this.foreignLabel,
    required this.expandLabel,
    required this.selectLabel,
    required this.allSelected,
    required this.onExpand,
    required this.onTap,
    required this.onToggleSelection,
  });

  final PdfDocument? document;
  final int sourceId;
  final PageRef firstPage;
  final String name;
  final String rangeLabel;

  /// Kartta başka dosyalardan sayfa varsa kaç tane olduğu.
  final String? foreignLabel;
  final String expandLabel;
  final String selectLabel;
  final bool allSelected;
  final VoidCallback onExpand;
  final VoidCallback onTap;
  final VoidCallback onToggleSelection;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final sourceColor = Theme.of(context)
        .extension<SourceColors>()!
        .of(sourceId);
    final text = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      label: '$name, $rangeLabel',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.fromLTRB(6, 6, 6, 4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: allSelected ? colors.primary : sourceColor,
              width: allSelected ? 3 : 2,
            ),
            color: allSelected
                ? colors.primaryContainer
                : colors.surfaceContainerHigh,
          ),
          child: Column(
            children: [
              Expanded(
                child: Stack(
                  children: [
                    // Arkadaki iki kağıt destenin çok sayfalı olduğunu anlatır.
                    for (final offset in const [8.0, 4.0])
                      Positioned.fill(
                        left: offset,
                        top: offset,
                        right: 0,
                        bottom: 0,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: colors.surface,
                            border: Border.all(color: colors.outlineVariant),
                          ),
                        ),
                      ),
                    Positioned.fill(
                      right: 8,
                      bottom: 8,
                      child: PageImage(
                        document: document,
                        page: firstPage,
                        maximumDpi: 96,
                      ),
                    ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Checkbox(
                        value: allSelected,
                        onChanged: (_) => onToggleSelection(),
                        semanticLabel: selectLabel,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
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
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.labelLarge,
                    ),
                  ),
                ],
              ),
              if (foreignLabel case final foreign?)
                Text(
                  foreign,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodySmall,
                ),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      rangeLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.unfold_more, size: 18),
                    visualDensity: VisualDensity.compact,
                    tooltip: expandLabel,
                    onPressed: onExpand,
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
