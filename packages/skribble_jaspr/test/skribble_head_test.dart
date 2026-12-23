import 'dart:convert';

import 'package:jaspr_test/server_test.dart';
import 'package:skribble_jaspr/skribble_jaspr.dart';

import 'helpers/render.dart';

/// The base64 font embedded in the loader script.
List<int> _embeddedFont(String script) {
  final data = RegExp(r'atob\("([A-Za-z0-9+/=]+)"\)').firstMatch(script)![1]!;
  return base64.decode(data);
}

void main() {
  group('SkribbleFonts', () {
    testServer('renders the inline loader script', (tester) async {
      final body = await renderBody(tester, const SkribbleFonts());
      final script = single(body, 'script');

      expect(script.text.trim(), kSkribbleFontLoaderScript);
      expect(script.text, contains('new FontFace("SkribbleNoto"'));
      expect(script.text, contains(kSkribbleFontCoreUnicodeRange));
      expect(body.querySelectorAll('style'), isEmpty);
    });

    test('embeds a WOFF2 of the Latin core', () {
      final font = _embeddedFont(kSkribbleFontLoaderScript);

      expect(ascii.decode(font.sublist(0, 4)), 'wOF2');
      // The Latin core stays small enough to inline on every page.
      expect(font.length, inInclusiveRange(4000, 24000));
    });

    test('is safe to inline in HTML and keeps going without the API', () {
      expect(kSkribbleFontLoaderScript, isNot(contains('</')));
      expect(kSkribbleFontLoaderScript, isNot(contains('<!--')));
      expect(
        kSkribbleFontLoaderScript,
        contains('if(!w.FontFace||!d.fonts||!w.atob)return;'),
      );
      expect(kSkribbleFontLoaderScript, contains('catch(e){}'));
    });

    testServer('serves other characters from fontUrl', (tester) async {
      final body = await renderBody(
        tester,
        const SkribbleFonts(fontUrl: '/fonts/SkribbleNoto-Regular.woff2'),
      );
      final style = single(body, 'style');

      expect(style.text, contains('font-family:"SkribbleNoto"'));
      expect(
        style.text,
        contains('url("/fonts/SkribbleNoto-Regular.woff2") format("woff2")'),
      );
      expect(style.text, contains('font-display:swap'));
      expect(
        style.text,
        contains('unicode-range:$kSkribbleFontRestUnicodeRange'),
      );
    });

    testServer('carries a CSP nonce', (tester) async {
      final body = await renderBody(
        tester,
        const SkribbleFonts(fontUrl: 'Noto.ttf', nonce: 'r4nd0m'),
      );

      expect(single(body, 'script').attributes['nonce'], 'r4nd0m');
      expect(single(body, 'style').attributes['nonce'], 'r4nd0m');
    });
  });

  group('SkribbleHead', () {
    testServer('inlines the stylesheet before the loader', (tester) async {
      final body = await renderBody(tester, const SkribbleHead());
      final children = body.children
          .where(
            (element) =>
                element.localName != 'script' ||
                element.text.contains('FontFace'),
          )
          .toList();

      expect(children.map((element) => element.localName), [
        'style',
        'script',
      ]);
      // Jaspr indents text it renders in development; compare the content.
      String squash(String text) => text.replaceAll(RegExp(r'\s+'), '');
      expect(squash(children.first.text), squash(skribbleCss));
      expect(children.last.text.trim(), kSkribbleFontLoaderScript);
    });

    testServer('passes fontUrl and nonce on', (tester) async {
      final body = await renderBody(
        tester,
        const SkribbleHead(fontUrl: 'fonts/Noto.ttf', nonce: 'n'),
      );
      final styles = body.querySelectorAll('style');

      expect(styles, hasLength(2));
      expect(styles.every((style) => style.attributes['nonce'] == 'n'), isTrue);
      expect(styles.last.text, contains('format("truetype")'));
    });
  });

  group('skribbleFontFaceCss', () {
    test('names the format from the extension, ignoring a query', () {
      expect(skribbleFontFaceCss('a.woff2?v=2'), contains('format("woff2")'));
      expect(skribbleFontFaceCss('a.WOFF'), contains('format("woff")'));
      expect(skribbleFontFaceCss('a.otf'), contains('format("opentype")'));
      expect(skribbleFontFaceCss('/font'), isNot(contains('format(')));
    });

    test('escapes quotes in the URL', () {
      expect(skribbleFontFaceCss('a"b.ttf'), contains(r'url("a\"b.ttf")'));
    });

    test('covers exactly what the core leaves out', () {
      expect(kSkribbleFontCoreUnicodeRange, startsWith('U+0000-007F'));
      expect(kSkribbleFontRestUnicodeRange, startsWith('U+0080-009F'));
      expect(kSkribbleFontRestUnicodeRange, endsWith('U+2193-10FFFF'));
    });
  });

  group('skribbleInlineFontScript', () {
    test('adds the bytes as a FontFace with its descriptors', () {
      final script = skribbleInlineFontScript(
        family: 'SkribbleMono',
        woff2: utf8.encode('wOF2 bytes'),
        unicodeRange: 'U+0000-007F',
        weight: '300 900',
      );

      expect(utf8.decode(_embeddedFont(script)), 'wOF2 bytes');
      expect(script, contains('new FontFace("SkribbleMono",b,'));
      expect(
        script,
        contains(
          [
            '{weight:"300 900"',
            'style:"normal"',
            'display:"swap"',
            'unicodeRange:"U+0000-007F"}',
          ].join(','),
        ),
      );
    });

    test('cannot close its script element', () {
      final script = skribbleInlineFontScript(
        family: '</script><b>',
        woff2: const [1, 2, 3],
      );

      expect(script, isNot(contains('</')));
      expect(script, isNot(contains('unicodeRange')));
    });
  });
}
