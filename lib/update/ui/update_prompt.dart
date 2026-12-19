import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';
import '../domain/update_controller.dart';

/// İlk açılışta bir kez sorulur; kapatılırsa seçim yapılmamış sayılır ve sonraki açılışta yeniden sorulur.
Future<void> askUpdatePreference(
  BuildContext context,
  UpdateController controller,
) async {
  final t = AppLocalizations.of(context);
  final choice = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(t.updatePromptTitle),
      content: Text(t.updatePromptBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(t.updatePromptNo),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(t.updatePromptYes),
        ),
      ],
    ),
  );
  if (choice != null) await controller.setEnabled(choice);
}
