import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../theme/app_theme.dart';
import '../domain/editor_controller.dart';

/// Eklenen dosyaların listesi. Bir dosyaya basınca sayfaları tek karta toplanır ya da açılır.
class SourceBar extends StatelessWidget {
  const SourceBar({super.key, required this.editor});

  final EditorController editor;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final layout = editor.layout;
    final colors = Theme.of(context).extension<SourceColors>()!;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final id in layout.sources) _chip(context, t, id, colors.of(id)),
      ],
    );
  }

  Widget _chip(BuildContext context, AppLocalizations t, int id, Color color) {
    final status = editor.layout.status(id);
    final name = editor.sourceName(id) ?? '';
    final host = status.hostSourceId == null
        ? ''
        : editor.sourceName(status.hostSourceId!) ?? '';
    final where = status.allInside
        ? t.sourceInsideAll(host)
        : status.insideCount > 0
        ? t.sourceInsidePart(status.insideCount, host)
        : null;
    final collapsed = editor.isCollapsed(id);
    final opensHost = status.allInside;
    return Tooltip(
      message: opensHost || collapsed ? t.expand : t.collapse,
      child: FilterChip(
        selected: collapsed,
        showCheckmark: false,
        avatar: Icon(Icons.circle, size: 12, color: color),
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                [t.sourceChip(name, status.pageCount), ?where].join(' · '),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              collapsed || opensHost ? Icons.unfold_more : Icons.unfold_less,
              size: 18,
            ),
          ],
        ),
        onSelected: (_) => editor.toggleSource(id),
      ),
    );
  }
}
