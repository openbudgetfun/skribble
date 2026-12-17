import 'package:jaspr/jaspr.dart';
import 'package:jaspr_test/server_test.dart';
import 'package:skribble_jaspr/skribble_jaspr.dart';

import 'helpers/css.dart';
import 'helpers/render.dart';

void main() {
  const guides = [
    WiredGuide.butterfly(classes: 'next'),
    WiredGuide.trail(classes: 'between'),
  ];

  testServer('keeps the task name and native focus target intact', (
    tester,
  ) async {
    final body = await renderBody(
      tester,
      const Component.element(
        tag: 'button',
        children: [Component.text('Next stop'), ...guides],
      ),
    );
    expect(single(body, 'button').text.trim(), 'Next stop');
    final ink = body.querySelectorAll('button > svg.skribble-guide');
    expect(ink, hasLength(2));
    for (final svg in ink) {
      expect(svg.attributes['aria-hidden'], 'true');
      expect(svg.attributes['focusable'], 'false');
      expect(svg.attributes, isNot(contains('tabindex')));
    }
    expect(ruleFor(skribbleCss, '.skribble-guide')['pointer-events'], 'none');
  });

  testServer('keeps the body still and sizes the wings proportionally', (
    tester,
  ) async {
    final body = await renderBody(tester, guides.first);
    final svg = single(body, 'svg.skribble-butterfly.next');
    expect(svg.attributes.containsKey('preserveAspectRatio'), isFalse);
    expect(svg.querySelectorAll('.skribble-wings path'), hasLength(2));
    expect(
      single(body, '.skribble-flight > path').attributes['d'],
      isNotEmpty,
    );
    expect(ruleFor(skribbleCss, '.skribble-butterfly')['height'], 'auto');
  });

  testServer('stretches the trail without scaling its pen', (tester) async {
    final body = await renderBody(tester, guides.last);
    final svg = single(body, 'svg.skribble-trail.between');
    expect(svg.attributes['preserveAspectRatio'], 'none');
    expect(svg.querySelectorAll('path'), hasLength(2));
    for (final path in svg.querySelectorAll('path')) {
      expect(path.attributes['vector-effect'], 'non-scaling-stroke');
      expect(path.attributes['d'], isNotEmpty);
    }
    final path = svg.querySelectorAll('path').first;
    expect(path.attributes['pathLength'] ?? path.attributes['pathlength'], '1');
  });

  testServer('adjacent guides need no shared element ids or scripts', (
    tester,
  ) async {
    final body = await renderBody(
      tester,
      const Component.fragment([...guides, ...guides]),
    );
    expect(body.querySelectorAll('svg'), hasLength(4));
    expect(body.querySelectorAll('[id], script, [tabindex]'), isEmpty);
  });

  test('limits the butterfly to three beats with motion allowed', () {
    final rule = cssRules(skribbleCss)
        .singleWhere((rule) => rule.selector.endsWith(' .skribble-wings'));
    expect(rule.declarations['animation'], 'skribble-flap 0.28s ease-in-out 3');
    expect(
      rule.atRules,
      contains(contains('prefers-reduced-motion: no-preference')),
    );
  });

  test('keeps the entire route visible without a usable timeline', () {
    final rules = cssRules(skribbleCss)
        .where((rule) => rule.selector.startsWith('.skribble-trail > path'));
    expect(rules, hasLength(2));
    for (final rule in rules) {
      expect(
        rule.atRules,
        contains(contains('prefers-reduced-motion: no-preference')),
      );
      expect(
        rule.atRules,
        contains(contains('@supports (animation-timeline: view())')),
      );
      expect(rule.declarations['animation-timeline'], '--skribble-entry');
    }
  });

  test(
    'the notebook changes only direct overlays and preserves a focus ring',
    () {
      final notebook = cssRules(skribbleCss).where(
        (rule) =>
            rule.selector.contains(
              ' > .skribble-ink > .skribble-ink-outline',
            ) &&
            rule.atRules.isEmpty,
      );
      for (final rule in notebook.where(
        (rule) => rule.declarations.containsKey('stroke-width'),
      )) {
        for (final selector in rule.selector.split(',')) {
          expect(
            selector,
            endsWith(' > .skribble-ink > .skribble-ink-outline'),
          );
        }
      }
      String? width(String role) => notebook
          .singleWhere((rule) => rule.selector.contains(role))
          .declarations['stroke-width'];
      expect(
        width('.skribble-card'),
        'calc(var(--skribble-stroke-width) * 0.5)',
      );
      expect(
        width('.skribble-button--secondary'),
        'calc(var(--skribble-stroke-width) * 0.75)',
      );
      expect(
        ruleFor(
          skribbleCss,
          '.skribble-button:focus-visible',
        )['outline'],
        '2px solid var(--skribble-ink)',
      );
    },
  );
}
