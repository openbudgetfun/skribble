// Renders a garden journal to a static HTML page.
//
// Run `dart run example/main.dart journal.html`, then open the file in a
// browser. The page needs no client JavaScript, and its first frame is already
// drawn and lettered.
import 'dart:io';

import 'package:jaspr/dom.dart';
import 'package:jaspr/server.dart';
import 'package:skribble_jaspr/skribble_jaspr.dart';

Future<void> main(List<String> arguments) async {
  Jaspr.initializeApp();
  final response = await renderComponent(
    const Document(
      title: 'Garden journal',
      lang: 'en',
      meta: {'viewport': 'width=device-width, initial-scale=1'},
      head: [
        SkribbleHead(),
        Component.element(tag: 'style', children: [RawText(_layout)]),
      ],
      body: GardenJournal(),
    ),
  );

  final file = File(arguments.firstOrNull ?? 'journal.html')
    ..writeAsBytesSync(response.body);
  stdout.writeln('Wrote ${file.path}');
}

/// A page that uses every skribble_jaspr component.
class GardenJournal extends StatelessComponent {
  /// Creates the example page.
  const GardenJournal({super.key});

  @override
  Component build(BuildContext context) {
    return Component.fragment([
      const Document.body(attributes: {'class': 'skribble-page'}),
      _element('main', [
        const _Welcome(),
        const _Beds(),
        const WiredDivider(seed: 2),
        _element('div', classes: 'week', const [_Plan(), _Notes()]),
      ]),
      const WiredMeadow.hills(
        seed: 498,
        sun: true,
        rainbow: true,
        trees: 1,
        classes: 'foot',
      ),
    ]);
  }
}

/// The page's focal place: words in the sky, and one loud action.
class _Welcome extends StatelessComponent {
  const _Welcome();

  @override
  Component build(BuildContext context) => _element('header', [
    WiredMeadow(
      seed: 6,
      rabbit: true,
      trees: 2,
      child: Component.fragment([
        _element('h1', [
          const Component.text('Everything is '),
          const WiredHighlight(
            kind: WiredHighlightKind.marker,
            seed: 3,
            child: Component.text('in bloom'),
          ),
        ]),
        _text('p', 'Notes from the garden, third week of April.'),
        _element('div', classes: 'actions', const [
          WiredButton(
            href: '#plan',
            seed: 5,
            child: Component.text('Plan the week'),
          ),
          WiredButton(
            href: '#beds',
            seed: 8,
            variant: WiredButtonVariant.secondary,
            child: Component.text('See the beds'),
          ),
        ]),
      ]),
    ),
  ]);
}

/// Four cards in four washes, each with a drawing of its own.
class _Beds extends StatelessComponent {
  const _Beds();

  static final List<(String, String, Component)> _beds = [
    ('Peonies', 'Fat pink buds. Stake them before the wind does.', _peony),
    ('Pond', 'Two frogs, and a heron who thinks nobody has noticed.', _pond),
    ('Sunflowers', 'Eleven came up. I planted nine.', _sunflower),
    ('Herbs', 'The mint has plans for the whole bed.', _mint),
  ];

  @override
  Component build(BuildContext context) => _element('section', id: 'beds', [
    _text('h2', 'Around the beds'),
    _element('div', classes: 'beds', [
      for (final (i, (name, note, drawing)) in _beds.indexed)
        WiredCard(
          seed: 11 + i,
          fillStyle: RoughFillStyle.solid,
          classes: 'skribble-wash-${i + 1} skribble-lift',
          child: Component.fragment([
            drawing,
            _text('h3', name),
            _text('p', note),
          ]),
        ),
    ]),
  ]);
}

/// Every pen mark in running text.
class _Notes extends StatelessComponent {
  const _Notes();

  @override
  Component build(BuildContext context) => _element('section', [
    _text('h2', 'Noticed today'),
    WiredCard(
      seed: 23,
      classes: 'skribble-tint-1',
      child: Component.fragment([_words, _tin]),
    ),
  ]);

