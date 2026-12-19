import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';
import '../domain/editor_controller.dart';

/// Alt araç çubuğu. Düğmeler metinli: simge tek başına ne yaptığını anlatmıyor.
class EditorToolbar extends StatelessWidget {
  const EditorToolbar({
    super.key,
    required this.editor,
    required this.onSelectByNumber,
    required this.onMove,
    required this.onSave,
  });

  final EditorController editor;
  final VoidCallback onSelectByNumber;
  final VoidCallback onMove;
  final Future<void> Function({required bool onlySelected}) onSave;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final canEdit = editor.hasSelection && !editor.busy;
    final count = editor.selected.length;
    return BottomAppBar(
      height: 72,
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  MenuAnchor(
                    builder: (context, menu, _) => TextButton.icon(
                      icon: const Icon(Icons.checklist),
                      label: Text(t.select),
                      onPressed: () => menu.isOpen ? menu.close() : menu.open(),
                    ),
                    menuChildren: [
                      MenuItemButton(
                        onPressed: editor.selectAll,
                        child: Text(t.selectAll),
                      ),
                      MenuItemButton(
                        onPressed: onSelectByNumber,
                        child: Text(t.selectByNumber),
                      ),
                      MenuItemButton(
                        onPressed: editor.hasSelection
                            ? editor.clearSelection
                            : null,
                        child: Text(t.clearSelection),
                      ),
                    ],
                  ),
                  TextButton.icon(
                    icon: const Icon(Icons.rotate_right),
                    label: Text(t.rotate),
                    onPressed: canEdit ? editor.rotateSelected : null,
                  ),
                  TextButton.icon(
                    icon: const Icon(Icons.low_priority),
                    label: Text(t.move),
                    onPressed: canEdit ? onMove : null,
                  ),
                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    tooltip: t.moveBack,
                    onPressed: canEdit ? () => editor.moveSelected(-1) : null,
                  ),
                  IconButton(
                    icon: const Icon(Icons.arrow_forward),
                    tooltip: t.moveForward,
                    onPressed: canEdit ? () => editor.moveSelected(1) : null,
                  ),
                  TextButton.icon(
                    icon: const Icon(Icons.delete_outline),
                    label: Text(t.delete),
                    onPressed: canEdit ? editor.deleteSelected : null,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          FilledButton.icon(
            icon: Icon(
              editor.hasSelection ? Icons.content_cut : Icons.merge_type,
            ),
            label: Text(
              editor.hasSelection ? t.saveSelectedLong(count) : t.saveAllLong,
            ),
            onPressed: editor.busy
                ? null
                : () => onSave(onlySelected: editor.hasSelection),
          ),
        ],
      ),
    );
  }
}
