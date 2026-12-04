import 'package:test/test.dart';

import '../bin/generate_rust_icon_set.dart';

const _catalog = '''
abstract final class DemoIcons {
  /// The `arrow-down-0-1` icon.
  static const WiredSvgIconData arrowDown0_1 = WiredSvgIconData(
    width: 24,
    height: 24,
    primitives: <WiredSvgPrimitive>[
      WiredSvgPrimitive.path(
        'M1 1L2 2',
        fillRule: WiredSvgFillRule.nonZero,
        strokeColor: 'currentColor',
        strokeWidth: 2,
      ),
    ],
  );

  /// The `a-very-long-icon-name-that-dart-format-wraps` icon.
  static const WiredSvgIconData aVeryLongIconNameThatDartFormatWraps =
      WiredSvgIconData(
        width: 24,
        height: 24,
        primitives: <WiredSvgPrimitive>[
          WiredSvgPrimitive.path(
            'M3 3Z',
            fillRule: WiredSvgFillRule.nonZero,
            fillColor: 'currentColor',
            strokeColor: 'currentColor',
            strokeWidth: 2,
          ),
        ],
      );
}
''';

void main() {
  test('parses constants, including ones dart format wrapped', () {
    final icons = parseDartCatalog(_catalog);
    expect(icons.map((icon) => icon.name), [
      'arrow-down-0-1',
      'a-very-long-icon-name-that-dart-format-wraps',
    ]);
    expect(icons.first.paths.single.data, 'M1 1L2 2');
    expect(icons.first.paths.single.filled, isFalse);
    expect(icons.last.paths.single.filled, isTrue);
    expect(icons.first.strokeWidth, '2');
  });

  test('names Rust constants in upper snake case', () {
    expect(rustConstName('a-arrow-down'), 'A_ARROW_DOWN');
    expect(rustConstName('arrow-down-0-1'), 'ARROW_DOWN_0_1');
    expect(rustConstName('arrow-down-01'), 'ARROW_DOWN_01');
    expect(rustConstName('1password'), 'N1PASSWORD');
  });

  test('renders sorted constants, names, and a lookup', () {
    final rust = renderRustModule(
      parseDartCatalog(_catalog),
      set: 'Demo',
      license: 'ISC',
      attributionUrl: 'https://example.com',
      source: 'demo.g.dart',
    );
    expect(
      rust.indexOf('pub const A_VERY_LONG'),
      lessThan(rust.indexOf('pub const ARROW_DOWN_0_1')),
    );
    expect(rust, contains('"arrow-down-0-1" => Some(&ARROW_DOWN_0_1),'));
    expect(rust, contains('filled: true'));
    expect(rust, contains('stroke_width: 2.0'));
  });

  test('refuses geometry it cannot carry over', () {
    expect(
      () => parseDartCatalog(
        _catalog.replaceFirst(
          'WiredSvgFillRule.nonZero',
          'WiredSvgFillRule.evenOdd',
        ),
      ),
      throwsFormatException,
    );
    expect(
      () => parseDartCatalog(
        _catalog.replaceFirst(
          "strokeColor: 'currentColor'",
          "strokeColor: '#ff0000'",
        ),
      ),
      throwsFormatException,
    );
    expect(() => parseDartCatalog('nothing here'), throwsFormatException);
  });
}
