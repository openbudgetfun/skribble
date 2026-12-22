import 'dart:convert';
import 'dart:io';

import 'package:skribble/src/design_tokens.g.dart';
import 'package:skribble/src/notebook.dart';
import 'package:skribble/src/wired_font.dart';
import 'package:skribble/src/wired_roughness.dart';
import 'package:skribble_rough/skribble_rough.dart';

/// Exports the bundled fonts and editable pen specimens from repository root.
Future<void> main(List<String> arguments) async {
  if (arguments.isNotEmpty) {
    stderr.writeln('Usage: dart run packages/skribble/tool/design_kit.dart');
    exitCode = 64;
    return;
  }

  await exportDesignKit(Directory.current, Directory('build/design-kit'));
  stdout.writeln('Design kit: build/design-kit/index.html');
}

/// Copies assets from [repository] into [destination], with a portable preview.
/// Existing kit files are replaced; unrelated files are left untouched.
Future<void> exportDesignKit(
  Directory repository,
  Directory destination,
) async {
  final fonts = Directory('${destination.path}/fonts');
  final specimens = Directory('${destination.path}/specimens');
  final plugin = Directory('${destination.path}/figma-noto');
  await plugin.create(recursive: true);
  for (final file in ['manifest.json', 'code.js']) {
    await File('${repository.path}/docs/design/figma-noto/$file')
        .copy('${plugin.path}/$file');
  }
  final fontRecords = <Map<String, Object>>[];
  final specimenRecords = <Map<String, Object>>[];
  final css = StringBuffer();
  final preview = StringBuffer();
  await fonts.create(recursive: true);
  await specimens.create(recursive: true);

  // The default lettering comes first: Noto, then the other levels.
  for (final font in WiredFont.notoFonts) {
    final family = font.familyFor(WiredRoughness.playful);
    final filename = '$family-Regular.ttf';
    await File(
      '${repository.path}/packages/${font.assetPackage}/assets/fonts/$filename',
    ).copy('${fonts.path}/$filename');
    fontRecords.add({
      'file': 'fonts/$filename',
      'family': family,
      'style': 'Regular',
      'postScriptName': '$family-Regular',
      'weight': 400,
      'italic': false,
      'default': font == WiredFont.noto,
    });
    css.writeln('''
@font-face { font-family: '$family'; src: url('fonts/$filename');
  font-weight: 400; font-style: normal; }
''');
    preview.writeln('''
<section style="font-family: '$family'"><h2>$family</h2>
<p>Little plans, big days. Café, piñata, £12.50, €42. Ελληνικά, кириллица.</p>
<p>Regular 400 only: Noto levels have one face.</p></section>
''');
  }

  for (final font in WiredFont.recursiveFonts) {
    for (final level in WiredRoughness.values) {
      final family = font.familyFor(level);

      for (final style in ['Regular', 'Bold', 'Italic', 'BoldItalic']) {
        final filename = '$family-$style.ttf';
        final weight = style.startsWith('Bold') ? 700 : 400;
        final italic = style.endsWith('Italic');
        await File(
          '${repository.path}/packages/skribble_font_recursive/lib/fonts/$filename',
        ).copy('${fonts.path}/$filename');
        fontRecords.add({
          'file': 'fonts/$filename',
          'family': family,
          'style': style == 'BoldItalic' ? 'Bold Italic' : style,
          'postScriptName': '$family-$style',
          'weight': weight,
          'italic': italic,
        });
        css.writeln('''
@font-face { font-family: '$family'; src: url('fonts/$filename');
  font-weight: $weight; font-style: ${italic ? 'italic' : 'normal'}; }
''');
      }

      preview.writeln('''
<section style="font-family: '$family'"><h2>$family</h2>
<p>Little plans, big days. Café, piñata, £12.50, €42.</p>
<p><b>Bold 700</b> · <i>Italic 400</i> · <b><i>Bold Italic 700</i></b></p></section>
''');
    }
  }

  await File(
    '${repository.path}/packages/skribble_font_recursive/lib/fonts/OFL.txt',
  ).copy('${fonts.path}/OFL.txt');
  await File(
    '${repository.path}/packages/skribble_font_noto_sketch/assets/fonts/OFL.txt',
  ).copy('${fonts.path}/OFL-Noto.txt');
  await File('${repository.path}/LICENSE').copy('${destination.path}/LICENSE');
  await File('${repository.path}/docs/site/content/reference/design-kit.md')
      .copy('${destination.path}/README.md');

  for (final level in WiredRoughness.values) {
    preview.writeln(
      '<h2>${level.name} pen specimens</h2><div class="specimens">',
    );

    for (final specimen in designSpecimens) {
      final file = '${level.name}-${specimen.name}.svg';
      await File('${specimens.path}/$file').writeAsString(specimen.svg(level));
      specimenRecords.add({
        'file': 'specimens/$file',
        'name': specimen.name,
        'roughness': level.name,
        'layoutWidth': specimen.width,
        'layoutHeight': specimen.height,
        'inkBox': [
          specimen.x,
          specimen.y,
          specimen.inkWidth,
          specimen.inkHeight,
        ],
        'pen': specimen.pen.name,
        'strokeWidth': specimen.pen.width(),
        'pressed': specimen.pressed,
        'reducedMotionFile':
            'specimens/${level.name}-${specimen.pressed ? 'button' : specimen.name}.svg',
      });
      preview.writeln('''
<figure><img src="specimens/$file" alt="${specimen.name}">
<figcaption>${specimen.name} · ${specimen.width} × ${specimen.height}</figcaption></figure>
''');
    }

    preview.writeln('</div>');
  }

  final colors = {
    'paper': NotebookColors.hex(NotebookColors.paper),
    'night': NotebookColors.hex(NotebookColors.night),
    'ink': NotebookColors.hex(NotebookColors.ink),
    'accent': NotebookColors.hex(NotebookColors.accent),
    'marker': NotebookColors.hex(NotebookColors.marker),
    'active': NotebookColors.hex(NotebookColors.active),
  };
  await File('${destination.path}/manifest.json').writeAsString(
    '${const JsonEncoder.withIndent('  ').convert({
      'theme': 'Notebook',
      'figma': {
        'family': 'Skribble Noto',
        'style': 'Regular',
        'font': 'fonts/SkribbleNoto-Regular.ttf',
        'plugin': 'figma-noto/manifest.json',
      },
      'colors': colors,
      'strokeWidths': {for (final pen in NotebookPen.values) pen.name: pen.width()},
      'fonts': fontRecords,
      'specimens': specimenRecords,
      'motion': {
        'pressMs': kSkribbleMotionPressMs,
        'entryRevealMs': kSkribbleMotionDrawMs,
        'revealOnce': true,
      },
    })}\n',
  );
  await File('${destination.path}/index.html').writeAsString('''
<!doctype html><html lang="en"><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>skribble · Notebook design kit</title><link rel="icon" href="data:,"><style>
$css
:root { ${colors.entries.map((e) => '--${e.key}:${e.value};').join()} }
body { margin: 0 auto; padding: 40px clamp(18px,5vw,70px); max-width: 1040px;
  background: var(--paper); color: var(--ink); font: 17px/1.55 SkribbleNoto, sans-serif; }
h1 { font-size: clamp(38px,7vw,76px); line-height: 1.1; margin: .35em 0; letter-spacing: -.045em; }
h2 { margin: 28px 0 6px; overflow-wrap: anywhere; }
p { margin: .4em 0; max-width: 62ch; }
a { color: inherit; text-underline-offset: 4px; }
mark { background: var(--marker); color: inherit; padding: 0 .15em; }
code { overflow-wrap: anywhere; }
section { padding: 12px 0 22px; border-bottom: 1px solid #dbd5e6; }
.specimens, .chips { display: flex; flex-wrap: wrap; align-items: center; gap: 20px; }
.chips { margin: 24px 0; }
.chips span { display: inline-flex; gap: 8px; align-items: center; }
.chips i { width: 1.2em; height: 1.2em; border-radius: 52% 48% 54% 45%; transform: rotate(-6deg); }
figure { margin: 12px 0; max-width: 100%; }
figcaption { margin-top: 8px; font-size: 14px; }
img { max-width: 100%; }
.roles { display: grid; grid-template-columns: repeat(auto-fit,minmax(min(100%,280px),1fr)); gap: 24px; margin: 30px 0; }
.example { display: grid; place-items: center; min-height: 132px; }
.sample { position: relative; max-width: 100%; }
.sample img { display: block; position: relative; }
.sample span { display: grid; align-content: center; justify-items: start; position: absolute; inset: 0 18px; }
.button span { justify-items: center; font-weight: bold; }
.button::before, .card::before { content: ""; position: absolute; inset: 5px 2px; border-radius: 9px; background: var(--accent); }
.card::before { inset: 2px; border-radius: 15px; background: color-mix(in oklab, var(--active) 15%, var(--paper)); }
.card span { gap: 6px; }
.field span { color: color-mix(in oklab, var(--ink) 74%, var(--paper)); }
.roles figure { margin: 0; text-align: center; }
.roles b { display: block; font-size: 20px; }
@media (max-width: 630px) { .example { min-height: 0; } }
</style>
<header>skribble / Design kit</header>
<h1>Notebook</h1>
<p>Plain skribble Noto keeps the words clear. Use a fine line to group, a firmer line for controls and full ink for the <mark>next action</mark>.</p>
<div class="chips">
${[('accent', 'Primary'), ('active', 'Switched on'), ('marker', 'Selected'), ('ink', 'Ink'), ('night', 'Night')].map((pair) => '<span><i style="background: var(--${pair.$1})"></i>${pair.$2} · ${colors[pair.$1]}</span>').join()}
</div>
<div class="roles">
${[
    ('card', '<mark>Today</mark>Water the cactus', 'Card or rule'),
    ('field', 'Write a note', 'Idle field'),
    ('button', 'Save note', 'Primary action'),
  ].map((example) {
    final (name, content, role) = example;
    final pen = designSpecimens.firstWhere((s) => s.name == name).pen;
    final width = pen.width();
    final digits = width == width.round() ? 0 : 1;
    return '''
<figure>
  <div class="example"><div class="sample $name">
    <img src="specimens/playful-$name.svg" alt=""><span>$content</span>
  </div></div>
  <figcaption><b>${width.toStringAsFixed(digits)} px</b>$role</figcaption>
</figure>''';
  }).join()}
</div>
<p><a href="README.md">Setup and motion</a> · <a href="manifest.json">Tokens and dimensions</a> · <a href="fonts/SkribbleNoto-Regular.ttf">Download skribble Noto</a></p>
<p>In Figma desktop, install the font and import <code>figma-noto/manifest.json</code> under Plugins → Development. Choose selected labels or the Notebook library.</p>
$preview
</html>
''');
}

