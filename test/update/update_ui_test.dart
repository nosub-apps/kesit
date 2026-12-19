import 'package:flutter_test/flutter_test.dart';
import 'package:kesit/app/app.dart';
import 'package:kesit/editor/data/file_gateway.dart';
import 'package:kesit/editor/data/pdfrx_engine.dart';
import 'package:kesit/settings/domain/settings_controller.dart';
import 'package:kesit/update/domain/update_controller.dart';
import 'package:kesit/update/domain/version.dart';

import '../settings/fake_settings_store.dart';
import 'fake_update_ports.dart';

void main() {
  late FakeSource source;
  late FakePlatform platform;
  late FakePreferences prefs;

  setUp(() {
    source = FakeSource()..next = release();
    platform = FakePlatform();
    prefs = FakePreferences();
  });

  Future<UpdateController> pumpApp(
    WidgetTester tester, {
    String lang = 'en',
  }) async {
    final settings = await SettingsController.load(FakeSettingsStore(), lang);
    final updates = UpdateController(
      currentVersion: const Version(1, 0, 0),
      source: source,
      downloader: FakeDownloader(),
      platform: platform,
      preferences: prefs,
    );
    await updates.load();
    await tester.pumpWidget(
      App(
        settings: settings,
        updates: updates,
        engine: PdfrxEngine(),
        files: FileGateway(),
      ),
    );
    await tester.pumpAndSettle();
    return updates;
  }

  testWidgets('ilk acilista sorar; Denetle secilince bant cikar', (
    tester,
  ) async {
    await pumpApp(tester, lang: 'tr');
    expect(find.text('Yeni sürümler denetlensin mi?'), findsOneWidget);
    await tester.tap(find.text('Denetle'));
    await tester.pumpAndSettle();
    expect(prefs.value, isTrue);
    expect(find.text('Kesit 1.1.0 çıktı.'), findsOneWidget);
  });

  testWidgets('Denetleme secilince ag kullanilmaz', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    expect(prefs.value, isFalse);
    expect(source.calls, 0);
  });

  testWidgets('secim yapilmissa yeniden sormaz', (tester) async {
    prefs.value = false;
    await pumpApp(tester);
    expect(find.text('Check for new versions?'), findsNothing);
  });

  testWidgets('Guncelle indirip kurar, Sonra bandi kapatir', (tester) async {
    prefs.value = true;
    final updates = await pumpApp(tester);
    await updates.checkOnStartup();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Later'));
    await tester.pumpAndSettle();
    expect(find.text('Kesit 1.1.0 is out.'), findsNothing);

    await updates.check(silent: true);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Update'));
    await tester.pumpAndSettle();
    expect(platform.installed, hasLength(1));
    expect(
      find.text('The installer is open. Tap Install to finish.'),
      findsOneWidget,
    );
  });

  testWidgets('kurulamayan platformda Indir dugmesi sayfayi acar', (
    tester,
  ) async {
    prefs.value = true;
    platform = FakePlatform(packageSuffixes: const []);
    final updates = await pumpApp(tester, lang: 'tr');
    await updates.checkOnStartup();
    await tester.pumpAndSettle();
    await tester.tap(find.text('İndir'));
    await tester.pumpAndSettle();
    expect(platform.opened, hasLength(1));
  });

  testWidgets('Ayarlar: anahtar ve Simdi denetle', (tester) async {
    prefs.value = false;
    source.next = release(version: '1.0.0');
    await pumpApp(tester);
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Check now'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Check now'));
    await tester.pumpAndSettle();
    expect(find.text("You're on the latest version (1.0.0)."), findsOneWidget);

    await tester.tap(find.text('Check for new versions'));
    await tester.pumpAndSettle();
    expect(prefs.value, isTrue);
  });
}
