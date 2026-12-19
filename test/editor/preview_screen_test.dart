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
}
