// Checks skribble_jaspr's stylesheet and rendered markup against the shared
// component parity fixture in `design/component-parity.json`.
//
// The fixture is recorded from Flutter's real widgets by
// `packages/skribble/test/design/component_parity_test.dart`. CSS
// `color-mix()` values are resolved with the same OKLab maths Flutter uses.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:html/dom.dart' as html;
import 'package:jaspr/jaspr.dart';
import 'package:jaspr_test/server_test.dart';
import 'package:skribble_jaspr/skribble_jaspr.dart';

import 'helpers/css.dart';
import 'helpers/render.dart';

class _Recipe {
  const _Recipe({
    required this.outline,
    required this.outlineWidth,
    required this.fillStyle,
    required this.fill,
    required this.radius,
    required this.content,
    this.gap,
  });

  final String? outline;
  final double outlineWidth;
  final String fillStyle;
  final String? fill;
  final double radius;
  final String? content;
  final double? gap;
}

class _KnownDifference {
  const _KnownDifference(
    this.caseName,
    this.property,
    this.current,
    this.reason,
  );

  final String caseName;
  final String property;
  final String current;
  final String reason;
}

/// Differences between Jaspr and Flutter.
const List<_KnownDifference> _knownDifferences = [
  _KnownDifference(
    'focus_ring',
    'geometry',
    'crisp',
    "Flutter draws the focus ring's line by hand; a button's is a CSS outline, which needs no markup or script. Colours, width, gap, and radius match.",
  ),
  _KnownDifference(
    'sunny.dark',
    'tintAt[0]',
    '#531961',
    "Jaspr dark tints use Flutter's lifted WiredPalette.nightTint; Flutter's WiredThemeData.tintAt uses a plain 38% OKLab mix into night paper.",
  ),
  _KnownDifference(
    'sunny.dark',
    'tintAt[1]',
    '#1f3478',
    "Jaspr dark tints use Flutter's lifted WiredPalette.nightTint; Flutter's WiredThemeData.tintAt uses a plain 38% OKLab mix into night paper.",
  ),
  _KnownDifference(
    'sunny.dark',
    'tintAt[2]',
    '#402c86',
    "Jaspr dark tints use Flutter's lifted WiredPalette.nightTint; Flutter's WiredThemeData.tintAt uses a plain 38% OKLab mix into night paper.",
  ),
  _KnownDifference(
    'sunny.dark',
    'tintAt[3]',
    '#01445a',
    "Jaspr dark tints use Flutter's lifted WiredPalette.nightTint; Flutter's WiredThemeData.tintAt uses a plain 38% OKLab mix into night paper.",
  ),
  _KnownDifference(
    'sunny.dark',
    'tintAt[4]',
    '#3c0f7c',
    "Jaspr dark tints use Flutter's lifted WiredPalette.nightTint; Flutter's WiredThemeData.tintAt uses a plain 38% OKLab mix into night paper.",
  ),
  _KnownDifference(
    'sunny.dark',
    'tintAt[5]',
    '#64183f',
    "Jaspr dark tints use Flutter's lifted WiredPalette.nightTint; Flutter's WiredThemeData.tintAt uses a plain 38% OKLab mix into night paper.",
  ),
];

/// Fixture cases Jaspr has no component for, with the reason.
const Map<String, String> _unsupported = {
  'checkbox_off': 'Jaspr has no checkbox component.',
  'checkbox_on': 'Jaspr has no checkbox component.',
  'checkbox_disabled': 'Jaspr has no checkbox component.',
  'radio_off': 'Jaspr has no radio component.',
  'radio_on': 'Jaspr has no radio component.',
  'radio_disabled': 'Jaspr has no radio component.',
  'switch_off': 'Jaspr has no switch component.',
  'switch_on': 'Jaspr has no switch component.',
  'switch_disabled': 'Jaspr has no switch component.',
  'input_idle': 'Jaspr has no text input component.',
  'input_focused': 'Jaspr has no text input component.',
  'input_disabled': 'Jaspr has no text input component.',
  'progress': 'Jaspr has no progress component.',
};

class _Checker {
  _Checker(this.fixture);

  final Map<String, dynamic> fixture;
  final Set<(String, String)> _used = {};
  final Set<String> _checkedCases = {};
  final List<String> failures = [];

