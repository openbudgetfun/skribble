import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';

void main() {
  Future<void> pumpWiredScaffold(
    WidgetTester tester,
    Widget widget, {
    WiredThemeData? wiredTheme,
  }) {
    return tester.pumpWidget(
      MaterialApp(
        home: WiredTheme(data: wiredTheme ?? WiredThemeData(), child: widget),
      ),
    );
  }

  group('WiredScaffold', () {
    testWidgets('renders app bar and body content', (tester) async {
      await pumpWiredScaffold(
        tester,
        const WiredScaffold(
          appBar: WiredAppBar(title: Text('Sketch Shell')),
          body: Text('Hello Skribble'),
        ),
      );

      expect(find.text('Sketch Shell'), findsOneWidget);
      expect(find.text('Hello Skribble'), findsOneWidget);
      expect(find.byType(WiredScaffold), findsOneWidget);
    });

    testWidgets('uses theme paper background by default', (tester) async {
      final theme = WiredThemeData(fillColor: const Color(0xFFFFF4D6));

      await pumpWiredScaffold(
        tester,
        const WiredScaffold(body: SizedBox.shrink()),
        wiredTheme: theme,
      );

      final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
      expect(scaffold.backgroundColor, theme.paperBackgroundColor);
    });

    testWidgets('respects custom background color override', (tester) async {
      await pumpWiredScaffold(
        tester,
        const WiredScaffold(
          backgroundColor: Colors.pink,
          body: SizedBox.shrink(),
        ),
      );

      final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
      expect(scaffold.backgroundColor, Colors.pink);
    });

    testWidgets('applies body padding and safe area when requested', (
      tester,
    ) async {
      await pumpWiredScaffold(
        tester,
        const WiredScaffold(
          applySafeArea: true,
          bodyPadding: EdgeInsets.all(24),
          body: Text('Padded body'),
        ),
      );

      expect(find.byType(SafeArea), findsOneWidget);
      expect(find.byType(Padding), findsWidgets);
      expect(find.text('Padded body'), findsOneWidget);
    });

    testWidgets('renders common scaffold slots', (tester) async {
      await pumpWiredScaffold(
        tester,
        WiredScaffold(
          body: const Text('Body'),
          floatingActionButton: WiredIconButton(
            icon: Icons.edit,
            onPressed: () {},
          ),
          bottomNavigationBar: const SizedBox(
            height: 40,
            child: Center(child: Text('Bottom nav')),
          ),
          persistentFooterButtons: const [Text('Footer action')],
          bottomSheet: const SizedBox(
            height: 32,
            child: Center(child: Text('Bottom sheet')),
          ),
        ),
      );

      expect(find.text('Body'), findsOneWidget);
      expect(find.text('Bottom nav'), findsOneWidget);
      expect(find.text('Footer action'), findsOneWidget);
      expect(find.text('Bottom sheet'), findsOneWidget);
      expect(find.byType(WiredIconButton), findsOneWidget);
    });

    testWidgets('renders drawer content', (tester) async {
      await pumpWiredScaffold(
        tester,
        const WiredScaffold(
          appBar: WiredAppBar(title: Text('Drawer host')),
          drawer: Drawer(child: Center(child: Text('Sketch drawer'))),
          body: SizedBox.shrink(),
        ),
      );

      final scaffoldState = tester.state<ScaffoldState>(find.byType(Scaffold));
      scaffoldState.openDrawer();
      await tester.pumpAndSettle();

      expect(find.text('Sketch drawer'), findsOneWidget);
    });

    TextStyle styleOf(WidgetTester tester, String text) =>
        tester.renderObject<RenderParagraph>(find.text(text)).text.style!;

    const page = WiredScaffold(
      appBar: WiredAppBar(title: Text('Title')),
      body: Text('Body'),
    );

    for (final brightness in Brightness.values) {
      testWidgets('letters a bare SkribbleApp in its own theme, by '
          '${brightness.name}', (tester) async {
        final theme = WiredThemeData.cuddly(brightness: brightness);
        await tester.pumpWidget(SkribbleApp(wiredTheme: theme, home: page));

        for (final text in ['Title', 'Body']) {
          final style = styleOf(tester, text);
          expect(style.fontFamily, theme.qualifiedFontFamily, reason: text);
          expect(style.color, theme.textColor, reason: text);
        }
      });
    }

    testWidgets('looks the same with and without WiredMaterialTheme', (
      tester,
    ) async {
      await tester.pumpWidget(const SkribbleApp(home: page));
      final bare = styleOf(tester, 'Body');
      await tester.pumpWidget(
        SkribbleApp(
          builder: (context, child) => WiredMaterialTheme(child: child!),
          home: page,
        ),
      );

      final hosted = styleOf(tester, 'Body');
      expect(hosted.fontFamily, bare.fontFamily);
      expect(hosted.fontSize, bare.fontSize);
      expect(hosted.height, bare.height);
      expect(hosted.letterSpacing, bare.letterSpacing);
      expect(hosted.color, bare.color);
    });

    testWidgets("keeps the lettering of a page's own Material theme", (
      tester,
    ) async {
      await tester.pumpWidget(
        SkribbleApp(
          home: Theme(
            data: ThemeData(fontFamily: 'Georgia'),
            child: page,
          ),
        ),
      );

      expect(styleOf(tester, 'Body').fontFamily, 'Georgia');
    });
  });
}
