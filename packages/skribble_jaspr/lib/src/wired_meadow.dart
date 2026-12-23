import 'dart:math' as math;

import 'package:jaspr/jaspr.dart';
import 'package:skribble_jaspr/src/ink.dart';
import 'package:skribble_jaspr/src/meadow_scene.dart';
import 'package:skribble_jaspr/src/wired_box.dart';

/// A hand-drawn spring day behind [child]: rolling hills with flowers,
/// clouds, and a butterfly. By night the same hills have a moon, stars, and
/// fireflies.
///
/// It gives a page one focal place, such as its header, an empty state, or its
/// foot, as Flutter's `WiredMeadow` does. Keep it to one or two on a page.
///
/// ```dart
/// WiredMeadow(
///   seed: 6,
///   rabbit: true,
///   child: Component.element(
///     tag: 'h1',
///     children: [Component.text('Good morning')],
///   ),
/// )
/// ```
///
/// The hills keep to the foot of the panel, and [child] always stands clear of
/// them. The scene is drawn on the server from [seed] and never needs a
/// script. It is decorative, so assistive technology hears [child] alone.
///
/// The colours are the page's own washes, so another colourway paints another
/// meadow. Set `--skribble-meadow-height` for taller hills, and
/// `--skribble-meadow-grass`, `--skribble-meadow-blue`,
/// `--skribble-meadow-violet`, or `--skribble-meadow-sun` when a wash of
/// yours stands at another place in the list. The flowers lean when a mouse
/// comes over the meadow, unless the reader asks for less motion.
class WiredMeadow extends StatelessComponent {
  /// Creates a meadow with [child] in its sky.
  const WiredMeadow({
    required Component this.child,
    this.seed = 1,
    this.sun = true,
    this.rabbit = false,
    this.rainbow = false,
    this.trees = 0,
    this.clearing,
    this.classes,
    super.key,
  }) : assert(trees >= 0 && trees <= 3, 'there is room for three trees');

  /// Creates the hills alone, without a sky or a frame, for the foot of a
  /// page or the edge of a section of your own.
  const WiredMeadow.hills({
    this.seed = 1,
    this.sun = false,
    this.rabbit = false,
    this.rainbow = false,
    this.trees = 0,
    this.clearing,
    this.classes,
    super.key,
  }) : assert(trees >= 0 && trees <= 3, 'there is room for three trees'),
       child = null;

  /// What stands in the sky, or null for [WiredMeadow.hills].
  final Component? child;

  /// Which meadow grows here. The same seed always grows the same flowers.
  final int seed;

  /// Whether the sun comes up behind the hills, or the moon by night.
  final bool sun;

  /// Whether a rabbit sits among the flowers.
  final bool rabbit;

  /// Whether a rainbow stands behind the hills by day.
  final bool rainbow;

  /// How many blossom trees grow on the middle hill, up to three. A narrow
  /// meadow shows its middle, so they stand outside it.
  final int trees;

  /// Where no flowers grow, from and to as fractions of the scene's width,
  /// for something of your own to stand there.
  final (double, double)? clearing;

  /// Extra CSS classes, added after the component's own.
  final String? classes;

  @override
  Component build(BuildContext context) {
    final scene = MeadowScene(
      seed,
      sun: sun,
      rabbit: rabbit,
      rainbow: rainbow,
      trees: trees,
      clearing: clearing,
    );
    final sky = child;
    if (sky == null) return _hills(scene, classes);

    return Component.element(
      tag: 'div',
      classes: joinClasses(['skribble-meadow', classes]),
      children: [
        Component.element(
          tag: 'div',
          classes: 'skribble-meadow__scene',
          attributes: const {'aria-hidden': 'true'},
          children: [..._air(seed), _hills(scene, null)],
        ),
        inkFrame(WiredCard.cardCanvas, seed: seed),
        Component.element(
          tag: 'div',
          classes: 'skribble-meadow__sky',
          children: [sky],
        ),
      ],
    );
  }
}

/// Which clouds and stars drift over a meadow, in the order they are placed by
/// the stylesheet.
List<Component> _air(int seed) {
  final hand = MeadowHand(seed + 104729);
  return [
    for (var i = 1; i <= 2; i++)
      _svg(
        'skribble-cloud skribble-cloud--$i',
        '-54 -34 108 60',
        [_path(null, hand.smooth(_cloud, closed: true, wobble: .6))],
      ),
    for (var i = 1; i <= 5; i++)
      _svg(
        'skribble-star skribble-star--$i',
        '-12 -12 24 24',
        [_path(null, hand.smooth(_star, closed: true, wobble: .5))],
      ),
  ];
}