  void checkRecipe(String caseName, String appearance, _Recipe actual) {
    _checkedCases.add(caseName);
    final expected =
        (fixture['cases'] as Map<String, dynamic>)[caseName]
            as Map<String, dynamic>;
    final values = expected[appearance] as Map<String, dynamic>;
    _checkField(
      caseName,
      appearance,
      'outline',
      actual.outline,
      values['outline'] as String?,
      isColor: true,
    );
    _checkField(
      caseName,
      appearance,
      'outlineWidth',
      _number(actual.outlineWidth),
      _numberValue(values['outlineWidth']),
    );
    _checkField(
      caseName,
      appearance,
      'fillStyle',
      actual.fillStyle,
      values['fillStyle'] as String,
    );
    _checkField(
      caseName,
      appearance,
      'fill',
      actual.fill,
      values['fill'] as String?,
      isColor: true,
    );
    _checkField(
      caseName,
      appearance,
      'radius',
      _number(actual.radius),
      _numberValue(values['radius']),
    );
    _checkField(
      caseName,
      appearance,
      'content',
      actual.content,
      values['content'] as String?,
      isColor: true,
    );
    if (actual.gap != null) {
      _checkField(
        caseName,
        appearance,
        'gap',
        _number(actual.gap!),
        _numberValue(values['gap']),
      );
    }
  }

  void _checkField(
    String caseName,
    String appearance,
    String property,
    String? actual,
    String? expected, {
    bool isColor = false,
  }) {
    final known = _knownDifferences
        .where(
          (difference) =>
              difference.caseName == caseName &&
              difference.property == property,
        )
        .firstOrNull;
    if (known != null) {
      final value = actual ?? 'null';
      final matchesCurrent = isColor
          ? _colorsClose(value, known.current)
          : value == known.current;
      if (!matchesCurrent) {
        failures.add(
          '$caseName.$appearance ($property): known difference changed: '
          'platform is $value, expected documented current value '
          '${known.current} (${known.reason})',
        );
      }
      final matchesExpected =
          expected != null &&
          (isColor ? _colorsClose(value, expected) : value == expected);
      if (matchesExpected) {
        failures.add(
          '$caseName.$appearance ($property): known difference is fixed; '
          'remove it from _knownDifferences',
        );
      }
      _used.add((caseName, property));
      return;
    }
    if (actual == null || expected == null) {
      if (actual != expected) {
        failures.add(
          '$caseName.$appearance ($property): Jaspr $actual != fixture $expected',
        );
      }
      return;
    }
    final matches = isColor
        ? _colorsClose(actual, expected)
        : actual == expected;
    if (!matches) {
      failures.add(
        '$caseName.$appearance ($property): Jaspr $actual != fixture $expected',
      );
    }
  }

  void checkColor(
    String caseName,
    String appearance,
    String property,
    String actual,
    String expected,
  ) {
    _checkedCases.add(caseName);
    _checkField(
      caseName,
      appearance,
      property,
      actual,
      expected,
      isColor: true,
    );
  }

  void finish() {
    final fixtureCases = (fixture['cases'] as Map<String, dynamic>).keys
        .toSet();
    final colorwayCases = <String>{
      for (final entry
          in (fixture['colorways'] as Map<String, dynamic>).entries)
        for (final mode in (entry.value as Map<String, dynamic>).keys)
          '${entry.key}.$mode',
    };
    final allowedCases = {...fixtureCases, ...colorwayCases};
    expect(
      _checkedCases.difference(allowedCases),
      isEmpty,
      reason: 'Checked cases missing from the fixture',
    );
    for (final known in _knownDifferences) {
      expect(
        allowedCases,
        contains(known.caseName),
        reason: 'Known difference names unknown case ${known.caseName}',
      );
      expect(
        _checkedCases,
        contains(known.caseName),
        reason: 'Known difference names unchecked case ${known.caseName}',
      );
      expect(
        _used,
        contains((known.caseName, known.property)),
        reason:
            'Known difference ${known.caseName}.${known.property} was never checked',
      );
    }
    for (final entry in _unsupported.entries) {
      expect(
        fixtureCases,
        contains(entry.key),
        reason: 'Unsupported entry names unknown case ${entry.key}',
      );
      expect(
        _checkedCases,
        isNot(contains(entry.key)),
        reason: 'Case ${entry.key} is both checked and unsupported',
      );
    }
    final accounted = <String>{
      ..._checkedCases.where(fixtureCases.contains),
      ..._knownDifferences
          .map((difference) => difference.caseName)
          .where(fixtureCases.contains),
      ..._unsupported.keys,
    };
    final missing = fixtureCases.difference(accounted).toList()..sort();
    expect(
      missing,
      isEmpty,
      reason:
          'Fixture cases not accounted for as checked, known difference, or '
          'unsupported: ${missing.join(', ')}',
    );
    expect(failures, isEmpty, reason: failures.join('\n'));
  }
}

