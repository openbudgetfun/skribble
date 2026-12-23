import 'dart:math' as math;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'design_tokens.g.dart';
import 'motion/wired_ink_interaction.dart';
import 'notebook.dart';
import 'rough/skribble_rough.dart';
import 'wired_font.dart';
import 'wired_hue.dart';
import 'wired_paint.dart';
import 'wired_palette.dart';
import 'wired_roughness.dart';
import 'wired_theme_scope.dart';

/// The default hand-drawn font family: skribble Noto.
///
/// Redrawn from Google Noto Sans with a round pen and a light wobble.
/// The family is registered
/// by the `skribble_font_noto` package; pass that as `TextStyle.package`
/// when using this name in a bare `TextStyle`.
const String skribbleFontFamily = kSkribbleFontFamily;

/// Theme data for Wired widgets: the palette, the pen, the roughness level,
/// the typeface, and the motion policy.
///
/// The defaults are skribble's light theme: indigo [WiredPalette.ink] on
/// clean [WiredPalette.paper], with the vivid [WiredColorway.sunny] colours: a
/// highlighter-yellow [markerColor], a tomato [accentColor] on primary
/// actions, a sky-blue [activeColor] in switched-on controls, and a run of
/// [accents] for colour-coding content.
/// [WiredThemeData.colorway] picks another colourway and brightness, and
/// [WiredThemeData.cuddly] builds the sunny theme for either brightness. Install a theme with
/// `SkribbleApp`, [WiredThemeScope], or [WiredTheme], and read it with
/// [WiredTheme.of].
///
/// Two themes with the same values are equal, so rebuilding with an equal
/// theme does not notify dependants.
class WiredThemeData {
  /// Whether decorative ink motion is permitted. Reduced motion still wins.
  final bool motionEnabled;

  /// Default decorative feedback for buttons in this theme.
  final WiredInkInteraction inkInteraction;

  /// Full-strength outline ink for focus and selection. Surfaces and idle
  /// controls use [surfaceBorderColor] and [controlBorderColor].
  final Color borderColor;

  /// Softens surface, idle and disabled outlines. Supplying [borderColor]
  /// defaults this to false, even when it matches the built-in ink.
  final bool softenBorders;

  /// Ink for text and, through [WiredThemeScope], for icons without a colour
  /// of their own.
  final Color textColor;

  /// Ink for the labels of disabled controls.
  final Color disabledTextColor;

  /// Ink for errors: the border of an input with error text and the error
  /// text itself.
  final Color errorColor;

  /// The paper: the fill inside controls and surfaces.
  final Color fillColor;

  /// The other ink [onColor] can choose, for words on a bright wash. Null uses
  /// [fillColor].
  ///
  /// [inkOn] sets it on a dark panel. The paper there is lifted towards the
  /// panel, and a label on a marker or an accent still wants the page's own
  /// darkest ink.
  final Color? washInkColor;

  /// The highlighter wash under selected things: navigation indicators,
  /// selected chips and segments, toggle buttons, and `WiredHighlight`.
  ///
  /// Ink still draws the shape and the label on top, so selection never
  /// relies on this colour alone.
  final Color markerColor;

  /// The fill of primary actions: `WiredFilledButton`s and the floating action
  /// button. Defaults to [WiredPalette.tomato].
  ///
  /// Labels on it use [onAccentColor], so any accent stays legible.
  final Color accentColor;

  /// The fill of switched-on and filled controls: switch tracks, slider and
  /// progress fills, and completed steps. Defaults to [WiredPalette.sky], so
  /// a switch, a selected chip, and a primary button show three colours.
  ///
  /// Ink still draws the shape on top, so state never relies on this colour
  /// alone.
  final Color activeColor;

  /// Vivid washes for colour-coding content: cards, chips, tags, and chart
  /// series. Read one with [accentAt], which cycles through the list.
  ///
  /// Defaults to the [WiredColorway.sunny] washes. Never empty.
  final List<Color> accents;

  /// The pen width of outlines, in logical pixels. Icons scale their ink
  /// with it too. Defaults to [kWiredStrokeWidth].
  final double strokeWidth;

