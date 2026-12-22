import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:skribble/src/design_tokens.g.dart';
import 'package:skribble/src/doodles/doodle_geometry.dart';
import 'package:skribble/src/notebook.dart';
import 'package:skribble/src/wired_doodle_kind.dart';
import 'package:skribble/src/wired_roughness.dart';
import 'package:skribble_rough/skribble_rough.dart';

// A resting shape. Selected and focused states take the emphasis pen.
NotebookPen _pen(String shape) => switch (shape) {
  'card' ||
  'swatch' ||
  'dialog' ||
  'snack-bar' ||
  'tooltip' ||
  'menu' => NotebookPen.surface,
  'fab' ||
  'radio-dot' ||
  'thumb' ||
  'avatar' ||
  'filled-button' => NotebookPen.emphasis,
  _ => NotebookPen.control,
};

/// Exports the same curves used by Flutter for Figma, GitHub, and browsers.
void main() {
  Directory('assets/brand').createSync(recursive: true);
  Directory('assets/flourishes').createSync(recursive: true);

  final ink = NotebookColors.hex(NotebookColors.ink);
  final paper = NotebookColors.hex(NotebookColors.paper);
  final marker = NotebookColors.hex(NotebookColors.marker);
  final night = NotebookColors.hex(NotebookColors.night);
  // The night mark uses a violet face so its white features stand out.
  for (final variant in [
    (name: 'light', ink: ink, face: marker, paper: paper),
    (
      name: 'dark',
      ink: paper,
      face: NotebookColors.hex(NotebookColors.nightFace),
      paper: night,
    ),
    (name: 'lilac', ink: ink, face: paper, paper: '#E5DDF4'),
  ]) {
    File('assets/brand/skribble-${variant.name}.svg').writeAsStringSync(
      _logoSvg(ink: variant.ink, face: variant.face, background: variant.paper),
    );
    File(
      'assets/brand/skribble-${variant.name}-transparent.svg',
    ).writeAsStringSync(_logoSvg(ink: variant.ink, face: variant.face));
  }

  for (final kind in WiredDoodleKind.values) {
    for (final seed in [1, 8, 21]) {
      File('assets/flourishes/${kind.name}-$seed.svg').writeAsStringSync(
        _svg(doodleGeometry(kind, seed: seed, amplitude: 1.25), ink),
      );
    }
  }

  // Browsers show favicons tiny, so they get a stronger pen.
  final favicon = _logoSvg(
    ink: ink,
    face: marker,
    background: paper,
    width: 6,
  );
  File('docs/site/web/favicon.svg').writeAsStringSync(favicon);
  File('apps/skribble_storybook/web/favicon.svg').writeAsStringSync(favicon);
  Directory('apps/skribble_storybook/web/icons').createSync(recursive: true);
  File('apps/skribble_storybook/web/icons/skribble.svg').writeAsStringSync(
    favicon,
  );
  // Maskable icons fill the square and keep the mark in the central safe zone.
  File(
    'apps/skribble_storybook/web/icons/skribble-maskable.svg',
  ).writeAsStringSync(
    _logoSvg(
      ink: ink,
      face: marker,
      background: paper,
      width: 6,
      bleed: true,
    ),
  );

  final shapes = <String, Object>{};

  for (final spec in [
    (name: 'button', width: 160.0, height: 44.0, radius: kSkribbleRadiusButton),
    (
      name: 'filled-button',
      width: 160.0,
      height: 44.0,
      radius: kSkribbleRadiusButton,
    ),
    (name: 'input', width: 320.0, height: 56.0, radius: kSkribbleRadiusInput),
    (name: 'card', width: 320.0, height: 160.0, radius: kSkribbleRadiusCard),
    (
      name: 'checkbox',
      width: 30.0,
      height: 30.0,
      radius: kSkribbleRadiusCheckbox,
    ),
    (name: 'switch', width: 60.0, height: 24.0, radius: 12.0),
    (name: 'chip', width: 112.0, height: 40.0, radius: 20.0),
    (name: 'swatch', width: 94.0, height: 72.0, radius: 12.0),
    (name: 'dialog', width: 400.0, height: 240.0, radius: kSkribbleRadiusCard),
    (
      name: 'text-area',
      width: 320.0,
      height: 120.0,
      radius: kSkribbleRadiusInput,
    ),
    (name: 'snack-bar', width: 400.0, height: 56.0, radius: 0.0),
    (name: 'tooltip', width: 160.0, height: 32.0, radius: 0.0),
    (name: 'menu', width: 240.0, height: 160.0, radius: kSkribbleRadiusInput),
    (name: 'segments', width: 320.0, height: 44.0, radius: 8.0),
    (name: 'search', width: 320.0, height: 48.0, radius: 24.0),
    (name: 'combo', width: 320.0, height: 48.0, radius: kSkribbleRadiusInput),
  ]) {
    final pen = _pen(spec.name);
    for (final level in WiredRoughness.values) {
      final generator = Generator(
        DrawConfig.build(
          roughness: level.roughness,
          maxRandomnessOffset: level.maxRandomnessOffset,
          lineWobble: level.lineWobble,
        ),
        SolidFiller(FillerConfig.defaultConfig),
      );
      final inset =
          pen.width() * level.pen.reach +
          1 +
          level.maxRandomnessOffset * level.roughness;
      final drawing = spec.radius == 0
          ? generator.rectangle(
              inset,
              inset,
              spec.width - 2 * inset,
              spec.height - 2 * inset,
            )
          : generator.roundedRectangle(
              inset,
              inset,
              spec.width - 2 * inset,
              spec.height - 2 * inset,
              spec.radius,
              spec.radius,
              spec.radius,
              spec.radius,
            );
      final path = drawing.sets.last.ops
          .map((op) {
            final points = op.data
                .map(
                  (p) => '${p.x.toStringAsFixed(3)} ${p.y.toStringAsFixed(3)}',
                )
                .join(' ');

            return '${switch (op.op) {
              OpType.move => 'M',
              OpType.lineTo => 'L',
              OpType.curveTo => 'C',
            }} $points';
          })
          .join(' ');
      shapes['${spec.name}/${level.name}'] = {
        'width': spec.width,
        'height': spec.height,
        'pen': pen.name,
        'strokeWidth': pen.width(),
        'path': path,
        'fillPath': _svgOps(drawing.sets.first.ops),
      };
    }
  }

  for (final spec in [
    (name: 'thumb', size: 24.0, ratio: 1.0),
    (name: 'radio', size: 48.0, ratio: 0.7),
    (name: 'radio-dot', size: 24.0, ratio: 0.7),
    (name: 'icon-button', size: 48.0, ratio: 0.85),
    (name: 'fab', size: 56.0, ratio: 1.0),
    (name: 'avatar', size: 64.0, ratio: 1.0),
  ]) {
    final pen = _pen(spec.name);
    for (final level in WiredRoughness.values) {
      final roughness = level.roughness * math.min(1.0, spec.size / 48);
      final inset =
          pen.width() * level.pen.reach +
          1 +
          level.maxRandomnessOffset * roughness;
      final generator = Generator(
        DrawConfig.build(
          roughness: roughness,
          maxRandomnessOffset: level.maxRandomnessOffset,
          lineWobble: level.lineWobble,
        ),
        SolidFiller(FillerConfig.defaultConfig),
      );
      final drawing = generator.circle(
        spec.size / 2,
        spec.size / 2,
        (spec.size - 2 * inset) * spec.ratio,
      );
      final path = drawing.sets.last.ops
          .map((op) {
            final points = op.data
                .map(
                  (p) => '${p.x.toStringAsFixed(3)} ${p.y.toStringAsFixed(3)}',
                )
                .join(' ');
            return '${switch (op.op) {
              OpType.move => 'M',
              OpType.lineTo => 'L',
              OpType.curveTo => 'C',
            }} $points';
          })
          .join(' ');
      shapes['${spec.name}/${level.name}'] = {
        'width': spec.size,
        'height': spec.size,
        'pen': pen.name,
        'strokeWidth': pen.width(),
        'path': path,
        'fillPath': _svgOps(drawing.sets.first.ops),
      };
    }
  }

  Directory('docs/design').createSync(recursive: true);
  File('docs/design/geometry.json').writeAsStringSync(
    '${const JsonEncoder.withIndent('  ').convert(shapes)}\n',
  );
  final assets = <String, String>{
    for (final file in Directory(
      'assets/flourishes',
    ).listSync().whereType<File>())
      file.uri.pathSegments.last: file.readAsStringSync(),
  };
  Directory('.screenshots/design').createSync(recursive: true);
  File('.screenshots/design/flourishes.json')
      .writeAsStringSync(jsonEncode(assets));
}

