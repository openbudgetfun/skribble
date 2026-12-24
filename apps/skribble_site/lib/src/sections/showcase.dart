import 'dart:math' as math;

import 'package:jaspr/dom.dart' show RawText;
import 'package:jaspr/jaspr.dart';
import 'package:skribble_jaspr/skribble_jaspr.dart';
import 'package:skribble_rough/skribble_rough.dart';
import 'package:skribble_site/src/band_visitor.dart';
import 'package:skribble_site/src/config.dart';
import 'package:skribble_site/src/controls.dart';
import 'package:skribble_site/src/html.dart';
import 'package:skribble_site/src/ink.dart';
import 'package:skribble_site/src/section_art.dart';
import 'package:skribble_site/src/sections/hero.dart';

/// A slow, endless strip of widget names.
class Marquee extends StatelessComponent {
  /// Creates the marquee.
  const Marquee({super.key});

  static const _names = [
    'WiredButton',
    'WiredSwitch',
    'WiredSlider',
    'WiredCalendar',
    'WiredTabBar',
    'WiredDataTable',
    'WiredStepper',
    'WiredColorPicker',
    'WiredNavigationRail',
    'WiredTooltip',
    'WiredSearchBar',
    'WiredExpansionTile',
    'WiredSkeleton',
    'WiredDoodle',
    'WiredTimePicker',
    'WiredBottomSheet',
  ];

  @override
  Component build(BuildContext context) {
    Component strip({required bool hidden}) => el(
      'ul',
      [
        for (final (index, name) in _names.indexed)
          el('li', [
            t(name),
            doodle(
              width: 22,
              height: 22,
              marks: [
                Mark(
                  roughStar(
                    Pen.playful.generator(
                      index + 100,
                      fill: RoughFillStyle.solid,
                    ),
                    11,
                    11,
                    9,
                  ),
                  fill: index.isEven ? Tone.sun : Tone.coral,
                  width: 1.4,
                ),
              ],
            ),
          ]),
      ],
      'marquee-strip',
      {if (hidden) 'aria-hidden': 'true'},
    );

    return el(
      'div',
      [strip(hidden: false), strip(hidden: true)],
      'marquee',
      {'aria-label': 'A few of the Wired widgets', 'role': 'region'},
    );
  }
}

/// Six fill styles, each pre-drawn from three seeds, with a shuffle button.
///
/// The page carries only the first seed's drawings. The other two are
/// [shuffleSeeds], a fragment the build writes to [shuffleSeedsFile] and
/// `site.js` fetches as the gallery nears the viewport, so the first load
/// skips a sixth of the page's markup. Shuffling needs that script anyway.
class FillGallery extends StatelessComponent {
  /// Creates the fill gallery.
  const FillGallery({super.key});

  /// Where the build writes [shuffleSeeds], relative to the site root.
  static const shuffleSeedsFile = 'fills.html';

  /// The drawings for every seed after the first: one `<div data-card>` per
  /// card, holding that card's drawings in seed order.
  static Component shuffleSeeds() => Component.fragment([
    for (final index in _fills.indexed.map((entry) => entry.$1))
      el(
        'div',
        [
          for (var seedIndex = 1; seedIndex < _seeds.length; seedIndex++)
            _art(index, seedIndex),
        ],
        null,
        {'data-card': '$index'},
      ),
  ]);

  /// Card [index]'s drawing from its [seedIndex]th seed.
  static Component _art(int index, int seedIndex) {
    final (_, style, tone, shape) = _fills[index];
    final seed = _seeds[seedIndex];

    final (:fill, :outline, :under, :over) = shape.draw(
      Pen.playful.generator(
        seed + index,
        fill: style,
        gap: style == RoughFillStyle.dots ? 13 : 8,
      ),
      Pen.playful.generator(seed + index + 40),
    );

    return doodle(
      width: 220,
      height: 170,
      classes: 'seed seed--$seedIndex',
      marks: [
        for (final detail in under) Mark(detail, width: 2.2),
        // The fill of a smooth shape is hatched inside a polygon whose own
        // edge stays out of sight under the outline.
        Mark(
          fill,
          // On its own purple the balloon would be lost in the section's.
          fill: shape == _Shape.balloon ? Tone.pink : tone,
          width: 0.01,
          fillWidth: style == RoughFillStyle.dots ? 2.4 : 1.6,
        ),
        for (final detail in [outline, ...over])
          Mark(
            detail,
            // The sun keeps its smile at night.
            stroke: shape == _Shape.sun && detail != outline
                ? Tone.plum
                : Tone.ink,
            width: 2.2,
          ),
        if (shape == _Shape.flower)
          Mark(
            Pen.gentle
                .generator(seed + index + 80, fill: RoughFillStyle.solid)
                .circle(110, 88, 38),
            fill: Tone.sun,
            width: 2.2,
          ),
      ],
    );
  }

