import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble/src/wired_segment_wash.dart';

import '../helpers/pump_app.dart';

/// The contrast ratio of two colours, from 1 to 21.
double _contrast(Color a, Color b) {
  final (x, y) = (a.computeLuminance() + .05, b.computeLuminance() + .05);
  return x > y ? x / y : y / x;
}

void main() {
  group('WiredThemeData', () {
    test('Notebook has white paper and three proportional line weights', () {
      final theme = WiredThemeData();
      expect(theme.paperBackgroundColor, const Color(0xffffffff));
      expect(theme.surfaceStrokeWidth, 1);
      expect(theme.controlStrokeWidth, 1.5);
      expect(theme.strokeWidth, 2);
      final heavy = theme.copyWith(strokeWidth: 4);
      expect(heavy.surfaceStrokeWidth, 2);
      expect(heavy.controlStrokeWidth, 3);
      final uniform = heavy.copyWith(softenBorders: false);
      expect(uniform.controlStrokeWidth, 4);
      expect(uniform.surfaceStrokeWidth, 4);
    });

    test('has correct default values', () {
      final theme = WiredThemeData();

      expect(theme.borderColor, WiredPalette.ink);
      expect(theme.textColor, WiredPalette.ink);
      expect(theme.disabledTextColor, WiredPalette.mutedInk);
      expect(theme.fillColor, WiredPalette.paper);
      expect(theme.markerColor, WiredPalette.sunshine);
      expect(theme.accentColor, WiredPalette.tomato);
      expect(theme.accents, WiredColorway.sunny.accents);
      expect(theme.errorColor, WiredPalette.cherry);
      expect(theme.strokeWidth, kWiredStrokeWidth);
      expect(theme.strokeWidth, 2);
      expect(theme.roughness, 1.1);
      expect(theme.fontFamily, skribbleFontFamily);
    });

    test('skribbleFontFamily constant is SkribbleNoto', () {
      expect(skribbleFontFamily, 'SkribbleNoto');
    });

    test('drawConfig uses the playful geometry when not provided', () {
      final theme = WiredThemeData();

      expect(theme.roughnessLevel, WiredRoughness.playful);
      expect(theme.drawConfig.roughness, 1.1);
      expect(
        theme.drawConfig.maxRandomnessOffset,
        WiredRoughness.playful.maxRandomnessOffset,
      );
      expect(theme.drawConfig.lineWobble, WiredRoughness.playful.lineWobble);
    });

    test('drawConfig returns custom value when provided', () {
      final customConfig = DrawConfig.build(roughness: 3);
      final theme = WiredThemeData(drawConfig: customConfig);

      expect(theme.drawConfig, customConfig);
    });

    test('defaultTheme is a valid WiredThemeData instance', () {
      final defaultTheme = WiredThemeData.defaultTheme;

      expect(defaultTheme, isA<WiredThemeData>());
      expect(defaultTheme.borderColor, WiredPalette.ink);
      expect(defaultTheme.strokeWidth, kWiredStrokeWidth);
    });

    test('accepts custom values', () {
      final theme = WiredThemeData(
        borderColor: Colors.red,
        textColor: Colors.blue,
        disabledTextColor: Colors.green,
        fillColor: Colors.yellow,
        strokeWidth: 4,
        roughness: 2.5,
        fontFamily: 'Comic Sans',
      );

      expect(theme.borderColor, Colors.red);
      expect(theme.textColor, Colors.blue);
      expect(theme.disabledTextColor, Colors.green);
      expect(theme.fillColor, Colors.yellow);
      expect(theme.strokeWidth, 4);
      expect(theme.roughness, 2.5);
      expect(theme.fontFamily, 'Comic Sans');
    });

    test('paperBackgroundColor softly lifts fillColor', () {
      final theme = WiredThemeData(fillColor: const Color(0xFFFFF8E1));

      expect(theme.paperBackgroundColor, isNot(theme.fillColor));
      expect(theme.paperBackgroundColor.alpha, 0xFF);
    });

    test('the quiet colourway marks in lilac by day and by night', () {
      for (final brightness in Brightness.values) {
        final theme = WiredThemeData.colorway(
          WiredColorway.quiet,
          brightness: brightness,
        );
        expect(theme.markerColor, WiredPalette.lilac);
        expect(theme.accentColor, WiredPalette.peach);
        expect(theme.activeColor, WiredPalette.sage);
      }
    });

    test('accentLike finds a yellow, a green, and a pink in a colourway', () {
      for (final way in WiredColorway.values) {
        if (way == WiredColorway.quiet) continue;
        final theme = WiredThemeData.colorway(way);
        expect(
          theme.accentLike(WiredPalette.sunshine),
          WiredPalette.sunshine,
          reason: way.name,
        );
        expect(
          theme.accentLike(WiredPalette.mint),
          WiredPalette.mint,
          reason: way.name,
        );
      }
      // Berry has two pinks. The marker is the nearer one.
      expect(
        WiredThemeData.colorway(
          WiredColorway.berry,
        ).accentLike(WiredPalette.bubblegum),
        WiredPalette.bubblegum,
      );
    });

    test('accentLike settles for the nearest hue a theme has', () {
      final theme = WiredThemeData(
        accents: const [WiredPalette.sky],
        markerColor: WiredPalette.tangerine,
        accentColor: WiredPalette.sky,
        activeColor: WiredPalette.sky,
      );
      expect(theme.accentLike(WiredPalette.sunshine), WiredPalette.tangerine);
      expect(theme.accentLike(WiredPalette.grape), WiredPalette.sky);
    });

    test('toColorScheme maps the marker to the container colours', () {
      final scheme = WiredThemeData(
        markerColor: WiredPalette.sage,
      ).toColorScheme();
      expect(scheme.primaryContainer, WiredPalette.sage);
      expect(scheme.secondaryContainer, WiredPalette.sage);
      expect(scheme.onPrimaryContainer, WiredPalette.ink);
    });

    test('toColorScheme maps Skribble palette to Material colors', () {
      final theme = WiredThemeData(
        borderColor: const Color(0xFF4A3470),
        textColor: const Color(0xFF2A2238),
        fillColor: const Color(0xFFFFFCF1),
      );

      final scheme = theme.toColorScheme();

      expect(scheme.primary, theme.borderColor);
      expect(scheme.secondary, theme.textColor);
      expect(scheme.surface, theme.fillColor);
      expect(scheme.onSurface, theme.textColor);
    });

    test(
      'toThemeData builds a Material theme aligned with Skribble colors',
      () {
        final theme = WiredThemeData(
          borderColor: const Color(0xFF4A3470),
          textColor: const Color(0xFF2A2238),
          fillColor: const Color(0xFFFFFCF1),
          strokeWidth: 3,
        );

        final materialTheme = theme.toThemeData();

        expect(materialTheme.useMaterial3, isTrue);
        expect(
          materialTheme.scaffoldBackgroundColor,
          theme.paperBackgroundColor,
        );
        expect(materialTheme.colorScheme.primary, theme.borderColor);
        expect(materialTheme.colorScheme.surface, theme.fillColor);
        expect(materialTheme.cardTheme.color, theme.fillColor);
        expect(
          materialTheme.inputDecorationTheme.enabledBorder,
          isA<RoughInputBorder>(),
        );
      },
    );

    test('toThemeData applies the Skribble font family to text theme', () {
      final theme = WiredThemeData();
      final materialTheme = theme.toThemeData();

      expect(
        materialTheme.textTheme.bodyLarge?.fontFamily,
        'packages/skribble_font_noto/SkribbleNoto',
      );
      expect(
        materialTheme.textTheme.bodyMedium?.fontFamily,
        'packages/skribble_font_noto/SkribbleNoto',
      );
      expect(
        materialTheme.textTheme.headlineMedium?.fontFamily,
        'packages/skribble_font_noto/SkribbleNoto',
      );
      expect(
        materialTheme.textTheme.titleLarge?.fontFamily,
        'packages/skribble_font_noto/SkribbleNoto',
      );
    });

    test('toThemeData applies a custom font family to text theme', () {
      final theme = WiredThemeData(fontFamily: 'CustomFont');
      final materialTheme = theme.toThemeData();

      expect(materialTheme.textTheme.bodyLarge?.fontFamily, 'CustomFont');
      expect(materialTheme.textTheme.displayLarge?.fontFamily, 'CustomFont');
    });

    group('copyWith', () {
      test('returns new instance with updated borderColor', () {
        final original = WiredThemeData();
        final copied = original.copyWith(borderColor: Colors.red);

        expect(copied.borderColor, Colors.red);
        expect(copied.textColor, original.textColor);
        expect(copied.fillColor, original.fillColor);
        expect(copied.strokeWidth, original.strokeWidth);
      });

      test('returns new instance with updated textColor', () {
        final original = WiredThemeData();
        final copied = original.copyWith(textColor: Colors.purple);

        expect(copied.textColor, Colors.purple);
        expect(copied.borderColor, original.borderColor);
      });

      test('returns new instance with updated disabledTextColor', () {
        final original = WiredThemeData();
        final copied = original.copyWith(disabledTextColor: Colors.orange);

        expect(copied.disabledTextColor, Colors.orange);
      });

      test('returns new instance with updated fillColor', () {
        final original = WiredThemeData();
        final copied = original.copyWith(fillColor: Colors.cyan);

        expect(copied.fillColor, Colors.cyan);
      });

      test('returns new instance with updated markerColor', () {
        final original = WiredThemeData();
        final copied = original.copyWith(markerColor: WiredPalette.butter);

        expect(copied.markerColor, WiredPalette.butter);
        expect(copied, isNot(original));
        expect(copied, original.copyWith(markerColor: WiredPalette.butter));
      });

      test('returns new instance with updated strokeWidth', () {
        final original = WiredThemeData();
        final copied = original.copyWith(strokeWidth: 5);

        expect(copied.strokeWidth, 5);
      });

      test('returns new instance with updated roughness', () {
        final original = WiredThemeData();
        final copied = original.copyWith(roughness: 3.0);

        expect(copied.roughness, 3.0);
      });

      test('returns new instance with updated drawConfig', () {
        final original = WiredThemeData();
        final newConfig = DrawConfig.build(roughness: 5);
        final copied = original.copyWith(drawConfig: newConfig);

        expect(copied.drawConfig, newConfig);
      });

      test('returns new instance with updated fontFamily', () {
        final original = WiredThemeData();
        final copied = original.copyWith(fontFamily: 'Roboto');

        expect(copied.fontFamily, 'Roboto');
        expect(copied.borderColor, original.borderColor);
      });

      test('preserves all values when no arguments provided', () {
        final original = WiredThemeData(
          borderColor: Colors.red,
          textColor: Colors.blue,
          disabledTextColor: Colors.green,
          fillColor: Colors.yellow,
          strokeWidth: 4,
          roughness: 2.5,
          fontFamily: 'TestFont',
        );
        final copied = original.copyWith();

        expect(copied.borderColor, original.borderColor);
        expect(copied.textColor, original.textColor);
        expect(copied.disabledTextColor, original.disabledTextColor);
        expect(copied.fillColor, original.fillColor);
        expect(copied.strokeWidth, original.strokeWidth);
        expect(copied.roughness, original.roughness);
        expect(copied.fontFamily, original.fontFamily);
      });
    });

    group('value equality', () {
      test('two themes with the same values are equal', () {
        expect(WiredThemeData(), equals(WiredThemeData()));
        expect(WiredThemeData().hashCode, WiredThemeData().hashCode);
      });

      test('a changed value makes themes unequal', () {
        expect(WiredThemeData(), isNot(equals(WiredThemeData(strokeWidth: 4))));
        expect(
          WiredThemeData(roughnessLevel: WiredRoughness.gentle),
          isNot(equals(WiredThemeData())),
        );
      });

      test('drawConfig is built once per instance', () {
        final theme = WiredThemeData();

        expect(identical(theme.drawConfig, theme.drawConfig), isTrue);
      });

      testWidgets('a value-equal theme does not rebuild dependents', (
        tester,
      ) async {
        var builds = 0;
        // One child instance across pumps, so only an inherited-widget
        // notification can rebuild it.
        final child = Builder(
          builder: (context) {
            builds++;
            WiredTheme.of(context);
            return const SizedBox();
          },
        );

        await pumpApp(tester, WiredTheme(data: WiredThemeData(), child: child));
        expect(builds, 1);

        await pumpApp(tester, WiredTheme(data: WiredThemeData(), child: child));
        expect(builds, 1, reason: 'equal theme data must not notify');

        await pumpApp(
          tester,
          WiredTheme(data: WiredThemeData(strokeWidth: 4), child: child),
        );
        expect(builds, 2, reason: 'changed theme data must notify');
      });
    });
  });

  group('WiredTheme', () {
    testWidgets('renders child widget', (tester) async {
      await pumpApp(
        tester,
        WiredTheme(data: WiredThemeData(), child: const Text('Hello')),
      );

      expect(find.text('Hello'), findsOneWidget);
    });

    testWidgets('provides theme data to descendants', (tester) async {
      late WiredThemeData capturedTheme;

      await pumpApp(
        tester,
        WiredTheme(
          data: WiredThemeData(borderColor: Colors.red),
          child: Builder(
            builder: (context) {
              capturedTheme = WiredTheme.of(context);
              return const SizedBox();
            },
          ),
        ),
      );

      expect(capturedTheme.borderColor, Colors.red);
    });

    testWidgets('of() returns defaultTheme when no WiredTheme ancestor', (
      tester,
    ) async {
      late WiredThemeData capturedTheme;

      await pumpApp(
        tester,
        Builder(
          builder: (context) {
            capturedTheme = WiredTheme.of(context);
            return const SizedBox();
          },
        ),
      );

      expect(
        capturedTheme.borderColor,
        WiredThemeData.defaultTheme.borderColor,
      );
      expect(capturedTheme.textColor, WiredThemeData.defaultTheme.textColor);
      expect(
        capturedTheme.strokeWidth,
        WiredThemeData.defaultTheme.strokeWidth,
      );
    });

    testWidgets('nearest WiredTheme wins when nested', (tester) async {
      late WiredThemeData capturedTheme;

      await pumpApp(
        tester,
        WiredTheme(
          data: WiredThemeData(borderColor: Colors.red),
          child: WiredTheme(
            data: WiredThemeData(borderColor: Colors.blue),
            child: Builder(
              builder: (context) {
                capturedTheme = WiredTheme.of(context);
                return const SizedBox();
              },
            ),
          ),
        ),
      );

      // The nearest ancestor theme (blue) should be returned.
      expect(capturedTheme.borderColor, Colors.blue);
    });

    testWidgets('updateShouldNotify returns true when data changes', (
      tester,
    ) async {
      var buildCount = 0;
      final themeData = ValueNotifier(WiredThemeData(borderColor: Colors.red));

      await pumpApp(
        tester,
        ValueListenableBuilder<WiredThemeData>(
          valueListenable: themeData,
          builder: (context, data, _) {
            return WiredTheme(
              data: data,
              child: Builder(
                builder: (context) {
                  // Access the theme to register dependency.
                  WiredTheme.of(context);
                  buildCount++;
                  return const SizedBox();
                },
              ),
            );
          },
        ),
      );

      final initialBuildCount = buildCount;

      // Change the theme data to trigger updateShouldNotify.
      themeData.value = WiredThemeData(borderColor: Colors.green);
      await tester.pump();

      // The builder should have been called again because the theme data
      // changed.
      expect(buildCount, greaterThan(initialBuildCount));
    });

    testWidgets('renders without error with default theme', (tester) async {
      await pumpApp(
        tester,
        WiredTheme(
          data: WiredThemeData.defaultTheme,
          child: const Text('Default theme'),
        ),
      );

      expect(find.text('Default theme'), findsOneWidget);
      expect(find.byType(WiredTheme), findsOneWidget);
    });

    testWidgets('WiredButton reads border color from theme', (tester) async {
      await pumpApp(
        tester,
        WiredTheme(
          data: WiredThemeData(borderColor: Colors.red),
          child: WiredButton(onPressed: () {}, child: const Text('Themed')),
        ),
      );
      // Should render without error using the custom theme
      expect(find.text('Themed'), findsOneWidget);
    });

    testWidgets('WiredDialog reads fill color from theme', (tester) async {
      await pumpApp(
        tester,
        WiredTheme(
          data: WiredThemeData(fillColor: Colors.amber),
          child: const WiredDialog(child: Text('Dialog')),
        ),
      );
      expect(find.text('Dialog'), findsOneWidget);
    });

    testWidgets('WiredCard reads fill color from theme', (tester) async {
      await pumpApp(
        tester,
        WiredTheme(
          data: WiredThemeData(fillColor: Colors.lime),
          child: WiredCard(child: const Text('Card')),
        ),
      );
      expect(find.text('Card'), findsOneWidget);
    });

    testWidgets('retains the provided data on its public boundary', (
      tester,
    ) async {
      await pumpApp(
        tester,
        WiredTheme(data: WiredThemeData(), child: const SizedBox()),
      );

      final widget = tester.widget<WiredTheme>(find.byType(WiredTheme));
      expect(widget.data.fontFamily, skribbleFontFamily);
    });

    testWidgets('provides all custom theme properties to descendants', (
      tester,
    ) async {
      late WiredThemeData capturedTheme;

      final customTheme = WiredThemeData(
        borderColor: Colors.purple,
        textColor: Colors.orange,
        disabledTextColor: Colors.pink,
        fillColor: Colors.teal,
        strokeWidth: 5,
        roughness: 3.0,
      );

      await pumpApp(
        tester,
        WiredTheme(
          data: customTheme,
          child: Builder(
            builder: (context) {
              capturedTheme = WiredTheme.of(context);
              return const SizedBox();
            },
          ),
        ),
      );

      expect(capturedTheme.borderColor, Colors.purple);
      expect(capturedTheme.textColor, Colors.orange);
      expect(capturedTheme.disabledTextColor, Colors.pink);
      expect(capturedTheme.fillColor, Colors.teal);
      expect(capturedTheme.strokeWidth, 5);
      expect(capturedTheme.roughness, 3.0);
    });

    testWidgets('provides fontFamily to descendants', (tester) async {
      late WiredThemeData capturedTheme;

      await pumpApp(
        tester,
        WiredTheme(
          data: WiredThemeData(fontFamily: 'TestHandwritten'),
          child: Builder(
            builder: (context) {
              capturedTheme = WiredTheme.of(context);
              return const SizedBox();
            },
          ),
        ),
      );

      expect(capturedTheme.fontFamily, 'TestHandwritten');
    });

    testWidgets('default fontFamily is skribbleFontFamily', (tester) async {
      late WiredThemeData capturedTheme;

      await pumpApp(
        tester,
        WiredTheme(
          data: WiredThemeData(),
          child: Builder(
            builder: (context) {
              capturedTheme = WiredTheme.of(context);
              return const SizedBox();
            },
          ),
        ),
      );

      expect(capturedTheme.fontFamily, skribbleFontFamily);
    });
  });
  group('WiredThemeData colour', () {
    test('accentAt cycles through the washes in both directions', () {
      final theme = WiredThemeData(
        accents: const [WiredPalette.sky, WiredPalette.mint],
      );
      expect(theme.accentAt(0), WiredPalette.sky);
      expect(theme.accentAt(1), WiredPalette.mint);
      expect(theme.accentAt(2), WiredPalette.sky);
      expect(theme.accentAt(-1), WiredPalette.mint);
    });

    test('empty accents fall back to the sunny washes', () {
      expect(
        WiredThemeData(accents: const []).accents,
        WiredColorway.sunny.accents,
      );
    });

    test('onColor picks the ink that reads on a wash', () {
      final day = WiredThemeData();
      final night = WiredThemeData.cuddly(brightness: Brightness.dark);
      expect(day.onColor(WiredPalette.sunshine), WiredPalette.ink);
      expect(night.onColor(WiredPalette.sunshine), WiredPalette.night);
      expect(night.onColor(WiredPalette.dusk), WiredPalette.paper);
      expect(day.onMarkerColor, WiredPalette.ink);
      expect(night.onAccentColor, WiredPalette.night);
    });

    test('inkOn swaps ink and paper only when it must', () {
      final day = WiredThemeData();
      expect(day.inkOn(WiredPalette.mint), same(day));
      final night = WiredThemeData.cuddly(brightness: Brightness.dark);
      final onWash = night.inkOn(WiredPalette.sky);
      expect(onWash.textColor, WiredPalette.night);
      expect(onWash.borderColor, WiredPalette.night);
      expect(onWash.fillColor, WiredPalette.paper);
    });

    test('content takes the colour of the primary action last', () {
      for (final colorway in WiredColorway.values) {
        final theme = WiredThemeData.colorway(colorway);
        expect(
          theme.accents.take(theme.accents.length - 1),
          isNot(contains(theme.accentColor)),
          reason: '$colorway',
        );
      }
    });

    test('inkOn deepens a mark that would vanish into the wash', () {
      final day = WiredThemeData();
      final onSky = day.inkOn(day.activeColor);
      expect(onSky.activeColor, day.pressedColor(day.activeColor));
      expect(onSky.markerColor, day.markerColor);
    });

    test('inkOn never marks anything in the colour of the wash', () {
      for (final colorway in WiredColorway.values) {
        for (final brightness in Brightness.values) {
          final theme = WiredThemeData.colorway(
            colorway,
            brightness: brightness,
          );
          for (final wash in {
            ...theme.accents,
            theme.activeColor,
            theme.markerColor,
            theme.accentColor,
          }) {
            final ink = theme.inkOn(wash);
            final reason = '$colorway, ${brightness.name}, $wash';
            expect(ink.activeColor, isNot(wash), reason: reason);
            expect(ink.markerColor, isNot(wash), reason: reason);
            expect(ink.accentColor, isNot(wash), reason: reason);
          }
        }
      }
    });

    test('copyWith and equality cover accents', () {
      final theme = WiredThemeData();
      final changed = theme.copyWith(
        accentColor: WiredPalette.grape,
        accents: const [WiredPalette.lime],
      );
      expect(changed.accentColor, WiredPalette.grape);
      expect(changed.accents, const [WiredPalette.lime]);
      expect(changed, isNot(theme));
      expect(theme.copyWith(), theme);
      expect(theme.copyWith().hashCode, theme.hashCode);
      expect(
        WiredThemeData(accents: const [WiredPalette.sky]),
        WiredThemeData(accents: const [WiredPalette.sky]),
      );
    });

    test('copyWith and equality cover the active colour', () {
      final theme = WiredThemeData();
      expect(theme.activeColor, WiredPalette.sky);
      final changed = theme.copyWith(activeColor: WiredPalette.mint);
      expect(changed.activeColor, WiredPalette.mint);
      expect(changed, isNot(theme));
      expect(changed.hashCode, isNot(theme.hashCode));
      expect(theme.onActiveColor, WiredPalette.ink);
      expect(
        WiredThemeData.cuddly(brightness: Brightness.dark).onActiveColor,
        WiredPalette.night,
      );
    });

    test('tintAt mixes a wash into the paper', () {
      final day = WiredThemeData();
      final night = WiredThemeData.cuddly(brightness: Brightness.dark);
      for (final theme in [day, night]) {
        for (var i = 0; i < theme.accents.length; i++) {
          final tint = theme.tintAt(i);
          expect(tint, isNot(theme.fillColor));
          expect(tint, isNot(theme.accentAt(i)));
          // Running text keeps AA contrast on every tint.
          final ink = theme.textColor.computeLuminance();
          final wash = tint.computeLuminance();
          final ratio = ink > wash
              ? (ink + .05) / (wash + .05)
              : (wash + .05) / (ink + .05);
          expect(ratio, greaterThanOrEqualTo(4.5), reason: '$i on $tint');
        }
      }
      expect(day.tintAt(0, amount: 0), day.fillColor);
    });

    test('dark paper is never lifted toward white', () {
      final night = WiredThemeData.cuddly(brightness: Brightness.dark);
      expect(night.paperBackgroundColor, night.fillColor);
    });

    test('the Material scheme carries the accent as tertiary', () {
      final scheme = WiredThemeData().toColorScheme();
      expect(scheme.tertiary, WiredPalette.tomato);
      expect(scheme.onTertiary, WiredPalette.ink);
    });
  });

  group('WiredThemeData.tintAt', () {
    WiredThemeData themeOf(WiredColorway colorway, Brightness brightness) =>
        WiredThemeData.colorway(colorway, brightness: brightness);

    test('mixes 38% of the wash into light paper', () {
      for (final colorway in WiredColorway.values) {
        final theme = themeOf(colorway, Brightness.light);
        for (var i = 0; i < theme.accents.length; i++) {
          final mixed = WiredPalette.mix(
            theme.accentAt(i),
            theme.fillColor,
            .38,
          );
          expect(theme.tintAt(i), mixed, reason: '$colorway $i');
          expect(theme.tintAt(i, amount: .38), mixed, reason: '$colorway $i');
        }
      }
      expect(WiredThemeData().tintAt(0), const Color(0xffffcfe2));
    });

    test('uses the night tint on night paper', () {
      for (final colorway in WiredColorway.values) {
        final theme = themeOf(colorway, Brightness.dark);
        for (var i = 0; i < theme.accents.length; i++) {
          final tint = theme.tintAt(i);
          expect(
            tint,
            WiredPalette.nightTint(theme.accentAt(i), theme.fillColor),
            reason: '$colorway $i',
          );
          expect(
            tint,
            isNot(WiredPalette.mix(theme.accentAt(i), theme.fillColor, .38)),
            reason: '$colorway $i',
          );
        }
      }
      // The sunny washes, as the Rust, Jaspr, and JavaScript themes draw them.
      expect(
        [
          for (var i = 0; i < 6; i++)
            themeOf(WiredColorway.sunny, Brightness.dark).tintAt(i),
        ],
        const [
          Color(0xff531961),
          Color(0xff1f3478),
          Color(0xff402c86),
          Color(0xff01445a),
          Color(0xff3c0f7c),
          Color(0xff64183f),
        ],
      );
    });

    test('mixes exactly the amount it is given on either paper', () {
      for (final brightness in Brightness.values) {
        for (final colorway in WiredColorway.values) {
          final theme = themeOf(colorway, brightness);
          for (var i = 0; i < theme.accents.length; i++) {
            final wash = theme.accentAt(i);
            for (final amount in const [0.0, .16, .24, .38, .5, 1.0]) {
              expect(
                theme.tintAt(i, amount: amount),
                WiredPalette.mix(wash, theme.fillColor, amount),
                reason: '$colorway $brightness $i at $amount',
              );
            }
            expect(theme.tintAt(i, amount: 0), theme.fillColor);
            expect(theme.tintAt(i, amount: 1), wash);
            // Out-of-range amounts clamp, as WiredPalette.mix does.
            expect(theme.tintAt(i, amount: -1), theme.fillColor);
            expect(theme.tintAt(i, amount: 2), wash);
          }
        }
      }
      // The plain night mix from before night tints were the default.
      expect(
        themeOf(WiredColorway.sunny, Brightness.dark).tintAt(0, amount: .38),
        const Color(0xff663a61),
      );
    });

    test('cycles through the washes, counting back from the end', () {
      for (final brightness in Brightness.values) {
        final theme = themeOf(WiredColorway.berry, brightness);
        final count = theme.accents.length;
        for (var i = 0; i < count; i++) {
          expect(theme.tintAt(i + count), theme.tintAt(i));
          expect(theme.tintAt(i - count), theme.tintAt(i));
          expect(
            theme.tintAt(i - count, amount: .5),
            theme.tintAt(i, amount: .5),
          );
        }
        expect(theme.tintAt(-1), theme.tintAt(count - 1));
        expect(theme.tintAt(count * 100 + 2), theme.tintAt(2));
        final single = theme.copyWith(accents: const [WiredPalette.sky]);
        expect(single.tintAt(7), single.tintAt(0));
        expect(single.tintAt(-3), single.tintAt(0));
      }
    });

    test('follows the theme ink and paper, not the colourway', () {
      // Light ink on custom dark paper is night.
      final custom = WiredThemeData(
        textColor: WiredPalette.paper,
        fillColor: WiredPalette.cobalt,
      );
      expect(
        custom.tintAt(1),
        WiredPalette.nightTint(custom.accentAt(1), WiredPalette.cobalt),
      );
      // Day ink and paper on a dark colourway's washes is day.
      final dayPaper = themeOf(WiredColorway.sunny, Brightness.dark).copyWith(
        textColor: WiredPalette.ink,
        fillColor: WiredPalette.paper,
      );
      expect(
        dayPaper.tintAt(1),
        WiredPalette.mix(dayPaper.accentAt(1), WiredPalette.paper, .38),
      );
      // Dark ink on a dark paper is still read as day, as pressedColor does.
      final dim = WiredThemeData(fillColor: WiredPalette.dusk);
      expect(
        dim.tintAt(2),
        WiredPalette.mix(dim.accentAt(2), WiredPalette.dusk, .38),
      );
    });

    test('follows inkOn onto a wash or a night panel', () {
      final day = themeOf(WiredColorway.sunny, Brightness.light);
      final night = themeOf(WiredColorway.sunny, Brightness.dark);
      // A light theme on a vivid wash keeps its own tints.
      expect(day.inkOn(WiredPalette.sunshine).tintAt(1), day.tintAt(1));
      // Night ink and paper swap on a bright wash, so tints there are day.
      final swapped = night.inkOn(WiredPalette.sky);
      expect(swapped.fillColor, WiredPalette.paper);
      expect(
        swapped.tintAt(3),
        WiredPalette.mix(swapped.accentAt(3), swapped.fillColor, .38),
      );
      // A night panel keeps light ink, so tints inside it stay night tints of
      // the panel's lifted paper.
      final panel = night.tintAt(1);
      final onPanel = night.inkOn(panel);
      expect(onPanel.fillColor, isNot(night.fillColor));
      expect(onPanel.textColor, night.textColor);
      expect(
        onPanel.tintAt(3),
        WiredPalette.nightTint(onPanel.accentAt(3), onPanel.fillColor),
      );
    });

    test('keeps every label readable on every tint', () {
      for (final brightness in Brightness.values) {
        for (final colorway in WiredColorway.values) {
          final theme = themeOf(colorway, brightness);
          for (var i = 0; i < theme.accents.length; i++) {
            final tint = theme.tintAt(i);
            final what = '$colorway $brightness $i on $tint';
            expect(theme.onColor(tint), theme.textColor, reason: what);
            expect(
              _contrast(theme.textColor, tint),
              greaterThanOrEqualTo(4.5),
              reason: what,
            );
            final inked = theme.inkOn(tint);
            expect(
              _contrast(
                Color.alphaBlend(inked.secondaryTextColor, tint),
                tint,
              ),
              greaterThanOrEqualTo(4.5),
              reason: what,
            );
          }
        }
      }
    });
  });

  group('WiredThemeData quiet inks', () {
    final day = WiredThemeData();
    final night = WiredThemeData.colorway(
      WiredColorway.sunny,
      brightness: Brightness.dark,
    );
    test('secondaryTextColor sits between the text and the disabled ink', () {
      for (final theme in [day, night]) {
        final paper = theme.fillColor;
        final secondary = _contrast(theme.secondaryTextColor, paper);
        expect(secondary, lessThan(_contrast(theme.textColor, paper)));
        expect(
          secondary,
          greaterThan(_contrast(theme.disabledTextColor, paper)),
        );
        expect(secondary, greaterThan(4.5));
      }
    });

    test('idle labels keep full ink by day and step back at night', () {
      expect(day.idleLabelColor, day.textColor);
      expect(night.idleLabelColor, night.secondaryTextColor);
    });

    test('inkOn keeps captions readable on every wash', () {
      for (final theme in [day, night]) {
        for (final wash in theme.accents) {
          final ink = theme.inkOn(wash);
          expect(
            _contrast(Color.alphaBlend(ink.secondaryTextColor, wash), wash),
            greaterThan(4.5),
            reason: '$wash',
          );
        }
      }
    });

    test('inkOn sets fields and buttons on a panel that glows at night', () {
      final panel = WiredPalette.nightTint(night.accentAt(4), night.fillColor);
      final onPanel = night.inkOn(panel);
      expect(onPanel.textColor, night.textColor);
      expect(onPanel.fillColor, isNot(night.fillColor));
      expect(
        onPanel.fillColor,
        WiredPalette.mix(panel, night.fillColor, .3),
      );
      // Words on a marker there still take the page's darkest ink.
      expect(onPanel.washInkColor, night.fillColor);
      expect(onPanel.onColor(WiredPalette.sunshine), night.fillColor);
      expect(
        _contrast(onPanel.disabledTextColor, panel),
        greaterThanOrEqualTo(4.5),
      );
      // The page itself is not a panel.
      expect(night.inkOn(night.fillColor).fillColor, night.fillColor);
    });

    test('washInkColor stands in for the paper on a wash', () {
      const ink = Color(0xFF102030);
      final theme = night.copyWith(washInkColor: ink);
      expect(theme.onColor(WiredPalette.sunshine), ink);
      expect(theme.onColor(WiredPalette.dusk), theme.textColor);
      expect(theme, isNot(night));
      expect(theme.copyWith(), theme);
      expect(theme.copyWith().hashCode, theme.hashCode);
    });

    test('inkOn keeps an error red, and readable', () {
      final ink = night.inkOn(WiredPalette.sky);
      final error = HSLColor.fromColor(ink.errorColor);
      expect(
        (error.hue - HSLColor.fromColor(night.errorColor).hue).abs() % 360,
        lessThan(2),
      );
      expect(error.saturation, greaterThan(.5));
      expect(_contrast(ink.errorColor, ink.fillColor), greaterThan(4.4));
    });

    test('a coloured surface keeps a light rim on night paper', () {
      for (final wash in night.accents) {
        final rim = night.surfaceBorderColor(wash);
        expect(
          rim.computeLuminance(),
          greaterThan(night.fillColor.computeLuminance()),
          reason: '$wash',
        );
      }
      expect(
        day.surfaceBorderColor(WiredPalette.sky).computeLuminance(),
        lessThan(WiredPalette.sky.computeLuminance()),
      );
    });

    test('the bundled hands are set tighter than Material tracks them', () {
      final body = day.toThemeData().textTheme.bodyMedium!;
      expect(body.letterSpacing, lessThan(.25));
    });
  });

  group('state colours', () {
    test('captions read on a pressed control in every colourway', () {
      for (final colorway in WiredColorway.values) {
        for (final brightness in Brightness.values) {
          final theme = WiredThemeData.colorway(
            colorway,
            brightness: brightness,
          );
          final pressed = theme.pressedColor();
          expect(pressed, isNot(theme.fillColor));
          for (final ink in [theme.textColor, theme.secondaryTextColor]) {
            expect(
              _contrast(ink, pressed),
              greaterThanOrEqualTo(4.5),
              reason: '$colorway $brightness',
            );
          }
        }
      }
    });

    test('a choice that is off is a wash its label reads on', () {
      for (final colorway in WiredColorway.values) {
        for (final brightness in Brightness.values) {
          final theme = WiredThemeData.colorway(
            colorway,
            brightness: brightness,
          );
          expect(theme.chosenOffColor, isNot(theme.fillColor));
          expect(
            _contrast(theme.disabledTextColor, theme.chosenOffColor),
            greaterThanOrEqualTo(4.5),
            reason: '$colorway $brightness',
          );
        }
      }
    });

    test('a pressed fill keeps its hue and its label', () {
      final theme = WiredThemeData();
      final fill = theme.accentColor;
      final pressed = theme.pressedColor(fill);
      expect(pressed, isNot(fill));
      expect(
        _contrast(theme.onColor(fill), pressed),
        greaterThanOrEqualTo(4.5),
      );
    });

    test('an error blushes the paper and stays readable on it', () {
      for (final colorway in WiredColorway.values) {
        for (final brightness in Brightness.values) {
          final theme = WiredThemeData.colorway(
            colorway,
            brightness: brightness,
          );
          expect(theme.errorPaper, isNot(theme.fillColor));
          expect(
            _contrast(theme.textColor, theme.errorPaper),
            greaterThanOrEqualTo(7),
            reason: '$colorway $brightness',
          );
        }
      }
    });
  });

  group('scrimColor', () {
    test('dims with the ink by day and with deep night after dark', () {
      final day = WiredThemeData();
      final night = WiredThemeData.cuddly(brightness: Brightness.dark);
      final veil = HSLColor.fromColor(day.scrimColor);
      final ink = HSLColor.fromColor(day.textColor);
      expect(veil.hue, closeTo(ink.hue, 1));
      expect(veil.saturation, greaterThan(ink.saturation));
      expect(day.scrimColor.a, inInclusiveRange(.3, .4));
      expect(
        night.scrimColor.withValues(alpha: 1).computeLuminance(),
        lessThan(night.fillColor.computeLuminance()),
      );
      expect(night.scrimColor.a, inInclusiveRange(.4, .6));
    });

    test('is what Material dialogs and sheets dim the page with', () {
      final theme = WiredThemeData();
      final material = theme.toThemeData();
      expect(material.dialogTheme.barrierColor, theme.scrimColor);
      expect(
        material.bottomSheetTheme.modalBarrierColor,
        theme.scrimColor,
      );
    });
  });
}
