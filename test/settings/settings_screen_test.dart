import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:kesit/app/app.dart';
import 'package:kesit/editor/data/file_gateway.dart';
import 'package:kesit/editor/data/pdfrx_engine.dart';
import 'package:kesit/settings/domain/settings_controller.dart';

import '../update/fake_update_ports.dart';
import 'fake_settings_store.dart';

void main() {
  testWidgets('dil ve tema yeniden baslatmadan degisir', (tester) async {
    final c = await SettingsController.load(FakeSettingsStore(), 'en');
    await tester.pumpWidget(
      App(
        settings: c,
        updates: devBuildUpdates(),
        engine: PdfrxEngine(),
        files: FileGateway(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Türkçe'));
    await tester.pumpAndSettle();
    expect(find.text('Ayarlar'), findsOneWidget);

    await tester.tap(find.text('Koyu'));
    await tester.pumpAndSettle();
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
  });

  testWidgets('kayit hatasi kullaniciya gosterilir', (tester) async {
    final c = await SettingsController.load(
      FakeSettingsStore(failSave: true),
      'en',
    );
    await tester.pumpWidget(
      App(
        settings: c,
        updates: devBuildUpdates(),
        engine: PdfrxEngine(),
        files: FileGateway(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(find.textContaining("Couldn't save"), findsOneWidget);
  });
}