  static const _seeds = [7, 23, 58];

  static final _fills = <(String, RoughFillStyle, Tone, _Shape)>[
    ('hachure', RoughFillStyle.hachure, Tone.coral, _Shape.heart),
    ('crossHatch', RoughFillStyle.crossHatch, Tone.sky, _Shape.balloon),
    ('zigzag', RoughFillStyle.zigzag, Tone.mint, _Shape.leaf),
    ('dashed', RoughFillStyle.dashed, Tone.lilac, _Shape.cloud),
    ('dots', RoughFillStyle.dots, Tone.pink, _Shape.flower),
    ('solid', RoughFillStyle.solid, Tone.sun, _Shape.sun),
  ];

  @override
  Component build(BuildContext context) {
    return pageSection(
      id: 'ink',
      classes: 'section--band section--band-lilac',
      eyebrow: 'The rough engine',
      art: SectionArt.rainbow,
      title: [
        t('Every line is '),
        const WiredHighlight(
          seed: 9,
          color: 'var(--coral)',
          child: Component.text('hand-drawn'),
        ),
      ],
      lede: 'Same seed, same sketch. New seed, new hand.',
      children: [
        el(
          'div',
          [
            for (final (index, (name, _, tone, _)) in _fills.indexed)
              el(
                'figure',
                [
                  el('div', [
                    _art(index, 0),
                  ], 'fill-art fill-art--${tone.name}'),
                  el('figcaption', [
                    // A narrow screen shows only the value, `.hachure`.
                    el('code', [
                      el('span', [t('RoughFillStyle')], 'fill-enum'),
                      t('.$name'),
                    ]),
                    el('span', [
                      for (final (seedIndex, seed) in _seeds.indexed)
                        el('span', [
                          t('seed ${seed + index}'),
                        ], 'seed seed--$seedIndex'),
                    ], 'fill-seed'),
                  ]),
                ],
                'fill-card reveal',
                {'style': '--d:$index'},
              ),
          ],
          'fill-grid',
          {'data-seed': '0', 'data-more': FillGallery.shuffleSeedsFile},
        ),
        el('div', [
          WiredButton(
            variant: WiredButtonVariant.secondary,
            seed: 30,
            classes: 'shuffle',
            attributes: const {'data-shuffle': ''},
            child: t('Shuffle the seeds'),
          ),
          anchor(SiteLinks.roughEngine, [t('How the rough engine works')]),
        ], 'section-actions'),
      ],
    );
  }
}

/// A shape's fill and outline, with extra strokes drawn under and over them.
typedef _Sketch = ({
  Drawable fill,
  Drawable outline,
  List<Drawable> under,
  List<Drawable> over,
});

/// What each card of the fill gallery draws: something you might see on a
/// spring walk.
enum _Shape {
  heart,
  balloon,
  leaf,
  cloud,
  flower,
  sun;

  /// The fill from [g], and everything else from the plain [pen].
  _Sketch draw(Generator g, Generator pen) {
    final outline = _smooth(_outline);
    final (:under, :over) = _details(pen);
    return (
      fill: g.polygon(outline),
      outline: pen.curvePath(outline),
      under: under,
      over: over,
    );
  }