void main() {
  testServer('component recipes match the parity fixture', (tester) async {
    final fixture = _fixture();
    final checker = _Checker(fixture);
    final variables = <String, Map<String, String>>{
      'light': _rootVariables('light'),
      'dark': _rootVariables('dark'),
    };

    for (final mode in ['light', 'dark']) {
      final vars = variables[mode]!;

      // Bare card.
      {
        final body = await renderBody(
          tester,
          const WiredCard(child: Component.text('Card')),
        );
        final card = single(body, '.skribble-card');
        expect(card.classes, contains('skribble-card'));
        expect(card.querySelectorAll('.skribble-ink-outline'), hasLength(2));
        expect(card.querySelectorAll('.skribble-ink-solid'), isEmpty);
        expect(card.querySelectorAll('.skribble-ink-hatch'), isEmpty);
        final outline = _declaration(
          '.skribble-card > .skribble-ink > .skribble-ink-outline',
          'stroke',
        );
        final width = _declaration(
          '.skribble-card > .skribble-ink > .skribble-ink-outline',
          'stroke-width',
        );
        final content = _declaration('.skribble-page', 'color');
        checker.checkRecipe(
          'card_bare',
          mode,
          _Recipe(
            outline: _resolve(outline, vars, mode),
            outlineWidth: _lengthPx(width, vars, mode),
            fillStyle: 'none',
            fill: null,
            radius: WiredCard.cardCanvas.radius,
            content: _resolve(content, vars, mode),
          ),
        );
      }

      // Washed and hatched cards.
      for (final (caseName, fillStyle) in [
        ('card_washed', RoughFillStyle.solid),
        ('card_hatched', RoughFillStyle.hachure),
      ]) {
        final body = await renderBody(
          tester,
          WiredCard(
            fillStyle: fillStyle,
            classes: 'skribble-wash-1',
            child: const Component.text('Card'),
          ),
        );
        final card = single(body, '.skribble-card');
        expect(card.classes, contains('skribble-wash-1'));
        final hasSolid = card
            .querySelectorAll('.skribble-ink-solid')
            .isNotEmpty;
        final hasHatch = card
            .querySelectorAll('.skribble-ink-hatch')
            .isNotEmpty;
        expect(hasSolid, fillStyle == RoughFillStyle.solid);
        expect(hasHatch, fillStyle == RoughFillStyle.hachure);
        final markupFillStyle = _markupFillStyle(card);
        final outline = _declaration(
          '.skribble-card:has(> .skribble-ink > :is(.skribble-ink-solid, .skribble-ink-hatch)) > .skribble-ink > .skribble-ink-outline',
          'stroke',
          atRuleContains: '@supports selector(:has(*))',
        );
        final width = _declaration(
          '.skribble-card > .skribble-ink > .skribble-ink-outline',
          'stroke-width',
        );
        final fill = _resolve(
          _declaration('.skribble-wash-1', '--skribble-fill'),
          vars,
          mode,
        );
        final content = hasSolid
            ? _declaration(
                '.skribble-box:has(> .skribble-ink > .skribble-ink-solid)[class*="skribble-wash-"]',
                'color',
              )
            : _declaration('.skribble-page', 'color');
        checker.checkRecipe(
          caseName,
          mode,
          _Recipe(
            outline: _resolve(outline, {
              ...vars,
              '--skribble-fill': fill,
            }, mode),
            outlineWidth: _lengthPx(width, vars, mode),
            fillStyle: markupFillStyle,
            fill: fill,
            radius: WiredCard.cardCanvas.radius,
            content: _resolve(content, vars, mode),
          ),
        );
      }

      // Divider.
      {
        final body = await renderBody(tester, const WiredDivider());
        final divider = single(body, '.skribble-divider');
        expect(divider.querySelectorAll('.skribble-ink-outline'), hasLength(1));
        checker.checkRecipe(
          'divider',
          mode,
          _Recipe(
            outline: _resolve(
              _declaration(
                '.skribble-divider > .skribble-ink > .skribble-ink-outline',
                'stroke',
              ),
              vars,
              mode,
            ),
            outlineWidth: _lengthPx(
              _declaration(
                '.skribble-divider > .skribble-ink > .skribble-ink-outline',
                'stroke-width',
              ),
              vars,
              mode,
            ),
            fillStyle: _markupFillStyle(divider),
            fill: null,
            radius: WiredDivider.dividerCanvas.radius,
            content: null,
          ),
        );
      }

      // Primary button.
      {
        final body = await renderBody(
          tester,
          const WiredButton(child: Component.text('Save')),
        );
        final button = single(body, '.skribble-button');
        expect(button.classes, contains('skribble-button--primary'));
        expect(button.querySelectorAll('.skribble-ink-solid'), isNotEmpty);
        checker.checkRecipe(
          'button_primary',
          mode,
          _Recipe(
            outline: _resolve(
              _declaration('.skribble-ink-outline', 'stroke'),
              vars,
              mode,
            ),
            outlineWidth: _lengthPx(
              _declaration('.skribble-ink-outline', 'stroke-width'),
              vars,
              mode,
            ),
            fillStyle: _markupFillStyle(button),
            fill: _resolve(
              _declaration('.skribble-ink-solid', 'fill'),
              vars,
              mode,
            ),
            radius: WiredButton.buttonCanvas.radius,
            content: _resolve(
              _declaration('.skribble-button--primary', 'color'),
              vars,
              mode,
            ),
          ),
        );
      }

      // Outlined button.
      {
        final body = await renderBody(
          tester,
          const WiredButton(
            variant: WiredButtonVariant.secondary,
            child: Component.text('Cancel'),
          ),
        );
        final button = single(body, '.skribble-button');
        expect(button.classes, contains('skribble-button--secondary'));
        expect(button.querySelectorAll('.skribble-ink-solid'), isNotEmpty);
        checker.checkRecipe(
          'button_outlined',
          mode,
          _Recipe(
            outline: _resolve(
              _declaration(
                '.skribble-button--secondary > .skribble-ink > .skribble-ink-outline',
                'stroke',
              ),
              vars,
              mode,
            ),
            outlineWidth: _lengthPx(
              _declaration(
                '.skribble-button--secondary > .skribble-ink > .skribble-ink-outline',
                'stroke-width',
              ),
              vars,
              mode,
            ),
            fillStyle: _markupFillStyle(button),
            fill: _resolve(
              _declaration(
                '.skribble-button--secondary > .skribble-ink > .skribble-ink-solid',
                'fill',
              ),
              vars,
              mode,
            ),
            radius: WiredButton.buttonCanvas.radius,
            content: _resolve(
              _declaration('.skribble-button', 'color'),
              vars,
              mode,
            ),
          ),
        );
      }

      // Disabled button (primary look, swapped to the disabled recipe).
      {
        final body = await renderBody(
          tester,
          const WiredButton(
            attributes: {'aria-disabled': 'true'},
            child: Component.text('Save'),
          ),
        );
        final button = single(body, '.skribble-button');
        expect(button.attributes['aria-disabled'], 'true');
        expect(button.classes, contains('skribble-button--primary'));
        expect(
          _declaration(
            '.skribble-button[aria-disabled="true"] > .skribble-ink > .skribble-ink-solid',
            'fill',
          ),
          'none',
        );
        checker.checkRecipe(
          'button_disabled',
          mode,
          _Recipe(
            outline: _resolve(
              _declaration(
                '.skribble-button[aria-disabled="true"] > .skribble-ink > .skribble-ink-outline',
                'stroke',
              ),
              vars,
              mode,
            ),
            outlineWidth: _lengthPx(
              _declaration('.skribble-ink-outline', 'stroke-width'),
              vars,
              mode,
            ),
            // The markup keeps its paper; the stylesheet stops painting it.
            fillStyle: 'none',
            fill: null,
            radius: WiredButton.buttonCanvas.radius,
            content: _resolve(
              _declaration(
                '.skribble-button[aria-disabled="true"]',
                'color',
              ),
              vars,
              mode,
            ),
          ),
        );
      }

      // Underline highlight.
      {
        final body = await renderBody(
          tester,
          const WiredHighlight(child: Component.text('mark')),
        );
        final highlight = single(body, '.skribble-highlight');
        expect(highlight.classes, contains('skribble-highlight--underline'));
        expect(
          highlight.querySelectorAll('.skribble-ink-outline'),
          hasLength(1),
        );
        checker.checkRecipe(
          'highlight_underline',
          mode,
          _Recipe(
            outline: _resolve(
              _declaration(
                '.skribble-highlight--underline .skribble-ink-outline',
                'stroke',
              ),
              vars,
              mode,
            ),
            outlineWidth: _lengthPx(
              _declaration(
                '.skribble-highlight--underline .skribble-ink-outline',
                'stroke-width',
              ),
              vars,
              mode,
            ),
            fillStyle: _markupFillStyle(highlight),
            fill: null,
            radius: 0,
            content: _resolve(
              _declaration('.skribble-page', 'color'),
              vars,
              mode,
            ),
          ),
        );
      }

      // Marker highlight.
      {
        final body = await renderBody(
          tester,
          const WiredHighlight(
            kind: WiredHighlightKind.marker,
            child: Component.text('mark'),
          ),
        );
        final highlight = single(body, '.skribble-highlight');
        expect(highlight.classes, contains('skribble-highlight--marker'));
        expect(highlight.querySelectorAll('.skribble-ink-solid'), hasLength(1));
        checker.checkRecipe(
          'highlight_marker',
          mode,
          _Recipe(
            outline: null,
            outlineWidth: 0,
            fillStyle: _markupFillStyle(highlight),
            fill: _resolve(
              _declaration('.skribble-highlight .skribble-ink-solid', 'fill'),
              vars,
              mode,
            ),
            radius: 0,
            content: _resolve(
              _declaration('.skribble-highlight--marker', 'color'),
              vars,
              mode,
            ),
          ),
        );
      }

      // Focus ring.
      {
        final body = await renderBody(
          tester,
          const WiredButton(child: Component.text('Focus')),
        );
        expect(
          single(body, '.skribble-button').classes,
          contains('skribble-button'),
        );
        final outline = _declaration(
          '.skribble-button:focus-visible',
          'outline',
        );
        final parts = _splitWhitespace(outline);
        expect(parts[1], 'solid');
        final width = _lengthPx(parts[0], vars, mode);
        final tone = _resolve(parts.last, vars, mode);
        final offset = _lengthPx(
          _declaration('.skribble-button:focus-visible', 'outline-offset'),
          vars,
          mode,
        );
        // The band's shadow, before the paper's.
        final band = _splitWhitespace(
          _declaration(
            '.skribble-button:focus-visible',
            'box-shadow',
          ).split(', ').first,
        );
        // The offset runs to the outline's inner edge. The recipe's gap and
        // radius follow the middle of its stroke.
        checker
          ..checkRecipe(
            'focus_ring',
            mode,
            _Recipe(
              outline: tone,
              outlineWidth: width,
              // The band of colour inside the line.
              fillStyle: 'solid',
              fill: _resolve(band.last, vars, mode),
              radius:
                  _cssBorderRadius('.skribble-button', vars, mode) +
                  offset +
                  width / 2,
              content: null,
              gap: offset + width / 2,
            ),
          )
          .._checkField(
            'focus_ring',
            mode,
            'geometry',
            parts[1] == 'solid' ? 'crisp' : parts[1],
            'hand-drawn',
          );
      }

      // Tints, resolved from the pinned light-dark() color-mix rules.
      {
        final body = await renderBody(
          tester,
          Component.element(
            tag: 'div',
            children: [
              for (var index = 1; index <= 6; index++)
                Component.element(
                  tag: 'div',
                  classes: 'skribble-tint-$index',
                  children: const [Component.text('Tint')],
                ),
            ],
          ),
        );
        for (var index = 1; index <= 6; index++) {
          final tint = single(body, '.skribble-tint-$index');
          expect(tint.classes, contains('skribble-tint-$index'));
          final declaration = _tintDeclaration(index);
          final value = _resolve(declaration, vars, mode);
          final sunny =
              (fixture['colorways'] as Map<String, dynamic>)['sunny']
                  as Map<String, dynamic>;
          final tintAt =
              (sunny[mode] as Map<String, dynamic>)['tintAt'] as List<dynamic>;
          final expected = tintAt[index - 1] as String;
          checker.checkColor(
            'sunny.$mode',
            mode,
            'tintAt[${index - 1}]',
            value,
            expected,
          );
        }
      }
    }

    checker.finish();
  });

  testServer(
    'disabled outlined buttons match Flutter and recipes follow custom variables',
    (
      tester,
    ) async {
      // Flutter's WiredOutlinedButton is not in design/component-parity.json.
      // Its disabled recipe comes from wired_outlined_button.dart and
      // wired_theme.dart: disabledBorderColor = mix(ink, paper, 46%)
      // (#958ea3 light, #77768b dark), the control pen stroke width, no fill,
      // and disabledTextColor = WiredPalette.mutedInk/mutedPaper (#6c5984 /
      // #bcb1d3).
      final body = await renderBody(
        tester,
        const WiredButton(
          variant: WiredButtonVariant.secondary,
          attributes: {'aria-disabled': 'true'},
          child: Component.text('Cancel'),
        ),
      );
      final button = single(body, '.skribble-button');
      expect(button.classes, contains('skribble-button--secondary'));
      // The paper in the markup is not painted while the button is disabled.
      expect(
        _declaration(
          '.skribble-button[aria-disabled="true"] > .skribble-ink > .skribble-ink-solid',
          'fill',
        ),
        'none',
      );
      final light = _rootVariables('light');
      final dark = _rootVariables('dark');
      final outline = _declaration(
        '.skribble-button[aria-disabled="true"] > .skribble-ink > .skribble-ink-outline',
        'stroke',
      );
      final label = _declaration(
        '.skribble-button[aria-disabled="true"]',
        'color',
      );
      expect(_resolve(outline, light, 'light'), '#958ea3');
      expect(_resolve(outline, dark, 'dark'), '#77768b');
      expect(_resolve(label, light, 'light'), '#6c5984');
      expect(_resolve(label, dark, 'dark'), '#bcb1d3');
      expect(
        _lengthPx(
          _declaration(
            '.skribble-button--secondary > .skribble-ink > .skribble-ink-outline',
            'stroke-width',
          ),
          light,
          'light',
        ),
        1.5,
      );

      final custom = <String, String>{
        ...light,
        '--skribble-ink': '#112233',
        '--skribble-paper': '#f0f0f0',
        '--skribble-accent': '#008800',
        '--skribble-muted-ink': '#445566',
        '--skribble-stroke-width': '3px',
      };
      expect(
        _resolve(
          _declaration(
            '.skribble-button[aria-disabled="true"] > .skribble-ink > .skribble-ink-outline',
            'stroke',
          ),
          custom,
          'light',
        ),
        _mixHex('#112233', '#f0f0f0', 0.46),
      );
      expect(
        _resolve(
          _declaration(
            '.skribble-button[aria-disabled="true"]',
            'color',
          ),
          custom,
          'light',
        ),
        '#445566',
      );
      final underline = _declaration(
        '.skribble-highlight--underline .skribble-ink-outline',
        'stroke-width',
      );
      expect(_lengthPx(underline, custom, 'light'), 6);
      expect(
        _resolve(
          _declaration(
            '.skribble-highlight--underline .skribble-ink-outline',
            'stroke',
          ),
          custom,
          'light',
        ),
        '#008800',
      );
    },
  );
}

