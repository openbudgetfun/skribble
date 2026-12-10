import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';

/// Every palette colour, by name.
const Map<String, Color> _palette = {
  'paper': WiredPalette.paper,
  'night': WiredPalette.night,
  'ink': WiredPalette.ink,
  'lilac': WiredPalette.lilac,
  'peach': WiredPalette.peach,
  'sage': WiredPalette.sage,
  'butter': WiredPalette.butter,
  'mutedInk': WiredPalette.mutedInk,
  'mutedPaper': WiredPalette.mutedPaper,
  'dusk': WiredPalette.dusk,
  'coral': WiredPalette.coral,
  'blush': WiredPalette.blush,
};

/// WCAG contrast ratio between two opaque colours.
double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final (light, dark) = la > lb ? (la, lb) : (lb, la);
  return (light + .05) / (dark + .05);
}

void main() {
  test('every colour is opaque and distinct', () {
    for (final MapEntry(key: name, value: colour) in _palette.entries) {
      expect(colour.a, 1, reason: name);
    }
    expect(_palette.values.toSet(), hasLength(_palette.length));
  });

  test('ink reads on both papers', () {
    expect(_contrast(WiredPalette.ink, WiredPalette.paper), greaterThan(12));
    expect(_contrast(WiredPalette.paper, WiredPalette.night), greaterThan(12));
    // Secondary text stays readable (WCAG AA for large text and UI).
    expect(
      _contrast(WiredPalette.mutedInk, WiredPalette.paper),
      greaterThan(4.5),
    );
    expect(
      _contrast(WiredPalette.mutedPaper, WiredPalette.night),
      greaterThan(4.5),
    );
  });

  test('marker washes stay behind the ink', () {
    // Ink drawn over a marker stays readable (WCAG AA for body text).
    for (final wash in [
      WiredPalette.lilac,
      WiredPalette.peach,
      WiredPalette.sage,
      WiredPalette.butter,
      WiredPalette.blush,
    ]) {
      expect(_contrast(WiredPalette.ink, wash), greaterThan(4.5));
    }
    expect(_contrast(WiredPalette.paper, WiredPalette.dusk), greaterThan(4.5));
  });

  test('the cuddly theme takes its colours from the palette', () {
    final day = WiredThemeData.cuddly();
    final night = WiredThemeData.cuddly(brightness: Brightness.dark);
    expect(day.fillColor, WiredPalette.paper);
    expect(day.textColor, WiredPalette.ink);
    expect(day.markerColor, WiredPalette.sunshine);
    expect(day.accentColor, WiredPalette.tomato);
    expect(night.fillColor, WiredPalette.night);
    expect(night.textColor, WiredPalette.paper);
    expect(night.markerColor, WiredPalette.sunshine);
    expect(night.errorColor, WiredPalette.cherryGlow);
  });
  double contrast(Color a, Color b) {
    final la = a.computeLuminance();
    final lb = b.computeLuminance();
    return la > lb ? (la + 0.05) / (lb + 0.05) : (lb + 0.05) / (la + 0.05);
  }

  test('every vivid wash reads with ink and night lettering', () {
    for (final colorway in WiredColorway.values) {
      if (colorway == WiredColorway.quiet) continue;
      for (final wash in [
        colorway.marker,
        colorway.accent,
        colorway.active,
        ...colorway.accents,
      ]) {
        expect(
          contrast(wash, WiredPalette.ink),
          greaterThanOrEqualTo(4.5),
          reason: '$colorway $wash on ink',
        );
        expect(
          contrast(wash, WiredPalette.night),
          greaterThanOrEqualTo(4.5),
          reason: '$colorway $wash on night',
        );
      }
    }
  });

  test('error ink reads on its paper', () {
    expect(
      contrast(WiredPalette.cherry, WiredPalette.paper),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      contrast(WiredPalette.cherryGlow, WiredPalette.night),
      greaterThanOrEqualTo(4.5),
    );
  });

  test('a colourway builds a theme for each brightness', () {
    for (final colorway in WiredColorway.values) {
      final day = WiredThemeData.colorway(colorway);
      final night = WiredThemeData.colorway(
        colorway,
        brightness: Brightness.dark,
      );
      expect(day.markerColor, colorway.marker);
      expect(day.accentColor, colorway.accent);
      expect(day.accents, colorway.accents);
      expect(day.fillColor, WiredPalette.paper);
      expect(night.fillColor, WiredPalette.night);
      expect(night.markerColor, colorway.markerFor(Brightness.dark));
      expect(night.accents, isNotEmpty);
    }
    expect(
      WiredColorway.quiet.markerFor(Brightness.dark),
      WiredPalette.dusk,
    );
    expect(
      WiredColorway.sunny.markerFor(Brightness.dark),
      WiredPalette.sunshine,
    );
  });

  group('mix', () {
    test('matches the ends and stays opaque', () {
      // Round trips through OKLab land within a rounding step of the input.
      void close(Color a, Color b) {
        expect((a.r - b.r).abs(), lessThan(0.005));
        expect((a.g - b.g).abs(), lessThan(0.005));
        expect((a.b - b.b).abs(), lessThan(0.005));
      }

      close(
        WiredPalette.mix(WiredPalette.sky, WiredPalette.paper, 0),
        WiredPalette.paper,
      );
      close(
        WiredPalette.mix(WiredPalette.sky, WiredPalette.paper, 1),
        WiredPalette.sky,
      );
      close(
        WiredPalette.mix(WiredPalette.sky, WiredPalette.paper, 5),
        WiredPalette.sky,
      );
      expect(
        WiredPalette.mix(WiredPalette.grape, WiredPalette.night, .3).a,
        1,
      );
    });

    test('keeps the hue instead of greying out', () {
      // Halfway from sky to paper stays blue: blue leads red and green.
      final tint = WiredPalette.mix(WiredPalette.sky, WiredPalette.paper, .5);
      expect(tint.b, greaterThan(tint.r));
      expect(
        tint.computeLuminance(),
        lessThan(WiredPalette.paper.computeLuminance()),
      );
      expect(
        tint.computeLuminance(),
        greaterThan(WiredPalette.sky.computeLuminance()),
      );
    });
  });

  test('each vivid colourway gives every role its own colour', () {
    for (final colorway in WiredColorway.values) {
      if (colorway == WiredColorway.quiet) continue;
      for (final brightness in Brightness.values) {
        final roles = {
          colorway.markerFor(brightness),
          colorway.accentFor(brightness),
          colorway.activeFor(brightness),
        };
        expect(roles, hasLength(3), reason: '$colorway $brightness');
      }
    }
    expect(
      WiredColorway.quiet.activeFor(Brightness.dark),
      WiredPalette.dusk,
    );
  });

  test('the sunny washes do not start with the marker', () {
    expect(WiredColorway.sunny.accents.first, isNot(WiredPalette.sunshine));
  });

  group('nightTint', () {
    const night = WiredPalette.night;

    double contrast(Color a, Color b) {
      final la = a.computeLuminance();
      final lb = b.computeLuminance();
      final hi = la > lb ? la : lb;
      final lo = la > lb ? lb : la;
      return (hi + 0.05) / (lo + 0.05);
    }

    test('returns the night itself at amount 0', () {
      final tint = WiredPalette.nightTint(WiredPalette.sky, night, amount: 0);
      expect(tint.computeLuminance(), closeTo(night.computeLuminance(), 0.01));
    });

    test('glows more than a plain mix, never greying out', () {
      for (final wash in WiredColorway.sunny.accents) {
        final plain = WiredPalette.mix(wash, night, 0.14);
        final tint = WiredPalette.nightTint(wash, night);
        final plainHsv = HSVColor.fromColor(plain);
        final tintHsv = HSVColor.fromColor(tint);
        expect(tintHsv.saturation, greaterThan(plainHsv.saturation));
      }
    });

    test('stays dark enough for paper ink to read on it', () {
      for (final wash in WiredColorway.sunny.accents) {
        final tint = WiredPalette.nightTint(wash, night);
        expect(contrast(tint, WiredPalette.paper), greaterThan(7));
      }
    });

    test('turns warm washes into deep berries, not olive or brown', () {
      for (final wash in [WiredPalette.sunshine, WiredPalette.tangerine]) {
        final tint = WiredPalette.nightTint(wash, night);
        // Red and blue lead green: a berry, not a yellow-brown.
        expect(tint.r, greaterThan(tint.g));
        expect(tint.b, greaterThan(tint.g));
      }
    });

    test('keeps the night alpha', () {
      final tint = WiredPalette.nightTint(WiredPalette.mint, night);
      expect(tint.a, night.a);
    });
  });
}