String _svgOps(List<Op> ops) => ops
    .map((op) {
      final points = op.data
          .map(
            (p) => '${p.x.toStringAsFixed(3)} ${p.y.toStringAsFixed(3)}',
          )
          .join(' ');
      return '${switch (op.op) {
        OpType.move => 'M',
        OpType.lineTo => 'L',
        OpType.curveTo => 'C',
      }} $points';
    })
    .join(' ');

/// The logo: a marker-filled face with rosy cheeks, inked in brackets.
///
/// Mirrors `WiredLogo`: the face sits a little off its outline, the way
/// every skribble marker fill does. [bleed] fills the whole square and
/// shrinks the mark into the safe zone of a maskable app icon.
String _logoSvg({
  required String ink,
  required String face,
  String? background,
  double width = 5.2,
  bool bleed = false,
}) {
  final rect = background == null
      ? ''
      : bleed
      ? '<rect width="100" height="100" fill="$background"/>'
      : '<rect width="100" height="100" rx="20" fill="$background"/>';
  final cheeks = logoCheekGeometry()
      .map((cheek) => '<path d="${cheek.svgPath}"/>')
      .join('\n');
  final strokes = logoGeometry()
      .map((stroke) => '<path d="${stroke.svgPath}"/>')
      .join('\n');
  return '''
<svg xmlns="http://www.w3.org/2000/svg" width="100" height="100" viewBox="0 0 100 100" fill="none">
$rect
<g${bleed ? ' transform="translate(15 15) scale(.7)"' : ''}>
<path d="${logoFaceGeometry().svgPath}" fill="$face" transform="translate(1.4 1.2)"/>
<g fill="#F59C9C">
$cheeks
</g>
<g stroke="$ink" stroke-width="$width" stroke-linecap="round" stroke-linejoin="round">
$strokes
</g>
</g>
</svg>
''';
}

String _svg(
  List<DoodleStroke> strokes,
  String ink, {
  String? background,
  double width = 3.125,
}) =>
    '''
<svg xmlns="http://www.w3.org/2000/svg" width="100" height="100" viewBox="0 0 100 100" fill="none">
${background == null ? '' : '<rect width="100" height="100" rx="20" fill="$background"/>'}
<g stroke="$ink" stroke-width="$width" stroke-linecap="round" stroke-linejoin="round">
${strokes.map((stroke) => '<path d="${stroke.svgPath}"/>').join('\n')}
</g>
</svg>
''';