Map<String, dynamic> _fixture() {
  var dir = Directory.current.absolute;
  while (true) {
    final candidate = File('${dir.path}/design/component-parity.json');
    if (candidate.existsSync()) {
      return jsonDecode(candidate.readAsStringSync()) as Map<String, dynamic>;
    }
    final parent = dir.parent;
    if (parent.path == dir.path) break;
    dir = parent;
  }
  throw StateError(
    'Could not find design/component-parity.json from ${Directory.current.path}',
  );
}

Map<String, String> _rootVariables(String mode) {
  final rules = cssRules(skribbleCss)
      .where((rule) => rule.selector == ':where(:root)')
      .toList();
  final raw = <String, String>{};
  void apply(CssRule rule) {
    for (final entry in rule.declarations.entries) {
      if (entry.key.startsWith('--')) {
        raw[entry.key] = entry.value;
      }
    }
  }

  apply(rules.singleWhere((rule) => rule.atRules.isEmpty));
  if (mode == 'dark') {
    apply(
      rules.singleWhere(
        (rule) => rule.atRules.contains('@media (prefers-color-scheme: dark)'),
      ),
    );
  }
  apply(
    rules.singleWhere(
      (rule) =>
          rule.atRules.contains('@supports (color: light-dark(#000, #fff))'),
    ),
  );
  // Display P3 upgrades are ignored: the fixture stores sRGB hex values.
  return raw;
}

