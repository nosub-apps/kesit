import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kesit/editor/data/pdfrx_engine.dart';
import 'package:kesit/editor/domain/page_ref.dart';
import 'package:kesit/editor/ui/preview_screen.dart';
import 'package:kesit/l10n/gen/app_localizations.dart';
import 'package:kesit/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

Widget app() => MaterialApp(
  theme: AppTheme.light,
  locale: const Locale('en'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: PreviewScreen(
    pages: const [
      PageRef(sourceId: 0, pageIndex: 0),
      PageRef(sourceId: 0, pageIndex: 1),
      PageRef(sourceId: 0, pageIndex: 2),
    ],
    initialIndex: 0,
    engine: PdfrxEngine(),
  ),
);

void main() {
  testWidgets('kaydirma ve dugmelerle sayfa degisir', (tester) async {
    await tester.pumpWidget(app());
    expect(find.text('Page 1 of 3'), findsOneWidget);

    await tester.fling(find.byType(PageView), const Offset(-600, 0), 1500);
    await tester.pumpAndSettle();
    expect(find.text('Page 2 of 3'), findsOneWidget);

    await tester.tap(find.byTooltip('Next page'));
    await tester.pumpAndSettle();
    expect(find.text('Page 3 of 3'), findsOneWidget);
  });

  testWidgets('yakinlastirma yuzdeyi degistirir ve sigdir sifirlar', (
    tester,
  ) async {
    await tester.pumpWidget(app());
    await tester.tap(find.byTooltip('Zoom in'));
    await tester.pump();
    expect(find.text('125%'), findsOneWidget);
    await tester.tap(find.byTooltip('Fit to window'));
    await tester.pump();
    expect(find.text('100%'), findsOneWidget);
  });

  Future<void> wheel(WidgetTester tester, Offset at, double dy) async {
    final pointer = TestPointer(1, PointerDeviceKind.mouse);
    await tester.sendEventToBinding(pointer.hover(at));
    await tester.sendEventToBinding(pointer.scroll(Offset(0, dy)));
    await tester.pumpAndSettle();
  }

  ScrollPosition scroll(WidgetTester tester, Axis axis) => tester
      .widgetList<SingleChildScrollView>(find.byType(SingleChildScrollView))
      .firstWhere((v) => v.scrollDirection == axis)
      .controller!
      .position;

  testWidgets('tekerlek yakinlastirir ve imlecin altindaki yeri korur', (
    tester,
  ) async {
    await tester.pumpWidget(app());
    final center = tester.getCenter(find.byType(PageView));
    final corner = center + const Offset(150, 150);
    await wheel(tester, corner, -40);
    expect(find.text('115%'), findsOneWidget);
    await wheel(tester, corner, -40);
    await wheel(tester, corner, -40);
    // Imlec ortanin altinda oldugu icin icerik asagi dogru kaydirilmis olmali; sayfa genislige
    // hala sigdigi icin yatay kaydirma yok.
    expect(scroll(tester, Axis.vertical).pixels, greaterThan(0));
    expect(scroll(tester, Axis.horizontal).pixels, 0);
    await wheel(tester, corner, 40);
    expect(find.text('132%'), findsOneWidget);
  });

  testWidgets('yakinken ok tuslari kaydirir, Page Down sayfa degistirir', (
    tester,
  ) async {
    await tester.pumpWidget(app());
    await tester.tap(find.byTooltip('Zoom in'));
    await tester.tap(find.byTooltip('Zoom in'));
    await tester.pumpAndSettle();
    final before = scroll(tester, Axis.vertical).pixels;
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(scroll(tester, Axis.vertical).pixels, greaterThan(before));
    expect(find.text('Page 1 of 3'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
    await tester.pumpAndSettle();
    expect(find.text('Page 2 of 3'), findsOneWidget);
    expect(find.text('100%'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(find.text('Page 3 of 3'), findsOneWidget);
  });

  testWidgets('fareyle surukleyince yakin sayfa kayar', (tester) async {
    await tester.pumpWidget(app());
    for (var i = 0; i < 4; i++) {
      await tester.tap(find.byTooltip('Zoom in'));
    }
    await tester.pumpAndSettle();
    final v = scroll(tester, Axis.vertical);
    final before = v.pixels;
    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(PageView)),
      kind: PointerDeviceKind.mouse,
    );
    await gesture.moveBy(const Offset(0, -60));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(v.pixels, closeTo(before + 60, 1));
  });
}
