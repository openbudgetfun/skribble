import 'dart:io';
import 'dart:typed_data';

import 'package:test/test.dart';

import '../../../tool/sync_web_font.dart';

Directory _repoRoot() {
  var directory = Directory.current.absolute;
  while (true) {
    if (File('${directory.path}/$webFontSourcePath').existsSync()) {
      return directory;
    }
    final parent = directory.parent;
    if (parent.path == directory.path) {
      throw StateError('Could not find $webFontSourcePath.');
    }
    directory = parent;
  }
}

void main() {
  late Directory root;
  late Uint8List source;
  late Uint8List core;
  late String tokens;

  setUpAll(() {
    root = _repoRoot();
    source = File('${root.path}/$webFontSourcePath').readAsBytesSync();
    core = File('${root.path}/$webFontCorePath').readAsBytesSync();
    tokens = File('${root.path}/$webFontTokensPath').readAsStringSync();
  });

  Map<String, String> render({Uint8List? font}) =>
      renderWebFontFiles(source: font ?? source, core: core, tokens: tokens);

  test('the committed files are current', () {
    expect(syncWebFont(root, check: true), isEmpty);
  });

  test('every platform gets the same fallback and the same letters', () {
    final files = render();
    expect(render(), files);
    final fallback = RegExp(r'size-adjust:[\d.]+%');
    final adjustments = {
      for (final path in [jasprWebFontPath, rustWebFontPath, jsWebFontPath])
        fallback.firstMatch(files[path]!)!.group(0),
    };
    expect(adjustments, hasLength(1));
    for (final path in [jasprWebFontPath, rustWebFontPath, jsWebFontPath]) {
      expect(files[path], contains('SkribbleNoto Fallback'));
      expect(files[path], contains('new FontFace('));
    }
  });

  test('the fallback is as wide and as tall as the font', () {
    final metrics = FontMetrics.parse(source);
    // The letters are wider than Arial's, which is why text used to move.
    expect(metrics.sizeAdjust, greaterThan(1));
    expect(
      metrics.averageAdvance,
      closeTo(arialAverageAdvance * metrics.sizeAdjust, 1e-9),
    );
    expect(metrics.ascent, greaterThan(metrics.descent));
    expect(metrics.lineGap, greaterThanOrEqualTo(0));
  });

  test('the core and the rest cover every character once', () {
    (int, int) parse(String range) {
      final ends = range.substring(2).split('-');
      return (
        int.parse(ends.first, radix: 16),
        int.parse(ends.last, radix: 16),
      );
    }

    final ranges = [
      ...coreUnicodeRange().split(',').map(parse),
      ...restUnicodeRange().split(',').map(parse),
    ]..sort((a, b) => a.$1 - b.$1);
    var next = 0;
    for (final (start, end) in ranges) {
      expect(start, next);
      next = end + 1;
    }
    expect(next, 0x110000);
  });

  test('a changed font stops the sync until the core is rebuilt', () {
    final changed = Uint8List.fromList(source)..last ^= 0xFF;
    final recorded = File('${root.path}/$webFontCoreSourcePath')
        .readAsStringSync();
    expect(() => checkCoreSource(source, recorded), returnsNormally);
    expect(
      () => checkCoreSource(changed, recorded),
      throwsA(
        isA<FormatException>().having(
          (error) => error.message,
          'message',
          contains('--subset'),
        ),
      ),
    );
    expect(
      render(font: changed)[rustWebFontPath],
      isNot(render()[rustWebFontPath]),
    );
  });

  test('every Flutter page waits behind the same loading screen', () {
    final screen = File('${root.path}/$loadingScreenPath').readAsStringSync();
    for (final page in webFontPages) {
      final html = File('${root.path}/$page').readAsStringSync();
      expect(copyLoadingScreen(screen, html, page), html, reason: page);
      expect(html, contains('<svg class="lawn"'), reason: page);
      expect(html, contains("'flutter-first-frame'"), reason: page);
    }
  });

  test('the loading screen is copied between its markers only', () {
    String page(String style, String drawing) => [
      '<title>Mine</title>',
      loadingScreenBlocks[0].$1,
      style,
      loadingScreenBlocks[0].$2,
      '<body>',
      loadingScreenBlocks[1].$1,
      drawing,
      loadingScreenBlocks[1].$2,
      '<script>mine()</script>',
    ].join('\n');

    expect(
      copyLoadingScreen(page('new', 'sun'), page('old', 'moon'), 'a.html'),
      page('new', 'sun'),
    );
    expect(
      () => copyLoadingScreen(page('new', 'sun'), '<body></body>', 'a.html'),
      throwsFormatException,
    );
  });

  test('a page without the markers is an error', () {
    expect(
      () => replaceWebFontBlock('<head></head>', '<style></style>', 'a.html'),
      throwsFormatException,
    );
    expect(
      replaceWebFontBlock(
        '  $webFontStartMarker\n  old\n  $webFontEndMarker\n',
        'new',
        'a.html',
      ),
      '  $webFontStartMarker\n  new\n  $webFontEndMarker\n',
    );
  });
}
