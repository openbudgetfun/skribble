import 'dart:math' as math;

import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:skribble_jaspr/skribble_jaspr.dart';
import 'package:skribble_rough/skribble_rough.dart';
import 'package:skribble_site/src/band_visitor.dart';
import 'package:skribble_site/src/config.dart';
import 'package:skribble_site/src/html.dart';
import 'package:skribble_site/src/ink.dart';
import 'package:skribble_site/src/install_command.dart';
import 'package:skribble_site/src/section_art.dart';

/// The companion packages: a candlestick chart from `skribble_charts` and a
/// map with hand-drawn overlays from `skribble_maps`.
///
/// Both are drawings of what the Flutter widgets render, made with the same
/// pens as the rest of the page. The live widgets are in the docs.
class ChartsAndMaps extends StatelessComponent {
  /// Creates the section.
  const ChartsAndMaps({super.key});

  @override
  Component build(BuildContext context) {
    return pageSection(
      id: 'charts-maps',
      classes: 'section--band section--band-mint',
      eyebrow: 'Charts and maps',
      art: SectionArt.tulipChart,
      visitor: BandVisitor.fence,
      footVisitor: BandVisitor.snail,
      title: [
        t('Your data, '),
        const WiredHighlight(
          seed: 31,
          color: 'var(--mint)',
          child: Component.text('in ink'),
        ),
      ],
      lede: 'Two companion packages draw charts and maps with the same pen.',
      children: [
        el('div', [
          _card(
            seed: 320,
            widget: 'WiredFinancialChart',
            package: 'skribble_charts',
            href: SiteLinks.charts,
            art: const _CandleChart(),
            caption:
                'Candles, volume, a moving average, and a marked price. '
                'Bodies span open to close; wicks reach the exact high and '
                'low.',
          ),
          _card(
            seed: 321,
            widget: 'WiredMap',
            package: 'skribble_maps',
            href: SiteLinks.maps,
            art: const _SketchMap(),
            caption:
                'A crisp MapLibre basemap underneath. skribble draws the '
                'pins, route, area, location, and controls on top.',
          ),
        ], 'companion-grid'),
      ],
    );
  }

  static Component _card({
    required int seed,
    required String widget,
    required String package,
    required String href,
    required Component art,
    required String caption,
  }) {
    return WiredCard(
      seed: seed,
      classes: 'companion-card reveal',
      child: Component.fragment([
        el('div', [
          // The same highlighter swipe as the widget cards' names.
          el('h3', [
            WiredHighlight(
              kind: WiredHighlightKind.marker,
              seed: seed,
              color: 'var(--wash)',
              child: el('code', [t(widget)]),
            ),
          ]),
          anchor(
            href,
            [t('Try it live')],
            classes: 'play-docs',
            attributes: {'aria-label': '$widget live example'},
          ),
        ], 'play-head'),
        art,
        para(caption, classes: 'companion-caption'),
        InstallCommand(command: 'flutter pub add $package', seed: seed + 60),
      ]),
    );
  }
}

const _artWidth = 560.0;
const _artHeight = 320.0;

/// Positions an HTML label at ([x], [y]) in the art's own units.
Component _tag(String text, double x, double y, String classes) => el(
  'span',
  [t(text)],
  classes,
  {
    'style': 'left:${_percent(x / _artWidth)};top:${_percent(y / _artHeight)}',
  },
);

String _percent(double fraction) => '${(fraction * 100).toStringAsFixed(2)}%';

/// The illustrative candles from the charts docs page, in cents.
const _closes = [
  14220, 14268, 14240, 14304, 14380, 14355, 14295, 14210, //
  14178, 14230, 14295, 14368, 14420, 14380, 14405, 14475,
  14520, 14490, 14430, 14485, 14540, 14512, 14580, 14605,
];

/// How far each candle's wick rises above and falls below its body, in cents.
const _wickUp = [
  18, 12, 30, 8, 22, 15, 10, 26, 12, 20, 9, 24, //
  16, 28, 11, 19, 25, 14, 30, 10, 17, 22, 13, 20,
];
const _wickDown = [
  14, 22, 9, 17, 11, 26, 19, 12, 24, 10, 15, 13, //
  21, 9, 18, 12, 16, 27, 11, 20, 14, 10, 23, 15,
];

/// Traded volume for each candle, in arbitrary units.
const _volumes = [
  8, 14, 6, 18, 26, 12, 20, 30, 22, 10, 16, 24, //
  28, 12, 9, 20, 26, 14, 18, 11, 24, 10, 16, 22,
];

/// A candlestick chart with volume, a five-candle moving average, and a
/// horizontal price annotation, as `WiredFinancialChart` draws it.
class _CandleChart extends StatelessComponent {
  const _CandleChart();