/// Fixed design examples. Layout sizes are handoff choices, not widget minima.
const designSpecimens = [
  DesignSpecimen(
    'button',
    160,
    48,
    y: 2,
    inkHeight: 44,
    radius: kSkribbleRadiusButton,
  ),
  DesignSpecimen(
    'button-pressed',
    160,
    48,
    y: 2,
    inkHeight: 44,
    radius: kSkribbleRadiusButton,
    pressed: true,
  ),
  DesignSpecimen(
    'field',
    280,
    56,
    radius: kSkribbleRadiusInput,
    pen: NotebookPen.control,
  ),
  DesignSpecimen(
    'card',
    280,
    130,
    radius: kSkribbleRadiusCard,
    pen: NotebookPen.surface,
  ),
  DesignSpecimen('focus-ring', 168, 56, radius: 8),
  DesignSpecimen(
    'navigation-selected',
    72,
    80,
    x: 8,
    y: 17,
    inkWidth: 56,
    inkHeight: 28,
    radius: 14,
    hachure: true,
  ),
];

/// An editable pen specimen with independent layout and ink rectangles.
class DesignSpecimen {
  /// Defines [name], layout [width]/[height], and an optional inner ink box.
  /// [x] and [y] locate it; [inkWidth]/[inkHeight] default to the layout size.
  /// [radius] rounds corners; [pressed] reinforces the pen; [hachure] fills it.
  const DesignSpecimen(
    this.name,
    this.width,
    this.height, {
    this.x = 0,
    this.y = 0,
    double? inkWidth,
    double? inkHeight,
    this.radius = 0,
    this.pen = NotebookPen.emphasis,
    this.pressed = false,
    this.hachure = false,
  }) : inkWidth = inkWidth ?? width,
       inkHeight = inkHeight ?? height;