  /// Notebook outlines for cards and separators. Custom uniform borders
  /// retain their full width as well as their colour.
  double get surfaceStrokeWidth =>
      softenBorders ? NotebookPen.surface.width(strokeWidth) : strokeWidth;

  /// Notebook outlines for idle controls and secondary actions.
  /// Selection, focus and primary actions use [strokeWidth].
  double get controlStrokeWidth =>
      softenBorders ? NotebookPen.control.width(strokeWidth) : strokeWidth;

  final DrawConfig? _drawConfig;

  /// Coordinated icon, border, and font settings. Defaults to playful ink.
  final WiredRoughness roughnessLevel;
  final double? _roughness;
  final String? _fontFamily;
  final RoughPen? _pen;

  /// Bundled typeface. Defaults to [WiredFont.noto], which keeps the
  /// same lettering at every [roughnessLevel]; the Recursive fonts
  /// ([WiredFont.casual], [WiredFont.linear], [WiredFont.mono]) follow it.
  /// An explicit [fontFamily] overrides this choice.
  final WiredFont font;

  /// Geometry amplitude; an explicit constructor value overrides the level.
  double get roughness => _roughness ?? roughnessLevel.roughness;

  /// How lines are inked; an explicit constructor value overrides the level.
  ///
  /// Gentle uses [RoughPen.fineliner], Playful [RoughPen.ink], and Expressive
  /// [RoughPen.brush]. Pass [RoughPen.uniform] for constant-width lines.
  RoughPen get pen => _pen ?? roughnessLevel.pen;

  /// Font family; an explicit constructor value overrides the level.
  String get fontFamily => _fontFamily ?? font.familyFor(roughnessLevel);

  /// The package that registers [fontFamily], or null when the app does.
  ///
  /// skribble Noto families resolve to their own `skribble_font_noto*`
  /// package. Recursive families resolve to null: the app declares the faces
  /// it uses from `skribble_font_recursive` in its own pubspec.
  String? get fontPackage => WiredFont.packageFor(fontFamily);

  /// App font families to try for characters [fontFamily] lacks, such as the
  /// skribble Noto kit scripts an app registers itself (`SkribbleNotoJP`).
  ///
  /// Names are used as written: they are never prefixed with [fontPackage].
  final List<String>? fontFamilyFallback;

  /// [fontFamily] already qualified with [fontPackage]
  /// (`packages/<package>/<family>`), or [fontFamily] itself for an
  /// app-provided family.
  ///
  /// The theme applies this name with no `TextStyle.package`, so fallback
  /// families merged in below the theme keep their own, unprefixed names.
  String get qualifiedFontFamily {
    final package = fontPackage;
    return package == null ? fontFamily : 'packages/$package/$fontFamily';
  }

  /// Creates a theme. Every value has a default; see the fields.
  ///
  /// `roughness`, `fontFamily`, `drawConfig`, and `pen` override what
  /// [roughnessLevel] and [font] would choose.
  WiredThemeData({
    this.motionEnabled = true,
    this.inkInteraction = WiredInkInteraction.pressure,
    Color? borderColor,
    bool? softenBorders,
    this.textColor = WiredPalette.ink,
    this.disabledTextColor = WiredPalette.mutedInk,
    this.errorColor = WiredPalette.cherry,
    this.fillColor = WiredPalette.paper,
    this.washInkColor,
    this.markerColor = WiredPalette.sunshine,
    this.accentColor = WiredPalette.tomato,
    this.activeColor = WiredPalette.sky,
    List<Color>? accents,
    this.strokeWidth = kWiredStrokeWidth,
    this.roughnessLevel = WiredRoughness.playful,
    this.font = WiredFont.noto,
    this.fontFamilyFallback,
    this._roughness,
    this._fontFamily,
    this._drawConfig,
    this._pen,
  }) : borderColor = borderColor ?? WiredPalette.ink,
       softenBorders = softenBorders ?? (borderColor == null),
       accents = accents == null || accents.isEmpty
           ? WiredColorway.sunny.accents
           : List.unmodifiable(accents);