  static const _low = 14120.0;
  static const _high = 14660.0;
  static const _plotLeft = 14.0;
  static const _plotRight = 486.0;
  static const _priceTop = 18.0;
  static const _priceBottom = 232.0;
  static const _volumeBottom = 304.0;
  static const _volumeHeight = 44.0;
  static const _marked = 14500;

  /// How wide each candle is.
  static const _body = 11.0;

  static double _y(num cents) =>
      _priceBottom -
      (cents - _low) / (_high - _low) * (_priceBottom - _priceTop);

  @override
  Component build(BuildContext context) {
    const slot = (_plotRight - _plotLeft) / 24;
    const body = _body;
    final marks = <Mark>[
      for (final (index, cents) in [14200, 14300, 14400, 14500, 14600].indexed)
        Mark(
          Pen.gentle
              .generator(330 + index)
              .line(
                _plotLeft,
                _y(cents),
                _plotRight,
                _y(cents),
              ),
          stroke: Tone.rule,
          width: 1,
        ),
      Mark(
        Pen.gentle
            .generator(336)
            .line(
              _plotLeft,
              _volumeBottom,
              _plotRight,
              _volumeBottom,
            ),
        stroke: Tone.rule,
        width: 1,
      ),
    ];

    for (final (index, close) in _closes.indexed) {
      final open = index == 0 ? 14190 : _closes[index - 1];
      final rise = close >= open;
      final centre = _plotLeft + slot * (index + 0.5);
      final top = _y(math.max(open, close));
      final bottom = _y(math.min(open, close));
      const pen = Pen.gentle;

      marks
        ..add(
          Mark(
            pen
                .generator(400 + index)
                .line(
                  centre,
                  _y(math.max(open, close) + _wickUp[index]),
                  centre,
                  _y(math.min(open, close) - _wickDown[index]),
                ),
            width: 1.2,
          ),
        )
        // Leaf when it rises and blossom when it falls, coloured in between
        // ink outlines as the Flutter chart draws it.
        ..add(
          Mark(
            pen
                .generator(440 + index, fill: RoughFillStyle.solid)
                .rectangle(
                  centre - body / 2,
                  top,
                  body,
                  math.max(bottom - top, 2),
                ),
            fill: rise ? Tone.mint : Tone.pink,
            width: 1.2,
          ),
        );
      if (rise) marks.add(_hatch(centre, top, bottom));
    }

    final loudest = _volumes.reduce(math.max);

    for (final (index, volume) in _volumes.indexed) {
      final close = _closes[index];
      final open = index == 0 ? 14190 : _closes[index - 1];
      final height = volume / loudest * _volumeHeight;
      final centre = _plotLeft + slot * (index + 0.5);

      marks.add(
        Mark(
          Pen.gentle
              .generator(480 + index, fill: RoughFillStyle.solid)
              .rectangle(
                centre - body / 2,
                _volumeBottom - height,
                body,
                height,
              ),
          fill: close >= open ? Tone.mint : Tone.pink,
          width: 1,
          classes: 'chart-volume',
        ),
      );
      if (close >= open) {
        marks.add(_hatch(centre, _volumeBottom - height, _volumeBottom));
      }
    }

    marks
      ..add(
        Mark(
          Pen.playful.generator(520).curvePath([
            for (var index = 4; index < _closes.length; index++)
              PointD(
                _plotLeft + slot * (index + 0.5),
                _y(
                  _closes
                          .sublist(index - 4, index + 1)
                          .reduce((sum, next) => sum + next) /
                      5,
                ),
              ),
          ]),
          stroke: Tone.grape,
          width: 2.2,
        ),
      )
      ..add(
        Mark(
          Pen.playful
              .generator(521)
              .line(
                _plotLeft,
                _y(_marked),
                _plotRight,
                _y(_marked),
              ),
          stroke: Tone.coral,
        ),
      );

    return el('div', [
      doodle(
        width: _artWidth,
        height: _artHeight,
        stretch: true,
        label:
            'A hand-drawn candlestick chart rising from 141.78 to 146.05, '
            'with volume bars, a moving average, and a line marked at '
            '145.00.',
        marks: marks,
      ),
      for (final cents in [14200, 14300, 14400, 14600])
        _tag(_price(cents), 494, _y(cents), 'chart-price'),
      _tag(_price(_marked), 494, _y(_marked), 'chart-price chart-price--mark'),
      _tag('SOL / USDC · 1m', 18, 6, 'chart-title'),
    ], 'companion-art chart-art');
  }

