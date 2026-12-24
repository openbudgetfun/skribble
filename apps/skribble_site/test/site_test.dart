import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:html/dom.dart' as html;
import 'package:html/parser.dart' as parser;
import 'package:jaspr/server.dart';
import 'package:skribble_jaspr/skribble_jaspr.dart'
    show kSkribbleFontLoaderScript;
import 'package:skribble_site/skribble_site.dart';
import 'package:skribble_site/src/ink.dart';
import 'package:test/test.dart';

final Directory _root = findWorkspaceRoot();
final SiteAssets _assets = loadSiteAssets(_root);

Future<html.Document> _render(Component page) async {
  final response = await renderComponent(page);

  return parser.parse(utf8.decode(response.body));
}

void main() {
  setUpAll(Jaspr.initializeApp);

  group('SiteConfig', () {
    test('normalizes base paths and site URLs', () {
      final config = SiteConfig.normalized(
        basePath: 'skribble',
        siteUrl: 'https://openbudgetfun.github.io/skribble/',
      );

      expect(config.basePath, '/skribble/');
      expect(config.siteUrl, 'https://openbudgetfun.github.io/skribble');
      expect(
        config.absolute('404.html'),
        'https://openbudgetfun.github.io/skribble/404.html',
      );
    });

    test('defaults to the skribble.dev root', () {
      final config = SiteConfig.normalized();

      expect(config.basePath, '/');
      expect(config.absolute(''), 'https://skribble.dev/');
    });
  });

  group('landing page', () {
    late html.Document page;

    setUpAll(() async {
      page = await _render(
        LandingPage(
          config: SiteConfig.normalized(basePath: '/skribble/'),
          assets: _assets,
        ),
      );
    });

    test('resolves every relative URL against the base path', () {
      expect(page.querySelector('base')?.attributes['href'], '/skribble/');
      expect(
        page.querySelector('link[rel="canonical"]')?.attributes['href'],
        'https://skribble.dev/',
      );
    });

    test('previews as a large card when the link is shared', () {
      String? meta(String key) =>
          (page.querySelector('meta[property="$key"]') ??
                  page.querySelector('meta[name="$key"]'))
              ?.attributes['content'];

      expect(meta('og:image'), 'https://skribble.dev/docs/share-card.png');
      expect(meta('og:image:width'), '1200');
      expect(meta('og:image:height'), '630');
      expect(meta('og:image:alt'), contains('spring meadow'));
      expect(meta('og:title'), page.querySelector('title')?.text);
      expect(meta('og:description'), meta('description'));
      expect(meta('twitter:card'), 'summary_large_image');
      expect(meta('twitter:image'), meta('og:image'));
      expect(meta('twitter:title'), meta('og:title'));
      expect(meta('twitter:description'), meta('og:description'));
      expect(meta('twitter:image:alt'), meta('og:image:alt'));
    });

    test('letters the page in Noto', () {
      final css = File('${_root.path}/apps/skribble_site/web/site.css')
          .readAsStringSync();

      expect(criticalFaces.first.$1, 'SkribbleNoto');
      expect(css, contains('--font-body: "SkribbleNoto"'));
      expect(css, contains('--font-display: var(--font-body);'));
    });

    test('letters headings in Noto without a faux bold', () {
      final css = File('${_root.path}/apps/skribble_site/web/site.css')
          .readAsStringSync();
      final headings = RegExp(r'h1,\s*h2,\s*h3\s*\{([^}]*)\}').firstMatch(css);

      expect(headings, isNotNull);
      expect(headings![1], contains('font-family: var(--font-display);'));
      expect(css, contains('font-synthesis: none;'));
    });

    test('shows what the chart and map packages draw', () {
      final section = page.getElementById('charts-maps')!;
      final widgets = section.querySelectorAll('h3 code').map((c) => c.text);
      final links = section
          .querySelectorAll('a')
          .map((a) => a.attributes['href']);
      final drawings = section.querySelectorAll('svg[role="img"]');

      expect(widgets, ['WiredFinancialChart', 'WiredMap']);
      expect(links, containsAll([SiteLinks.charts, SiteLinks.maps]));
      expect(drawings, hasLength(2));
      expect(
        drawings.map((svg) => svg.attributes['aria-label']),
        everyElement(isNotEmpty),
      );
      expect(section.text, contains('flutter pub add skribble_charts'));
      expect(section.text, contains('flutter pub add skribble_maps'));
      expect(section.querySelector('.chart-price--mark')?.text, '145.00');
    });

    test('has one h1 and labelled sections', () {
      expect(page.querySelectorAll('h1'), hasLength(1));

      for (final section in page.querySelectorAll('section')) {
        final labelledBy = section.attributes['aria-labelledby'];
        expect(
          labelledBy,
          isNotNull,
          reason: section.outerHtml.substring(0, 80),
        );
        expect(page.getElementById(labelledBy!), isNotNull, reason: labelledBy);
      }
    });

    test('renders every section the header links to', () {
      for (final id in ['widgets', 'pens', 'fonts', 'ink', 'art', 'code']) {
        expect(page.getElementById(id), isNotNull, reason: id);
      }
    });

    test('gives every image alternative text', () {
      for (final image in page.querySelectorAll('img')) {
        expect(image.attributes['alt'], isNotEmpty, reason: image.outerHtml);
      }
    });

    test('labels every form control', () {
      for (final input in page.querySelectorAll('input')) {
        final id = input.attributes['id'];
        final labelled =
            input.attributes.containsKey('aria-label') ||
            _hasAncestor(input, 'label') ||
            (id != null && page.querySelector('label[for="$id"]') != null);

        expect(labelled, isTrue, reason: input.outerHtml);
      }
    });

    test('hides decorative ink from assistive technology', () {
      final inks = page.querySelectorAll('svg.ink');
      expect(inks, isNotEmpty);

      for (final ink in inks) {
        final decorative = ink.attributes['aria-hidden'] == 'true';
        final labelled =
            ink.attributes['role'] == 'img' &&
            (ink.attributes['aria-label'] ?? '').isNotEmpty;

        expect(decorative || labelled, isTrue);
      }
    });

    test('lets every stroke draw itself on', () {
      final strokes = page.querySelectorAll('svg.ink path.ink-line');
      expect(strokes, isNotEmpty);

      for (final stroke in strokes) {
        expect(
          stroke.attributes['pathLength'] ?? stroke.attributes['pathlength'],
          '1',
        );
      }
    });

    test('draws each pen variant of the phone', () {
      final phone = page.querySelector('.phone')!;

      expect(phone.attributes['data-pen'], 'playful');
      for (final pen in ['gentle', 'playful', 'expressive']) {
        expect(phone.querySelectorAll('.pen--$pen'), isNotEmpty, reason: pen);
      }
    });

    test('shows the Flutter pen roughness and wobble values', () {
      final cards = page.querySelectorAll('.pen-card');
      expect(cards, hasLength(3));
      final roughness =
          (jsonDecode(
                File('${_root.path}/design/tokens.json').readAsStringSync(),
              ) as Map<String, dynamic>)['roughness']
              as Map<String, dynamic>;
      for (final (index, pen) in Pen.values.indexed) {
        final values = cards[index]
            .querySelectorAll('.pen-stats dd')
            .map((element) => element.text)
            .toList();
        final expected = roughness[pen.name] as Map<String, dynamic>;
        expect(values, [
          '${(expected['roughness'] as num).toDouble()}',
          '${(expected['lineWobble'] as num).toDouble()}',
        ], reason: pen.name);
      }
    });

    test('only loads its own scripts and styles', () {
      final scripts = page
          .querySelectorAll('script[src]')
          .map((script) => script.attributes['src']);
      final styles = page
          .querySelectorAll('link[rel="stylesheet"]')
          .map((link) => link.attributes['href']);

      expect(scripts, ['site.js']);
      // site.css is inlined, so the first paint waits on no request.
      expect(styles, isEmpty);
      expect(
        page.querySelectorAll('head style').map((style) => style.text).join(),
        contains('.skribble-page'),
      );
    });

    test('letters the first frame without waiting for a font', () {
      final inline = page
          .querySelectorAll('head script:not([src])')
          .map((script) => script.text)
          .join();

      // Nothing to preload or wait for: the core slices are inline.
      expect(page.querySelectorAll('link[rel="preload"][as="font"]'), isEmpty);
      expect(inline, contains(kSkribbleFontLoaderScript));
      expect(inline, isNot(contains('inking')));
      expect(inline, isNot(contains('setTimeout(show')));
    });

    test('draws the theme button in the first frame', () {
      // Showing it from a script moved the menu to make room for it.
      final toggle = page.querySelector('.theme-toggle')!;
      expect(toggle.attributes, isNot(contains('hidden')));
      expect(toggle.attributes['aria-label'], isNotEmpty);
    });

    test('inlines the code face the build hands it', () async {
      final withMono = await _render(
        LandingPage(
          config: SiteConfig.normalized(basePath: '/skribble/'),
          assets: _assets.withInlineFaces([
            (family: 'SkribbleMonoPlayful', weight: 400, woff2: [1, 2, 3]),
          ]),
        ),
      );
      final inline = withMono
          .querySelectorAll('head script:not([src])')
          .map((script) => script.text)
          .join();

      expect(inline, contains('new FontFace("SkribbleMonoPlayful",b,'));
      expect(inline, contains('weight:"400"'));
      expect(inline, contains('atob("AQID")'));
    });

    test('serves every font face as a web font', () {
      final css = page
          .querySelectorAll('head style')
          .map((style) => style.text)
          .join();

      expect(css, isNot(contains('.ttf')));
      for (final family in _assets.fonts) {
        expect(css, contains('font-family:"${family.family}"'));
        for (final face in family.faces) {
          final inlined = criticalFaces.any(
            (critical) =>
                critical.$1 == family.family &&
                critical.$3 == face.weight &&
                !face.italic,
          );
          expect(
            css,
            inlined
                ? isNot(contains('fonts/${face.webFile}"'))
                : contains('fonts/${face.webFile}'),
            reason: face.file,
          );
          expect(
            css,
            contains('fonts/${face.webFileFor(WebFontSubset.extended)}'),
            reason: face.file,
          );
        }
      }
    });

    test('offers every font family in the tester', () {
      final picks = page
          .querySelectorAll('input[name="font-family"]')
          .map((input) => input.attributes['value']);

      expect(picks, [for (final family in _assets.fonts) family.family]);
      expect(picks.first, 'SkribbleNoto');
      expect(
        page
            .querySelector('input[name="font-family"][checked]')
            ?.attributes['value'],
        'SkribbleNoto',
      );
      expect(
        page.querySelector('[data-font-install]')?.text,
        'flutter pub add skribble_font_noto',
      );
    });

    test('tells Recursive users to declare the faces they use', () {
      String? install(String family) => page
          .querySelector('input[name="font-family"][value="$family"]')
          ?.attributes['data-install'];

      expect(
        install('SkribbleNotoLively'),
        'flutter pub add skribble_font_noto_lively',
      );
      expect(
        install('SkribbleGentle'),
        'flutter pub add skribble_font_recursive && '
        'dart run skribble_font_recursive:pubspec_fonts --level gentle',
      );
      expect(
        install('SkribbleMonoPlayful'),
        endsWith('--font mono --level playful'),
      );
    });

    test('keeps internal links relative so the base path applies', () {
      for (final link in page.querySelectorAll('a[href]')) {
        final href = link.attributes['href']!;
        if (href.startsWith('https://')) continue;

        expect(href.startsWith('/'), isFalse, reason: href);
      }
    });

    test('links only to documentation pages that exist', () {
      final content = '${_root.path}/docs/site/content';
      final docsLinks = page
          .querySelectorAll('a[href^="docs/"]')
          .map((link) => Uri.parse(link.attributes['href']!).path)
          .toSet();

      expect(docsLinks, isNotEmpty);

      for (final href in docsLinks) {
        final route = href
            .substring('docs/'.length)
            .replaceFirst(RegExp(r'/$'), '');
        if (route.isEmpty || route == 'storybook') continue;

        expect(
          File('$content/$route.md').existsSync(),
          isTrue,
          reason: '$href has no docs/site/content/$route.md',
        );
      }
    });

    test('renders the same markup every build', () async {
      final again = await _render(
        LandingPage(
          config: SiteConfig.normalized(basePath: '/skribble/'),
          assets: _assets,
        ),
      );

      expect(again.outerHtml, page.outerHtml);
    });
  });

  group('not found page', () {
    late html.Document page;

    setUpAll(() async {
      page = await _render(
        NotFoundPage(config: SiteConfig.normalized(), assets: _assets),
      );
    });

    test('is kept out of search results', () {
      expect(
        page.querySelector('meta[name="robots"]')?.attributes['content'],
        'noindex',
      );
    });

    test('redirects old documentation links before painting', () {
      final inline = page
          .querySelectorAll('head script:not([src])')
          .map((script) => script.text)
          .join();

      expect(inline, contains("'docs/'"));
      expect(inline, contains('#fonts'));
    });

    test('draws the meadow that the eraser went over', () {
      final drawing = page.querySelector('.lost svg.erased')!;
      expect(drawing.attributes['role'], 'img');
      expect(drawing.attributes['aria-label'], contains('rubbed out'));
      // The eraser's path is as wide as an eraser, over the scene and under
      // the pencil lines it left.
      final classes = [
        for (final part in drawing.querySelectorAll('[class]'))
          part.attributes['class'],
      ];
      expect(
        classes.indexOf('rubbed'),
        lessThan(classes.indexOf('pencilled')),
      );
      for (final stroke in drawing.querySelectorAll('.rubbed path')) {
        expect(stroke.attributes['stroke'], 'var(--paper)');
      }
      expect(classes, contains('eraser'));
    });

    test('offers a way home and to the docs', () {
      final hrefs = page
          .querySelectorAll('.lost a')
          .map((link) => link.attributes['href']);

      expect(hrefs, containsAll(['./', 'docs/']));
    });
  });

  group('design tokens', () {
    late Map<String, dynamic> tokens;
    late String css;

    setUpAll(() {
      tokens = jsonDecode(
        File('${_root.path}/design/tokens.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      css = File('${_root.path}/apps/skribble_site/web/site.css')
          .readAsStringSync();
    });

    String rootVariable(String name) =>
        RegExp('--$name:\\s*([^;]+);').firstMatch(css)!.group(1)!.trim();

    test('uses the Flutter pen presets from design/tokens.json', () {
      final presets = tokens['roughness'] as Map<String, dynamic>;
      for (final pen in Pen.values) {
        final preset = presets[pen.name] as Map<String, dynamic>;
        expect(
          pen.roughness,
          (preset['roughness'] as num).toDouble(),
          reason: '${pen.name}.roughness',
        );
        expect(
          pen.maxRandomnessOffset,
          (preset['maxRandomnessOffset'] as num).toDouble(),
          reason: '${pen.name}.maxRandomnessOffset',
        );
        expect(
          pen.lineWobble,
          (preset['lineWobble'] as num).toDouble(),
          reason: '${pen.name}.lineWobble',
        );
      }
    });

    test('uses the design swatches and night tints in site.css', () {
      final swatches = tokens['swatches'] as Map<String, dynamic>;
      for (final (variable, swatch) in [
        ('ink', 'ink'),
        ('paper', 'paper'),
        ('coral', 'tomato'),
        ('sun', 'sunshine'),
        ('tangerine', 'tangerine'),
        ('sky', 'sky'),
        ('mint', 'mint'),
        ('pink', 'bubblegum'),
        ('magenta', 'magenta'),
        ('lilac', 'grape'),
      ]) {
        expect(
          rootVariable(variable),
          (swatches[swatch] as Map<String, dynamic>)['hex'],
          reason: '--$variable',
        );
      }
      expect(
        rootVariable('sun-night'),
        _nightTint(tokens, 'sunshine'),
        reason: '--sun-night',
      );
      expect(
        rootVariable('tangerine-night'),
        _nightTint(tokens, 'tangerine'),
        reason: '--tangerine-night',
      );
    });
  });

  group('workspace assets', () {
    test('resolves every emoji colour token', () {
      expect(_assets.emoji, hasLength(featuredEmoji.length));

      for (final art in _assets.emoji) {
        expect(art.svg, isNot(contains('data-include')), reason: art.name);
        expect(
          RegExp('(fill|stroke)="(?!none|#)[^"]*"').hasMatch(art.svg),
          isFalse,
          reason: art.name,
        );
      }
    });

    test('finds every featured icon', () {
      expect(_assets.icons.map((icon) => icon.name), featuredIcons);

      for (final icon in _assets.icons) {
        expect(icon.paths, isNotEmpty, reason: icon.name);
      }
    });

    test('ships font files that exist', () {
      for (final family in _assets.fonts) {
        final fonts =
            '${_root.path}/packages/${family.package}/${family.fontsFolder}';

        for (final face in family.faces) {
          expect(
            File('$fonts/${face.file}').existsSync(),
            isTrue,
            reason: face.file,
          );
        }
        expect(File('$fonts/OFL.txt').existsSync(), isTrue);
      }
    });

    test('shows the Recursive families and every Noto level it can find', () {
      final families = _assets.fonts.map((family) => family.family).toList();

      expect(
        families,
        containsAll([
          'SkribblePlayful',
          'SkribbleGentle',
          'Skribble',
          'SkribbleMonoPlayful',
        ]),
      );
      for (final family in fontFamilies) {
        final present = Directory(
          '${_root.path}/packages/${family.package}',
        ).existsSync();

        expect(
          families.contains(family.family),
          present,
          reason: family.family,
        );
      }
    });

    test('recolours the logo for both themes', () {
      expect(_assets.logoSvg, contains('currentColor'));
      expect(_assets.logoSvg, contains('var(--logo-face)'));
      expect(_assets.logoSvg, isNot(contains('width="100"')));
    });

    test('counts the shipped artwork', () {
      expect(_assets.emojiCount, greaterThan(1000));
      expect(_assets.iconCount, greaterThan(1000));
    });
  });

  test('builds a deployable folder', () async {
    final output = Directory.systemTemp.createTempSync('skribble_site_');
    addTearDown(() => output.deleteSync(recursive: true));

    await buildSite(
      config: SiteConfig.normalized(basePath: '/skribble/'),
      root: _root,
      output: output,
    );

    for (final file in [
      'index.html',
      '404.html',
      'site.js',
      'favicon.svg',
      'robots.txt',
      'fonts/OFL.txt',
      'fonts/SkribblePlayful-Regular.woff2',
      'fonts/SkribblePlayful-Regular-ext.woff2',
      for (final (_, file, _) in criticalFaces) 'fonts/$file',
      'emoji/rocket.svg',
      FillGallery.shuffleSeedsFile,
    ]) {
      expect(File('${output.path}/$file').existsSync(), isTrue, reason: file);
    }
    expect(File('${output.path}/site.css').existsSync(), isFalse);

    final seeds = parser.parseFragment(
      File('${output.path}/${FillGallery.shuffleSeedsFile}').readAsStringSync(),
    );
    final cards = seeds.querySelectorAll('[data-card]');
    expect(cards, hasLength(6));
    for (final card in cards) {
      expect(card.querySelectorAll('svg.seed--1'), hasLength(1));
      expect(card.querySelectorAll('svg.seed--2'), hasLength(1));
    }
  });

  group('page weight', () {
    late html.Document page;

    setUpAll(() async {
      page = await _render(
        LandingPage(config: const SiteConfig(), assets: _assets),
      );
    });

    test('carries only the first seed of the fill gallery', () {
      final grid = page.querySelector('.fill-grid')!;

      expect(grid.attributes['data-more'], FillGallery.shuffleSeedsFile);
      expect(grid.querySelectorAll('svg.seed--0'), hasLength(6));
      expect(grid.querySelectorAll('svg.seed--1, svg.seed--2'), isEmpty);
    });

    test('writes path data compactly', () {
      for (final path in page.querySelectorAll('svg.ink path')) {
        final data = path.attributes['d']!;
        expect(data, isNot(contains(RegExp(r'\d\.\d\d'))), reason: data);
        expect(data, isNot(contains(RegExp('[LC]'))), reason: data);
      }
    });

    test('splits every web font by unicode-range', () {
      final css = page
          .querySelectorAll('head style')
          .map((style) => style.text)
          .join();

      for (final subset in WebFontSubset.values) {
        expect(css, contains('unicode-range:${subset.unicodeRange}'));
      }
      expect(css, isNot(contains('.woff"')));
    });
  });

  group('minifyCss', () {
    test('drops comments and spare whitespace', () {
      expect(
        minifyCss('/* note */\n.a  .b ,\n.c > d {\n  color: red;\n}\n'),
        '.a .b,.c > d{color:red}',
      );
    });

    test('keeps descendant pseudo-classes and strings intact', () {
      expect(
        minifyCss('.lab :is(.x) { content: "  a ; b  "; }'),
        '.lab :is(.x){content:"  a ; b  "}',
      );
    });
  });
}

/// The night tint of [wash] into night paper, matching Flutter's
/// `WiredPalette.nightTint` and `tool/sync_design_tokens.dart`.
String _nightTint(Map<String, dynamic> tokens, String wash) {
  final tint = tokens['tint'] as Map<String, dynamic>;
  final night = tint['night'] as Map<String, dynamic>;
  final swatches = tokens['swatches'] as Map<String, dynamic>;
  String hex(String name) =>
      (swatches[name] as Map<String, dynamic>)['hex'] as String;
  final amount = (night['amount'] as num).toDouble().clamp(0.0, 1.0);
  final a = _toOklab(hex(wash));
  final b = _toOklab(hex('night'));
  final lightness = b.$1 + (a.$1 - b.$1) * amount;
  final washChroma = math.sqrt(a.$2 * a.$2 + a.$3 * a.$3);
  final washHue = (math.atan2(a.$3, a.$2) * 180 / math.pi) % 360;
  final warmHueMin = (night['warmHueMin'] as num).toDouble();
  final warmHueMax = (night['warmHueMax'] as num).toDouble();
  final warmChromaMin = (night['warmChromaMin'] as num).toDouble();
  int channel(double value) => (value * 255).round().clamp(0, 255);
  String toHex((double, double, double) lab, [double alpha = 1]) {
    final l = math.pow(
      lab.$1 + 0.3963377774 * lab.$2 + 0.2158037573 * lab.$3,
      3,
    );
    final m = math.pow(
      lab.$1 - 0.1055613458 * lab.$2 - 0.0638541728 * lab.$3,
      3,
    );
    final s = math.pow(
      lab.$1 - 0.0894841775 * lab.$2 - 1.2914855480 * lab.$3,
      3,
    );
    final r = channel(
      _toGamma(4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s),
    );
    final g = channel(
      _toGamma(-1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s),
    );
    final bl = channel(
      _toGamma(-0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s),
    );
    final rgb =
        '#${r.toRadixString(16).padLeft(2, '0')}${g.toRadixString(16).padLeft(2, '0')}${bl.toRadixString(16).padLeft(2, '0')}';
    return alpha == 1
        ? rgb
        : '$rgb${channel(alpha).toRadixString(16).padLeft(2, '0')}';
  }

  if (washHue >= warmHueMin &&
      washHue <= warmHueMax &&
      washChroma > warmChromaMin) {
    final hue =
        ((night['warmHueTo'] as num).toDouble() -
            (washHue - (night['warmHueFrom'] as num).toDouble()) *
                (night['warmHueScale'] as num).toDouble()) *
        math.pi /
        180;
    final strength =
        math.max(
          math.min(
            1,
            washChroma / (night['warmChromaDivisor'] as num).toDouble(),
          ),
          (night['warmPastelStrength'] as num).toDouble() *
              math.min(
                1,
                washChroma / (night['warmPastelChroma'] as num).toDouble(),
              ),
        ) *
        math.min(1, amount / (night['amount'] as num).toDouble());
    final chroma = (night['warmChroma'] as num).toDouble() * strength;
    return toHex((
      lightness + (night['warmLightnessLift'] as num).toDouble() * strength,
      chroma * math.cos(hue),
      chroma * math.sin(hue),
    ));
  }
  final lift = (night['lift'] as num).toDouble();
  return toHex((
    lightness,
    (b.$2 + (a.$2 - b.$2) * amount) * lift,
    (b.$3 + (a.$3 - b.$3) * amount) * lift,
  ));
}

(double, double, double) _toOklab(String hex) {
  double linear(int channel) {
    final c = channel / 255;
    return c <= 0.04045
        ? c / 12.92
        : math.pow((c + 0.055) / 1.055, 2.4).toDouble();
  }

  final value = int.parse(hex.substring(1), radix: 16);
  final r = linear((value >> 16) & 0xff);
  final g = linear((value >> 8) & 0xff);
  final b = linear(value & 0xff);
  double cbrt(double x) =>
      x < 0 ? -math.pow(-x, 1 / 3).toDouble() : math.pow(x, 1 / 3).toDouble();
  final l = cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b);
  final m = cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b);
  final s = cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b);
  return (
    0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s,
    1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s,
    0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s,
  );
}

double _toGamma(double c) {
  final v = c <= 0.0031308 ? 12.92 * c : 1.055 * math.pow(c, 1 / 2.4) - 0.055;
  return v.clamp(0.0, 1.0);
}

bool _hasAncestor(html.Element element, String tag) {
  for (var parent = element.parent; parent != null; parent = parent.parent) {
    if (parent.localName == tag) return true;
  }

  return false;
}
