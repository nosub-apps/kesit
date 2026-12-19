import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';
import '../domain/app_settings.dart';
import '../../update/domain/update_controller.dart';
import '../../update/ui/update_settings_section.dart';
import '../domain/settings_controller.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.controller,
    required this.updates,
  });

  final SettingsController controller;
  final UpdateController updates;

  static const _languageNames = {
    // Dil adları her zaman kendi dilinde yazılır ki kullanıcı kendi dilini bulabilsin.
    LanguageChoice.turkish: 'Türkçe',
    LanguageChoice.english: 'English',
  };

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final themeNames = {
      ThemeChoice.light: t.themeLight,
      ThemeChoice.dark: t.themeDark,
      ThemeChoice.system: t.themeSystem,
    };
    return Scaffold(
      appBar: AppBar(title: Text(t.settingsTitle)),
      body: ListenableBuilder(
        listenable: controller,
        builder: (context, _) => ListView(
          children: [
            if (controller.lastSaveFailed)
              MaterialBanner(
                content: Text(t.settingsSaveError),
                actions: const [SizedBox.shrink()],
              ),
            _SectionTitle(t.languageSection),
            RadioGroup<LanguageChoice>(
              groupValue: controller.settings.language,
              onChanged: (v) => controller.setLanguage(v!),
              child: Column(
                children: [
                  for (final l in LanguageChoice.values)
                    RadioListTile(value: l, title: Text(_languageNames[l]!)),
                ],
              ),
            ),
            _SectionTitle(t.themeSection),
            RadioGroup<ThemeChoice>(
              groupValue: controller.settings.theme,
              onChanged: (v) => controller.setTheme(v!),
              child: Column(
                children: [
                  for (final c in ThemeChoice.values)
                    RadioListTile(value: c, title: Text(themeNames[c]!)),
                ],
              ),
            ),
            _SectionTitle(t.updatesSection),
            UpdateSettingsSection(controller: updates),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
    child: Text(text, style: Theme.of(context).textTheme.titleMedium),
  );
}