  /// Clean paper and indigo ink with the default [WiredColorway.sunny]
  /// colours, for either [brightness].
  ///
  /// `WiredThemeData.cuddly(brightness: Brightness.dark)` is skribble's night
  /// theme: paper ink on [WiredPalette.night], with the same vivid marker
  /// and accent glowing on the dark paper.
  factory WiredThemeData.cuddly({
    Brightness brightness = Brightness.light,
    WiredRoughness roughnessLevel = WiredRoughness.playful,
  }) => WiredThemeData.colorway(
    WiredColorway.sunny,
    brightness: brightness,
    roughnessLevel: roughnessLevel,
  );

  /// Clean paper and indigo ink (or paper ink on night) in one of skribble's
  /// [WiredColorway]s.
  ///
  /// ```dart
  /// SkribbleApp(
  ///   wiredTheme: WiredThemeData.colorway(WiredColorway.berry),
  ///   darkWiredTheme: WiredThemeData.colorway(
  ///     WiredColorway.berry,
  ///     brightness: Brightness.dark,
  ///   ),
  ///   home: const Home(),
  /// )
  /// ```
  factory WiredThemeData.colorway(
    WiredColorway colorway, {
    Brightness brightness = Brightness.light,
    WiredRoughness roughnessLevel = WiredRoughness.playful,
  }) {
    final dark = brightness == Brightness.dark;
    return WiredThemeData(
      borderColor: dark ? WiredPalette.paper : WiredPalette.ink,
      softenBorders: true,
      textColor: dark ? WiredPalette.paper : WiredPalette.ink,
      disabledTextColor: dark ? WiredPalette.mutedPaper : WiredPalette.mutedInk,
      errorColor: dark ? WiredPalette.cherryGlow : WiredPalette.cherry,
      fillColor: dark ? WiredPalette.night : WiredPalette.paper,
      markerColor: colorway.markerFor(brightness),
      accentColor: colorway.accentFor(brightness),
      activeColor: colorway.activeFor(brightness),
      accents: colorway.accentsFor(brightness),
      roughnessLevel: roughnessLevel,
    );
  }

  /// Resolved drawing configuration, built once per theme instance.
  ///
  /// Painters replay its random stream before each shape, so sharing one
  /// instance across a subtree stays deterministic.
  late final DrawConfig drawConfig =
      _drawConfig ??
      DrawConfig.build(
        roughness: roughness,
        maxRandomnessOffset: roughnessLevel.maxRandomnessOffset,
        lineWobble: roughnessLevel.lineWobble,
        pen: pen,
      );

  /// The theme used where none is installed: `WiredThemeData()`.
  static final defaultTheme = WiredThemeData();

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WiredThemeData &&
          runtimeType == other.runtimeType &&
          motionEnabled == other.motionEnabled &&
          inkInteraction == other.inkInteraction &&
          borderColor == other.borderColor &&
          softenBorders == other.softenBorders &&
          textColor == other.textColor &&
          disabledTextColor == other.disabledTextColor &&
          errorColor == other.errorColor &&
          fillColor == other.fillColor &&
          washInkColor == other.washInkColor &&
          markerColor == other.markerColor &&
          accentColor == other.accentColor &&
          activeColor == other.activeColor &&
          listEquals(accents, other.accents) &&
          strokeWidth == other.strokeWidth &&
          roughnessLevel == other.roughnessLevel &&
          font == other.font &&
          _roughness == other._roughness &&
          _fontFamily == other._fontFamily &&
          listEquals(fontFamilyFallback, other.fontFamilyFallback) &&
          _drawConfig == other._drawConfig &&
          _pen == other._pen;

  @override
  int get hashCode => Object.hash(
    motionEnabled,
    inkInteraction,
    borderColor,
    softenBorders,
    textColor,
    disabledTextColor,
    errorColor,
    Object.hash(fillColor, washInkColor),
    markerColor,
    accentColor,
    activeColor,
    Object.hashAll(accents),
    strokeWidth,
    roughnessLevel,
    font,
    _roughness,
    _fontFamily,
    fontFamilyFallback == null ? null : Object.hashAll(fontFamilyFallback!),
    _drawConfig,
    _pen,
  );

