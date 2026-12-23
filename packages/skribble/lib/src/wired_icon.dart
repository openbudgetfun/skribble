import 'dart:collection';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'generated/skribble_glyphs.g.dart';
import 'rough/skribble_rough.dart';
import 'wired_icon_registry.dart';
import 'wired_svg_icon_data.dart';
import 'wired_svg_icon_painter.dart';
import 'wired_theme.dart';

/// The theme stroke width icons are designed against. A theme with a wider
/// pen draws proportionally bolder icons.
const double _referenceInkWidth = 2.4;

/// How many distinct icon geometries to keep prepared for reuse.
const int _kIconGeometryCacheCapacity = 256;

/// How many distinct colour-bound icon painters to keep prepared for reuse.
const int _kIconPainterCacheCapacity = 512;

/// How many derived icon `DrawConfig` instances to cache per `(theme, size)`.
const int _kIconConfigCacheCapacity = 64;

final LinkedHashMap<_IconGeometryKey, WiredSvgIconGeometry> _iconGeometryCache =
    LinkedHashMap<_IconGeometryKey, WiredSvgIconGeometry>();

final LinkedHashMap<_IconPainterKey, WiredSvgPainterEntry> _iconPainterCache =
    LinkedHashMap<_IconPainterKey, WiredSvgPainterEntry>();

final LinkedHashMap<(DrawConfig, double), DrawConfig> _iconConfigCache =
    LinkedHashMap<(DrawConfig, double), DrawConfig>();

/// One prepared painter plus the generation counter at its creation.
///
/// The counter exists so tests can assert that equal-valued icon data reuses
/// a cached painter instead of preparing a new one.
final class WiredSvgPainterEntry {
  /// Wraps [painter] and stamps it with the [generation] number.
  WiredSvgPainterEntry(this.painter, this.generation);

  /// The prepared painter shared by every icon with the same inputs.
  final WiredSvgIconPainter painter;

  /// The value of [debugIconPainterGenerations] when the underlying geometry
  /// was prepared.
  final int generation;
}

int _iconPainterGenerations = 0;

/// How many distinct icon geometries the cache has prepared since the last
/// [debugResetIconPainterCacheStats], for cache regression tests.
///
/// Changing only `color` or `markerColor` reuses cached geometry and does not
/// increment this counter.
@visibleForTesting
int get debugIconPainterGenerations => _iconPainterGenerations;

/// Returns the painter-generation counters and caches to zero. Test-only.
@visibleForTesting
void debugResetIconPainterCacheStats() {
  _iconGeometryCache.clear();
  _iconPainterCache.clear();
  _iconConfigCache.clear();
  _iconPainterGenerations = 0;
}

/// Colour-independent inputs an icon's wavered geometry and pen outlines
/// depend on.
typedef _IconGeometryKey = (
  WiredSvgIconData data,
  double size,
  bool flip,
  WiredIconFillStyle fillStyle,
  double weight,
  DrawConfig drawConfig,
  double hachureGap,
  double hachureAngle,
);

/// Full inputs a [WiredSvgIconPainter] depends on, including ambient colours.
typedef _IconPainterKey = (
  _IconGeometryKey geometryKey,
  Color color,
  Color? markerColor,
);

