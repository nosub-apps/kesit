import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';
import '../domain/editor_controller.dart';

/// Alt araç çubuğu. Geniş ekranda tek satır; dar ekranda düzenleme düğmeleri
/// eşit aralıklı bir satırda, kaydetme düğmesi altında tam genişlikte durur.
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

  static const _narrowWidth = 720.0;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final canEdit = editor.hasSelection && !editor.busy;
    final actions = [
      _Action(icon: Icons.checklist, label: t.select, menu: _selectMenu(t)),
      _Action(
        icon: Icons.rotate_right,
        label: t.rotate,
        onPressed: canEdit ? editor.rotateSelected : null,
      ),
      _Action(
        icon: Icons.low_priority,
        label: t.move,
        onPressed: canEdit ? onMove : null,
      ),
      _Action(
        icon: Icons.delete_outline,
        label: t.delete,
        onPressed: canEdit ? editor.deleteSelected : null,
      ),
    ];
    final save = FilledButton.icon(
      icon: Icon(editor.hasSelection ? Icons.content_cut : Icons.merge_type),
      label: Text(
        editor.hasSelection
            ? t.saveSelectedLong(editor.selected.length)
            : t.saveAllLong,
      ),
      onPressed: editor.busy
          ? null
          : () => onSave(onlySelected: editor.hasSelection),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < _narrowWidth;
        return Material(
          color: Theme.of(context).colorScheme.surfaceContainer,
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 6, 8, 8),
              child: narrow
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            for (final a in actions)
                              Expanded(child: a.stacked()),
                          ],
                        ),
                        const SizedBox(height: 6),
                        SizedBox(width: double.infinity, child: save),
                      ],
                    )
                  : Row(
                      children: [
                        for (final a in actions) a.inline(),
                        IconButton(
                          icon: const Icon(Icons.arrow_back),
                          tooltip: t.moveBack,
                          onPressed: canEdit
                              ? () => editor.moveSelected(-1)
                              : null,
                        ),
                        IconButton(
                          icon: const Icon(Icons.arrow_forward),
                          tooltip: t.moveForward,
                          onPressed: canEdit
                              ? () => editor.moveSelected(1)
                              : null,
                        ),
                        const Spacer(),
                        save,
                      ],
                    ),
            ),
          ),
        );
      },
    );
  }

  List<Widget> _selectMenu(AppLocalizations t) => [
    MenuItemButton(onPressed: editor.selectAll, child: Text(t.selectAll)),
    MenuItemButton(onPressed: onSelectByNumber, child: Text(t.selectByNumber)),
    MenuItemButton(
      onPressed: editor.hasSelection ? editor.clearSelection : null,
      child: Text(t.clearSelection),
    ),
  ];
}

/// Bir araç düğmesi; dar ekranda simge üstte yazı altta, geniş ekranda yan yana.
class _Action {
  const _Action({
    required this.icon,
    required this.label,
    this.onPressed,
    this.menu,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final List<Widget>? menu;

  Widget inline() => _withMenu(
    (onTap) =>
        TextButton.icon(icon: Icon(icon), label: Text(label), onPressed: onTap),
  );

  Widget stacked() => _withMenu(
    (onTap) => TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 6),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon),
          const SizedBox(height: 2),
          Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
        ],
      ),
    ),
  );

  Widget _withMenu(Widget Function(VoidCallback? onTap) build) {
    final items = menu;
    if (items == null) return build(onPressed);
    return MenuAnchor(
      menuChildren: items,
      builder: (context, controller, _) => build(
        () => controller.isOpen ? controller.close() : controller.open(),
      ),
    );
  }
}