  List<(num, num)> get _outline => switch (this) {
    heart => const [
      (110, 156), (72, 124), (40, 92), (34, 56), (56, 28), (88, 28), //
      (110, 54), (134, 26), (166, 30), (186, 58), (178, 94), (146, 126),
    ],
    balloon => const [
      (110, 10), (146, 20), (166, 50), (158, 88), (132, 116), //
      (110, 124), (88, 116), (62, 88), (54, 50), (74, 20),
    ],
    leaf => const [
      (40, 142), (36, 104), (52, 66), (88, 36), (134, 22), (186, 20), //
      (182, 68), (164, 110), (128, 138), (84, 148),
    ],
    cloud => const [
      (28, 128), (14, 104), (34, 80), (54, 76), (66, 44), (98, 30), //
      (126, 46), (152, 38), (178, 60), (180, 82), (204, 98), (196, 126),
      (150, 136), (80, 136),
    ],
    // Five round petals.
    flower => [
      for (var petal = 0; petal < 5; petal++)
        for (final (turn, reach) in const [
          (-.5, 34), (-.36, 62), (-.17, 76), (.17, 76), (.36, 62), //
        ])
          (
            110 + math.cos((petal + turn) * math.pi * .4 - math.pi / 2) * reach,
            88 + math.sin((petal + turn) * math.pi * .4 - math.pi / 2) * reach,
          ),
    ],
    sun => [
      for (var i = 0; i < 12; i++)
        (
          110 + math.cos(i * math.pi / 6) * 44,
          85 + math.sin(i * math.pi / 6) * 44,
        ),
    ],
  };

  ({List<Drawable> under, List<Drawable> over}) _details(Generator pen) =>
      switch (this) {
        heart => const (under: [], over: []),
        balloon => (
          under: [
            pen.curvePath(_points(const [(110, 130), (104, 146), (116, 164)])),
          ],
          over: [
            pen.polygon(_points(const [(110, 123), (102, 135), (119, 134)])),
          ],
        ),
        leaf => (
          under: const [],
          over: [
            pen.curvePath(_points(const [(20, 162), (74, 112), (148, 54)])),
            pen.curvePath(_points(const [(74, 112), (76, 86), (72, 68)])),
            pen.curvePath(_points(const [(98, 92), (128, 96), (146, 92)])),
          ],
        ),
        cloud => const (under: [], over: []),
        flower => (under: const [], over: const []),
        sun => (
          under: [
            for (var i = 0; i < 12; i++)
              pen.line(
                110 + math.cos(i * math.pi / 6) * 56,
                85 + math.sin(i * math.pi / 6) * 56,
                110 + math.cos(i * math.pi / 6) * (i.isEven ? 76 : 68),
                85 + math.sin(i * math.pi / 6) * (i.isEven ? 76 : 68),
              ),
          ],
          over: [
            pen.curvePath(
              _points(
                const [(92, 92), (97, 99), (110, 103), (123, 99), (128, 92)],
              ),
            ),
            pen.line(96, 74, 96, 78),
            pen.line(124, 74, 124, 78),
          ],
        ),
      };

  static List<PointD> _points(List<(num, num)> points) => [
    for (final (x, y) in points) PointD(x.toDouble(), y.toDouble()),
  ];

  /// A smooth closed line, sampled from a curve through [points].
  static List<PointD> _smooth(List<(num, num)> points) {
    final n = points.length;
    (double, double) at(int i) {
      final (x, y) = points[(i + n) % n];
      return (x.toDouble(), y.toDouble());
    }

    double blend(double a, double b, double c, double d, double t) =>
        .5 *
        (2 * b +
            (c - a) * t +
            (2 * a - 5 * b + 4 * c - d) * t * t +
            (3 * b - a - 3 * c + d) * t * t * t);

    return [
      for (var i = 0; i <= n; i++)
        for (final t in i == n ? const [0.0] : const [0.0, .5])
          PointD(
            blend(at(i - 1).$1, at(i).$1, at(i + 1).$1, at(i + 2).$1, t),
            blend(at(i - 1).$2, at(i).$2, at(i + 1).$2, at(i + 2).$2, t),
          ),
    ];
  }
}

/// The three pens side by side, each drawing the same little form.
class PenComparison extends StatelessComponent {
  /// Creates the comparison.
  const PenComparison({super.key});