  /// The slanting pencil strokes across a rising candle or bar, so it differs
  /// from a falling one by more than its colour.
  static Mark _hatch(double centre, double top, double bottom) => Mark(
    Pen.gentle
        .generator(7, fill: RoughFillStyle.hachure, gap: 5)
        .rectangle(
          centre - _body / 2 + .9,
          top + .9,
          _body - 1.8,
          math.max(bottom - top - 1.8, .5),
        ),
    fill: Tone.ink,
    width: .5,
    fillWidth: .7,
    classes: 'chart-hatch',
  );

  static String _price(int cents) =>
      '${cents ~/ 100}.${(cents % 100).toString().padLeft(2, '0')}';
}

/// A paper basemap with hand-drawn pins, a route, an area, the user's
/// location, and zoom controls, as `WiredMap` and its layers draw them.
class _SketchMap extends StatelessComponent {
  const _SketchMap();

  static const _route = [
    (112, 118),
    (150, 146),
    (206, 166),
    (262, 150),
    (318, 120),
    (380, 104),
    (436, 96),
  ];

  @override
  Component build(BuildContext context) {
    final pins = [(112.0, 118.0, Tone.coral), (436.0, 96.0, Tone.sun)];

    return el('div', [
      RawText(_basemap()),
      doodle(
        width: _artWidth,
        height: _artHeight,
        stretch: true,
        label:
            'A street map with a hand-drawn route between two pins, a '
            'hatched area, the current location, and zoom buttons.',
        marks: [
          Mark(
            Pen.gentle
                .generator(540, fill: RoughFillStyle.hachure, gap: 7)
                .polygon([
                  // A blob with an organic edge, like a wood on a map.
                  for (var step = 0; step < 40; step++)
                    PointD(
                      380 +
                          (74 + 9 * math.sin(step * math.pi / 10 + 1)) *
                              math.cos(step * math.pi / 20),
                      216 +
                          (48 + 6 * math.sin(step * math.pi / 20 * 3)) *
                              math.sin(step * math.pi / 20),
                    ),
                ]),
            stroke: Tone.grape,
            fill: Tone.lilac,
            width: 2.2,
          ),
          // Ink under the route, so it stands out from every street it takes.
          Mark(
            roughCurve(Pen.playful.generator(541), _route),
            width: 6.4,
          ),
          Mark(
            roughCurve(Pen.playful.generator(541), _route),
            stroke: Tone.coral,
            width: 4,
          ),
          for (final (index, (x, y, tone)) in pins.indexed) ...[
            Mark(
              _steady(550 + index).polygon(_pin(x, y, 18)),
              fill: tone,
              width: 2.2,
            ),
            Mark(
              _steady(560 + index).polygon(_disc(x, y - 26, 6)),
              fill: Tone.paper,
            ),
          ],
          // You are here: a sky dot on a paper halo, looking uphill.
          Mark(
            _steady(572).polygon(_disc(214, 250, 16)),
            stroke: Tone.sky,
            fill: Tone.paper,
            width: 1.4,
          ),
          Mark(
            Pen.gentle
                .generator(570, fill: RoughFillStyle.hachure, gap: 4)
                .polygon([
                  PointD(214, 246),
                  PointD(200, 214),
                  PointD(228, 214),
                ]),
            stroke: Tone.sky,
            fill: Tone.sky,
            width: 1.2,
          ),
          Mark(
            _steady(571).polygon(_disc(214, 250, 8.5)),
            fill: Tone.sky,
            width: 2.4,
          ),
          for (final (index, y) in const [24.0, 66.0].indexed)
            Mark(
              Pen.playful
                  .generator(580 + index, fill: RoughFillStyle.solid)
                  .roundedRectangle(506, y, 36, 36, 9, 9, 9, 9),
              fill: Tone.paper,
            ),
          Mark(
            Pen.playful.generator(590).line(514, 42, 534, 42),
            width: 2.4,
          ),
          Mark(
            Pen.playful.generator(591).line(524, 32, 524, 52),
            width: 2.4,
          ),
          Mark(
            Pen.playful.generator(592).line(514, 84, 534, 84),
            width: 2.4,
          ),
        ],
      ),
      _tag('Fern Park', 78, 242, 'map-place'),
      _tag('River Brook', 330, 76, 'map-place map-place--water'),
      _tag('Bluebell Wood', 380, 206, 'map-label'),
      _tag('Studio', 112, 140, 'map-label'),
      _tag('Café', 436, 118, 'map-label'),
    ], 'companion-art map-art');
  }

  /// A steadier hand, for marks only a few pixels across: a big wobble there
  /// reads as a slip rather than a sketch.
  static Generator _steady(int seed) {
    final config = DrawConfig.build(
      seed: seed,
      roughness: .3,
      maxRandomnessOffset: .5,
    );
    return Generator(
      config,
      RoughFillStyle.solid.filler(FillerConfig.build(drawConfig: config)),
    );
  }