/// Returns a painter for the given inputs, reusing cached geometry across
/// colour changes and returning the exact same painter when all inputs match.
WiredSvgIconPainter _iconPainter(
  _IconGeometryKey geometryKey,
  Color color,
  Color? markerColor,
) {
  final painterKey = (geometryKey, color, markerColor);
  final cachedPainter = _iconPainterCache.remove(painterKey);
  if (cachedPainter != null) {
    _iconPainterCache[painterKey] = cachedPainter;
    return cachedPainter.painter;
  }

  var geometry = _iconGeometryCache.remove(geometryKey);
  final int generation;
  if (geometry == null) {
    final (
      data,
      size,
      flip,
      fillStyle,
      weight,
      drawConfig,
      hachureGap,
      hachureAngle,
    ) = geometryKey;
    geometry = WiredSvgIconGeometry(
      primitives: prepareIconPrimitives(data, size, flip: flip),
      fillStyle: fillStyle,
      weight: weight,
      drawConfig: drawConfig,
      hachureGap: hachureGap,
      hachureAngle: hachureAngle,
    );
    generation = _iconPainterGenerations++;
  } else {
    generation = _iconPainterGenerations;
  }
  _iconGeometryCache[geometryKey] = geometry;
  if (_iconGeometryCache.length > _kIconGeometryCacheCapacity) {
    _iconGeometryCache.remove(_iconGeometryCache.keys.first);
  }

  final painter = WiredSvgIconPainter(
    primitives: geometry.primitives,
    geometry: geometry,
    color: color,
    fillStyle: geometry.fillStyle,
    markerColor: markerColor,
    weight: geometry.weight,
    drawConfig: geometry.drawConfig,
    hachureGap: geometry.hachureGap,
    hachureAngle: geometry.hachureAngle,
  );
  _iconPainterCache[painterKey] = WiredSvgPainterEntry(painter, generation);
  if (_iconPainterCache.length > _kIconPainterCacheCapacity) {
    _iconPainterCache.remove(_iconPainterCache.keys.first);
  }
  return painter;
}

/// Renders hand-drawn icon geometry with the theme's pen.
///
/// Strokes in the source artwork (Lucide and the curated set) are inked by
/// the theme's `RoughPen`, so they taper and swell like the rest of the
/// interface. Silhouettes in the ambient colour (Material, Boxicons, brand
/// sets) are filled according to [fillStyle].
///
/// [weight] follows Flutter's icon weight scale from 100 to 700 and defaults
/// to [IconThemeData.weight], or 400 when no theme sets one. It applies to
/// every set: strokes are inked thinner or bolder, and silhouettes grow or
/// shrink evenly along their edges. Icon ink also follows the theme's
/// `strokeWidth`, in proportion to 2.4: the default fine pen draws icons a
/// little lighter than that, and a wider pen draws them bolder, so one
/// setting controls the weight of borders and icons together.
class WiredSvgIcon extends HookWidget {
  /// Creates an icon from precomputed geometry.
  const WiredSvgIcon({
    super.key,
    required this.data,
    this.size,
    this.color,
    this.weight,
    this.semanticLabel,
    this.fillStyle = WiredIconFillStyle.marker,
    this.markerColor,
    this.drawConfig,
    this.flipHorizontally = false,
    this.hachureGap = 2.25,
    this.hachureAngle = 320,
  });

  /// The icon geometry.
  final WiredSvgIconData data;

  /// Size in logical pixels, falling back to [IconThemeData.size] or 24.
  final double? size;

  /// Ambient colour, falling back to [IconThemeData.color] or the theme's
  /// text colour. Artwork with its own colours keeps them.
  final Color? color;

  /// Pen weight from 100 (thin) to 700 (bold), 400 being normal.
  ///
  /// Falls back to [IconThemeData.weight], then 400.
  final double? weight;

  /// Accessible description. Icons without one add nothing to semantics.
  final String? semanticLabel;

  /// How ambient silhouettes are filled. Stroke artwork ignores it.
  final WiredIconFillStyle fillStyle;

  /// The colour [WiredIconFillStyle.marker] colours the silhouette in with,
  /// such as the theme's `markerColor` or `theme.accentAt(i)`. The outline
  /// stays in the icon's ink.
  ///
  /// Null colours in with a translucent stroke of the icon's own ink. Other
  /// fill styles ignore it.
  final Color? markerColor;

  /// Overrides theme-driven wavering and pen. Zero roughness paints the
  /// source geometry with only the pen's taper.
  final DrawConfig? drawConfig;

  /// Mirrors the icon, for directional icons in right-to-left layouts.
  final bool flipHorizontally;

  /// <!-- {=dartHachureGap|trim|linePrefix:"  /// "} -->
  /// Distance between hachure strokes, in logical pixels.
  /// <!-- {/dartHachureGap} -->
  final double hachureGap;

  /// <!-- {=dartHachureAngle|trim|linePrefix:"  /// "} -->
  /// Angle of hachure strokes, in degrees.
  /// <!-- {/dartHachureAngle} -->
  final double hachureAngle;

