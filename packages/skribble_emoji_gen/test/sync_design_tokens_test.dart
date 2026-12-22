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

  test('renders deterministic constants for all three platforms', () {
    final files = renderDesignTokenFiles(source);
    expect(files.keys, [flutterTokensPath, jasprTokensPath, rustTokensPath]);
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

    final jaspr = files[jasprTokensPath]!;
    expect(jaspr, contains("const String kSkribbleAccent = '#fb6a50';"));
    expect(
      jaspr,
      contains("const String kSkribbleAccentP3 = 'oklch(70% 0.232 32)';"),
    );
    expect(jaspr, contains("const String kSkribbleNightTint3 = '#4f1d4c';"));

    final rust = files[rustTokensPath]!;
    expect(rust, contains('Do not edit by hand.'));
    expect(rust, contains('pub const STROKE_WIDTH: f32 = 2.0;'));
    expect(rust, contains('pub const COLORWAY_SUNNY_MARKER_LIGHT: u32'));
    expect(rust, contains('pub const SWATCH_SUNSHINE: u32 = 0xfa_db2c;'));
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
