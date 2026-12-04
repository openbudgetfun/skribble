import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';

void main() {
  test('variable families resolve package assets at every roughness', () {
    for (final level in WiredRoughness.values) {
      final family = WiredFont.variableFamilyFor(level);
      expect(WiredFont.isBundled(family), isTrue);
      expect(WiredFont.assetPackageFor(family), 'skribble_font_recursive');
      // The app registers Recursive faces under their plain names.
      expect(WiredThemeData(fontFamily: family).fontPackage, isNull);
      expect(
        WiredThemeData(fontFamily: family).qualifiedFontFamily,
        family,
      );
    }
  });
  test('each bundled typeface follows the roughness and copyWith', () {
    expect(WiredThemeData().font, WiredFont.notoSketch);
    for (final font in WiredFont.values) {
      for (final level in WiredRoughness.values) {
        final theme = WiredThemeData().copyWith(
          font: font,
          roughnessLevel: level,
        );
        expect(theme.fontFamily, font.familyFor(level));
        expect(theme.fontPackage, font.package);
        expect(theme.roughness, level.roughness);
        expect(theme.copyWith(strokeWidth: 3).font, font);
        expect(
          theme.toThemeData().textTheme.bodyMedium!.fontFamily,
          font.package == null
              ? font.familyFor(level)
              : 'packages/${font.package}/${font.familyFor(level)}',
        );
      }
    }
  });

  test('Noto Sketch is the default at every roughness and brightness', () {
    expect(WiredThemeData.defaultTheme.font, WiredFont.notoSketch);

    for (final level in WiredRoughness.values) {
      final direct = WiredThemeData(roughnessLevel: level);
      final rebuilt = WiredThemeData().copyWith(roughnessLevel: level);

      for (final theme in [direct, rebuilt]) {
        expect(theme.font, WiredFont.notoSketch);
        expect(theme.fontFamily, 'SkribbleNotoSketch');
        expect(theme.fontPackage, 'skribble_font_noto_sketch');
        expect(
          theme.toThemeData().textTheme.bodyMedium!.fontFamily,
          'packages/skribble_font_noto_sketch/SkribbleNotoSketch',
        );
      }

      for (final brightness in Brightness.values) {
        final cuddly = WiredThemeData.cuddly(
          brightness: brightness,
          roughnessLevel: level,
        );

        expect(cuddly.font, WiredFont.notoSketch);
        expect(cuddly.fontFamily, 'SkribbleNotoSketch');
        expect(cuddly.fontPackage, 'skribble_font_noto_sketch');
      }
    }
  });

  test('explicit Recursive fonts still resolve from light and dark themes', () {
    for (final brightness in Brightness.values) {
      for (final font in WiredFont.recursiveFonts) {
        for (final level in WiredRoughness.values) {
          final theme = WiredThemeData.cuddly(brightness: brightness)
              .copyWith(font: font, roughnessLevel: level);

          expect(theme.font, font);
          expect(theme.fontFamily, font.familyFor(level));
          expect(theme.fontPackage, isNull);
          expect(
            theme
                .toThemeData(brightness: brightness)
                .textTheme
                .bodyMedium!
                .fontFamily,
            font.familyFor(level),
          );
        }
      }
    }
  });

  test('recursive typefaces follow the roughness from one package', () {
    expect(WiredFont.recursiveFonts, [
      WiredFont.casual,
      WiredFont.linear,
      WiredFont.mono,
    ]);
    for (final font in WiredFont.recursiveFonts) {
      expect(font.followsRoughness, isTrue);
      expect(font.assetPackage, 'skribble_font_recursive');
      // Apps declare the faces they use, so no package registers them.
      expect(font.package, isNull);
      final families = {
        for (final level in WiredRoughness.values) font.familyFor(level),
      };
      expect(families, hasLength(WiredRoughness.values.length));
    }
  });

  test('Skribble Noto levels are fixed families in their own packages', () {
    expect(WiredFont.notoFonts, [
      WiredFont.noto,
      WiredFont.notoSketch,
      WiredFont.notoLively,
    ]);
    const expected = {
      WiredFont.noto: ('SkribbleNoto', 'skribble_font_noto'),
      WiredFont.notoSketch: ('SkribbleNotoSketch', 'skribble_font_noto_sketch'),
      WiredFont.notoLively: ('SkribbleNotoLively', 'skribble_font_noto_lively'),
    };
    for (final MapEntry(key: font, value: (family, package))
        in expected.entries) {
      expect(font.followsRoughness, isFalse);
      expect(font.package, package);
      expect(font.assetPackage, package);
      for (final level in WiredRoughness.values) {
        expect(font.familyFor(level), family);
      }
      expect(WiredFont.isBundled(family), isTrue);
      expect(WiredFont.packageFor(family), package);
      expect(WiredFont.assetPackageFor(family), package);
      expect(WiredThemeData(fontFamily: family).fontPackage, package);
    }
  });

  test('Skribble Noto keeps the theme ink while changing the lettering', () {
    final theme = WiredThemeData(
      font: WiredFont.notoSketch,
      roughnessLevel: WiredRoughness.expressive,
    );
    expect(theme.fontFamily, 'SkribbleNotoSketch');
    expect(theme.fontPackage, 'skribble_font_noto_sketch');
    expect(theme.roughness, WiredRoughness.expressive.roughness);
    expect(theme.copyWith(font: WiredFont.noto).fontFamily, 'SkribbleNoto');
    expect(theme.copyWith(font: WiredFont.casual).fontPackage, isNull);
  });

  test('unknown families resolve to no package', () {
    expect(WiredFont.packageFor('Noto Sans'), isNull);
    expect(WiredFont.packageFor(''), isNull);
    expect(WiredFont.assetPackageFor('Noto Sans'), isNull);
    expect(WiredFont.isBundled('SkribbleNotoSoft'), isFalse);
  });

  test('explicit font overrides survive family and roughness changes', () {
    final custom = WiredThemeData(
      fontFamily: 'MyFont',
    ).copyWith(font: WiredFont.mono, roughnessLevel: WiredRoughness.expressive);
    expect(custom.fontFamily, 'MyFont');
    expect(custom.fontPackage, isNull);
    final bundled = WiredThemeData(fontFamily: 'SkribbleMonoGentle');
    expect(bundled.fontPackage, isNull);
    expect(WiredFont.isBundled(bundled.fontFamily), isTrue);
  });

  testWidgets('nested themes resolve typefaces without changing parent ink', (
    tester,
  ) async {
    late WiredThemeData outer;
    late WiredThemeData inner;
    Future<void> render(WiredFont font) => tester.pumpWidget(
      WiredTheme(
        data: WiredThemeData(
          roughnessLevel: WiredRoughness.gentle,
          font: WiredFont.casual,
        ),
        child: Builder(
          builder: (context) {
            outer = WiredTheme.of(context);
            return WiredTheme(
              data: outer.copyWith(font: font),
              child: Builder(
                builder: (context) {
                  inner = WiredTheme.of(context);
                  return const SizedBox();
                },
              ),
            );
          },
        ),
      ),
    );
    await render(WiredFont.linear);
    expect(inner.fontFamily, 'SkribbleLinearGentle');
    await render(WiredFont.mono);
    expect(inner.fontFamily, 'SkribbleMonoGentle');
    expect(outer.fontFamily, 'SkribbleGentle');
    expect(inner.roughness, outer.roughness);
  });

  testWidgets('kit fallbacks keep their own names under a packaged family', (
    tester,
  ) async {
    late TextStyle themed;
    late TextStyle merged;
    await tester.pumpWidget(
      WiredTheme(
        data: WiredThemeData(
          font: WiredFont.noto,
          fontFamilyFallback: const ['SkribbleNotoJP'],
        ),
        child: Builder(
          builder: (context) {
            themed = DefaultTextStyle.of(context).style;
            return DefaultTextStyle.merge(
              style: const TextStyle(
                fontFamilyFallback: ['SkribbleNotoArabic'],
              ),
              child: Builder(
                builder: (context) {
                  merged = DefaultTextStyle.of(context).style;
                  return const SizedBox();
                },
              ),
            );
          },
        ),
      ),
    );
    expect(themed.fontFamily, 'packages/skribble_font_noto/SkribbleNoto');
    expect(themed.fontFamilyFallback, ['SkribbleNotoJP']);
    expect(merged.fontFamily, 'packages/skribble_font_noto/SkribbleNoto');
    expect(merged.fontFamilyFallback, ['SkribbleNotoArabic']);
  });

  test('font fallbacks survive copyWith and take part in equality', () {
    final theme = WiredThemeData(fontFamilyFallback: const ['SkribbleNotoKR']);
    expect(theme.copyWith(font: WiredFont.notoLively).fontFamilyFallback, [
      'SkribbleNotoKR',
    ]);
    expect(theme, WiredThemeData(fontFamilyFallback: const ['SkribbleNotoKR']));
    expect(
      theme.hashCode,
      WiredThemeData(fontFamilyFallback: const ['SkribbleNotoKR']).hashCode,
    );
    expect(theme == WiredThemeData(), isFalse);
    expect(theme.toThemeData().textTheme.bodyMedium!.fontFamilyFallback, [
      'SkribbleNotoKR',
    ]);
  });

  test('qualified family carries the package only for package fonts', () {
    expect(
      WiredThemeData(font: WiredFont.notoSketch).qualifiedFontFamily,
      'packages/skribble_font_noto_sketch/SkribbleNotoSketch',
    );
    expect(WiredThemeData(fontFamily: 'MyFont').qualifiedFontFamily, 'MyFont');
    expect(
      WiredThemeData(font: WiredFont.casual).qualifiedFontFamily,
      'SkribblePlayful',
    );
  });

  testWidgets('a Skribble app starts on Noto Sketch without a theme', (
    tester,
  ) async {
    late WiredThemeData theme;
    late TextStyle textStyle;
    await tester.pumpWidget(
      SkribbleApp(
        home: Builder(
          builder: (context) {
            theme = WiredTheme.of(context);
            textStyle = DefaultTextStyle.of(context).style;
            return const Text('Hello');
          },
        ),
      ),
    );

    expect(theme.font, WiredFont.notoSketch);
    expect(
      textStyle.fontFamily,
      'packages/skribble_font_noto_sketch/SkribbleNotoSketch',
    );
  });
}