  @override
  Widget build(BuildContext context) {
    final iconTheme = IconTheme.of(context);
    final wiredTheme = WiredTheme.of(context);
    final effectiveSize = size ?? iconTheme.size ?? 24;
    final effectiveColor = color ?? iconTheme.color ?? wiredTheme.textColor;
    final effectiveWeight =
        wiredIconWeightFactor(weight ?? iconTheme.weight ?? 400) *
        wiredTheme.strokeWidth /
        _referenceInkWidth;
    final effectiveDrawConfig =
        drawConfig ?? _iconDrawConfig(wiredTheme, effectiveSize);

    // The shared geometry cache keeps wavered contours and pen outlines across
    // colour changes and scrolled-away items, and the painter cache returns
    // the exact same CustomPainter when all inputs match.
    final painter = _iconPainter(
      (
        data,
        effectiveSize,
        flipHorizontally,
        fillStyle,
        effectiveWeight,
        effectiveDrawConfig,
        hachureGap,
        hachureAngle,
      ),
      effectiveColor,
      markerColor,
    );

    // Like Flutter's Icon, the drawing is centred in its square when a parent
    // forces a larger box, while staying effectiveSize × effectiveSize under
    // loose constraints — without allocating a separate GPU RepaintBoundary
    // layer for every small static icon.
    Widget child = Center(
      widthFactor: 1,
      heightFactor: 1,
      child: SizedBox.square(
        dimension: effectiveSize,
        child: CustomPaint(painter: painter),
      ),
    );

    // A plain label, as Icon gives: an image flag would merge into any
    // ancestor that merges its descendants and turn a whole card or button
    // into one image for assistive technology.
    if (semanticLabel case final label? when label.isNotEmpty) {
      child = Semantics(
        label: label,
        child: ExcludeSemantics(child: child),
      );
    }

    return child;
  }

  // Small silhouettes need more separation between the theme levels than
  // borders do. Gentle keeps the original amplitude; local wobble increases
  // it for Playful and Expressive. An explicit icon config bypasses this.
  static DrawConfig _iconDrawConfig(WiredThemeData theme, double size) {
    final config = theme.drawConfig;
    final key = (config, size);
    final cached = _iconConfigCache.remove(key);
    if (cached != null) {
      _iconConfigCache[key] = cached;
      return cached;
    }
    final built = DrawConfig.build(
      maxRandomnessOffset:
          config.maxRandomnessOffset *
          (1 + 1.5 * config.lineWobble) *
          math.min(2.0, size / 24),
      roughness: config.roughness,
      lineWobble: config.lineWobble,
      bowing: 0.8,
      curveFitting: 0.9,
      curveTightness: 0,
      curveStepCount: 8,
      seed: config.seed,
      pen: config.pen,
    );
    _iconConfigCache[key] = built;
    if (_iconConfigCache.length > _kIconConfigCacheCapacity) {
      _iconConfigCache.remove(_iconConfigCache.keys.first);
    }
    return built;
  }
}

/// Renders a hand-drawn version of a Flutter [IconData].
///
/// Material icons that are line drawings already (arrows, chevrons, a tick, and
/// the outlined home, search, mail, and so on) are drawn with the matching
/// `SkribbleGlyphs`: one stroke of the pen for each line, whichever catalog is
/// registered. Everything else, and any icon given a sketched [fillStyle] or a
/// [markerColor] of its own, is resolved through the registered icon catalog
/// (see `registerSkribbleIcons`).
///
/// Without a catalog, the solid versions of those icons take the glyphs too,
/// and anything else falls back to Flutter's [Icon] so the interface stays
/// usable.
///
/// See [WiredSvgIcon] for [weight] and [fillStyle].
class WiredIcon extends StatelessWidget {
  /// Creates a hand-drawn icon for [icon].
  const WiredIcon({
    super.key,
    required this.icon,
    this.size,
    this.color,
    this.weight,
    this.semanticLabel,
    this.fillStyle = WiredIconFillStyle.marker,
    this.markerColor,
    this.drawConfig,
    this.hachureGap = 2.25,
    this.hachureAngle = 320,
  });

  /// The icon to draw.
  final IconData icon;