  /// Returns a copy with the given values replaced.
  ///
  /// Explicit `roughness`, `fontFamily`, `drawConfig`, and `pen` overrides
  /// carry over, including when [roughnessLevel] changes. A null argument
  /// keeps the current value, so a copy cannot clear an override.
  /// Supplying [borderColor] turns off softening unless [softenBorders]
  /// is also set to true.
  WiredThemeData copyWith({
    bool? motionEnabled,
    WiredInkInteraction? inkInteraction,
    Color? borderColor,
    bool? softenBorders,
    Color? textColor,
    Color? disabledTextColor,
    Color? errorColor,
    Color? fillColor,
    Color? washInkColor,
    Color? markerColor,
    Color? accentColor,
    Color? activeColor,
    List<Color>? accents,
    double? strokeWidth,
    DrawConfig? drawConfig,
    double? roughness,
    String? fontFamily,
    WiredRoughness? roughnessLevel,
    WiredFont? font,
    List<String>? fontFamilyFallback,
    RoughPen? pen,
  }) {
    return WiredThemeData(
      motionEnabled: motionEnabled ?? this.motionEnabled,
      inkInteraction: inkInteraction ?? this.inkInteraction,
      borderColor: borderColor ?? this.borderColor,
      softenBorders:
          softenBorders ?? (borderColor == null && this.softenBorders),
      textColor: textColor ?? this.textColor,
      disabledTextColor: disabledTextColor ?? this.disabledTextColor,
      errorColor: errorColor ?? this.errorColor,
      fillColor: fillColor ?? this.fillColor,
      washInkColor: washInkColor ?? this.washInkColor,
      markerColor: markerColor ?? this.markerColor,
      accentColor: accentColor ?? this.accentColor,
      activeColor: activeColor ?? this.activeColor,
      accents: accents ?? this.accents,
      strokeWidth: strokeWidth ?? this.strokeWidth,
      drawConfig: drawConfig ?? _drawConfig,
      roughnessLevel: roughnessLevel ?? this.roughnessLevel,
      font: font ?? this.font,
      fontFamilyFallback: fontFamilyFallback ?? this.fontFamilyFallback,
      roughness: roughness ?? _roughness,
      fontFamily: fontFamily ?? _fontFamily,
      pen: pen ?? _pen,
    );
  }

  /// The wash at [index] in [accents], cycling past the end, so a list of
  /// any length can colour-code its items: `theme.accentAt(i)`.
  ///
  /// Negative indexes count back from the end.
  Color accentAt(int index) => accents[index % accents.length];

  /// The theme's own colour nearest in hue to [color], for a drawing that
  /// needs a yellow sun or a green leaf whatever colourway it is in:
  /// `theme.accentLike(WiredPalette.sunshine)`.
  ///
  /// It looks through [accents], [markerColor], [accentColor], and
  /// [activeColor].
  Color accentLike(Color color) => wiredNearestHue([
    ...accents,
    markerColor,
    accentColor,
    activeColor,
  ], HSVColor.fromColor(color).hue);

  /// A soft tint of [accentAt] for large surfaces: [amount] of the wash mixed
  /// into [fillColor] in the OKLab colour space, the same colour as CSS
  /// `color-mix(in oklab, wash 38%, paper)`.
  ///
  /// Use it for page sections, panels, and banners that should carry colour
  /// without the full wash shouting. Ink stays readable on it in light and
  /// dark themes.
  Color tintAt(int index, {double amount = kSkribbleTintAmount}) =>
      WiredPalette.mix(accentAt(index), fillColor, amount);

  /// The colour a control's [fill] turns while it is pressed. Under a mouse it
  /// goes half way there.
  ///
  /// A coloured fill, such as a button's accent, deepens as if the marker went
  /// over it again. One that is too deep for that already, such as grape, gets
  /// lighter instead, so its label keeps 4.5:1 contrast. Bare paper, the
  /// default, soaks up the [activeColor]: a pale sky in the sunny colourway, a
  /// deeper blue at night. It takes no more than leaves [secondaryTextColor]
  /// easy to read on it.
  ///
  /// Every skribble control uses it. Pass it to `WiredCanvas.washColor` or
  /// `RoughBoxDecoration.washColor` for a control of your own.
  Color pressedColor([Color? fill]) {
    if (fill != null && fill != fillColor) {
      final deeper = WiredPalette.overlap(WiredPalette.overlap(fill));
      return _contrastRatio(onColor(fill), deeper) >= 4.5
          ? deeper
          : WiredPalette.mix(const Color(0xffffffff), fill, .3);
    }
    return _pressedPaper;
  }

