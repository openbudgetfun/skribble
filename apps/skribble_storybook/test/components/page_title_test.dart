import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_storybook/components/page_title.dart';

import '../support/skribble_fonts.dart';

void main() {
  setUpAll(loadSkribbleFonts);

  group('PageTitle', () {
    Future<double> heightAt(
      WidgetTester tester,
      double width, {
      double scale = 1,
      TextDirection direction = TextDirection.ltr,
    }) async {
      tester.view
        ..physicalSize = Size(width, 400)
        ..devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(
        WiredMaterialApp(
          wiredTheme: WiredThemeData(),
          home: Directionality(
            textDirection: direction,
            child: WiredScaffold(
              appBar: WiredAppBar(title: const PageTitle('Buttons')),
              body: const SizedBox(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      return tester.getSize(find.text('Buttons')).height;
    }

    testWidgets('shows the page’s name', (tester) async {
      await heightAt(tester, 360);
      expect(find.text('Buttons'), findsOneWidget);
    });

    testWidgets('steps up from 768 pixels wide', (tester) async {
      final phone = await heightAt(tester, 360);
      final nearly = await heightAt(tester, 767);
      final tablet = await heightAt(tester, 768);
      final desktop = await heightAt(tester, 1280);

      expect(nearly, phone);
      expect(tablet, greaterThan(phone));
      expect(desktop, tablet);
    });

    testWidgets('follows the window as it is resized', (tester) async {
      final before = await heightAt(tester, 1280);
      tester.view.physicalSize = const Size(360, 400);
      await tester.pumpAndSettle();
      expect(
        tester.getSize(find.text('Buttons')).height,
        lessThan(before),
      );
    });

    testWidgets('grows with the reader’s text size', (tester) async {
      final usual = await heightAt(tester, 1280);
      expect(await heightAt(tester, 1280, scale: 1.3), greaterThan(usual));
    });

    testWidgets('reads right to left', (tester) async {
      await heightAt(tester, 1280, direction: TextDirection.rtl);
      expect(tester.getCenter(find.text('Buttons')).dx, greaterThan(640));
    });

    testWidgets('an empty name takes no width', (tester) async {
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: Center(child: PageTitle('')),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(PageTitle)).width, 0);
    });
  });
}