  static final Component _words = _element('p', classes: 'notes', const [
    Component.text('The first swallow came back '),
    WiredHighlight(seed: 4, child: Component.text('at ten past six')),
    Component.text('. Count the ladybirds: '),
    WiredHighlight(
      kind: WiredHighlightKind.strikethrough,
      seed: 2,
      color: 'var(--skribble-accent)',
      child: Component.text('seven'),
    ),
    Component.text(' no, '),
    WiredHighlight(
      kind: WiredHighlightKind.circle,
      seed: 6,
      color: 'var(--skribble-accent)',
      child: Component.text('nine'),
    ),
    Component.text(' of them. Seeds go in the tin marked '),
    WiredHighlight(
      kind: WiredHighlightKind.box,
      seed: 7,
      child: Component.text('NOT BISCUITS'),
    ),
    Component.text('.'),
  ]);
}

/// Numbered steps, with the butterfly beside the one to do now.
class _Plan extends StatelessComponent {
  const _Plan();

  static const _steps = [
    ('Water the seedlings', 'Before the sun reaches them.'),
    ('Tie in the sweet peas', 'Soft string, loose knots.'),
    ('Sit on the bench', 'With tea. This one is not optional.'),
  ];

  @override
  Component build(BuildContext context) => _element(
    'section',
    id: 'plan',
    [
      _text('h2', 'This week'),
      WiredCard(
        seed: 21,
        classes: 'skribble-tint-2',
        child: Component.fragment([
          const WiredGuide.butterfly(),
          _element('ol', classes: 'steps', [
            for (final (i, (task, detail)) in _steps.indexed)
              _element('li', [
                WiredCircle(
                  tag: 'span',
                  seed: 31 + i,
                  fillStyle: RoughFillStyle.solid,
                  classes: 'skribble-wash-${i + 3}',
                  child: Component.text('${i + 1}'),
                ),
                _element('div', [_text('strong', task), _text('p', detail)]),
              ]),
          ]),
        ]),
      ),
    ],
  );
}

final Component _peony = _drawing(3, [
  SketchLayer.curve(points: const [(44, 88), (42, 72), (44, 56)]),
  _leaf((58, 76), 28, 13),
  for (final (x, y) in const [(26, 24), (62, 24), (22, 44), (66, 44), (44, 54)])
    _blob((x, y), 32, 'var(--skribble-paper)'),
  _blob((44, 34), 44, 'var(--skribble-paper)'),
  _blob((44, 35), 22, 'var(--skribble-accent)'),
]);

final Component _pond = _drawing(5, [
  _blob((60, 58), 114, 'var(--skribble-paper)', height: 52),
  _leaf((84, 66), 40, 16),
  _leaf((40, 64), 54, 22),
  _blob((40, 48), 40, 'var(--skribble-wash-4)', height: 30),
  for (final x in const [29, 51]) ...[
    _blob((x, 33), 16, 'var(--skribble-wash-4)'),
    _blob((x, 32), 5, 'var(--skribble-ink)'),
  ],
  SketchLayer.curve(points: const [(32, 50), (40, 55), (48, 50)]),
]);

final Component _sunflower = _drawing(7, [
  SketchLayer.curve(points: const [(42, 89), (44, 78), (42, 62)]),
  _leaf((57, 82), 28, 12),
  for (final (x, y) in const [
    (42, 11),
    (61, 19),
    (69, 37),
    (61, 55),
    (42, 63),
    (23, 55),
    (15, 37),
    (23, 19),
  ])
    _blob((x, y), 21, 'var(--skribble-wash-6)'),
  _blob((42, 37), 36, 'var(--skribble-ink)'),
]);

final Component _mint = _drawing(9, [
  SketchLayer.curve(points: const [(40, 66), (42, 40), (40, 12)]),
  for (final (x, y) in const [(26, 50), (55, 44), (28, 32), (53, 26)])
    _leaf((x, y), 28, 14),
  _leaf((40, 12), 16, 20),
  SketchLayer.polygon(
    points: const [(20, 62), (60, 62), (54, 88), (26, 88)],
    fill: 'var(--skribble-accent)',
    fillStyle: RoughFillStyle.solid,
  ),
]);