String _tintDeclaration(int index) {
  final rules = cssRules(skribbleCss).where(
    (rule) =>
        rule.selector == '.skribble-tint-$index' &&
        rule.declarations.containsKey('background-color'),
  );
  final pinned = rules.where((rule) {
    final value = _squash(rule.declarations['background-color'] ?? '');
    return rule.atRules.contains('@supports (color: light-dark(#000, #fff))') &&
        value.startsWith('light-dark(') &&
        !value.contains('oklch(from');
  });
  if (pinned.isNotEmpty) return pinned.first.declarations['background-color']!;
  return rules
      .singleWhere((rule) => rule.atRules.isEmpty)
      .declarations['background-color']!;
}

String _declaration(
  String selector,
  String property, {
  String? atRuleContains,
}) {
  final rules = cssRules(skribbleCss).where(
    (rule) =>
        _selectors(rule.selector).contains(selector) &&
        rule.declarations.containsKey(property) &&
        (atRuleContains == null
            ? rule.atRules.isEmpty
            : rule.atRules.any((at) => at.contains(atRuleContains))),
  );
  if (rules.isEmpty) {
    throw StateError('No CSS rule $selector { $property }');
  }
  return rules.first.declarations[property]!;
}

String _markupFillStyle(html.Element element) {
  if (element.querySelectorAll('.skribble-ink-solid').isNotEmpty) {
    return 'solid';
  }
  if (element.querySelectorAll('.skribble-ink-hatch').isNotEmpty) {
    return 'hachure';
  }
  return 'none';
}

