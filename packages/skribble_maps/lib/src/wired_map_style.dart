import 'package:flutter/widgets.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_maps/src/map_lettering.dart';
import 'package:skribble_maps/src/wired_basemap.dart';

/// A MapLibre style source with the small amount of chrome styling that
/// skribble owns.
@immutable
class WiredMapStyle {
  /// Creates a MapLibre-backed map style.
  ///
  /// [styleString] accepts the same URL, asset path, file path, or raw JSON as
  /// MapLibre's `styleString` option.
  const WiredMapStyle({
    required this.styleString,
    this.attributionButtonColor,
  });

  /// A map in the colours of [theme]: mint parks, sky-blue water, and streets
  /// drawn as strips of paper between two pen lines, or the same town under
  /// a deep indigo night when the theme is dark.
  ///
  /// It is the style a `WiredMap` draws when it is given none. The colours
  /// come from the theme's own washes, so each colourway has its own map.
  ///
  /// [tiles] is the TileJSON URL of any vector tiles in the
  /// [OpenMapTiles schema](https://openmaptiles.org/schema/). It defaults to
  /// OpenFreeMap's public service, which is keyless and has no availability
  /// guarantee. Point it at your own infrastructure in production.
  ///
  /// Names are lettered in skribble Noto on the web, when [theme] uses it.
  /// Elsewhere they use the Noto Sans it is drawn from, because MapLibre can
  /// only letter a map from a glyph server there. [glyphs] is the URL of that
  /// server, which needs Noto Sans in regular, bold, and italic. It defaults
  /// to OpenFreeMap's too, and is used on every platform when you set it.
  ///
  /// The style is written out once per call, so keep the result instead of
  /// calling this in every build.
  factory WiredMapStyle.themed(
    WiredThemeData theme, {
    String tiles = 'https://tiles.openfreemap.org/planet',
    String? glyphs,
  }) => WiredMapStyle(
    styleString: wiredBasemapStyle(
      theme,
      tiles: tiles,
      glyphs: canLetterMaps && theme.fontFamily == skribbleFontFamily
          ? glyphs
          : glyphs ?? _servedGlyphs,
    ),
    attributionButtonColor: theme.textColor,
  );

  static const _servedGlyphs =
      'https://tiles.openfreemap.org/fonts/{fontstack}/{range}.pbf';

  /// A MapLibre style URL, asset path, file path, or raw style JSON.
  final String styleString;

  /// The native attribution button tint where the MapLibre platform supports
  /// it.
  final Color? attributionButtonColor;

  /// OpenFreeMap's quiet, high-contrast Positron style.
  ///
  /// The public OpenFreeMap service is keyless but has no availability
  /// guarantee. Supply a different [styleString] for production infrastructure
  /// with an explicit service agreement.
  static const positron = WiredMapStyle(
    styleString: 'https://tiles.openfreemap.org/styles/positron',
    attributionButtonColor: Color(0xFF34332F),
  );

  /// OpenFreeMap's fuller-colour Liberty style.
  static const liberty = WiredMapStyle(
    styleString: 'https://tiles.openfreemap.org/styles/liberty',
    attributionButtonColor: Color(0xFF34332F),
  );

  /// OpenFreeMap's dark style.
  static const dark = WiredMapStyle(
    styleString: 'https://tiles.openfreemap.org/styles/dark',
    attributionButtonColor: Color(0xFFF4F0E7),
  );

  /// The quiet, grey paper basemap, for a map that should stay behind busy data.
  static const WiredMapStyle paper = positron;

  /// The quiet low-light basemap.
  static const WiredMapStyle night = dark;

  /// Returns a style with selected values replaced.
  WiredMapStyle copyWith({
    String? styleString,
    Color? attributionButtonColor,
  }) {
    return WiredMapStyle(
      styleString: styleString ?? this.styleString,
      attributionButtonColor:
          attributionButtonColor ?? this.attributionButtonColor,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is WiredMapStyle &&
        other.styleString == styleString &&
        other.attributionButtonColor == attributionButtonColor;
  }

  @override
  int get hashCode => Object.hash(styleString, attributionButtonColor);
}