/// A seed tin, hatched where nothing is written.
final Component _tin = WiredSketch.layers(
  width: 200,
  height: 96,
  seed: 12,
  roughness: 0.5,
  layers: [
    SketchLayer.curve(
      points: const [(8, 14), (34, 10), (62, 26), (86, 54)],
      arrowhead: true,
      color: 'var(--skribble-accent)',
    ),
    SketchLayer.rectangle(
      origin: (100, 34),
      width: 92,
      height: 56,
      fill: 'var(--skribble-paper)',
      fillStyle: RoughFillStyle.solid,
    ),
    SketchLayer.rectangle(
      origin: (100, 34),
      width: 92,
      height: 56,
      fill: 'var(--skribble-wash-6)',
      fillStyle: RoughFillStyle.hachure,
    ),
    SketchLayer.rectangle(
      origin: (95, 22),
      width: 102,
      height: 14,
      fill: 'var(--skribble-wash-6)',
      fillStyle: RoughFillStyle.solid,
    ),
    _blob((146, 63), 26, 'var(--skribble-paper)'),
    _leaf((141, 61), 11, 6),
    _leaf((152, 64), 11, 6),
  ],
);

Component _drawing(int seed, List<SketchLayer> layers) => WiredSketch.layers(
  width: 120,
  height: 92,
  seed: seed,
  roughness: 0.35,
  layers: layers,
);

SketchLayer _leaf(SketchPoint center, double width, double height) =>
    _blob(center, width, 'var(--leaf)', height: height);

SketchLayer _blob(
  SketchPoint center,
  double width,
  String fill, {
  double? height,
}) => SketchLayer.ellipse(
  center: center,
  width: width,
  height: height ?? width,
  fill: fill,
  fillStyle: RoughFillStyle.solid,
);

Component _text(String tag, String text) =>
    Component.element(tag: tag, children: [Component.text(text)]);

Component _element(
  String tag,
  List<Component> children, {
  String? classes,
  String? id,
}) => Component.element(tag: tag, classes: classes, id: id, children: children);

const _layout = '''
body {
  margin: 0;
  line-height: 1.5;
  --leaf: color-mix(in oklab, var(--skribble-wash-4) 66%, var(--skribble-on-wash));
}
main { max-width: 60rem; margin: 0 auto; padding: 1.5rem 1rem 1rem; }
section { padding-top: 2.5rem; }
h1, h2, h3, p { margin: 0; }
h1 { font-size: clamp(2rem, 6vw, 3.25rem); line-height: 1.25; }
h2 { margin-bottom: 1rem; font-size: 1.6rem; }
h3 { margin: 0.5rem 0 0.25rem; font-size: 1.2rem; }
header p { margin-top: 0.5rem; font-size: 1.125rem; }
.actions { display: flex; flex-wrap: wrap; gap: 0.75rem; margin: 1.25rem 0 0.5rem; }
.beds { display: grid; grid-template-columns: repeat(auto-fit, minmax(13rem, 1fr)); gap: 1.25rem; }
.beds .skribble-sketch { --skribble-stroke-width: 1.5px; }
.skribble-divider { margin: 2.5rem 0 0; }
.week { display: grid; grid-template-columns: repeat(auto-fit, minmax(min(100%, 22rem), 1fr)); gap: 0 1.25rem; }
.week section { display: grid; grid-template-rows: auto 1fr; }
.week .skribble-card { display: grid; align-content: space-between; gap: 1rem; }
/* The butterfly has settled on the corner of the card. */
.week .skribble-butterfly { position: absolute; top: -1rem; right: 1rem; }
.notes { font-size: 1.125rem; line-height: 1.9; }
.notes + .skribble-sketch { justify-self: end; }
.steps { display: grid; gap: 1rem; margin: 0; padding: 0; list-style: none; }
.steps li { display: flex; align-items: center; gap: 1rem; }
.foot { margin-top: 3rem; }
''';
