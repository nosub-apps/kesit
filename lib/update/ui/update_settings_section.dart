import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';
import '../domain/update_controller.dart';
import 'update_messages.dart';

class UpdateSettingsSection extends StatelessWidget {
  const UpdateSettingsSection({super.key, required this.controller});

  final UpdateController controller;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) {
      final t = AppLocalizations.of(context);
      if (!controller.canCheck) {
        return ListTile(subtitle: Text(t.updateDevBuild));
      }
      final current = controller.currentVersion.toString();
      final status = switch (controller.state) {
        UpdateChecking() => t.updateChecking,
        UpdateUpToDate() => t.updateUpToDate(current),
        UpdateAvailable(:final release) => t.updateAvailable(
          release.version.toString(),
        ),
        UpdateFailed(:final error) => updateErrorMessage(t, error),
        _ => null,
      };
      return Column(
        children: [
          SwitchListTile(
            title: Text(t.checkUpdatesTitle),
            subtitle: Text(t.checkUpdatesSubtitle),
            value: controller.enabled ?? false,
            onChanged: controller.setEnabled,
          ),
          ListTile(
            title: Text(t.checkNow),
            subtitle: status == null ? null : Text(status),
            trailing: controller.state is UpdateChecking
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.refresh),
            onTap: controller.state is UpdateChecking
                ? null
                : () => controller.check(),
          ),
        ],
      );
    },
  );
}
