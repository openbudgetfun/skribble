import 'package:jaspr/jaspr.dart';
import 'package:jaspr_test/server_test.dart';
import 'package:skribble_jaspr/skribble_jaspr.dart';

import 'helpers/css.dart';
import 'helpers/render.dart';

/// The least room between content and a drawn line, matching the Flutter
/// widgets' `kWiredInkPadding`.
const _vertical = 8.0;
const _horizontal = 12.0;

/// The `[vertical, horizontal]` padding of [rule], in pixels.
List<double> _padding(Map<String, String> rule, {required double em}) {
  final values = rule['padding']!.split(' ');

  return [
    cssPixels(values.first, em: em),
    cssPixels(values.last, em: em),
  ];
}

void main() {
  group('ink padding', () {
    testServer('keeps box content clear of the line at any size', (
      tester,
    ) async {
      final [vertical, horizontal] = _padding(
        ruleFor(skribbleCss, ':where(.skribble-box)'),
        em: 16,
      );

      for (var seed = 1; seed <= 40; seed++) {
        final body = await renderBody(
          tester,
          WiredBox(seed: seed, child: const Component.text('Box')),
        );
        final (x, y) = frameReach(single(body, '.skribble-ink'));

        expect(vertical - y, greaterThanOrEqualTo(_vertical), reason: '$seed');
        expect(
          horizontal - x,
          greaterThanOrEqualTo(_horizontal),
          reason: '$seed',
        );
      }
    });

    testServer('keeps card content clear of the line at any size', (
      tester,
    ) async {
      final [vertical, horizontal] = _padding(
        ruleFor(skribbleCss, '.skribble-card'),
        em: 16,
      );

      for (var seed = 1; seed <= 40; seed++) {
        final body = await renderBody(
          tester,
          WiredCard(seed: seed, child: const Component.text('Card')),
        );
        final (x, y) = frameReach(single(body, '.skribble-ink'));

        expect(vertical - y, greaterThanOrEqualTo(_vertical), reason: '$seed');
        expect(
          horizontal - x,
          greaterThanOrEqualTo(_horizontal),
          reason: '$seed',
        );
      }
    });

    testServer('keeps button labels clear of the line at 1x and 1.3x text', (
      tester,
    ) async {
      final button = ruleFor(skribbleCss, '.skribble-button');

      for (final scale in [1.0, 1.3]) {
        final rem = 16 * scale;
        final font = cssPixels(button['font-size']!, rem: rem, em: rem);
        final [vertical, horizontal] = _padding(button, em: font);

        for (var seed = 1; seed <= 40; seed++) {
          final body = await renderBody(
            tester,
            WiredButton(seed: seed, child: const Component.text('Go')),
          );

          for (final svg in body.querySelectorAll('.skribble-ink')) {
            final (x, y) = frameReach(svg);

            expect(
              vertical - y,
              greaterThanOrEqualTo(_vertical),
              reason: 'seed $seed at ${scale}x',
            );
            expect(
              horizontal - x,
              greaterThanOrEqualTo(_horizontal),
              reason: 'seed $seed at ${scale}x',
            );
          }
        }
      }
    });
  });
}
