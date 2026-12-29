import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';

import '../../../tool/sync_design_tokens.dart';

Directory _repoRoot() {
  var directory = Directory.current.absolute;
  while (true) {
    if (File('${directory.path}/design/tokens.json').existsSync()) {
      return directory;
    }
    final parent = directory.parent;
    if (parent.path == directory.path) {
      throw StateError('Could not find design/tokens.json.');
    }
    directory = parent;
  }
}

void main() {
  late String source;

  setUpAll(() {
    source = File('${_repoRoot().path}/design/tokens.json').readAsStringSync();
  });

  test('renders deterministic constants for every platform', () {
    final files = renderDesignTokenFiles(source);
    expect(files.keys, [
      flutterTokensPath,
      jasprTokensPath,
      rustTokensPath,
      jsTokensPath,
    ]);
    expect(renderDesignTokenFiles(source), files);

    final flutter = files[flutterTokensPath]!;
    expect(flutter, contains('GENERATED CODE - DO NOT MODIFY BY HAND.'));
    expect(flutter, isNot(contains('dart:ui')));
    expect(flutter, contains('const int kSkribbleColorPaper = 0xFFFFFFFF;'));
    expect(
      flutter,
      contains('const RoughPen kSkribbleRoughnessPlayfulPen = RoughPen.ink;'),
    );
    expect(flutter, contains('const double kSkribbleRadiusButton = 10.0;'));
    expect(flutter, contains('const double kSkribbleHachureGapCard = 7.0;'));

    final jaspr = files[jasprTokensPath]!;
    expect(jaspr, contains("const String kSkribbleAccent = '#fb6a50';"));
    expect(
      jaspr,
      contains("const String kSkribbleAccentP3 = 'oklch(70% 0.232 32)';"),
    );
    expect(jaspr, contains("const String kSkribbleNightTint3 = '#402c86';"));
    expect(jaspr, contains("const String kSkribbleMutedInk = '#6c5984';"));
    expect(jaspr, contains("const String kSkribbleMutedPaper = '#bcb1d3';"));
    expect(jaspr, contains("const String kSkribbleOutlineDisabled = '46%';"));
    expect(jaspr, contains('const double kSkribbleHachureGapCard = 7.0;'));

    final rust = files[rustTokensPath]!;
    expect(rust, contains('Do not edit by hand.'));
    expect(rust, contains('pub const STROKE_WIDTH: f32 = 2.0;'));
    expect(rust, contains('pub const COLORWAY_SUNNY_MARKER_LIGHT: u32'));
    expect(rust, contains('pub const SWATCH_SUNSHINE: u32 = 0xfa_db2c;'));
    expect(rust, contains('pub const HACHURE_GAP_CARD: f64 = 7.0;'));

    final js = files[jsTokensPath]!;
    expect(js, contains('Do not edit by hand.'));
    expect(js, contains('sunshine: "#fadb2c",'));
    expect(js, contains('marker: palette.sunshine,'));
    expect(js, contains('} as const;'));
    // The JavaScript theme draws no cards, so it takes no card gap.
    expect(js, isNot(contains('hachure')));
  });

  test('--check reports stale files without writing them', () {
    final root = Directory.systemTemp.createTempSync('skribble-tokens-');
    addTearDown(() => root.deleteSync(recursive: true));
    final tokens = File('${root.path}/design/tokens.json')
      ..createSync(recursive: true)
      ..writeAsStringSync(source);

    final written = syncDesignTokens(root);
    expect(written.writtenFiles, [
      flutterTokensPath,
      jasprTokensPath,
      rustTokensPath,
      jsTokensPath,
    ]);
    expect(written.staleFiles, isEmpty);
    expect(syncDesignTokens(root, check: true).staleFiles, isEmpty);

    final staleFile = File('${root.path}/$flutterTokensPath');
    staleFile.writeAsStringSync(
      '${staleFile.readAsStringSync()}\n// stale edit\n',
    );
    final checked = syncDesignTokens(root, check: true);
    expect(checked.staleFiles, [flutterTokensPath]);
    expect(checked.writtenFiles, isEmpty);
    expect(staleFile.readAsStringSync(), endsWith('// stale edit\n'));

    File('${root.path}/$rustTokensPath').deleteSync();
    expect(syncDesignTokens(root, check: true).staleFiles, [
      flutterTokensPath,
      rustTokensPath,
    ]);
    expect(File('${root.path}/$rustTokensPath').existsSync(), isFalse);
    expect(tokens.readAsStringSync(), source);
  });

  test('rejects a p3 value when only the hex changes', () {
    final tokens = jsonDecode(source) as Map<String, dynamic>;
    final tomato =
        (tokens['swatches'] as Map<String, dynamic>)['tomato']
            as Map<String, dynamic>;
    tomato['hex'] = '#e04a35';
    expect(
      () => renderDesignTokenFiles(jsonEncode(tokens)),
      throwsA(
        isA<FormatException>().having(
          (error) => error.message,
          'message',
          allOf(
            contains('swatches.tomato.p3'),
            contains('#e04a35'),
            contains('oklch(70% 0.232 32)'),
            contains('lightness 61.6%'),
            contains('hue 31.0°'),
          ),
        ),
      ),
    );
  });

  test('accepts a matching hex and p3 change', () {
    final tokens = jsonDecode(source) as Map<String, dynamic>;
    final tomato =
        (tokens['swatches'] as Map<String, dynamic>)['tomato']
            as Map<String, dynamic>;
    tomato['hex'] = '#e04a35';
    tomato['p3'] = 'oklch(61.6% 0.24 31)';
    final files = renderDesignTokenFiles(jsonEncode(tokens));
    expect(
      files[flutterTokensPath],
      contains('const int kSkribbleColorTomato = 0xFFE04A35;'),
    );
    expect(
      files[jasprTokensPath],
      contains("const String kSkribbleAccent = '#e04a35';"),
    );
  });

  test('compares p3 hue across 0 and 360 degrees', () {
    final tokens = jsonDecode(source) as Map<String, dynamic>;
    final magenta =
        (tokens['swatches'] as Map<String, dynamic>)['magenta']
            as Map<String, dynamic>;
    magenta['hex'] = '#ff288c';
    magenta['p3'] = 'oklch(66% 0.26 0.5)';
    expect(() => renderDesignTokenFiles(jsonEncode(tokens)), returnsNormally);
  });

  test('--check fails when a p3 value drifts from its hex', () {
    final root = Directory.systemTemp.createTempSync('skribble-tokens-p3-');
    addTearDown(() => root.deleteSync(recursive: true));
    final tokens = jsonDecode(source) as Map<String, dynamic>;
    final tomato =
        (tokens['swatches'] as Map<String, dynamic>)['tomato']
            as Map<String, dynamic>;
    tomato['hex'] = '#e04a35';
    File('${root.path}/design/tokens.json')
      ..createSync(recursive: true)
      ..writeAsStringSync(jsonEncode(tokens));
    expect(
      () => syncDesignTokens(root, check: true),
      throwsA(
        isA<FormatException>().having(
          (error) => error.message,
          'message',
          contains('swatches.tomato.p3'),
        ),
      ),
    );
    expect(Directory('${root.path}/packages').existsSync(), isFalse);
  });

  test('reports malformed input clearly', () {
    final tokens = jsonDecode(source) as Map<String, dynamic>;

    Map<String, dynamic> copy() =>
        jsonDecode(jsonEncode(tokens)) as Map<String, dynamic>;

    final missing = copy();
    (missing['stroke'] as Map<String, dynamic>).remove('base');
    expect(
      () => renderDesignTokenFiles(jsonEncode(missing)),
      throwsA(
        isA<FormatException>().having(
          (error) => error.message,
          'message',
          contains('stroke.base'),
        ),
      ),
    );

    final badColour = copy();
    ((badColour['swatches'] as Map<String, dynamic>)['paper']
            as Map<String, dynamic>)['hex'] =
        '#fff';
    expect(
      () => renderDesignTokenFiles(jsonEncode(badColour)),
      throwsA(
        isA<FormatException>().having(
          (error) => error.message,
          'message',
          allOf(contains('swatches.paper.hex'), contains('#rrggbb')),
        ),
      ),
    );

    final flatGap = copy();
    (flatGap['hachureGap'] as Map<String, dynamic>)['card'] = 0;
    expect(
      () => renderDesignTokenFiles(jsonEncode(flatGap)),
      throwsA(
        isA<FormatException>().having(
          (error) => error.message,
          'message',
          allOf(contains('hachureGap.card'), contains('positive')),
        ),
      ),
    );

    final badRole = copy();
    ((badRole['colorways'] as Map<String, dynamic>)['sunny']
            as Map<String, dynamic>)['marker'] =
        'missing';
    expect(
      () => renderDesignTokenFiles(jsonEncode(badRole)),
      throwsA(
        isA<FormatException>().having(
          (error) => error.message,
          'message',
          contains('unknown swatch "missing"'),
        ),
      ),
    );
  });
}
