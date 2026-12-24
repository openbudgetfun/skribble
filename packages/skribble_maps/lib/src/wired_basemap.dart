import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_maps/src/map_lettering.dart';

/// Writes the MapLibre style that `WiredMapStyle.themed` draws a map with.
///
/// The style reads vector tiles in the OpenMapTiles schema from [tiles] and
/// takes every colour from [theme], so parks, water, and roads belong to the
/// same colourway as the page around the map.
///
/// Names use the Noto Sans that [glyphs] serves. Without it they are drawn
/// with the fonts of the page, in the faces `loadMapLettering` adds to it.
String wiredBasemapStyle(
  WiredThemeData theme, {
  required String tiles,
  String? glyphs,
}) => jsonEncode(
  _Basemap(
    _BasemapInk(theme),
    glyphs == null ? MapLettering.page : MapLettering.served,
  ).style(tiles: tiles, glyphs: glyphs),
);

/// The colours of a basemap, from the theme's own washes.
class _BasemapInk {
  _BasemapInk(WiredThemeData theme)
    : _theme = theme,
      paper = theme.fillColor,
      ink = theme.textColor,
      night =
          theme.textColor.computeLuminance() >
          theme.fillColor.computeLuminance();

  final WiredThemeData _theme;

  /// What the map is drawn on, and the halo that lifts a name off it.
  final Color paper;

  /// The ink of names.
  final Color ink;

  /// Whether the paper is dark.
  final bool night;

  /// The theme's wash nearest to [wash], mixed into the paper: [day] of it on
  /// white paper, and [dark] of it, kept colourful, at night.
  Color wash(Color wash, {required double day, required double dark}) => night
      ? WiredPalette.nightTint(_theme.accentLike(wash), paper, amount: dark)
      : WiredPalette.mix(_theme.accentLike(wash), paper, day);

  /// The ink thinned with paper, for lines that must not shout.
  Color line({required double day, required double dark}) =>
      WiredPalette.mix(ink, paper, night ? dark : day);

  late final Color land = wash(WiredPalette.mint, day: .1, dark: 0);
  late final Color town = night
      ? line(day: 0, dark: .05)
      : WiredPalette.mix(_theme.accentLike(WiredPalette.grape), paper, .06);
  late final Color grass = wash(WiredPalette.mint, day: .42, dark: .3);
  late final Color wood = wash(WiredPalette.mint, day: .62, dark: .4);
  late final Color grassLine = wash(WiredPalette.mint, day: .95, dark: .62);
  late final Color water = wash(WiredPalette.sky, day: .55, dark: .34);
  late final Color waterLine = wash(WiredPalette.sky, day: 1, dark: .66);
  late final Color sand = wash(WiredPalette.sunshine, day: .4, dark: .16);
  late final Color field = wash(WiredPalette.mint, day: .2, dark: .1);
  late final Color ice = wash(WiredPalette.sky, day: .16, dark: .12);
  late final Color school = wash(WiredPalette.sunshine, day: .3, dark: .2);
  late final Color hospital = wash(WiredPalette.bubblegum, day: .26, dark: .2);

  /// The paint pots of a street of houses. Orange is left out at night, when
  /// it is a dull red.
  late final List<Color> _houses = [
    WiredPalette.grape,
    WiredPalette.bubblegum,
    if (night) WiredPalette.grape else WiredPalette.tangerine,
    WiredPalette.grape,
    WiredPalette.sunshine,
  ];
  late final List<Color> buildings = [
    for (final house in _houses) wash(house, day: .3, dark: .26),
  ];
  late final List<Color> buildingLines = [
    for (final house in _houses) wash(house, day: .7, dark: .5),
  ];
  // Lamplight: streets are lavender at night, so they stand off the houses.
  late final Color street = night
      ? WiredPalette.mix(
          WiredPalette.mix(ink, _theme.accentLike(WiredPalette.grape), .45),
          paper,
          .38,
        )
      : paper;
  late final Color streetLine = line(day: .34, dark: .5);
  late final Color avenue = night
      ? _theme.accentLike(WiredPalette.sunshine)
      : wash(WiredPalette.sunshine, day: .6, dark: 0);
  late final Color avenueName = night ? _theme.onColor(avenue) : ink;
  // A dark orange is brown, so the widest roads are pink at night.
  late final Color motorway = wash(
    night ? WiredPalette.bubblegum : WiredPalette.tangerine,
    day: .8,
    dark: .5,
  );