double _cssBorderRadius(
  String selector,
  Map<String, String> vars,
  String mode,
) {
  final rules = cssRules(skribbleCss).where(
    (rule) =>
        _selectors(rule.selector).contains(selector) &&
        rule.declarations.containsKey('border-radius'),
  );
  if (rules.isEmpty) return 0;
  return _lengthPx(rules.first.declarations['border-radius']!, vars, mode);
}

List<String> _selectors(String selector) =>
    _splitTopLevel(selector)
        .map((part) => part.replaceAll(RegExp(r'\s+'), ' ').trim())
        .toList();

String _squash(String value) => value.replaceAll(RegExp(r'\s+'), ' ').trim();

String _resolve(String raw, Map<String, String> vars, String mode) {
  final value = raw.trim();
  if (value == 'transparent') return '#00000000';
  if (RegExp(r'^#[0-9a-fA-F]{6}$').hasMatch(value)) {
    return value.toLowerCase();
  }
  if (value.startsWith('var(')) {
    final args = _splitTopLevel(_callArgs(value));
    final name = args.first.trim();
    if (vars.containsKey(name)) {
      return _resolve(vars[name]!, vars, mode);
    }
    if (args.length > 1) {
      return _resolve(args[1], vars, mode);
    }
    throw StateError('Unknown custom property $name in $raw');
  }
  if (value.startsWith('light-dark(')) {
    final args = _splitTopLevel(_callArgs(value));
    return _resolve(mode == 'dark' ? args[1] : args[0], vars, mode);
  }
  if (value.startsWith('color-mix(')) {
    final args = _splitTopLevel(_callArgs(value));
    if (args.first.trim() != 'in oklab') {
      throw StateError('Unsupported color-mix space in $raw');
    }
    final first = _colorAndPercent(args[1], vars, mode);
    final second = _colorAndPercent(args[2], vars, mode);
    var firstPercent = first.percent;
    var secondPercent = second.percent;
    if (firstPercent == null && secondPercent == null) {
      firstPercent = 50;
      secondPercent = 50;
    } else {
      firstPercent ??= 100 - secondPercent!;
      secondPercent ??= 100 - firstPercent;
    }
    return _mixHex(first.color, second.color, firstPercent / 100);
  }
  return value;
}