Component _hills(MeadowScene scene, String? classes) {
  final light = _translate(MeadowScene.light);
  final flowers = _Flowers(scene.plants);
  return _svg(
    joinClasses(['skribble-hills', classes]),
    '0 0 ${meadowNumber(MeadowScene.width)} ${meadowNumber(MeadowScene.height)}',
    attributes: const {'preserveAspectRatio': 'xMidYMax slice'},
    [
      if (scene.sun) ...[
        _group('skribble-by-day', light, [
          _path('skribble-glow', scene.sunGlow.first),
          _path('skribble-glow skribble-glow--near', scene.sunGlow.last),
          _path('skribble-rays', scene.sunRays),
          _path('skribble-sun', scene.sunDisc),
        ]),
        _group('skribble-by-night', light, [
          _group(null, 'translate(0 -30)', [
            _path('skribble-glow', scene.moonGlow.first),
            _path('skribble-glow skribble-glow--near', scene.moonGlow.last),
            _path('skribble-sun', scene.moonDisc),
          ]),
        ]),
      ],
      if (scene.bow case final bow?)
        _group(
          'skribble-by-day',
          _translate((x: bow.x, y: bow.y)),
          [
            for (final (i, band) in bow.bands.indexed)
              _path('skribble-bow skribble-bow--${i + 1}', band),
            _path('skribble-bow-line', bow.lines),
          ],
        ),
      ..._hill('far', scene.ridges[0]),
      ..._hill('mid', scene.ridges[1]),
      for (final tree in scene.blossomTrees)
        _group('skribble-tree', _translate((x: tree.x, y: tree.y)), [
          _path('skribble-trunk', tree.trunk),
          _path('skribble-crown', tree.crown),
          _path('skribble-blossom', tree.blossoms),
        ]),
      for (final flower in scene.middleFlowers) flowers.draw(flower),
      ..._hill('near', scene.ridges[2]),
      _path('skribble-grass', scene.grass),
      for (final (:x, :y) in scene.daisies) ...[
        // A round cap on a dot of a line, which is the shortest circle.
        _path('skribble-daisy', 'M${meadowPair((x: x, y: y))}h0'),
        _path(
          'skribble-daisy skribble-daisy-heart',
          'M${meadowPair((x: x, y: y))}h0',
        ),
      ],
      if (scene.guest case final rabbit?) _rabbit(rabbit),
      for (final flower in scene.nearFlowers) flowers.draw(flower),
      _group('skribble-by-night', null, [
        for (final (i, (:x, :y)) in scene.fireflies.indexed)
          _path(
            'skribble-firefly',
            'M${meadowPair((x: x, y: y))}h0',
            style: '--i:$i',
          ),
      ]),
      _group(
        'skribble-by-day',
        '${_translate(scene.butterfly)} rotate(18)',
        const [
          Component.element(
            tag: 'path',
            classes: 'skribble-petals',
            attributes: {'d': MeadowScene.butterflyWings},
          ),
          Component.element(
            tag: 'path',
            classes: 'skribble-feelers',
            attributes: {'d': MeadowScene.butterflyFeelers},
          ),
        ],
      ),
    ],
  );
}

/// Plants flowers, each with its place in the breeze.
class _Flowers {
  _Flowers(this.plants);

  final List<MeadowPlant> plants;
  var _index = 0;

  Component draw(MeadowFlower flower) {
    final plant = plants[flower.plant];
    return _group(
      null,
      '${_translate((x: flower.x, y: flower.y))} '
      'scale(${flower.scale.toStringAsFixed(2)})',
      [
        _group(
          'skribble-flower skribble-flower--${flower.petal + 1}',
          null,
          style: '--i:${_index++}',
          [
            _path('skribble-stem', plant.stem),
            _path('skribble-leaf', plant.leaf),
            _path('skribble-petals', plant.petals),
            if (plant.heart case final heart?) _path('skribble-heart', heart),
          ],
        ),
      ],
    );
  }
}

Component _rabbit(MeadowRabbit rabbit) => _group(
  'skribble-rabbit',
  '${_translate((x: rabbit.x, y: rabbit.y))} '
      'scale(${rabbit.scale.toStringAsFixed(2)})',
  [
    _path('skribble-fur', rabbit.tail),
    _path('skribble-fur', rabbit.ears),
    _path('skribble-blush', rabbit.insides),
    _path('skribble-fur', rabbit.body),
    _path('skribble-fur', rabbit.head),
    for (final cheek in MeadowScene.rabbitCheeks)
      _path('skribble-cheek', 'M${meadowPair(cheek)}h0'),
    for (final eye in MeadowScene.rabbitEyes)
      _path('skribble-eye', 'M${meadowPair(eye)}h0'),
    _path('skribble-blush skribble-nose', rabbit.nose),
    _path('skribble-feelers', rabbit.mouth),
  ],
);

List<Component> _hill(String name, String ridge) => [
  _path(
    'skribble-hill skribble-hill--$name',
    '${ridge}V${meadowNumber(MeadowScene.height + 4)}H-40Z',
  ),
  _path('skribble-ridge', ridge),
];

String _translate(MeadowPoint at) => 'translate(${meadowPair(at)})';

Component _svg(
  String classes,
  String viewBox,
  List<Component> children, {
  Map<String, String> attributes = const {},
}) => Component.element(
  tag: 'svg',
  classes: classes,
  attributes: {
    'viewBox': viewBox,
    ...attributes,
    'aria-hidden': 'true',
    'focusable': 'false',
  },
  children: children,
);

Component _group(
  String? classes,
  String? transform,
  List<Component> children, {
  String? style,
}) => Component.element(
  tag: 'g',
  classes: classes,
  attributes: {'transform': ?transform, 'style': ?style},
  children: children,
);

Component _path(String? classes, String data, {String? style}) =>
    Component.element(
      tag: 'path',
      classes: classes,
      attributes: {'d': data, 'style': ?style},
    );

const _cloud = <MeadowPoint>[
  (x: -33, y: 22),
  (x: -43, y: 19),
  (x: -50, y: 11),
  (x: -50, y: 0),
  (x: -43, y: -10),
  (x: -34, y: -13),
  (x: -28, y: -24),
  (x: -17, y: -31),
  (x: -4, y: -30),
  (x: 5, y: -21),
  (x: 15, y: -23),
  (x: 24, y: -21),
  (x: 31, y: -15),
  (x: 34, y: -6),
  (x: 42, y: -4),
  (x: 49, y: 2),
  (x: 50, y: 12),
  (x: 45, y: 19),
  (x: 36, y: 22),
  (x: 0, y: 21),
];

final _star = <MeadowPoint>[
  for (var i = 0; i < 8; i++)
    meadowPolar(i * math.pi / 4 - math.pi / 2, i.isEven ? 10 : 2.6),
];
