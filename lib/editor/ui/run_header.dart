import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';
import '../domain/page_run.dart';

/// Bir dosyadan gelen sayfa grubunun başlığı: ad, sayfa aralığı ve grup işlemleri.
class RunHeader extends StatelessWidget {
  const RunHeader({
    super.key,
    required this.run,
    required this.name,
    required this.expanded,
    required this.allSelected,
    required this.isFirst,
    required this.isLast,
    required this.enabled,
    required this.onToggleExpanded,
    required this.onToggleSelection,
    required this.onMove,
    required this.onRemove,
  });

  final PageRun run;
  final String name;
  final bool expanded;
  final bool allSelected;
  final bool isFirst;
  final bool isLast;
  final bool enabled;
  final VoidCallback onToggleExpanded;
  final VoidCallback onToggleSelection;
  final void Function(int direction) onMove;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        child: Row(
          children: [
            IconButton(
              icon: Icon(expanded ? Icons.expand_less : Icons.expand_more),
              tooltip: expanded ? t.collapse : t.expand,
              onPressed: onToggleExpanded,
            ),
            Checkbox(
              value: allSelected,
              onChanged: enabled ? (_) => onToggleSelection() : null,
              semanticLabel: t.selectFilePages,
            ),
            const SizedBox(width: 4),
            Expanded(
              child: InkWell(
                onTap: onToggleExpanded,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleSmall,
                    ),
                    Text(
                      t.runPages(run.start + 1, run.end),
                      style: text.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.arrow_upward),
              tooltip: t.moveFileUp,
              onPressed: enabled && !isFirst ? () => onMove(-1) : null,
            ),
            IconButton(
              icon: const Icon(Icons.arrow_downward),
              tooltip: t.moveFileDown,
              onPressed: enabled && !isLast ? () => onMove(1) : null,
            ),
            IconButton(
              icon: const Icon(Icons.close),
              tooltip: t.removeFile,
              onPressed: enabled ? onRemove : null,
            ),
          ],
        ),
      ),
    );
  }
}