String _callArgs(String value) {
  final open = value.indexOf('(');
  if (open < 0 || !value.endsWith(')')) {
    throw StateError('Not a CSS function: $value');
  }
  return value.substring(open + 1, value.length - 1);
}

({String color, double? percent}) _colorAndPercent(
  String argument,
  Map<String, String> vars,
  String mode,
) {
  final tokens = _splitWhitespace(argument);
  final color = _resolve(tokens.first, vars, mode);
  if (tokens.length == 1) return (color: color, percent: null);
  final percentText = _resolve(tokens.sublist(1).join(' '), vars, mode);
  if (!percentText.endsWith('%')) {
    throw StateError('Unsupported color-mix percentage: $percentText');
  }
  return (
    color: color,
    percent: double.parse(percentText.substring(0, percentText.length - 1)),
  );
}

List<String> _splitTopLevel(String value) {
  final parts = <String>[];
  var depth = 0;
  var start = 0;
  for (var index = 0; index < value.length; index++) {
    final char = value[index];
    if (char == '(') {
      depth++;
    } else if (char == ')') {
      depth--;
    } else if (char == ',' && depth == 0) {
      parts.add(value.substring(start, index).trim());
      start = index + 1;
    }
  }
  parts.add(value.substring(start).trim());
  return parts;
}

List<String> _splitWhitespace(String value) {
  final parts = <String>[];
  var depth = 0;
  var start = 0;
  for (var index = 0; index < value.length; index++) {
    final char = value[index];
    if (char == '(') {
      depth++;
    } else if (char == ')') {
      depth--;
    } else if (RegExp(r'\s').hasMatch(char) && depth == 0) {
      if (start < index) parts.add(value.substring(start, index));
      start = index + 1;
    }
  }
  if (start < value.length) parts.add(value.substring(start));
  return parts;
}

