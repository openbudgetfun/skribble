import 'dart:convert';
import 'dart:io';

import 'package:skribble_jaspr/src/meadow_scene.dart';
import 'package:test/test.dart';

/// Holds this package's meadow and `skribble_core`'s together.
///
/// Both grow from the same seeds, step for step. This test records what
/// [MeadowScene] grows in `design/meadow-parity.json`, and
/// `rust/core/src/meadow/scene.rs` grows the same scenes and compares every
/// line. After a change to the scene, record it again and make the same change
/// in Rust:
///
/// ```sh
/// UPDATE_MEADOW_PARITY=1 dart test test/meadow_parity_test.dart
/// ```
void main() {
  test('the recorded meadows are the ones this package grows', () {
    final file = File('../../design/meadow-parity.json');
    final grown =
        '${const JsonEncoder.withIndent('  ').convert({
          'scenes': [
            _record(6, sun: true, rabbit: true, rainbow: true, trees: 3),
            _record(2, sun: true),
            _record(41, clearing: (.3, .55)),
          ],
        })}\n';

    if (Platform.environment['UPDATE_MEADOW_PARITY'] == '1') {
      file.writeAsStringSync(grown);
    }

    expect(
      jsonDecode(file.readAsStringSync()),
      jsonDecode(grown),
      reason: 'Record the scene again, and change skribble_core with it.',
    );
  });
}

Map<String, Object?> _record(
  int seed, {
  bool sun = false,
  bool rabbit = false,
  bool rainbow = false,
  int trees = 0,
  (double, double)? clearing,
}) {
  final scene = MeadowScene(
    seed,
    sun: sun,
    rabbit: rabbit,
    rainbow: rainbow,
    trees: trees,
    clearing: clearing,
  );
  return {
    'seed': seed,
    'sun': sun,
    'rabbit': rabbit,
    'rainbow': rainbow,
    'trees': trees,
    'clearing': clearing == null ? null : [clearing.$1, clearing.$2],
    'light': sun
        ? [
            ...scene.sunGlow,
            scene.sunRays,
            scene.sunDisc,
            ...scene.moonGlow,
            scene.moonDisc,
          ]
        : null,
    'plants': [
      for (final plant in scene.plants)
        [plant.stem, plant.leaf, plant.petals, ?plant.heart],
    ],
    'ridges': scene.ridges,
    'middleFlowers': scene.middleFlowers.map(_flower).toList(),
    'nearFlowers': scene.nearFlowers.map(_flower).toList(),
    'grass': scene.grass,
    'daisies': scene.daisies.map(meadowPair).toList(),
    'fireflies': scene.fireflies.map(meadowPair).toList(),
    'butterfly': meadowPair(scene.butterfly),
    'blossomTrees': [
      for (final tree in scene.blossomTrees)
        [_at(tree.x, tree.y), tree.trunk, tree.crown, tree.blossoms],
    ],
    'bow': switch (scene.bow) {
      final bow? => [_at(bow.x, bow.y), ...bow.bands, bow.lines],
      null => null,
    },
    'guest': switch (scene.guest) {
      final guest? => [
        _at(guest.x, guest.y),
        guest.tail,
        guest.ears,
        guest.insides,
        guest.body,
        guest.head,
        guest.nose,
        guest.mouth,
      ],
      null => null,
    },
  };
}

String _at(double x, double y) => meadowPair((x: x, y: y));

List<Object> _flower(MeadowFlower flower) => [
  _at(flower.x, flower.y),
  flower.scale.toStringAsFixed(4),
  flower.plant,
  flower.petal,
];