  /// File and layer identifier.
  final String name;

  /// Layout frame width in logical pixels.
  final double width;

  /// Layout frame height in logical pixels.
  final double height;

  /// Ink box horizontal origin.
  final double x;

  /// Ink box vertical origin.
  final double y;

  /// Ink box width before reserving pen bleed.
  final double inkWidth;

  /// Ink box height before reserving pen bleed.
  final double inkHeight;

  /// Radius before the generator clamps it to fit the inset rectangle.
  final double radius;

  /// How strongly the resting outline is drawn.
  final NotebookPen pen;

  /// Whether this shows the fully pressed pen at 125 percent width.
  final bool pressed;

  /// Whether to include selected-navigation hatching.
  final bool hachure;

  /// Generates stable editable paths using the runtime engine for [level].
  ///
  /// Pen-inked outlines are exported as filled shapes, exactly as the app
  /// paints them. The pressed state reinforces those shapes with a thin
  /// stroke, which is how the runtime adds pen pressure.
  String svg(WiredRoughness level) {
    final strokeWidth = pen.width();
    final config = DrawConfig.build(
      roughness: level.roughness,
      maxRandomnessOffset: level.maxRandomnessOffset,
      lineWobble: level.lineWobble,
      pen: level.pen,
      seed: 1,
    );
    final filler = hachure
        ? HachureFiller(FillerConfig.build(drawConfig: config, hachureGap: 2))
        : NoFiller();
    final generator = Generator(config, filler);
    // Matches WiredBase's reserved bleed; pressure changes only pen width.
    final bleed =
        strokeWidth * level.pen.reach +
        1 +
        level.maxRandomnessOffset * level.roughness;
    final figure = generator.roundedRectangle(
      x + bleed,
      y + bleed,
      inkWidth - 2 * bleed,
      inkHeight - 2 * bleed,
      radius,
      radius,
      radius,
      radius,
    );
    final ink = StringBuffer();
    final inkColor = switch (pen) {
      NotebookPen.surface => '#958EA3',
      NotebookPen.control => '#635876',
      NotebookPen.emphasis => NotebookColors.hex(NotebookColors.ink),
    };
    final reinforcement = strokeWidth * 0.25;

    for (final path in DrawableInk(
      figure,
      outlineWidth: strokeWidth,
      sketchWidth: 2,
    ).svgPaths()) {
      final outline = path.type == OpSetType.path;
      final attributes = path.filled
          ? (pressed && outline
                ? 'stroke-width="$reinforcement"'
                : 'stroke="none"')
          : 'fill="none" stroke-width="${path.strokeWidth}"';
      ink.writeln('<path d="${path.data}" $attributes/>');
    }

    return '''
<svg xmlns="http://www.w3.org/2000/svg" width="$width" height="$height" viewBox="0 0 $width $height">
<title>$name, ${level.name}</title>
<desc>Static completed ink. Layout frame is separate from painted geometry.</desc>
<g id="layout-bounds" fill="none" stroke="none"><rect width="$width" height="$height"/></g>
<g id="ink" fill="$inkColor" stroke="$inkColor" stroke-linecap="round" stroke-linejoin="round">
$ink</g>
</svg>
''';
  }
}