double _lengthPx(String raw, Map<String, String> vars, String mode) {
  var value = raw.trim();
  // Resolve any var() references inside calc() or a plain length.
  value = value.replaceAllMapped(RegExp(r'var\([^)]*\)'), (match) {
    return _resolve(match[0]!, vars, mode);
  });
  final calc = RegExp(r'^calc\(([\d.]+)px\s*\*\s*([\d.]+)\)$')
      .firstMatch(value);
  if (calc != null) {
    return double.parse(calc[1]!) * double.parse(calc[2]!);
  }
  final plain = RegExp(r'^([\d.]+)px$').firstMatch(value);
  if (plain != null) return double.parse(plain[1]!);
  throw StateError('Unsupported CSS length: $raw -> $value');
}

String _number(double value) =>
    value == value.roundToDouble() ? value.toInt().toString() : '$value';

String _numberValue(Object? value) {
  if (value is int) return value.toString();
  if (value is double) return _number(value);
  throw StateError('Expected a fixture number, got $value');
}

String _mixHex(String colorHex, String baseHex, double amount) {
  final t = amount.clamp(0.0, 1.0);
  if (t == 0) return baseHex.toLowerCase();
  if (t == 1) return colorHex.toLowerCase();
  final a = _rgba(colorHex);
  final b = _rgba(baseHex);
  final alpha = b.$4 + (a.$4 - b.$4) * t;
  if (alpha == 0) return '#00000000';
  final aLab = _toOklab((a.$1, a.$2, a.$3));
  final bLab = _toOklab((b.$1, b.$2, b.$3));
  // CSS color-mix interpolates premultiplied colour in OKLab.
  double channel(double from, double to) =>
      (to * b.$4 * (1 - t) + from * a.$4 * t) / alpha;
  return _fromOklab(
    channel(aLab.$1, bLab.$1),
    channel(aLab.$2, bLab.$2),
    channel(aLab.$3, bLab.$3),
    (alpha * 255).round(),
  );
}

(int, int, int, double) _rgba(String hex) {
  final digits = hex.substring(1);
  final value = int.parse(digits, radix: 16);
  if (digits.length == 8) {
    return (
      (value >> 24) & 0xff,
      (value >> 16) & 0xff,
      (value >> 8) & 0xff,
      (value & 0xff) / 255,
    );
  }
  return (
    (value >> 16) & 0xff,
    (value >> 8) & 0xff,
    value & 0xff,
    1,
  );
}

double _toLinear(int channel) {
  final c = channel / 255.0;
  return c <= 0.04045
      ? c / 12.92
      : math.pow((c + 0.055) / 1.055, 2.4).toDouble();
}

double _toGamma(double c) {
  final v = c <= 0.0031308 ? 12.92 * c : 1.055 * math.pow(c, 1 / 2.4) - 0.055;
  return v.clamp(0.0, 1.0);
}

double _cbrt(double x) =>
    x < 0 ? -math.pow(-x, 1 / 3).toDouble() : math.pow(x, 1 / 3).toDouble();

(double, double, double) _toOklab((int, int, int) rgb) {
  final r = _toLinear(rgb.$1);
  final g = _toLinear(rgb.$2);
  final b = _toLinear(rgb.$3);
  final l = _cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b);
  final m = _cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b);
  final s = _cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b);
  return (
    0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s,
    1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s,
    0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s,
  );
}

String _fromOklab(double lightness, double a, double b, [int alpha = 255]) {
  final l = math.pow(lightness + 0.3963377774 * a + 0.2158037573 * b, 3);
  final m = math.pow(lightness - 0.1055613458 * a - 0.0638541728 * b, 3);
  final s = math.pow(lightness - 0.0894841775 * a - 1.2914855480 * b, 3);
  int channel(double value) => (value * 255).round().clamp(0, 255);
  final r = channel(
    _toGamma(4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s),
  );
  final g = channel(
    _toGamma(-1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s),
  );
  final bl = channel(
    _toGamma(-0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s),
  );
  final hex =
      '#${r.toRadixString(16).padLeft(2, '0')}'
      '${g.toRadixString(16).padLeft(2, '0')}'
      '${bl.toRadixString(16).padLeft(2, '0')}';
  return alpha == 255
      ? hex
      : '$hex${alpha.clamp(0, 255).toRadixString(16).padLeft(2, '0')}';
}

List<int> _channels(String hex) {
  final digits = hex.substring(1);
  int channel(int start) =>
      int.parse(digits.substring(start, start + 2), radix: 16);
  final alpha = digits.length == 8 ? channel(6) : 255;
  return [channel(0), channel(2), channel(4), alpha];
}

bool _colorsClose(String actual, String expected) {
  final a = _channels(actual);
  final b = _channels(expected);
  for (var index = 0; index < 4; index++) {
    if ((a[index] - b[index]).abs() > 1) return false;
  }
  return true;
}