  /// What a dot on the map stands for, by the washes of skribble's map pins.
  late final Map<Color, List<String>> places = {
    _theme.accentLike(WiredPalette.tangerine): [
      'cafe',
      'restaurant',
      'fast_food',
      'bar',
      'beer',
      'bakery',
      'ice_cream',
    ],
    _theme.accentLike(WiredPalette.mint): ['shop', 'grocery', 'clothing_store'],
    _theme.accentLike(WiredPalette.grape): [
      'museum',
      'art_gallery',
      'library',
      'theatre',
      'cinema',
      'music',
    ],
    _theme.accentLike(WiredPalette.sky): ['railway', 'bus', 'ferry_terminal'],
    _theme.accentLike(WiredPalette.bubblegum): ['hospital', 'pharmacy'],
  };

  late final Color otherPlace = _theme.accentLike(WiredPalette.sunshine);
  late final Color path = line(day: .52, dark: .56);
  late final Color quietName = line(day: .86, dark: .88);
  late final Color waterName = night
      ? line(day: 0, dark: .84)
      : WiredPalette.mix(ink, _theme.accentLike(WiredPalette.sky), .72);
  late final Color parkName = night
      ? line(day: 0, dark: .84)
      : WiredPalette.mix(ink, _theme.accentLike(WiredPalette.mint), .72);
}

/// The layers of a basemap, from the ground up.
class _Basemap {
  const _Basemap(this.colors, this.lettering);

  final _BasemapInk colors;
  final MapLettering lettering;

  static const _source = 'openmaptiles';

  Map<String, Object> style({required String tiles, String? glyphs}) => {
    'version': 8,
    'name': colors.night ? 'skribble night' : 'skribble',
    'sources': {
      _source: {'type': 'vector', 'url': tiles},
    },
    'glyphs': ?glyphs,
    'layers': [
      {
        'id': 'land',
        'type': 'background',
        'paint': {'background-color': _hex(colors.land)},
      },
      ..._ground,
      ..._water,
      ..._buildings,
      ..._roads,
      ..._borders,
      ..._names,
    ],
  };

  List<Map<String, Object>> get _ground => [
    _fill(
      'town',
      'landuse',
      colors.town,
      where: _is(['residential', 'suburb', 'neighbourhood']),
    ),
    _fill('ice', 'landcover', colors.ice, where: _is(['ice'])),
    _fill('sand', 'landcover', colors.sand, where: _is(['sand'])),
    _fill('field', 'landcover', colors.field, where: _is(['farmland'])),
    _fill('grass', 'landcover', colors.grass, where: _is(['grass'])),
    _fill('wood', 'landcover', colors.wood, where: _is(['wood'])),
    _fill('park', 'park', colors.grass),
    _fill(
      'garden',
      'landuse',
      colors.grass,
      where: _is(['cemetery', 'pitch', 'playground', 'zoo']),
    ),
    _fill(
      'school',
      'landuse',
      colors.school,
      where: _is(['school', 'university', 'college', 'kindergarten']),
    ),
    _fill('hospital', 'landuse', colors.hospital, where: _is(['hospital'])),
    _line('park-line', 'park', colors.grassLine, _grow({12: .6, 16: 1.6})),
    _line(
      'park-tufts',
      'park',
      colors.grassLine,
      _grow({13: .5, 16: 1.2}),
      from: 13,
      inset: 4,
      dash: [7, 4, 2, 5],
    ),
  ];

