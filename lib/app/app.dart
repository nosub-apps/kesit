import 'package:material_ui/material_ui.dart';

import '../editor/data/file_gateway.dart';
import '../editor/data/pdfrx_engine.dart';
import '../editor/ui/editor_screen.dart';
import '../l10n/gen/app_localizations.dart';
import '../settings/domain/app_settings.dart';
import '../settings/domain/settings_controller.dart';
import '../theme/app_theme.dart';
import '../update/domain/update_controller.dart';

class App extends StatelessWidget {
  const App({
    super.key,
    required this.settings,
    required this.updates,
    required this.engine,
    required this.files,
  });

  final SettingsController settings;
  final UpdateController updates;
  final PdfrxEngine engine;
  final FileGateway files;

  static const _themeModes = {
    ThemeChoice.light: ThemeMode.light,
    ThemeChoice.dark: ThemeMode.dark,
    ThemeChoice.system: ThemeMode.system,
  };

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: settings,
    builder: (context, _) => MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      locale: Locale(settings.settings.language.code),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeModes[settings.settings.theme],
      home: EditorScreen(
        settings: settings,
        updates: updates,
        engine: engine,
        files: files,
      ),
    ),
  );
}
