import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:jaspr_test/server_test.dart';
import 'package:skribble_jaspr/skribble_jaspr.dart';

import 'helpers/css.dart';
import 'helpers/render.dart';

String _squash(String value) => value.replaceAll(RegExp(r'\s+'), ' ').trim();

void main() {
  group('skribbleCss', () {
    test('declares every theme custom property', () {
      for (final property in [
        '--skribble-ink',
        '--skribble-muted-ink',
        '--skribble-paper',
        '--skribble-accent',
        '--skribble-on-accent',
        '--skribble-marker',
        '--skribble-on-marker',
        for (var i = 1; i <= 6; i++) '--skribble-wash-$i',
        '--skribble-tint-amount',
        '--skribble-night-tint-amount',
        '--skribble-night-tint-lift',
        for (var i = 1; i <= 6; i++) '--skribble-night-tint-$i',
        '--skribble-stroke-width',
        '--skribble-font',
      ]) {
        expect(skribbleCss, contains('$property:'), reason: property);
      }
    });

    test('letters pages in Skribble Noto first', () {
      expect(
        skribbleCss,
        contains(
          '--skribble-font: "SkribbleNoto", "Skribble Noto", '
          '"SkribbleNoto Fallback", system-ui, sans-serif',
        ),
      );
    });

    test('declares a metric-matched fallback that downloads nothing', () {
      final rule = RegExp(
        r'@font-face\{font-family:"SkribbleNoto Fallback";([^}]*)\}',
      ).firstMatch(skribbleCss);
      expect(rule, isNotNull);
      final body = rule![1]!;
      expect(body, isNot(contains('url(')));
      expect(body, contains('local("Arial")'));
      expect(body, contains('local("Roboto")'));
      expect(body, matches(RegExp(r'size-adjust:1\d\d\.\d\d%')));
      expect(body, contains('ascent-override:'));
      expect(body, contains('descent-override:'));
      expect(body, contains('line-gap-override:'));
    });

    test('switches palettes for dark mode', () {
      expect(skribbleCss, contains('@media (prefers-color-scheme: dark)'));
    });

    test('only moves when the reader has not asked for less motion', () {
      // A reduce block can lose to the motion rules on specificity, so every
      // moving declaration must sit behind no-preference instead.
      final moving = [
        for (final rule in cssRules(skribbleCss))
          if (!rule.atRules.any((at) => at.startsWith('@keyframes')))
            for (final MapEntry(:key, :value) in rule.declarations.entries)
              if (const {
                    'animation',
                    'animation-name',
                    'transition',
                    'transform',
                  }.contains(key) &&
                  value != 'none')
                rule,
      ];

      expect(moving, hasLength(greaterThanOrEqualTo(4)));

      for (final rule in moving) {
        expect(
          rule.atRules,
          contains(contains('(prefers-reduced-motion: no-preference)')),
          reason: rule.selector,
        );
      }
    });

    test('keeps disabled buttons and links still', () {
      for (final rule in cssRules(skribbleCss)) {
        final moves = rule.declarations.keys.any(
          const {'animation', 'animation-name', 'transform'}.contains,
        );

        if (!moves || !rule.selector.contains(RegExp(':hover|:active'))) {
          continue;
        }

        for (final selector in rule.selector.split(',')) {
          expect(
            selector,
            contains(':not(:disabled):not([aria-disabled="true"])'),
            reason: selector,
          );
        }
      }
    });

    test('draws the ink in system colours under forced colours', () {
      final forced = {
        for (final rule in cssRules(skribbleCss))
          if (rule.atRules.contains('@media (forced-colors: active)'))
            rule.selector: rule.declarations,
      };

      expect(
        forced['.skribble-ink-outline,\n  .skribble-highlight .skribble-ink-outline'],
        {'stroke': 'CanvasText'},
      );
      expect(forced['.skribble-button .skribble-ink-outline'], {
        'stroke': 'ButtonText',
      });
      expect(
        forced['.skribble-button:disabled,\n  .skribble-button[aria-disabled="true"]'],
        {'color': 'GrayText'},
      );
      expect(
        forced['.skribble-button:disabled > .skribble-ink > .skribble-ink-outline,\n'
            '  .skribble-button[aria-disabled="true"] > .skribble-ink > .skribble-ink-outline'],
        {'stroke': 'GrayText'},
      );
      // Forced text over the accent fill would be unreadable.
      expect(forced['.skribble-ink-solid'], {'fill': 'none'});
      expect(
        forced['.skribble-highlight--marker .skribble-ink-solid'],
        containsPair('fill', 'Highlight'),
      );
      expect(
        forced['.skribble-highlight--marker'],
        containsPair('color', 'HighlightText'),
      );
    });

    test('pads boxes with a rule any page style overrides', () {
      expect(ruleFor(skribbleCss, ':where(.skribble-box)'), {
        'padding': '0.8rem 1.25rem',
      });
    });

    test('keeps overlays wider than their box under an svg reset', () {
      final ink = skribbleCss.substring(
        skribbleCss.indexOf('.skribble-ink {'),
        skribbleCss.indexOf('}', skribbleCss.indexOf('.skribble-ink {')),
      );

      expect(ink, contains('max-width: none'));
    });

    test('draws a visible keyboard focus ring', () {
      expect(skribbleCss, contains('.skribble-button:focus-visible'));
      expect(skribbleCss, contains('outline: 2px solid'));
    });

    test('styles every class the components render', () {
      for (final selector in [
        '.skribble-box',
        '.skribble-ink',
        '.skribble-ink-outline',
        '.skribble-ink-hatch',
        '.skribble-ink-solid',
        '.skribble-card',
        '.skribble-circle',
        '.skribble-button',
        '.skribble-wobble',
        '.skribble-divider',
        '.skribble-sketch',
        '.skribble-meadow',
        '.skribble-meadow__scene',
        '.skribble-meadow__sky',
        '.skribble-hills',
        for (final kind in WiredHighlightKind.values)
          '.skribble-highlight--${kind.name}',
      ]) {
        expect(skribbleCss, contains(selector), reason: selector);
      }
    });

    test('has balanced braces', () {
      expect(
        '{'.allMatches(skribbleCss).length,
        '}'.allMatches(skribbleCss).length,
      );
    });

    testServer('can be inlined in a style element unchanged', (tester) async {
      final body = await renderBody(
        tester,
        const Component.element(tag: 'style', children: [RawText(skribbleCss)]),
      );

      // The server re-indents raw text, so compare the CSS token stream.
      String tokens(String css) => css.split(RegExp(r'\s+')).join(' ').trim();

      expect(tokens(single(body, 'style').text), tokens(skribbleCss));
    });
    test('defaults to the sunny colourway', () {
      final root = ruleFor(skribbleCss, ':where(:root)');
      expect(root['--skribble-ink'], '#2a1a40');
      expect(root['--skribble-muted-ink'], '#6c5984');
      expect(root['--skribble-paper'], '#ffffff');
      expect(root['--skribble-accent'], '#fb6a50');
      expect(root['--skribble-marker'], '#fadb2c');
      expect(root['--skribble-active'], '#60ccfc');
      expect(root['color-scheme'], 'light dark');
      expect(root['--skribble-tint-amount'], '38%');
      expect(root['--skribble-night-tint-amount'], '24%');
      expect(root['--skribble-night-tint-lift'], '1.8');
      for (final (index, hex) in const [
        (1, '#531961'),
        (2, '#1f3478'),
        (3, '#402c86'),
        (4, '#01445a'),
        (5, '#3c0f7c'),
        (6, '#64183f'),
      ]) {
        expect(root['--skribble-night-tint-$index'], hex);
      }
    });

    test('pairs light and dark ink with light-dark()', () {
      final paired = cssRules(skribbleCss).singleWhere(
        (rule) =>
            rule.selector == ':where(:root)' &&
            rule.atRules.any((at) => at.contains('light-dark')),
      );
      expect(
        paired.declarations['--skribble-ink'],
        'light-dark(#2a1a40, #ffffff)',
      );
      expect(
        paired.declarations['--skribble-muted-ink'],
        'light-dark(#6c5984, #bcb1d3)',
      );
      expect(
        paired.declarations['--skribble-paper'],
        'light-dark(#ffffff, #181232)',
      );
      expect(
        paired.declarations['--skribble-on-wash'],
        'light-dark(#2a1a40, #181232)',
      );
    });

    test('upgrades every vivid colour to oklch on Display P3 screens', () {
      final wide = cssRules(skribbleCss).singleWhere(
        (rule) =>
            rule.selector == ':where(:root)' &&
            rule.atRules.contains('@media (color-gamut: p3)'),
      );
      for (final name in [
        'accent',
        'marker',
        'active',
        for (var i = 1; i <= 6; i++) 'wash-$i',
      ]) {
        expect(
          wide.declarations['--skribble-$name'],
          startsWith('oklch('),
          reason: name,
        );
      }
    });

    test('tint classes mix a wash into the paper in oklab', () {
      for (var i = 1; i <= 6; i++) {
        expect(ruleFor(skribbleCss, '.skribble-tint-$i'), {
          '--skribble-tint':
              'color-mix(in oklab, var(--skribble-wash-$i) '
              'var(--skribble-tint-amount), var(--skribble-paper))',
        });
      }
    });

    test(
      'night tints match Flutter nightTint on fallback and pinned modes',
      () {
        final rules = cssRules(skribbleCss);
        for (var i = 1; i <= 6; i++) {
          final tintRules = rules.where(
            (rule) => rule.selector == '.skribble-tint-$i',
          );
          final fallback = tintRules.singleWhere(
            (rule) =>
                rule.atRules.contains('@media (prefers-color-scheme: dark)'),
          );
          expect(
            fallback.declarations['--skribble-tint'],
            'var(--skribble-night-tint-$i)',
          );

          final pinned = tintRules
              .where(
                (rule) =>
                    rule.atRules.contains(
                      '@supports (color: light-dark(#000, #fff))',
                    ) &&
                    _squash(rule.declarations['--skribble-tint'] ?? '')
                        .contains('light-dark('),
              )
              .toList();
          expect(pinned, hasLength(1), reason: '$i');
          expect(
            _squash(pinned.single.declarations['--skribble-tint']!),
            contains('var(--skribble-night-tint-$i)'),
            reason: '$i',
          );
          final computed = tintRules.where(
            (rule) =>
                rule.atRules.any(
                  (at) =>
                      at.contains('light-dark') && at.contains('oklch(from'),
                ) &&
                _squash(rule.declarations['--skribble-tint'] ?? '')
                    .contains('light-dark('),
          );
          if (i == 3 || i == 6) {
            expect(computed, isEmpty, reason: '$i warm berry');
          } else {
            expect(computed, hasLength(1), reason: '$i');
            expect(
              _squash(computed.single.declarations['--skribble-tint']!),
              contains('--skribble-night-tint-amount'),
              reason: '$i',
            );
          }
        }
        expect(
          skribbleCss,
          contains('calc(c * var(--skribble-night-tint-lift))'),
        );
      },
    );

    test('washed card outlines mix contrasting ink into their own wash', () {
      final rules = cssRules(skribbleCss);
      final base = rules.singleWhere(
        (rule) =>
            rule.atRules.isEmpty &&
            rule.selector.startsWith(
              '.skribble-divider > .skribble-ink > .skribble-ink-outline',
            ) &&
            rule.selector.contains('.skribble-card'),
      );
      expect(
        base.declarations['stroke'],
        'color-mix(in oklab, var(--skribble-ink) 46%, var(--skribble-paper))',
      );

      final washed = rules.singleWhere(
        (rule) =>
            rule.atRules.contains('@supports selector(:has(*))') &&
            rule.selector.contains('.skribble-card:has(') &&
            rule.declarations.containsKey('stroke'),
      );
      expect(washed.atRules, contains('@supports selector(:has(*))'));
      expect(
        _squash(washed.declarations['stroke']!),
        'color-mix(in oklab, var(--skribble-ink) 46%, '
        'var(--skribble-fill, var(--skribble-accent)))',
      );
      final forced = rules.singleWhere(
        (rule) =>
            rule.selector.contains('.skribble-card:has(') &&
            rule.atRules.contains('@media (forced-colors: active)'),
      );
      expect(forced.declarations['stroke'], 'CanvasText');
    });

    test(
      'styles 16px button labels with Notebook weights and a 44px target',
      () {
        final button = ruleFor(skribbleCss, '.skribble-button');
        expect(button['font-size'], '1rem');
        expect(cssPixels(button['font-size']!, em: 16), 16);
        expect(button['min-height'], '2.75rem');
        expect(cssPixels(button['min-height']!, em: 16), 44);
        expect(button['font-weight'], '500');
        expect(
          ruleFor(skribbleCss, '.skribble-button--primary')['font-weight'],
          '600',
        );
        expect(
          ruleFor(skribbleCss, '.skribble-button--secondary')['font-weight'],
          '500',
        );
      },
    );

    test(
      'rounds buttons for the focus ring without changing their look',
      () {
        final button = ruleFor(skribbleCss, '.skribble-button');
        expect(button['background'], 'none');
        expect(button['border'], '0');
        // Chromium draws the outline's outer radius at 13 + 3 + 2 = 18px, so
        // the 2px stroke is centred at 13 + 3 + 1 = 17px.
        expect(button['border-radius'], '13px');
        expect(ruleFor(skribbleCss, '.skribble-button::before'), {
          'content': "''",
          'position': 'absolute',
          'inset': '0',
        });
        expect(
          ruleFor(skribbleCss, '.skribble-button:focus-visible'),
          {
            'outline': '2px solid var(--skribble-ink)',
            'outline-offset': '3px',
            'box-shadow':
                '0 0 0 4px var(--skribble-active), '
                'inset 0 0 0 3px var(--skribble-paper)',
          },
        );
        // Flutter's focus ring is a 2px stroke at radius 17.
        final radius =
            cssPixels(button['border-radius']!, em: 16) +
            cssPixels(
              ruleFor(
                skribbleCss,
                '.skribble-button:focus-visible',
              )['outline-offset']!,
              em: 16,
            ) +
            cssPixels(
                  '2px',
                  em: 16,
                ) /
                2;
        expect(radius, 17);
      },
    );

    test('colours a button in under the mouse, and more while it is held', () {
      final fills = {
        for (final rule in cssRules(skribbleCss))
          if (rule.declarations['fill'] case final fill?
              when rule.selector.contains(RegExp(':hover|:active')))
            rule.selector: (fill, rule.atRules),
      };
      const enabled =
          '.skribble-button:not(:disabled):not([aria-disabled="true"])';
      const solid = '> .skribble-ink > .skribble-ink-solid';
      expect(fills.keys, ['$enabled:hover $solid', '$enabled:active $solid']);

      // Half way under a mouse. A touch screen has no hover to leave behind.
      final (hovered, hoverRules) = fills['$enabled:hover $solid']!;
      expect(
        hovered,
        'color-mix(in oklab, var(--skribble-button-pressed), '
        'var(--skribble-button-fill))',
      );
      expect(hoverRules.single, contains('(hover: hover)'));
      expect(
        fills['$enabled:active $solid']!.$1,
        'var(--skribble-button-pressed)',
      );
      for (final (_, atRules) in fills.values) {
        expect(atRules.single, contains('(forced-colors: none)'));
      }
    });

    test('swaps disabled button colours instead of fading the control', () {
      expect(skribbleCss, isNot(contains('opacity: 0.55')));
      final rules = cssRules(skribbleCss);
      for (final selector in [
        '.skribble-button:disabled',
        '.skribble-button[aria-disabled="true"]',
        '.skribble-button:disabled > .skribble-ink > .skribble-ink-outline',
        '.skribble-button[aria-disabled="true"] > .skribble-ink > .skribble-ink-outline',
        '.skribble-button:disabled > .skribble-ink > .skribble-ink-solid',
        '.skribble-button[aria-disabled="true"] > .skribble-ink > .skribble-ink-solid',
      ]) {
        expect(
          rules.any(
            (rule) =>
                rule.atRules.isEmpty &&
                rule.selector
                    .split(',')
                    .map((part) => part.trim())
                    .contains(selector),
          ),
          isTrue,
          reason: selector,
        );
      }
      Map<String, String> declarationsOf(String selector) => {
        for (final rule in rules)
          if (rule.atRules.isEmpty &&
              rule.selector
                  .split(',')
                  .map((part) => part.trim())
                  .contains(selector))
            ...rule.declarations,
      };
      expect(declarationsOf('.skribble-button[aria-disabled="true"]'), {
        'cursor': 'not-allowed',
        'color': 'var(--skribble-muted-ink)',
      });
      expect(
        declarationsOf(
          '.skribble-button[aria-disabled="true"] > .skribble-ink > .skribble-ink-solid',
        ),
        {'fill': 'none'},
      );
    });

    test(
      'underline highlights draw at twice the base pen inside their overlay',
      () {
        final ink = ruleFor(
          skribbleCss,
          '.skribble-highlight--underline > .skribble-ink',
        );
        expect(ink['bottom'], 'calc(-0.1em - var(--skribble-stroke-width))');
        expect(ink['height'], '0.5em');
        expect(
          ruleFor(
            skribbleCss,
            '.skribble-highlight .skribble-ink-outline',
          )['stroke'],
          'var(--skribble-highlight, var(--skribble-ink))',
        );
        for (final kind in ['circle', 'strikethrough', 'box', 'marker']) {
          expect(
            cssRules(skribbleCss).where(
              (rule) =>
                  rule.selector.contains('skribble-highlight--$kind') &&
                  rule.declarations.containsKey('stroke-width'),
            ),
            isEmpty,
            reason: kind,
          );
        }
      },
    );

    test('underlines default to the accent colour', () {
      expect(
        ruleFor(
          skribbleCss,
          '.skribble-highlight--underline .skribble-ink-outline',
        ),
        {
          'stroke': 'var(--skribble-highlight, var(--skribble-accent))',
          'stroke-width': 'calc(var(--skribble-stroke-width) * 2)',
        },
      );
      expect(
        ruleFor(skribbleCss, '.skribble-highlight .skribble-ink-outline'),
        {'stroke': 'var(--skribble-highlight, var(--skribble-ink))'},
      );
      expect(ruleFor(skribbleCss, '.skribble-highlight .skribble-ink-solid'), {
        'fill': 'var(--skribble-highlight, var(--skribble-marker))',
      });
    });

    test('matches Flutter draw and highlight swipe timings', () {
      final rules = cssRules(skribbleCss);
      final draw = rules.singleWhere(
        (rule) =>
            rule.declarations['animation']?.contains('skribble-draw') ?? false,
      );
      expect(draw.declarations['animation'], contains('skribble-draw 0.65s'));
      expect(
        draw.atRules,
        contains(contains('(prefers-reduced-motion: no-preference)')),
      );
      final swipe = rules.singleWhere(
        (rule) =>
            rule.declarations['animation']?.contains('skribble-swipe') ?? false,
      );
      expect(swipe.declarations['animation'], contains('skribble-swipe 0.56s'));
      expect(
        swipe.atRules,
        contains(contains('(prefers-reduced-motion: no-preference)')),
      );
      expect(skribbleCss, isNot(contains('skribble-swipe 0.6s')));
    });

    test('wash classes colour-code a fill', () {
      for (var i = 1; i <= 6; i++) {
        expect(ruleFor(skribbleCss, '.skribble-wash-$i'), {
          '--skribble-fill': 'var(--skribble-wash-$i)',
        });
      }
    });

    test('swaps ink and paper for what is drawn on a solid wash', () {
      final rule = cssRules(skribbleCss).singleWhere(
        (rule) =>
            rule.selector.contains('skribble-wash-') &&
            rule.selector.endsWith('> :not(.skribble-ink)'),
      );

      expect(rule.selector, contains(':has(> .skribble-ink > '));
      expect(rule.declarations, {
        '--skribble-ink': 'var(--skribble-on-wash)',
        '--skribble-muted-ink':
            'color-mix(in oklab, var(--skribble-on-wash) 72%, '
            'var(--skribble-fill))',
        '--skribble-paper': 'var(--skribble-wash-paper)',
      });
      // White by day and by night, when the page's ink is white.
      expect(
        cssRules(skribbleCss)
            .where((rule) => rule.selector == ':where(:root)')
            .map((rule) => rule.declarations['--skribble-wash-paper'])
            .nonNulls,
        [
          'var(--skribble-paper)',
          'var(--skribble-ink)',
          'light-dark(var(--skribble-paper), var(--skribble-ink))',
        ],
      );
    });

    test('tints a box up to its round line', () {
      const box = '.skribble-box[class*="skribble-tint-"]';

      expect(ruleFor(skribbleCss, '[class*="skribble-tint-"]'), {
        'background-color': 'var(--skribble-tint)',
      });
      expect(ruleFor(skribbleCss, box), {'background-color': 'transparent'});
      final paint = ruleFor(skribbleCss, '$box::before');
      expect(paint, containsPair('background', 'var(--skribble-tint)'));
      expect(paint, containsPair('inset', '3px'));
      expect(paint, containsPair('border-radius', '12.0px'));
      expect(
        ruleFor(
          skribbleCss,
          '.skribble-card[class*="skribble-tint-"]::before',
        ),
        {'border-radius': '16.0px'},
      );
    });

    test('sizes a link like a button and a lone digit like a circle', () {
      expect(
        ruleFor(skribbleCss, '.skribble-button'),
        containsPair('box-sizing', 'border-box'),
      );
      expect(
        ruleFor(skribbleCss, '.skribble-circle'),
        containsPair('min-width', 'calc(1lh + 2em)'),
      );
    });

    test('keeps a highlight to the words in loosely set text', () {
      expect(
        ruleFor(skribbleCss, '.skribble-highlight')['line-height'],
        'min(1lh, 1.35em)',
      );
    });

    test('draws ink on, pops, and lifts only with motion allowed', () {
      final moving = {
        for (final rule in cssRules(skribbleCss))
          if (rule.selector.contains(RegExp(r'skribble-(draw|pop|lift)\b')))
            rule.selector: rule.atRules,
      };
      expect(moving.keys, contains(contains('.skribble-pop')));
      expect(moving.keys, contains(contains('.skribble-draw')));
      expect(moving.keys, contains(contains('.skribble-lift')));
      for (final MapEntry(:key, :value) in moving.entries) {
        expect(
          value,
          contains(contains('(prefers-reduced-motion: no-preference)')),
          reason: key,
        );
      }
    });

    test('springs with a linear() easing and a cubic fallback', () {
      expect(skribbleCss, contains('animation: skribble-pop 0.72s linear(0,'));
      expect(
        skribbleCss,
        contains('animation: skribble-pop 0.72s cubic-bezier('),
      );
    });
  });
}