  late final Color _pressedPaper = () {
    final night = textColor.computeLuminance() > fillColor.computeLuminance();
    Color soaked(double amount) => night
        ? WiredPalette.nightTint(activeColor, fillColor, amount: amount)
        : WiredPalette.mix(activeColor, fillColor, amount);
    var amount = night ? .42 : .5;
    while (amount > .2 &&
        _contrastRatio(secondaryTextColor, soaked(amount)) < 4.5) {
      amount -= .02;
    }
    return soaked(amount);
  }();

  /// The paper of a field whose value needs putting right: [fillColor] with a
  /// blush of [errorColor], under an outline of [errorColor] itself.
  Color get errorPaper =>
      textColor.computeLuminance() > fillColor.computeLuminance()
      ? WiredPalette.nightTint(errorColor, fillColor, amount: .16)
      : WiredPalette.mix(errorColor, fillColor, .07);

  /// Quiet ink for rules and cards. The line picks up the card's [wash],
  /// or the paper colour when bare. Softened outlines use whichever of
  /// [borderColor] and [fillColor] contrasts more with that surface, except
  /// on night paper, where the rim stays light so a colourful card glows on
  /// the page instead of fraying into it.
  Color surfaceBorderColor([Color? wash]) =>
      _softenedBorder(wash, kSkribbleOutlineSurface);

  Color _softenedBorder(Color? wash, double weight) {
    if (!softenBorders) return borderColor;
    final base = wash == null
        ? fillColor
        : Color.alphaBlend(
            wash.withValues(colorSpace: fillColor.colorSpace),
            fillColor,
          );
    // On night paper a coloured surface keeps a light rim. A darker one would
    // melt into the page and leave the wash looking nibbled at its edges.
    final night = borderColor.computeLuminance() > fillColor.computeLuminance();
    final ink =
        night ||
            _contrastRatio(base, borderColor) >= _contrastRatio(base, fillColor)
        ? borderColor
        : fillColor;
    // A panel glowing on night paper is brighter than the paper of the fields
    // in it, so a rule drawn on it takes more ink to show as well.
    final onPanel = night && wash == null && washInkColor != null;
    return WiredPalette.mix(
      ink,
      base,
      onPanel ? (weight + 1) / 2 - .1 : weight,
    );
  }

  /// A stronger outline for idle controls. Focus and selection keep the
  /// full [borderColor].
  late final Color controlBorderColor = softenBorders
      ? WiredPalette.mix(borderColor, fillColor, kSkribbleOutlineControl)
      : borderColor;

  /// Opaque softened ink for enabled outlined buttons, between [controlBorderColor]
  /// and the full [borderColor] used for focus.
  late final Color outlinedButtonBorderColor = softenBorders
      ? WiredPalette.mix(
          borderColor,
          fillColor,
          kSkribbleOutlineOutlinedButton,
        ).withValues(alpha: 1)
      : borderColor;

  /// Disabled outlines recede to surface ink without dimming the label.
  late final Color disabledBorderColor = _softenedBorder(
    null,
    kSkribbleOutlineDisabled,
  );

  /// Whichever of [textColor] and [fillColor] reads better on [background]:
  /// the colour for a label, icon, or number drawn on a wash. Where
  /// [washInkColor] is set, it stands in for [fillColor].
  Color onColor(Color background) {
    final other = washInkColor ?? fillColor;
    return _contrastRatio(background, textColor) >=
            _contrastRatio(background, other)
        ? textColor
        : other;
  }

