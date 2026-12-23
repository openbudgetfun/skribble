import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';

import '../helpers/pixels.dart';
import '../helpers/pump_app.dart';

Finder get _glass => find.byType(WiredGlass);

Finder get _backdrop =>
    find.descendant(of: _glass, matching: find.byType(BackdropFilter));

WiredGlassInkBase _ink(WidgetTester tester, [int index = 0]) =>
    tester
            .widgetList<WiredCanvas>(
              find.descendant(of: _glass, matching: find.byType(WiredCanvas)),
            )
            .elementAt(index)
            .painter
        as WiredGlassInkBase;

void main() {
  group('WiredGlass', () {
    testWidgets('renders its child over a blurred backdrop with rough ink', (
      tester,
    ) async {
      await pumpWired(tester, const WiredGlass(child: Text('Board')));
      await tester.pump();

      expect(find.text('Board'), findsOneWidget);
      expect(_backdrop, findsOneWidget);
      final ink = _ink(tester);
      expect(ink.glint, isTrue);
      expect(ink.washColor, isNull);
      expect(ink.borderRadius, isNull, reason: 'a capsule by default');
      expect(tester.takeException(), isNull);
    });

    testWidgets('wraps its child with the ink padding, and grows with it', (
      tester,
    ) async {
      await pumpWired(
        tester,
        const WiredGlass(child: SizedBox(width: 50, height: 20)),
      );
      expect(tester.getSize(_glass), const Size(74, 36));

      await pumpWired(
        tester,
        const WiredGlass(
          padding: kWiredButtonPadding,
          child: SizedBox(width: 50, height: 20),
        ),
      );
      final size = tester.getSize(_glass);
      expect(size.width, 50 + kWiredButtonPadding.horizontal);
      expect(size.height, greaterThan(0));

      await pumpWired(
        tester,
        const SizedBox(
          width: 240,
          height: 400,
          child: WiredGlass(
            borderRadius: BorderRadius.all(Radius.circular(24)),
            child: SizedBox.expand(),
          ),
        ),
      );
      expect(tester.getSize(_glass), const Size(240, 400));
      expect(
        _ink(tester).borderRadius,
        const BorderRadius.all(Radius.circular(24)),
      );
    });

    testWidgets('lets taps through to its content, never to its ink', (
      tester,
    ) async {
      var taps = 0;
      await pumpWired(
        tester,
        WiredGlass(
          child: GestureDetector(
            onTap: () => taps++,
            child: const Text('New plan'),
          ),
        ),
      );

      await tester.tap(find.text('New plan'));
      await tester.tap(find.text('New plan'));
      expect(taps, 2);
      expect(
        find.descendant(of: _glass, matching: find.byType(IgnorePointer)),
        findsWidgets,
      );
    });

    testWidgets('redraws when its variant, tint, or style changes', (
      tester,
    ) async {
      final theme = WiredThemeData();
      await pumpWired(
        tester,
        WiredGlass(
          variant: WiredGlassVariant.tinted,
          tint: theme.accentAt(1),
          child: const Text('Tinted'),
        ),
        theme: theme,
      );
      // The tint is an even wash in the glass itself: no hachure strokes
      // cross the label.
      expect(_ink(tester).washColor, isNull);
      final skyGlass = _surface(tester);

      await pumpWired(
        tester,
        const WiredGlass(
          variant: WiredGlassVariant.tinted,
          child: Text('Tinted'),
        ),
        theme: theme,
      );
      // Without a tint the glass takes the marker wash instead.
      expect(_surface(tester), isNot(skyGlass));

      await pumpWired(
        tester,
        const WiredGlass(
          variant: WiredGlassVariant.prominent,
          child: Text('New plan'),
        ),
        theme: theme,
      );
      expect(_ink(tester).washColor, isNull);
      // The prominent label is inked for the accent it sits on.
      final label = tester.widget<RichText>(
        find.descendant(
          of: find.text('New plan'),
          matching: find.byType(RichText),
        ),
      );
      expect(label.text.style?.color, theme.onAccentColor);

      await pumpWired(
        tester,
        const WiredGlassTheme(
          data: WiredGlassStyle(reduceTransparency: true),
          child: WiredGlass(child: Text('Frosted')),
        ),
        theme: theme,
      );
      expect(_backdrop, findsNothing);
      expect(_ink(tester).glint, isFalse);
      expect(tester.takeException(), isNull);
    });

    testWidgets('handles no child, tiny panes, and shared backdrops', (
      tester,
    ) async {
      await pumpWired(tester, const WiredGlass());
      expect(tester.getSize(_glass), const Size(24, 16));
      expect(tester.takeException(), isNull);

      await pumpWired(
        tester,
        const SizedBox(width: 2, height: 2, child: WiredGlass()),
      );
      expect(tester.takeException(), isNull);

      await pumpWired(
        tester,
        const WiredGlassGroup(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              WiredGlass(child: Text('Back')),
              WiredGlass(child: Text('Forward')),
            ],
          ),
        ),
      );
      final filters = tester.widgetList<BackdropFilter>(_backdrop).toList();
      expect(filters, hasLength(2));
      expect(filters.first.backdropGroupKey, isNotNull);
      expect(
        filters.first.backdropGroupKey,
        same(filters.last.backdropGroupKey),
      );

      // Rapid rebuilds keep the same group key.
      final key = filters.first.backdropGroupKey;
      await tester.pump();
      await tester.pump();
      expect(
        tester.widgetList<BackdropFilter>(_backdrop).first.backdropGroupKey,
        same(key),
      );
    });

    testWidgets('keeps its label in semantics, in RTL, and at large text', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpWiredRtl(tester, const WiredGlass(child: Text('Weekend')));
      expect(find.bySemanticsLabel('Weekend'), findsOneWidget);
      expect(tester.takeException(), isNull);
      semantics.dispose();

      await pumpWired(tester, const WiredGlass(child: Text('Weekend')));
      final regular = tester.getSize(_glass).height;
      await pumpWired(
        tester,
        const WiredGlass(child: Text('Weekend')),
        textScaler: const TextScaler.linear(2),
      );
      expect(tester.getSize(_glass).height, greaterThan(regular));
    });

    testWidgets('draws a solid rim when the platform asks for contrast', (
      tester,
    ) async {
      await pumpWired(tester, const WiredGlass(child: Text('Board')));
      final soft = _ink(tester);
      expect(soft.rimColor.a, closeTo(0.62, 0.01));

      // A primary action is ruled in full ink anyway.
      await pumpWired(
        tester,
        const WiredGlass(
          variant: WiredGlassVariant.prominent,
          child: Text('Board'),
        ),
      );
      expect(_ink(tester).rimColor, WiredThemeData().borderColor);

      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(highContrast: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await pumpWired(tester, const WiredGlass(child: Text('Board')));
      await tester.pump();
      final solid = _ink(tester);
      expect(solid.rimColor.a, 1);
      expect(solid.strokeWidth, greaterThan(soft.strokeWidth));
    });
  });

  group('WiredGlassStyle', () {
    test('compares by value and copies with changes', () {
      const style = WiredGlassStyle();
      expect(style, const WiredGlassStyle());
      expect(style.hashCode, const WiredGlassStyle().hashCode);
      final frosted = style.copyWith(reduceTransparency: true, frost: 0.5);
      expect(frosted.reduceTransparency, isTrue);
      expect(frosted.frost, 0.5);
      expect(frosted.blurSigma, style.blurSigma);
      expect(frosted, isNot(style));
    });
  });

  group('WiredGlass frost', () {
    testWidgets(
      'frosts lighter than the paper at night, and clear stays clear',
      (
        tester,
      ) async {
        final night = WiredThemeData.colorway(
          WiredColorway.sunny,
          brightness: Brightness.dark,
        );
        Future<Color> surface(
          WiredGlassVariant variant,
          WiredThemeData theme,
        ) async {
          await pumpWired(
            tester,
            WiredGlass(
              key: ValueKey((variant, theme)),
              variant: variant,
              child: const Text('Board'),
            ),
            theme: theme,
          );
          return _surface(tester);
        }

        final day = WiredThemeData();
        final frosted = await surface(WiredGlassVariant.regular, night);
        expect(
          frosted.withValues(alpha: 1).computeLuminance(),
          greaterThan(night.fillColor.computeLuminance()),
        );
        final daylight = await surface(WiredGlassVariant.regular, day);
        expect(daylight.withValues(alpha: 1), isSameColorAs(day.fillColor));
        for (final theme in [day, night]) {
          final clear = await surface(WiredGlassVariant.clear, theme);
          final regular = await surface(WiredGlassVariant.regular, theme);
          expect(clear.a, lessThan(regular.a));
          expect(clear.a, lessThanOrEqualTo(.2));
        }
      },
    );

    testWidgets('tinted glass is mostly its own colour, day and night', (
      tester,
    ) async {
      for (final theme in [
        WiredThemeData(),
        WiredThemeData.colorway(
          WiredColorway.sunny,
          brightness: Brightness.dark,
        ),
      ]) {
        final pixels = await paintWired(
          tester,
          const WiredGlass(
            variant: WiredGlassVariant.tinted,
            tint: WiredPalette.sky,
            child: SizedBox(width: 100, height: 40),
          ),
          theme: theme,
        );
        final colour = pixels.at(tester.getCenter(_glass));
        final hue = HSVColor.fromColor(colour).hue;
        expect(
          hue,
          closeTo(HSVColor.fromColor(WiredPalette.sky).hue, 15),
        );
        expect(colour.computeLuminance(), greaterThan(.4));
      }
    });
  });
}

/// The glass surface colour of the only pane.
Color _surface(WidgetTester tester) => tester
    .widget<ColoredBox>(
      find.descendant(of: _glass, matching: find.byType(ColoredBox)).first,
    )
    .color;