  @override
  Component build(BuildContext context) {
    return pageSection(
      id: 'pens',
      classes: 'section--band section--band-sky',
      eyebrow: 'Pens',
      art: SectionArt.jar,
      visitor: BandVisitor.ducks,
      footVisitor: BandVisitor.toadstools,
      title: [
        t('Three pens, '),
        el('span', [t('one design system')], 'keep'),
      ],
      lede: 'One setting redraws the whole app.',
      children: [
        el('div', [
          for (final (index, pen) in Pen.values.indexed)
            el(
              'article',
              [
                doodle(
                  width: 320,
                  height: 300,
                  stretch: true,
                  classes: 'pen-card-frame',
                  marks: [
                    Mark(
                      roughBox(
                        pen.generator(140 + index),
                        320,
                        300,
                        radius: 16,
                      ),
                      width: 1,
                    ),
                  ],
                ),
                el('h3', [t(_title(pen))]),
                el('div', [
                  el('span', [
                    doodle(
                      width: 150,
                      height: 46,
                      stretch: true,
                      marks: [
                        Mark(
                          roughBox(
                            pen.generator(
                              150 + index,
                              fill: RoughFillStyle.solid,
                            ),
                            150,
                            46,
                          ),
                          // On paper, so the pen is all that differs.
                          fill: Tone.paper,
                          width: 1.5,
                          nib: true,
                        ),
                      ],
                    ),
                    t('Save sketch'),
                  ], 'pen-demo-button'),
                  el('span', [
                    doodle(
                      width: 26,
                      height: 26,
                      marks: [
                        // Checked: the box fills with the active colour and
                        // an ink tick, as skribble's checkboxes draw it.
                        Mark(
                          roughBox(
                            pen.generator(
                              160 + index,
                              fill: RoughFillStyle.solid,
                            ),
                            26,
                            26,
                          ),
                          fill: Tone.sky,
                          nib: true,
                        ),
                        Mark(
                          roughTick(size: 26),
                          width: 3,
                          classes: 'tick',
                        ),
                      ],
                    ),
                    t('Remember me'),
                  ], 'pen-demo-check'),
                ], 'pen-demo'),
                // A pen shows best up close: the corner of a box it drew, held
                // under a lens. The two passes of a gentle pen lie on top of
                // each other; an expressive one's wander apart.
                el(
                  'div',
                  [
                    doodle(
                      width: 104,
                      height: 104,
                      stretch: true,
                      marks: [
                        Mark(
                          roughBox(
                            pen.generator(184 + index, magnify: 5),
                            360,
                            360,
                            inset: 36,
                            radius: 34,
                          ),
                          width: 9,
                          nib: true,
                        ),
                      ],
                    ),
                  ],
                  'pen-lens',
                  const {'aria-hidden': 'true'},
                ),
                el('dl', [
                  el('dt', [t('roughness')]),
                  el('dd', [t('${pen.roughness}')]),
                  el('dt', [t('wobble')]),
                  el('dd', [t('${pen.lineWobble}')]),
                ], 'pen-stats'),
              ],
              'pen-card pen-card--${pen.name} reveal draw',
              {'style': '--d:$index'},
            ),
        ], 'pen-grid'),
        el('div', [
          anchor(SiteLinks.theming, [t('Theme your app')]),
          el('details', [
            el('summary', [t('Try the three pens on a phone')]),
            const Phone(),
          ], 'pen-phone'),
        ], 'section-actions'),
      ],
    );
  }

  static String _title(Pen pen) =>
      '${pen.name[0].toUpperCase()}${pen.name.substring(1)}';
}

/// A grid of working controls, each named after its Wired widget.
class Playground extends StatelessComponent {
  /// Creates the playground.
  const Playground({super.key});

  @override
  Component build(BuildContext context) {
    // Each card takes the wash its widget has in the storybook, in an order
    // that never sets two of one colour side by side.
    Component card(
      int seed,
      String widget,
      String wash,
      String href,
      List<Component> demo,
    ) {
      return WiredCard(
        seed: seed,
        classes: 'play-card play-card--$wash reveal',
        child: Component.fragment([
          el('div', [
            // The widget's name wears a highlighter swipe in the card's
            // wash, as each section title does in the storybook.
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
              [t('Docs')],
              classes: 'play-docs',
              attributes: {
                // Starts with the widget's name, and holds the words shown.
                'aria-label': '$widget Docs',
              },
            ),
          ], 'play-head'),
          el('div', demo, 'play-demo'),
        ]),
      );
    }

