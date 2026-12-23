import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';

Widget _host(Widget child) =>
    Directionality(textDirection: TextDirection.ltr, child: child);

void main() {
  testWidgets('of falls back to the default theme without a scope', (
    tester,
  ) async {
    late WiredThemeData? maybe;
    late WiredThemeData resolved;
    await tester.pumpWidget(
      _host(
        Builder(
          builder: (context) {
            maybe = WiredThemeScope.maybeOf(context);
            resolved = WiredThemeScope.of(context);
            return const SizedBox();
          },
        ),
      ),
    );

    expect(maybe, isNull);
    expect(resolved, WiredThemeData.defaultTheme);
  });

  testWidgets('renders its child and exposes the installed theme', (
    tester,
  ) async {
    final data = WiredThemeData(textColor: const Color(0xFF123456));
    late WiredThemeData found;
    await tester.pumpWidget(
      _host(
        WiredThemeScope(
          data: data,
          child: Builder(
            builder: (context) {
              found = WiredTheme.of(context);
              return const Text('ink');
            },
          ),
        ),
      ),
    );

    expect(find.text('ink'), findsOneWidget);
    expect(found, data);
  });

  testWidgets('text inherits the qualified family, fallbacks, and color', (
    tester,
  ) async {
    final data = WiredThemeData(
      font: WiredFont.notoSketch,
      fontFamilyFallback: const ['SkribbleNotoSketchJP'],
      textColor: const Color(0xFF123456),
    );
    late TextStyle style;
    await tester.pumpWidget(
      _host(
        WiredThemeScope(
          data: data,
          child: Builder(
            builder: (context) {
              style = DefaultTextStyle.of(context).style;
              return const SizedBox();
            },
          ),
        ),
      ),
    );

    expect(
      style.fontFamily,
      'packages/skribble_font_noto_sketch/SkribbleNotoSketch',
    );
    expect(style.fontFamilyFallback, ['SkribbleNotoSketchJP']);
    expect(style.color, const Color(0xFF123456));
  });

  testWidgets('custom app fonts stay unqualified', (tester) async {
    late TextStyle style;
    await tester.pumpWidget(
      _host(
        WiredThemeScope(
          data: WiredThemeData(fontFamily: 'MyInk'),
          child: Builder(
            builder: (context) {
              style = DefaultTextStyle.of(context).style;
              return const SizedBox();
            },
          ),
        ),
      ),
    );

    expect(style.fontFamily, 'MyInk');
    expect(style.fontFamilyFallback, isNull);
  });

  testWidgets('a nested scope overrides the outer theme for its subtree', (
    tester,
  ) async {
    final outer = WiredThemeData(font: WiredFont.noto);
    final inner = WiredThemeData(font: WiredFont.notoLively);
    late WiredThemeData outerFound;
    late WiredThemeData innerFound;
    await tester.pumpWidget(
      _host(
        WiredThemeScope(
          data: outer,
          child: Column(
            children: [
              Builder(
                builder: (context) {
                  outerFound = WiredThemeScope.of(context);
                  return const SizedBox();
                },
              ),
              WiredThemeScope(
                data: inner,
                child: Builder(
                  builder: (context) {
                    innerFound = WiredThemeScope.of(context);
                    return const SizedBox();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );

    expect(outerFound, outer);
    expect(innerFound, inner);
  });

  testWidgets('rebuilds dependents when the theme changes', (tester) async {
    var builds = 0;
    late WiredThemeData found;
    final child = Builder(
      builder: (context) {
        builds++;
        found = WiredThemeScope.of(context);
        return const SizedBox();
      },
    );

    await tester.pumpWidget(
      _host(WiredThemeScope(data: WiredThemeData(), child: child)),
    );
    await tester.pumpWidget(
      _host(WiredThemeScope(data: WiredThemeData(), child: child)),
    );
    expect(builds, 1, reason: 'an equal theme does not notify');

    final changed = WiredThemeData(font: WiredFont.notoSketch);
    await tester.pumpWidget(
      _host(WiredThemeScope(data: changed, child: child)),
    );
    expect(builds, 2);
    expect(found, changed);
  });

  testWidgets('washes selected words with the ink around them', (tester) async {
    final theme = WiredThemeData.cuddly(brightness: Brightness.dark);
    final onYellow = theme.inkOn(theme.markerColor);
    final styles = <DefaultSelectionStyle>[];
    Widget read(Widget child) => Builder(
      builder: (context) {
        styles.add(DefaultSelectionStyle.of(context));
        return child;
      },
    );
    await tester.pumpWidget(
      _host(
        WiredThemeScope(
          data: theme,
          child: read(
            WiredThemeScope(data: onYellow, child: read(const SizedBox())),
          ),
        ),
      ),
    );

    for (final (index, ink) in [theme, onYellow].indexed) {
      expect(styles[index].cursorColor, ink.borderColor);
      expect(styles[index].selectionColor?.withValues(alpha: 1), ink.textColor);
      expect(styles[index].selectionColor?.a, closeTo(.2, .01));
    }
  });

  testWidgets('passes the motion policy to its subtree', (tester) async {
    late bool enabled;
    await tester.pumpWidget(
      _host(
        WiredThemeScope(
          data: WiredThemeData(motionEnabled: false),
          child: Builder(
            builder: (context) {
              enabled = WiredMotion.enabledOf(context);
              return const SizedBox();
            },
          ),
        ),
      ),
    );

    expect(enabled, isFalse);
  });

  group('paperOf', () {
    final night = WiredThemeData.cuddly(brightness: Brightness.dark);

    Future<(WiredThemeData, WiredThemeData)> read(
      WidgetTester tester,
      Widget Function(Widget probe) wrap,
    ) async {
      late WiredThemeData nearest;
      late WiredThemeData paper;
      await tester.pumpWidget(
        _host(
          wrap(
            Builder(
              builder: (context) {
                nearest = WiredThemeScope.of(context);
                paper = WiredThemeScope.paperOf(context);
                return const SizedBox();
              },
            ),
          ),
        ),
      );
      return (nearest, paper);
    }

    testWidgets('is the nearest theme on plain paper', (tester) async {
      final (nearest, paper) = await read(
        tester,
        (probe) => WiredThemeScope(data: night, child: probe),
      );
      expect(paper, same(nearest));
    });

    testWidgets('skips the ink of a card, and of a card in a card', (
      tester,
    ) async {
      final (nearest, paper) = await read(
        tester,
        (probe) => WiredThemeScope(
          data: night,
          child: WiredCard(
            color: night.accentAt(0),
            child: WiredCard(color: night.accentAt(3), child: probe),
          ),
        ),
      );
      expect(nearest.fillColor, isNot(night.fillColor));
      expect(paper, night);
    });

    testWidgets('follows another colourway round the same card', (
      tester,
    ) async {
      final berry = WiredThemeData.colorway(
        WiredColorway.berry,
        brightness: Brightness.dark,
      );
      final (_, paper) = await read(
        tester,
        (probe) => WiredThemeScope(
          data: night,
          child: WiredThemeScope(
            data: berry,
            child: WiredCard(color: berry.accentAt(0), child: probe),
          ),
        ),
      );
      expect(paper, berry);
    });

    testWidgets('keeps the nearest theme when there is no paper below', (
      tester,
    ) async {
      final inked = night.inkOn(night.accentAt(0));
      final (_, paper) = await read(
        tester,
        (probe) => WiredThemeScope(data: inked, child: probe),
      );
      expect(paper, inked);
    });

    testWidgets('hears when the paper underneath changes', (tester) async {
      final day = WiredThemeData();
      late WiredThemeData paper;
      final probe = Builder(
        builder: (context) {
          paper = WiredThemeScope.paperOf(context);
          return const SizedBox();
        },
      );
      final inked = night.inkOn(night.accentAt(0));
      Widget page(WiredThemeData data) => _host(
        WiredThemeScope(
          data: data,
          child: WiredThemeScope(data: inked, child: probe),
        ),
      );
      await tester.pumpWidget(page(night));
      expect(paper, night);
      await tester.pumpWidget(page(day));
      expect(paper, day);
    });
  });
}
