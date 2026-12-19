import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';
import '../domain/page_range_parser.dart';

/// Sayfa numarasıyla seçim. Geçerli girişi döner; vazgeçilirse null.
Future<String?> showSelectByNumberDialog(BuildContext context, int pageCount) {
  final t = AppLocalizations.of(context);
  return showDialog<String>(
    context: context,
    builder: (_) => _NumberDialog(
      title: t.selectByNumberTitle,
      hint: t.selectByNumberHint,
      errorText: t.selectByNumberError(pageCount),
      isValid: (text) => parsePageRanges(text, pageCount) != null,
      keyboardType: TextInputType.text,
    ),
  );
}

/// Taşıma hedefi: 1 tabanlı "şu sayfanın önüne" konumu; sona taşıma için pageCount + 1.
Future<int?> showMoveDialog(BuildContext context, int pageCount) {
  final t = AppLocalizations.of(context);
  return showDialog<int>(
    context: context,
    builder: (context) => SimpleDialog(
      title: Text(t.moveTitle),
      children: [
        SimpleDialogOption(
          onPressed: () => Navigator.pop(context, 1),
          child: Text(t.moveToStart),
        ),
        SimpleDialogOption(
          onPressed: () => Navigator.pop(context, pageCount + 1),
          child: Text(t.moveToEnd),
        ),
        SimpleDialogOption(
          onPressed: () async {
            final text = await showDialog<String>(
              context: context,
              builder: (_) => _NumberDialog(
                title: t.moveBefore,
                hint: '1',
                errorText: t.moveBeforeError(pageCount),
                isValid: (text) {
                  final n = int.tryParse(text.trim());
                  return n != null && n >= 1 && n <= pageCount;
                },
                keyboardType: TextInputType.number,
              ),
            );
            if (!context.mounted) return;
            Navigator.pop(
              context,
              text == null ? null : int.parse(text.trim()),
            );
          },
          child: Text('${t.moveBefore}…'),
        ),
      ],
    ),
  );
}

class _NumberDialog extends StatefulWidget {
  const _NumberDialog({
    required this.title,
    required this.hint,
    required this.errorText,
    required this.isValid,
    required this.keyboardType,
  });

  final String title;
  final String hint;
  final String errorText;
  final bool Function(String) isValid;
  final TextInputType keyboardType;

  @override
  State<_NumberDialog> createState() => _NumberDialogState();
}

class _NumberDialogState extends State<_NumberDialog> {
  final _text = TextEditingController();
  bool _showError = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _submit() {
    if (widget.isValid(_text.text)) {
      Navigator.pop(context, _text.text);
    } else {
      setState(() => _showError = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _text,
        autofocus: true,
        keyboardType: widget.keyboardType,
        decoration: InputDecoration(
          hintText: widget.hint,
          errorText: _showError ? widget.errorText : null,
        ),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(t.cancel),
        ),
        FilledButton(onPressed: _submit, child: Text(t.apply)),
      ],
    );
  }
}