    return pageSection(
      id: 'widgets',
      eyebrow: 'Widgets',
      art: SectionArt.wateringCan,
      title: [
        t('Touch the '),
        const WiredHighlight(
          kind: WiredHighlightKind.circle,
          seed: 14,
          color: 'var(--coral)',
          child: Component.text('ink'),
        ),
      ],
      lede: 'Real inputs. Go on, poke them.',
      children: [
        el('div', [
          card(201, 'WiredCheckbox', 'mint', 'docs/widgets/selection', [
            sketchCheckbox('Bring snacks', seed: 210, checked: true),
            sketchCheckbox('Pack the sketchbook', seed: 211),
            sketchCheckbox('Charge the pencil', seed: 212),
          ]),
          card(202, 'WiredSwitch', 'pink', 'docs/widgets/selection', [
            sketchSwitch('Notifications', seed: 220, checked: true),
            sketchSwitch('Reduce motion', seed: 222),
            sketchSwitch('Birdsong', seed: 224, checked: true),
          ]),
          card(203, 'WiredRadio', 'lilac', 'docs/widgets/selection', [
            for (final (index, size) in ['Small', 'Medium', 'Large'].indexed)
              sketchRadio(
                size,
                name: 'cup',
                seed: 230 + index * 3,
                checked: index == 1,
              ),
          ]),
          card(205, 'WiredInput', 'pink', 'docs/widgets/inputs', [
            sketchField(
              'Name your sketchbook',
              id: 'play-name',
              seed: 250,
              placeholder: 'Things in bloom',
            ),
          ]),
          card(206, 'WiredSlider', 'mint', 'docs/widgets/inputs', [
            sketchSlider('Ink level', id: 'play-ink', seed: 260),
            el(
              'div',
              [
                el('span', [t('Faint')]),
                el('span', [t('Bold')]),
              ],
              'slider-ends',
              {'aria-hidden': 'true'},
            ),
          ]),
          card(204, 'WiredFilterChip', 'tangerine', 'docs/widgets/selection', [
            el('div', [
              sketchChip('Ink', seed: 240, checked: true),
              sketchChip('Paper', seed: 242),
              sketchChip('Doodles', seed: 244, checked: true),
              sketchChip('Crayons', seed: 246),
            ], 'chip-row'),
          ]),
          card(207, 'WiredProgress', 'lilac', 'docs/widgets/loading', [
            for (final (index, (label, percent)) in const [
              ('Colouring in', 62),
              ('Drying the ink', 24),
              ('Pressing the flowers', 88),
            ].indexed) ...[
              para(label, classes: 'field-label'),
              el(
                'div',
                [
                  doodle(
                    width: 260,
                    height: 20,
                    stretch: true,
                    marks: [
                      Mark(
                        roughBox(
                          // Paper under the fill, as every idle control is.
                          Pen.gentle.generator(
                            271 + index * 4,
                            fill: RoughFillStyle.solid,
                          ),
                          260,
                          20,
                          radius: 6,
                        ),
                        fill: Tone.paper,
                        width: 0.01,
                      ),
                      Mark(
                        roughBox(
                          // A solid sky fill, as WiredProgress draws it.
                          Pen.playful.generator(
                            270 + index * 4,
                            fill: RoughFillStyle.solid,
                          ),
                          260,
                          20,
                          radius: 6,
                        ),
                        fill: Tone.sky,
                        width: 1.6,
                        classes: 'progress-fill',
                      ),
                      Mark(
                        roughBox(
                          Pen.playful.generator(271 + index * 4),
                          260,
                          20,
                          radius: 6,
                        ),
                        width: 1.6,
                      ),
                    ],
                  ),
                ],
                index == 0 ? 'progress' : 'progress progress--still',
                {
                  'role': 'progressbar',
                  'aria-label': label,
                  if (index > 0) 'aria-valuenow': '$percent',
                  'style': '--done:$percent',
                },
              ),
            ],
          ]),
          card(209, 'WiredFilledButton', 'sky', 'docs/widgets/buttons', [
            para('One loud button', classes: 'field-label'),
            el('div', [
              WiredButton(seed: 290, child: t('Stamp it')),
              WiredButton(
                seed: 291,
                variant: WiredButtonVariant.secondary,
                child: t('Not now'),
              ),
            ], 'button-row'),
            para('Washes for the rest', classes: 'field-label'),
            el('div', [
              for (final (index, (name, wash)) in const [
                ('Sunshine', 'sun'),
                ('Mint', 'mint'),
                ('Grape', 'lilac'),
              ].indexed)
                WiredButton(
                  seed: 292 + index,
                  attributes: {'style': '--skribble-fill: var(--$wash)'},
                  child: t(name),
                ),
            ], 'button-row'),
          ]),
          card(208, 'WiredTabBar', 'pink', 'docs/widgets/navigation', [
            const _Tabs(),
          ]),
        ], 'play-grid'),
        el('div', [
          WiredButton(
            href: SiteLinks.storybook,
            variant: WiredButtonVariant.secondary,
            seed: 299,
            child: t('Open the full storybook'),
          ),
          anchor(SiteLinks.widgets, [t('Browse the widget catalogue')]),
        ], 'section-actions'),
      ],
    );
  }
}

