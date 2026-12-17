// Builds the offline design comparison from the repository root.
// See docs/design/ink-study/README.md for the optional homepage captures.
import 'dart:convert';
import 'dart:io';

import 'package:jaspr/server.dart';
import 'package:skribble_jaspr/skribble_jaspr.dart';
import 'package:skribble_rough/skribble_rough.dart';
import 'package:skribble_site/src/sections/notebook_art.dart';

const _study = 'docs/design/ink-study';
const _captures = '.screenshots/directions';

Future<void> main(List<String> args) async {
  Jaspr.initializeApp();
  final site = args.isEmpty ? 'apps/skribble_site/build/web' : args.single;
  final page = File('$_study/study.html').readAsStringSync();
  final replacements = {
    'style': '$skribbleCss\n${File('$_study/study.css').readAsStringSync()}',
    'script':
        '$skribbleGuideScript\n${File('$_study/study.js').readAsStringSync()}',
    'sun': _art(notebookSun),
    'rays': _art(notebookRays),
    'cactus': _art(notebookCactus),
    'arrow': notebookArrow,
    'logo': File('assets/brand/skribble-light-transparent.svg')
        .readAsStringSync()
        .replaceAll('#FADB2C', 'var(--sun)')
        .replaceAll('#2A1A40', 'currentColor')
        .replaceAll('#F59C9C', 'var(--pink)'),
    'fonts': [
      for (final (family, style) in [
        ('figtree', 'normal'),
        ('fraunces', 'normal'),
        ('fraunces', 'italic'),
      ])
        _font(family, style),
      for (final (name, file, family) in [
        ('SkribbleNoto', 'SkribbleNoto-Regular', 'noto/assets'),
        (
          'SkribbleNotoSketch',
          'SkribbleNotoSketch-Regular',
          'noto_sketch/assets',
        ),
        ('Display', 'SkribbleGentle-Black', 'recursive/lib'),
      ])
        _face(
          name,
          File('$site/fonts/$file.woff2'),
          File('packages/skribble_font_$family/fonts/OFL.txt'),
        ),
    ].join('\n'),
    'original': _homepage(),
    'rows': utf8.decode(
      (await renderComponent(
        Component.fragment([
          for (var i = 0; i < 8; i++)
            WiredBox(
              seed: i + 1,
              fillStyle: RoughFillStyle.solid,
              fill:
                  'color-mix(in oklab, var(--skribble-wash-${i % 6 + 1}) 30%, var(--skribble-paper))',
              child: const Component.text(''),
            ),
        ]),
        standalone: true,
      )).body,
    ),
    for (final entry in _parts.entries)
      entry.key: utf8
          .decode((await renderComponent(entry.value, standalone: true)).body)
          .trim(),
    for (final (name, pen) in _pens)
      '${name}Edge': InkStroke(
        [
          Op.move(PointD(14, 5)),
          Op.curveTo(PointD(47, 4), PointD(92, 6), PointD(124, 5)),
          Op.curveTo(PointD(134, 5), PointD(137, 9), PointD(136, 18)),
          Op.lineTo(PointD(135, 34)),
          Op.curveTo(PointD(135, 43), PointD(133, 46), PointD(120, 46)),
          Op.lineTo(PointD(18, 47)),
          Op.curveTo(PointD(9, 47), PointD(4, 44), PointD(4, 36)),
          Op.lineTo(PointD(4, 17)),
          Op.curveTo(PointD(4, 10), PointD(6, 5), PointD(14, 5)),
        ],
        width: 3.2,
        pen: pen,
        seed: 8,
      ).svgPathData,
    'brush': InkStroke(
      [
        Op.move(PointD(4, 17)),
        Op.curveTo(PointD(70, 2), PointD(146, 13), PointD(216, 7)),
      ],
      width: 5,
      pen: RoughPen.brush,
      seed: 8,
    ).svgPathData,
  };
  final output = File('$_study/build/index.html');
  output.parent.createSync(recursive: true);
  output.writeAsStringSync(
    page.replaceAllMapped(
      RegExp(r'\{\{(\w+)\}\}'),
      (match) => replacements[match[1]]!,
    ),
  );
  stdout.writeln(output.absolute.path);
}

const List<(String, RoughPen)> _pens = [
  ('uniform', RoughPen.uniform),
  ('fine', RoughPen.fineliner),
  ('ink', RoughPen.ink),
  ('brush', RoughPen.brush),
];

String _font(String family, String style) {
  final root = '.audit/node_modules/@fontsource-variable/$family';
  final font = File('$root/files/$family-latin-wght-$style.woff2');
  if (!font.existsSync()) return '';
  return _face(
    family,
    font,
    File('$root/LICENSE'),
    descriptors: 'font-style:$style;font-weight:300 900;',
  );
}

String _face(
  String family,
  File font,
  File license, {
  String descriptors = '',
}) {
  final bytes = base64Encode(font.readAsBytesSync());
  return '''
/* ${license.readAsStringSync()} */
@font-face {
  font-family: $family;
  $descriptors
  src: url(data:font/woff2;base64,$bytes) format("woff2");
}
''';
}

String _homepage() {
  final images = <String>[];
  for (final size in [390, 1280]) {
    for (final mode in ['light', 'dark']) {
      final file = File('$_captures/site-$size-$mode.png');
      if (!file.existsSync()) return '';
      images.add(
        '<img class="site-$size $mode" width="$size" alt="Current skribble homepage, '
        '$mode, $size pixels. A marker headline, two buttons, the install command '
        'and a hand-drawn phone surrounded by confetti." '
        'src="data:image/png;base64,${base64Encode(file.readAsBytesSync())}">',
      );
    }
  }
  return images.join('\n');
}

const _parts = <String, Component>{
  'butterfly': WiredGuide.butterfly(),
  'trail': WiredGuide.trail(),
  'install': WiredButton(
    seed: 7,
    href:
        'https://openbudgetfun.github.io/skribble/getting-started/installation',
    attributes: {'target': '_blank', 'rel': 'noopener'},
    child: Component.text('Get started ↗'),
  ),
  'primary': WiredButton(seed: 7, child: Component.text('Continue')),
  'secondary': WiredButton(
    seed: 12,
    variant: WiredButtonVariant.secondary,
    child: Component.text('Go back'),
  ),
  'divider': WiredDivider(seed: 4),
  'card': WiredCard(seed: 15, child: Component.text('Your itinerary')),
};

String _art(String svg) => svg
    .replaceAll('note-', '')
    .replaceAll('--coral', '--red')
    .replaceAll('--tangerine', '--orange');