  /// This theme with its ink swapped for one that reads on [wash], for
  /// content drawn on a coloured surface such as a card washed with
  /// [accentAt].
  ///
  /// Returns this theme when [textColor] already reads better on [wash] than
  /// [fillColor]: indigo ink on any vivid wash in light themes. On night paper,
  /// where the ink is light, it swaps ink and paper, so text, icons, and
  /// outlines inside a sunshine card turn dark. On a dark panel, such as one
  /// tinted with [WiredPalette.nightTint], the ink stays light and the paper of
  /// the fields and buttons inside takes some of the panel's colour, so they sit
  /// on it instead of looking cut out of it.
  ///
  /// The quieter inks follow: on a deep wash such as grape they darken until
  /// [secondaryTextColor] keeps 5:1 contrast, or as near as the ink itself
  /// comes to it, because thin handwriting reads lighter than it measures.
  WiredThemeData inkOn(Color wash) {
    final other = washInkColor ?? fillColor;
    final onPanel =
        fillColor.computeLuminance() < .2 &&
        wash != fillColor &&
        onColor(wash) == textColor;
    final theme = onPanel
        ? copyWith(
            softenBorders: softenBorders,
            fillColor: WiredPalette.mix(wash, fillColor, .3),
            washInkColor: other,
            disabledTextColor: _legibleOn(wash, disabledTextColor, 4.5),
          )
        : onColor(wash) == textColor
        ? this
        : copyWith(
            borderColor: other,
            softenBorders: softenBorders,
            textColor: other,
            fillColor: textColor,
            washInkColor: textColor,
            disabledTextColor: other.withValues(alpha: 0.7),
            errorColor: _errorOn(textColor),
          );
    for (final strength in const [0.0, .25, .5, .75]) {
      final quiet = strength == 0
          ? theme
          : theme.copyWith(
              softenBorders: softenBorders,
              disabledTextColor: WiredPalette.mix(
                theme.textColor,
                theme.disabledTextColor,
                strength,
              ),
            );
      final caption = Color.alphaBlend(quiet.secondaryTextColor, wash);
      if (_contrastRatio(wash, caption) >= 5) return quiet;
    }
    return theme.copyWith(
      softenBorders: softenBorders,
      disabledTextColor: theme.textColor,
    );
  }

  /// [ink] with as little of [textColor] mixed in as brings it to [least]
  /// contrast on [wash].
  Color _legibleOn(Color wash, Color ink, double least) {
    for (final strength in const [0.0, .15, .3, .45, .6, .75, .9]) {
      final mixed = WiredPalette.mix(textColor, ink, strength);
      if (_contrastRatio(wash, mixed) >= least) return mixed;
    }
    return textColor;
  }

  /// [errorColor] as deep, or as bright, as it needs to be to show on [paper].
  ///
  /// It keeps its hue and strength, so a warning stays red instead of fading
  /// towards the ink.
  Color _errorOn(Color paper) {
    final error = HSLColor.fromColor(errorColor);
    final step = paper.computeLuminance() > .2 ? -.02 : .02;
    var lightness = error.lightness;
    var color = errorColor;
    while (_contrastRatio(paper, color) < 4.5 &&
        lightness + step > 0 &&
        lightness + step < 1) {
      lightness += step;
      color = error.withLightness(lightness).toColor();
    }
    return color;
  }

  /// Quieter ink for writing that supports something else: a caption, a
  /// subtitle, or the label of a tab that is not selected.
  ///
  /// It sits halfway between [textColor] and [disabledTextColor], so it stays
  /// easy to read and never looks switched off.
  late final Color secondaryTextColor = WiredPalette.mix(
    disabledTextColor,
    textColor,
    .5,
  );

  /// The ink for the label of a choice that is not picked, such as an idle
  /// chip or segment.
  ///
  /// It is [textColor] by day. White ink on night paper glows, so it reads a
  /// step heavier than the same pen by day; there an idle label steps back to
  /// [secondaryTextColor], and the picked one still looks the boldest.
  Color get idleLabelColor =>
      textColor.computeLuminance() > fillColor.computeLuminance()
      ? secondaryTextColor
      : textColor;

  /// The ink for labels and icons on [markerColor].
  Color get onMarkerColor => onColor(markerColor);

  /// The ink for labels and icons on [accentColor].
  Color get onAccentColor => onColor(accentColor);

  /// The ink for marks drawn on [activeColor], such as a switch thumb.
  Color get onActiveColor => onColor(activeColor);

  /// Space required by a divider's pen, wobble, and anti-aliased edges.
  double get inkExtent =>
      strokeWidth * drawConfig.pen.reach * 2 +
      2 +
      drawConfig.maxRandomnessOffset * drawConfig.roughness * 2;