  List<Map<String, Object>> get _water => [
    _line(
      'stream',
      'waterway',
      colors.water,
      _grow({9: .6, 14: 2.5, 18: 12}),
    ),
    _fill('water', 'water', colors.water),
    _line('water-line', 'water', colors.waterLine, _grow({9: .5, 15: 1.8})),
    // Ripples along the bank, the way an engraver shades water.
    _line(
      'water-ripple',
      'water',
      colors.waterLine,
      _grow({12: .4, 15: 1.1}),
      from: 12,
      inset: 4,
      dash: [16, 5, 6, 7],
    ),
  ];

  List<Map<String, Object>> get _buildings => [
    // A faint wash from far away, and painted houses up close.
    _fill(
      'building',
      'building',
      _painted(colors.buildings),
      from: 13.5,
      opacity: _grow({13.5: 0, 14.2: .45, 15: .7, 16.5: 1}),
    ),
    _line(
      'building-line',
      'building',
      _painted(colors.buildingLines),
      _grow({15: .5, 17: 1.4}),
      from: 15,
    ),
  ];

  /// One of [colors] for each building, picked by its id and height so that it
  /// never changes. Tiles without ids still differ where heights do.
  static List<Object> _painted(List<Color> colors) => [
    'match',
    [
      '%',
      [
        '+',
        [
          'to-number',
          ['id'],
          0,
        ],
        [
          'round',
          [
            'to-number',
            ['get', 'render_height'],
            0,
          ],
        ],
      ],
      colors.length,
    ],
    for (final (index, color) in colors.indexed.skip(1)) ...[
      index,
      _hex(color),
    ],
    _hex(colors.first),
  ];

  /// The width of the roads of one kind, at a few zooms.
  static final _street = {11.0: .4, 13.0: 1.6, 15.0: 6.0, 18.0: 30.0};
  static final _lane = {12.5: .5, 14.0: 2.4, 15.0: 4.5, 18.0: 24.0};
  static final _avenue = {
    7.0: .6,
    11.0: 1.8,
    14.0: 6.0,
    16.0: 14.0,
    18.0: 38.0,
  };
  static final _motorway = {
    5.0: .7,
    10.0: 2.6,
    14.0: 8.0,
    16.0: 17.0,
    18.0: 42.0,
  };

  List<Map<String, Object>> get _roads {
    const lanes = ['minor', 'service', 'track'];
    const streets = ['secondary', 'tertiary'];
    const avenues = ['primary', 'trunk'];
    const motorways = ['motorway'];
    // Every road is a strip of paper between two pen lines. All the lines come
    // first, so roads of any size open into each other where they meet.
    Map<String, Object> edge(
      String id,
      List<String> kinds,
      Map<double, double> width, {
      double? from,
    }) => _line(
      '$id-line',
      'transportation',
      colors.streetLine,
      _grow({
        for (final MapEntry(:key, :value) in width.entries)
          key: value + (key < 13 ? .8 : 2),
      }),
      where: _is(kinds),
      from: from,
      cap: 'butt',
    );
    Map<String, Object> strip(
      String id,
      List<String> kinds,
      Map<double, double> width,
      Color color, {
      double? from,
    }) => _line(
      id,
      'transportation',
      color,
      _grow(width),
      where: _is(kinds),
      from: from,
    );
    return [
      _line(
        'runway',
        'aeroway',
        colors.street,
        _grow({10: 1, 14: 12, 17: 60}),
        where: _is(['runway', 'taxiway']),
        from: 10,
      ),
      _line(
        'path',
        'transportation',
        colors.path,
        _grow({14: .8, 18: 2.4}),
        where: _is(['path', 'pier']),
        from: 14,
        dash: [2, 2.4],
      ),
      edge('lane', lanes, _lane, from: 13),
      edge('street', streets, _street, from: 11),
      edge('avenue', avenues, _avenue, from: 7),
      edge('motorway', motorways, _motorway, from: 5),
      strip('lane', lanes, _lane, colors.street, from: 12.5),
      strip('street', streets, _street, colors.street, from: 10),
      strip('avenue', avenues, _avenue, colors.avenue, from: 7),
      strip('motorway', motorways, _motorway, colors.motorway, from: 5),
      _line(
        'rail',
        'transportation',
        colors.path,
        _grow({11: .6, 16: 2}),
        where: _is(['rail', 'transit']),
        from: 11,
      ),
      _line(
        'rail-ties',
        'transportation',
        colors.path,
        _grow({13: 3, 16: 8}),
        where: _is(['rail', 'transit']),
        from: 13,
        cap: 'butt',
        dash: [.25, 1.6],
      ),
    ];
  }

