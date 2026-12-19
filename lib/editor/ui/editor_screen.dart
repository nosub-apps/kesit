import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../settings/domain/settings_controller.dart';
import '../../settings/ui/settings_screen.dart';
import '../data/file_gateway.dart';
import '../data/pdfrx_engine.dart';
import '../domain/editor_controller.dart';
import 'error_messages.dart';
import 'page_tile.dart';

class EditorScreen extends StatefulWidget {
  const EditorScreen({
    super.key,
    required this.settings,
    required this.engine,
    required this.files,
  });

  final SettingsController settings;
  final PdfrxEngine engine;
  final FileGateway files;

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  late final EditorController _editor = EditorController(widget.engine);

  @override
  void dispose() {
    _editor.dispose();
    super.dispose();
  }

  void _show(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), duration: const Duration(seconds: 6)),
      );
  }

  Future<void> _addFiles() async {
    final t = AppLocalizations.of(context);
    final picked = await widget.files.pickPdfs(t.pickDialogTitle);
    if (picked.isEmpty) return;
    final failures = await _editor.addFiles(picked);
    if (!mounted || failures.isEmpty) return;
    _show(
      failures.entries
          .map((e) => fileErrorMessage(t, e.value, e.key))
          .join('\n'),
    );
  }

  Future<void> _save({required bool onlySelected}) async {
    final t = AppLocalizations.of(context);
    final (bytes, error) = await _editor.buildPdf(onlySelected: onlySelected);
    if (!mounted) return;
    if (error != null) return _show(fileErrorMessage(t, error, ''));
    try {
      final saved = await widget.files.savePdf(
        dialogTitle: t.saveDialogTitle,
        fileName: _suggestedName(),
        bytes: bytes!,
      );
      if (saved && mounted) _show(t.saved);
    } catch (_) {
      if (mounted) _show(t.errorSaveFailed);
    }
  }

  String _suggestedName() {
    final first = _editor.pages.isEmpty
        ? null
        : _editor.sourceName(_editor.pages.first.sourceId);
    final base = (first ?? 'kesit').replaceAll(
      RegExp(r'\.pdf$', caseSensitive: false),
      '',
    );
    // Kaynakla aynı ad önerilmez ki orijinal dosya yanlışlıkla ezilmesin.
    return '$base-kesit.pdf';
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: _editor,
      builder: (context, _) => Scaffold(
        appBar: AppBar(
          title: Text(
            _editor.hasSelection
                ? t.selectedCount(_editor.selected.length)
                : t.appTitle,
          ),
          actions: [
            if (_editor.hasPages)
              IconButton(
                icon: const Icon(Icons.restart_alt),
                tooltip: t.startOver,
                onPressed: _editor.busy ? null : _editor.clear,
              ),
            IconButton(
              icon: const Icon(Icons.settings),
              tooltip: t.settingsTitle,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => SettingsScreen(controller: widget.settings),
                ),
              ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _editor.busy ? null : _addFiles,
          icon: const Icon(Icons.add),
          label: Text(t.addPdf),
        ),
        bottomNavigationBar: _editor.hasPages
            ? _Toolbar(editor: _editor, onSave: _save)
            : null,
        body: Stack(
          children: [
            if (_editor.hasPages) _grid(t) else _EmptyState(t: t),
            if (_editor.busy) const LinearProgressIndicator(),
          ],
        ),
      ),
    );
  }

  Widget _grid(AppLocalizations t) => GridView.builder(
    padding: const EdgeInsets.fromLTRB(12, 12, 12, 96),
    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
      maxCrossAxisExtent: 160,
      childAspectRatio: 0.72,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
    ),
    itemCount: _editor.pages.length,
    itemBuilder: (context, i) {
      final page = _editor.pages[i];
      return PageTile(
        key: ValueKey(Object.hash(page, i)),
        document: widget.engine.document(page.sourceId),
        page: page,
        label: t.pageLabel(i + 1),
        selected: _editor.selected.contains(i),
        onTap: () => _editor.toggleSelection(i),
      );
    },
  );
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.t});
  final AppLocalizations t;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.picture_as_pdf_outlined,
            size: 64,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 16),
          Text(
            t.emptyTitle,
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(t.emptyBody, textAlign: TextAlign.center),
        ],
      ),
    ),
  );
}

class _Toolbar extends StatelessWidget {
  const _Toolbar({required this.editor, required this.onSave});

  final EditorController editor;
  final Future<void> Function({required bool onlySelected}) onSave;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final canEdit = editor.hasSelection && !editor.busy;
    return BottomAppBar(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            IconButton(
              icon: Icon(
                editor.hasSelection ? Icons.deselect : Icons.select_all,
              ),
              tooltip: editor.hasSelection ? t.clearSelection : t.selectAll,
              onPressed: editor.hasSelection
                  ? editor.clearSelection
                  : editor.selectAll,
            ),
            IconButton(
              icon: const Icon(Icons.rotate_right),
              tooltip: t.rotate,
              onPressed: canEdit ? editor.rotateSelected : null,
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
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: t.delete,
              onPressed: canEdit ? editor.deleteSelected : null,
            ),
            const SizedBox(width: 8),
            if (editor.hasSelection)
              TextButton.icon(
                icon: const Icon(Icons.content_cut),
                label: Text(t.saveSelected),
                onPressed: editor.busy
                    ? null
                    : () => onSave(onlySelected: true),
              )
            else
              FilledButton.icon(
                icon: const Icon(Icons.save_alt),
                label: Text(t.saveAll),
                onPressed: editor.busy
                    ? null
                    : () => onSave(onlySelected: false),
              ),
          ],
        ),
      ),
    );
  }
}