  /// The veil drawn over the page while a dialog, a sheet, or a menu is open.
  ///
  /// It is thin enough for the colours of the page to show through. By day it
  /// is a livelier shade of the theme's own ink, so the page turns to dusk
  /// rather than grey. At night it is the paper itself, a shade deeper.
  late final Color scrimColor = switch (HSLColor.fromColor(textColor)) {
    _ when textColor.computeLuminance() > fillColor.computeLuminance() =>
      WiredPalette.mix(
        fillColor,
        const Color(0xff000000),
        .5,
      ).withValues(alpha: .5),
    final ink =>
      ink
          .withSaturation(math.min(1, ink.saturation * 1.5))
          .withLightness(math.max(ink.lightness, .3))
          .toColor()
          .withValues(alpha: .36),
  };

  /// The page behind surfaces: light paper softly lifted toward white, or
  /// dark paper as it is.
  ///
  /// Dark paper is never lifted: mixing white into the night greys it out,
  /// and the vivid washes glow best against the deep colour itself.
  Color get paperBackgroundColor => fillColor.computeLuminance() < 0.5
      ? fillColor
      : Color.alphaBlend(fillColor.withValues(alpha: 0.92), Colors.white);

  /// Builds a Material [ColorScheme] from skribble theme colors.
  ColorScheme toColorScheme({Brightness brightness = Brightness.light}) {
    final base = ColorScheme.fromSeed(
      seedColor: borderColor,
      brightness: brightness,
      surface: fillColor,
    );

    return base.copyWith(
      primary: borderColor,
      onPrimary: _bestContrastingColor(borderColor),
      secondary: textColor,
      onSecondary: _bestContrastingColor(textColor),
      primaryContainer: markerColor,
      onPrimaryContainer: onMarkerColor,
      secondaryContainer: markerColor,
      onSecondaryContainer: onMarkerColor,
      tertiary: accentColor,
      onTertiary: onAccentColor,
      tertiaryContainer: accentColor,
      onTertiaryContainer: onAccentColor,
      surface: fillColor,
      onSurface: textColor,
      onSurfaceVariant: disabledTextColor,
      error: errorColor,
      onError: _bestContrastingColor(errorColor),
      outline: borderColor.withValues(alpha: 0.7),
      surfaceTint: borderColor,
      shadow: borderColor.withValues(alpha: 0.12),
    );
  }

  /// [theme] with [tracking] on every style that doesn't set its own.
  static TextTheme _withTracking(TextTheme theme, double tracking) {
    TextStyle track(TextStyle? style) => (style ?? const TextStyle()).copyWith(
      letterSpacing: style?.letterSpacing ?? tracking,
    );
    return TextTheme(
      displayLarge: track(theme.displayLarge),
      displayMedium: track(theme.displayMedium),
      displaySmall: track(theme.displaySmall),
      headlineLarge: track(theme.headlineLarge),
      headlineMedium: track(theme.headlineMedium),
      headlineSmall: track(theme.headlineSmall),
      titleLarge: track(theme.titleLarge),
      titleMedium: track(theme.titleMedium),
      titleSmall: track(theme.titleSmall),
      bodyLarge: track(theme.bodyLarge),
      bodyMedium: track(theme.bodyMedium),
      bodySmall: track(theme.bodySmall),
      labelLarge: track(theme.labelLarge),
      labelMedium: track(theme.labelMedium),
      labelSmall: track(theme.labelSmall),
    );
  }