  List<Map<String, Object>> get _borders => [
    _line(
      'border',
      'boundary',
      colors.path,
      _grow({2: .8, 8: 2}),
      where: [
        'all',
        [
          '<=',
          ['get', 'admin_level'],
          4,
        ],
        [
          '!=',
          ['get', 'maritime'],
          1,
        ],
      ],
      dash: [3, 2],
    ),
  ];

  List<Map<String, Object>> get _names => [
    _name(
      'river-name',
      'waterway',
      colors.waterName,
      _grow({12: 12, 16: 15}),
      from: 12,
      font: lettering.italic,
      halo: colors.water,
      layout: {
        'symbol-placement': 'line',
        'symbol-spacing': 420,
        'text-letter-spacing': .1,
      },
    ),
    _name(
      'water-name',
      'water_name',
      colors.waterName,
      _grow({2: 11, 16: 15}),
      where: _shaped(['Point', 'MultiPoint']),
      font: lettering.italic,
      halo: colors.water,
      layout: {'text-letter-spacing': .08, 'text-max-width': 6},
    ),
    _name(
      'street-name',
      'transportation_name',
      colors.quietName,
      _grow({13: 12, 17: 15}),
      where: _is(['minor', 'service', 'tertiary', 'secondary']),
      from: 14,
      halo: colors.night ? colors.paper : colors.street,
      layout: {'symbol-placement': 'line', 'symbol-spacing': 520},
    ),
    _name(
      'avenue-name',
      'transportation_name',
      colors.avenueName,
      _grow({11: 11, 17: 15}),
      where: _is(['primary', 'trunk']),
      from: 11,
      halo: colors.avenue,
      layout: {'symbol-placement': 'line', 'symbol-spacing': 420},
    ),
    _name(
      'motorway-name',
      'transportation_name',
      colors.ink,
      _grow({9: 11, 17: 15}),
      where: _is(['motorway']),
      from: 9,
      halo: colors.motorway,
      layout: {'symbol-placement': 'line', 'symbol-spacing': 520},
    ),
    _name(
      'park-name',
      'poi',
      colors.parkName,
      _grow({14: 12, 17: 14}),
      where: [
        'all',
        _is(['park', 'garden', 'golf', 'cemetery']),
        _rankBelow(8),
      ],
      from: 13.5,
      halo: colors.grass,
      layout: {'text-max-width': 7},
    ),
    {
      'id': 'place-dot',
      'type': 'circle',
      'source': _source,
      'source-layer': 'poi',
      'filter': _places,
      'minzoom': 15,
      'paint': {
        'circle-color': [
          'match',
          ['get', 'class'],
          for (final MapEntry(:key, :value) in colors.places.entries) ...[
            value,
            _hex(key),
          ],
          _hex(colors.otherPlace),
        ],
        'circle-radius': _grow({15: 3.5, 18: 6}),
        'circle-stroke-color': _hex(colors.ink),
        'circle-stroke-width': 1.2,
      },
    },
    _name(
      'place-name',
      'poi',
      colors.quietName,
      _grow({15: 11, 18: 13}),
      where: _places,
      from: 15,
      layout: {
        'text-max-width': 7,
        'text-anchor': 'top',
        'text-offset': [0, .7],
      },
    ),
    _name(
      'quarter-name',
      'place',
      colors.quietName,
      _grow({11: 12, 15: 16}),
      where: _is(['suburb', 'neighbourhood', 'quarter', 'hamlet', 'village']),
      from: 11,
      font: lettering.bold,
      layout: {'text-max-width': 7},
    ),
    _name(
      'town-name',
      'place',
      colors.ink,
      _grow({5: 12, 14: 24}),
      where: _is(['town', 'city']),
      font: lettering.bold,
      layout: {'text-max-width': 8},
    ),
    _name(
      'country-name',
      'place',
      colors.ink,
      _grow({1: 11, 6: 20}),
      where: _is(['country', 'state']),
      font: lettering.bold,
      layout: {'text-max-width': 7},
    ),
  ];