  /// Size in logical pixels, falling back to [IconThemeData.size] or 24.
  final double? size;

  /// Ambient colour, falling back to [IconThemeData.color] or the theme's
  /// text colour.
  final Color? color;

  /// Pen weight from 100 (thin) to 700 (bold), 400 being normal.
  final double? weight;

  /// Accessible description. Icons without one add nothing to semantics.
  final String? semanticLabel;

  /// How ambient silhouettes are filled. Stroke artwork ignores it.
  final WiredIconFillStyle fillStyle;

  /// The colour [WiredIconFillStyle.marker] colours the silhouette in with,
  /// such as the theme's `markerColor` or `theme.accentAt(i)`. The outline
  /// stays in the icon's ink.
  ///
  /// Null colours in with a translucent stroke of the icon's own ink. Other
  /// fill styles ignore it.
  final Color? markerColor;

  /// Overrides theme-driven wavering and pen.
  final DrawConfig? drawConfig;

  /// <!-- {=dartHachureGap|trim|linePrefix:"  /// "} -->
  /// Distance between hachure strokes, in logical pixels.
  /// <!-- {/dartHachureGap} -->
  final double hachureGap;

  /// <!-- {=dartHachureAngle|trim|linePrefix:"  /// "} -->
  /// Angle of hachure strokes, in degrees.
  /// <!-- {/dartHachureAngle} -->
  final double hachureAngle;

  @override
  Widget build(BuildContext context) {
    final material = icon.fontFamily == 'MaterialIcons';
    final line = material ? kSkribbleGlyphLines[icon.codePoint] : null;
    // A catalog traces both edges of a line, which doubles it. Only its
    // silhouettes can be coloured in, though.
    final plain =
        markerColor == null &&
        (fillStyle == WiredIconFillStyle.marker ||
            fillStyle == WiredIconFillStyle.solid);
    final data =
        (plain ? line : null) ??
        lookupMaterialRoughIcon(icon) ??
        line ??
        (material ? kSkribbleGlyphMaterialFallbacks[icon.codePoint] : null);
    if (data == null) {
      return Icon(
        icon,
        size: size,
        color: color,
        weight: weight,
        semanticLabel: semanticLabel,
      );
    }

    return WiredSvgIcon(
      data: data,
      size: size,
      color: color,
      weight: weight,
      semanticLabel: semanticLabel,
      fillStyle: fillStyle,
      markerColor: markerColor,
      drawConfig: drawConfig,
      flipHorizontally:
          icon.matchTextDirection &&
          Directionality.of(context) == TextDirection.rtl,
      hachureGap: hachureGap,
      hachureAngle: hachureAngle,
    );
  }
}

/// Returns precomputed hand-drawn geometry for [icon], or `null` when no
/// icon-set package has registered a catalog covering it.
///
/// Importing an icon-set package (for example `package:skribble_icons_material`)
/// and calling its registration function installs the catalog. Without one,
/// [WiredIcon] falls back to Flutter's regular [Icon] widget, which renders the
/// font glyph. Identifier lookups live with each catalog instead, because only
/// the owning package knows its own names.
WiredSvgIconData? lookupMaterialRoughIcon(IconData icon) {
  return wiredIconCatalog?.resolve(icon);
}

/// Returns the font-backed [IconData] for a catalog [identifier], or `null`
/// when no catalog is registered or none ships the name.
///
/// The bundled catalogs generate an icon font whose codepoints match their
/// geometry map, so this is the glyph-rendering counterpart to
/// [lookupMaterialRoughIconByIdentifier]. The name is kept for compatibility
/// with earlier releases, when only the Material catalog existed.
IconData? lookupMaterialRoughFontIcon(String identifier) =>
    wiredIconCatalog?.resolveFontIcon(identifier);

/// Returns precomputed hand-drawn geometry for a catalog [identifier] such as
/// `'search'`, or `null` when no catalog is registered or none ships the name.
///
/// This searches whichever catalog was registered, so it stays useful to code
/// that should not care which icon set is loaded.
WiredSvgIconData? lookupMaterialRoughIconByIdentifier(String identifier) {
  return wiredIconCatalog?.resolveByIdentifier(identifier);
}