  /// A circle round ([x], [y]), drawn in one pass.
  static List<PointD> _disc(double x, double y, double radius) => [
    for (var step = 0; step < 28; step++)
      PointD(
        x + radius * math.cos(step * math.pi / 14),
        y + radius * math.sin(step * math.pi / 14),
      ),
  ];

  /// A teardrop pin whose point sits on ([x], [y]).
  static List<PointD> _pin(double x, double y, double radius) {
    final centre = y - radius * 1.45;

    return [
      PointD(x, y),
      for (var step = 0; step <= 24; step++)
        PointD(
          x + radius * math.cos(math.pi * (0.78 + step / 24 * 1.44)),
          centre + radius * math.sin(math.pi * (0.78 + step / 24 * 1.44)),
        ),
    ];
  }

  /// The crisp basemap: MapLibre draws tiles exactly, so this is plain SVG.
  static String _basemap() {
    final svg =
        StringBuffer(
            '<svg class="map-base" xmlns="http://www.w3.org/2000/svg" '
            'viewBox="0 0 560 320" preserveAspectRatio="none" '
            'aria-hidden="true" focusable="false">',
          )
          ..write('<rect width="560" height="320" class="map-land"/>')
          // A park with a pond, and a green along the far bank.
          ..write(
            '<path d="M22 214 C 40 192, 92 200, 132 196 S 186 208, 184 246 '
            'S 164 302, 112 298 S 14 300, 16 262 S 14 226, 22 214 Z" '
            'class="map-park"/>',
          )
          ..write(
            '<path d="M330 -8 C 340 26, 400 36, 452 20 S 480 -4, 486 -10 Z" '
            'class="map-park"/>',
          )
          ..write(
            '<path d="M120 232 C 138 222, 164 232, 160 250 S 126 266, 114 256 '
            'S 106 240, 120 232 Z" class="map-pond"/>',
          )
          ..write(
            '<path d="M-10 70 C 120 60, 180 120, 300 92 S 470 40, 570 54" '
            'class="map-water"/>',
          );

    for (final (path, kind) in const [
      ('M26 262 C 70 262, 96 282, 178 262', 'path'),
      ('M-10 122 C 90 104, 180 144, 300 130 S 480 96, 570 116', 'minor'),
      ('M-10 246 C 6 244, 10 306, 60 312 S 180 316, 214 250', 'minor'),
      ('M214 250 C 300 244, 420 252, 570 232', 'minor'),
      ('M100 -10 C 96 50, 112 100, 108 168', 'minor'),
      ('M304 -10 C 296 90, 300 210, 280 330', 'minor'),
      ('M393 114 C 398 170, 404 240, 414 330', 'minor'),
      ('M-10 172 C 110 164, 160 176, 214 168 S 430 150, 570 152', 'major'),
      ('M196 -10 C 204 90, 210 170, 214 250 S 224 310, 226 330', 'major'),
      ('M470 -10 C 460 90, 478 200, 474 330', 'major'),
    ]) {
      svg.write('<path d="$path" class="map-road map-road--$kind"/>');
    }

    // Short terraces along the streets, each a touch off square.
    for (final (x, y, w, h, turn) in const [
      (224, 14, 30, 20, 2),
      (260, 16, 24, 20, 2),
      (226, 42, 24, 24, 2),
      (120, 18, 30, 22, -3),
      (156, 16, 26, 24, -3),
      (22, 132, 34, 22, -2),
      (62, 130, 28, 22, 2),
      (126, 136, 26, 20, 3),
      (232, 186, 34, 22, -2),
      (232, 216, 24, 20, -2),
      (240, 268, 30, 26, 2),
      (312, 268, 34, 20, 1),
      (352, 270, 32, 24, 1),
      (428, 262, 30, 24, 2),
      (490, 170, 28, 22, -1),
      (524, 168, 26, 24, -1),
      (492, 250, 36, 22, -3),
      (500, 280, 28, 22, -3),
      (424, 170, 32, 20, 0),
    ]) {
      svg.write(
        '<rect x="$x" y="$y" width="$w" height="$h" rx="3" class="map-block" '
        'transform="rotate($turn ${x + w / 2} ${y + h / 2})"/>',
      );
    }

    for (final (x, y, r) in const [
      (44, 226, 9),
      (60, 218, 7),
      (78, 214, 8),
      (48, 280, 8),
      (66, 288, 7),
      (92, 276, 9),
      (134, 284, 8),
      (152, 276, 7),
      (170, 214, 7),
      (360, 12, 8),
      (380, 18, 7),
      (438, 10, 8),
      (20, 40, 7),
      (40, 32, 8),
      (62, 40, 6),
    ]) {
      svg.write('<circle cx="$x" cy="$y" r="$r" class="map-tree"/>');
    }

    return (svg..write('</svg>')).toString();
  }
}