  /// Builds a Material [ThemeData] aligned with the active skribble palette.
  ThemeData toThemeData({
    Brightness brightness = Brightness.light,
    bool useMaterial3 = true,
    TextTheme? textTheme,
  }) {
    final colorScheme = toColorScheme(brightness: brightness);
    final baseTextTheme =
        textTheme ??
        ThemeData(brightness: brightness, useMaterial3: useMaterial3).textTheme;
    final themedTextTheme = baseTextTheme
        .apply(
          fontFamily: qualifiedFontFamily,
          fontFamilyFallback: fontFamilyFallback,
        )
        .apply(bodyColor: textColor, displayColor: textColor);

    return ThemeData(
      brightness: brightness,
      useMaterial3: useMaterial3,
      colorScheme: colorScheme,
      fontFamily: qualifiedFontFamily,
      fontFamilyFallback: fontFamilyFallback,
      scaffoldBackgroundColor: paperBackgroundColor,
      canvasColor: fillColor,
      dividerColor: surfaceBorderColor(),
      // The Noto hands are lettered with room of their own, so Material's
      // extra tracking would set them too loose to read as words.
      textTheme: fontPackage == null
          ? themedTextTheme
          : _withTracking(themedTextTheme, -.2),
      iconTheme: IconThemeData(color: textColor),
      primaryIconTheme: IconThemeData(color: colorScheme.onPrimary),
      appBarTheme: AppBarTheme(
        backgroundColor: paperBackgroundColor,
        foregroundColor: textColor,
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        color: fillColor,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: fillColor,
        modalBarrierColor: scrimColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: fillColor,
        barrierColor: scrimColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      dividerTheme: DividerThemeData(
        color: surfaceBorderColor(),
        thickness: surfaceStrokeWidth,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: fillColor,
        contentTextStyle: TextStyle(
          color: textColor,
          fontFamily: qualifiedFontFamily,
          fontFamilyFallback: fontFamilyFallback,
        ),
        actionTextColor: borderColor,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: fillColor,
        // As tall as a WiredInput.
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
        // Labels and hints in the theme's secondary ink, which keeps 4.5:1
        // on the paper in light and dark themes.
        labelStyle: TextStyle(color: disabledTextColor),
        hintStyle: TextStyle(color: disabledTextColor),
        floatingLabelStyle: TextStyle(color: textColor),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(kSkribbleRadiusInput),
          borderSide: BorderSide(
            color: controlBorderColor,
            width: controlStrokeWidth,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(kSkribbleRadiusInput),
          borderSide: BorderSide(
            color: controlBorderColor,
            width: controlStrokeWidth,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(kSkribbleRadiusInput),
          borderSide: BorderSide(color: borderColor, width: strokeWidth),
        ),
      ),
    );
  }
}

double _contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return la > lb ? (la + 0.05) / (lb + 0.05) : (lb + 0.05) / (la + 0.05);
}

Color _bestContrastingColor(Color color) {
  return ThemeData.estimateBrightnessForColor(color) == Brightness.dark
      ? Colors.white
      : Colors.black;
}

/// Cascades geometry, ink colors, and typography to descendant Wired widgets,
/// and keeps the surrounding Material text styles in sync.
///
/// Use `SkribbleApp` at the app root for a widgets-only tree, or
/// `WiredMaterialApp` when the app already depends on Material. A nested
/// [WiredTheme] can override a section; use
/// `WiredTheme.of(context).copyWith(roughnessLevel: ...)` to
/// retain the surrounding palette. Explicit font and geometry overrides are
/// preserved by `copyWith`, including when changing levels.
///
/// Material sync is the only reason this widget imports `material.dart`. For a
/// boundary that does not touch Material, use [WiredThemeScope]; `WiredTheme`
/// builds on it.
class WiredTheme extends HookWidget {
  /// Creates a theme boundary without rebuilding its child's local state.
  const WiredTheme({super.key, required this.data, required this.child});

  /// The resolved theme for this subtree.
  final WiredThemeData data;

  /// The subtree that inherits this theme.
  final Widget child;

  /// Returns the nearest Wired theme, or the playful default.
  ///
  /// Finds a [WiredThemeScope] as well as a [WiredTheme], so widgets keep
  /// working in a widgets-only shell such as `SkribbleApp`.
  static WiredThemeData of(BuildContext context) => WiredThemeScope.of(context);

  /// Returns the nearest Wired theme, or null when none is installed.
  static WiredThemeData? maybeOf(BuildContext context) =>
      WiredThemeScope.maybeOf(context);

  @override
  Widget build(BuildContext context) {
    // The compatibility bridge updates Material text styles as well as plain
    // Text, so local font overrides reach existing Material-backed controls.
    final parent = Theme.of(context);
    TextTheme apply(TextTheme value) => value.apply(
      fontFamily: data.qualifiedFontFamily,
      fontFamilyFallback: data.fontFamilyFallback,
      bodyColor: data.textColor,
      displayColor: data.textColor,
    );
    return WiredThemeScope(
      data: data,
      child: Theme(
        data: parent.copyWith(
          textTheme: apply(parent.textTheme),
          primaryTextTheme: apply(parent.primaryTextTheme),
        ),
        child: child,
      ),
    );
  }
}