/// Radio-driven tabs: the selected tab's panel shows, with no JavaScript.
class _Tabs extends StatelessComponent {
  const _Tabs();

  /// A tulip in a flower bed, drawn as far as its [stage].
  static Component _tulip(String stage) => RawText(
    [
      '<svg class="tab-tulip tab-tulip--$stage" viewBox="0 0 240 92" ',
      'aria-hidden="true" focusable="false">',
      '<path class="guide" d="M120 2v10M88 51h64"/>',
      '<path class="shading" d="M107 38l13-19M112 47l20-29M122 49l14-20"/>',
      '<path d="M8 85c40-3 72 1 112-1s74 2 112-1"/>',
      '<path class="leaves" d="M119 82c-4-14-16-24-32-27 1 15 13 27 32 27z',
      'M122 82c3-17 14-27 31-31 0 17-12 30-31 31z"/>',
      '<path d="M120 83c1-11-1-21 0-33"/>',
      '<path class="petals" d="M102 13c6 1 9 4 11 9 1-6 4-11 8-14 4 3 7 8 8 ',
      '14 2-5 6-8 11-9 3 20-4 37-19 38-15 0-22-18-19-38z"/>',
      '<path d="M113 22c-1 6 0 11 2 16M129 22c1 6 0 11-2 16"/>',
      '</svg>',
    ].join(),
  );

  static const _tabs = [
    ('Sketch', 'Rough out the idea with a pencil.'),
    ('Ink', 'Trace the keepers with a pen.'),
    ('Colour', 'Wash in marker and hatching.'),
  ];

  @override
  Component build(BuildContext context) {
    return el('div', [
      el(
        'div',
        [
          for (final (index, (name, _)) in _tabs.indexed)
            el('label', [
              el('input', const [], 'control', {
                'type': 'radio',
                'name': 'stage',
                'value': name,
                if (index == 0) 'checked': '',
              }),
              el('span', [t(name)], 'tab-label'),
              // A marker pill marks the open tab, as WiredTabBar draws it.
              doodle(
                width: 112,
                height: 40,
                stretch: true,
                classes: 'tab-marker',
                marks: [
                  Mark(
                    roughBox(
                      Pen.gentle.generator(
                        280 + index,
                        fill: RoughFillStyle.solid,
                      ),
                      112,
                      40,
                      radius: 17,
                    ),
                    fill: Tone.sun,
                  ),
                ],
              ),
            ], 'tab'),
        ],
        'tab-list',
        {'role': 'radiogroup', 'aria-label': 'Drawing stage'},
      ),
      ruledLine('tab-rule'),
      el(
        'div',
        [
          for (final (name, copy) in _tabs)
            el('div', [
              para(copy),
              _tulip(name.toLowerCase()),
            ], 'tab-panel'),
        ],
        'tab-panels',
        {'aria-live': 'polite'},
      ),
    ], 'tabs');
  }
}