  static final List<Object> _places = [
    'all',
    [
      '!',
      _is(['park', 'garden', 'golf', 'cemetery']),
    ],
    _rankBelow(8),
  ];

  static List<Object> _is(List<String> kinds) => [
    'match',
    ['get', 'class'],
    kinds,
    true,
    false,
  ];

  static List<Object> _shaped(List<String> shapes) => [
    'match',
    ['geometry-type'],
    shapes,
    true,
    false,
  ];

  static List<Object> _rankBelow(int rank) => [
    '<',
    [
      'to-number',
      ['get', 'rank'],
      0,
    ],
    rank,
  ];

  /// A size that grows smoothly with the zoom, through [stops].
  static List<Object> _grow(Map<double, double> stops) => [
    'interpolate',
    ['exponential', 1.4],
    ['zoom'],
    for (final MapEntry(:key, :value) in stops.entries) ...[key, value],
  ];

  static Map<String, Object> _fill(
    String id,
    String layer,
    Object color, {
    List<Object>? where,
    double? from,
    List<Object>? opacity,
  }) => {
    'id': id,
    'type': 'fill',
    'source': _source,
    'source-layer': layer,
    'filter': [
      'all',
      _shaped(['Polygon', 'MultiPolygon']),
      ?where,
    ],
    'minzoom': ?from,
    'paint': {'fill-color': _paint(color), 'fill-opacity': ?opacity},
  };

  static Map<String, Object> _line(
    String id,
    String layer,
    Object color,
    List<Object> width, {
    List<Object>? where,
    double? from,
    String cap = 'round',
    List<double>? dash,
    double? inset,
  }) => {
    'id': id,
    'type': 'line',
    'source': _source,
    'source-layer': layer,
    'filter': ?where,
    'minzoom': ?from,
    'layout': {'line-cap': cap, 'line-join': 'round'},
    'paint': {
      'line-color': _paint(color),
      'line-width': width,
      'line-dasharray': ?dash,
      'line-offset': ?inset,
    },
  };

  Map<String, Object> _name(
    String id,
    String layer,
    Color color,
    List<Object> size, {
    List<Object>? where,
    double? from,
    Color? halo,
    String? font,
    Map<String, Object> layout = const {},
  }) => {
    'id': id,
    'type': 'symbol',
    'source': _source,
    'source-layer': layer,
    'filter': ?where,
    'minzoom': ?from,
    'layout': {
      // A name in another script stands beside its Latin spelling: under it
      // on a place, and after it along a street.
      'text-field': [
        'case',
        ['has', 'name:nonlatin'],
        [
          'concat',
          ['get', 'name:latin'],
          if (layout['symbol-placement'] == 'line') ' ' else '\n',
          ['get', 'name:nonlatin'],
        ],
        [
          'coalesce',
          ['get', 'name:latin'],
          ['get', 'name'],
          '',
        ],
      ],
      'text-font': [font ?? lettering.regular],
      'text-size': size,
      ...layout,
    },
    'paint': {
      'text-color': _hex(color),
      'text-halo-color': _hex(halo ?? colors.paper),
      'text-halo-width': 2,
    },
  };

  /// A colour as MapLibre writes it, or an expression that picks one.
  static Object _paint(Object color) => color is Color ? _hex(color) : color;

  static String _hex(Color color) {
    final value = color.toARGB32() & 0xffffff;
    return '#${value.toRadixString(16).padLeft(6, '0')}';
  }
}
