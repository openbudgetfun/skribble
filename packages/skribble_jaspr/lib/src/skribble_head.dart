import 'dart:convert';

import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:skribble_jaspr/src/skribble_css.dart';
import 'package:skribble_jaspr/src/web_font.g.dart';

export 'package:skribble_jaspr/src/web_font.g.dart'
    show
        kSkribbleFontCoreUnicodeRange,
        kSkribbleFontFallbackCss,
        kSkribbleFontFallbackFamily,
        kSkribbleFontLoaderScript,
        kSkribbleFontRestUnicodeRange;

/// An `@font-face` rule that serves every character outside the inline
/// Latin core from [url], the full `SkribbleNoto-Regular.ttf` (or a WOFF2
/// of it) on your own server. The browser downloads it only when a page
/// shows a character the core lacks, such as ü or ł.
String skribbleFontFaceCss(String url) {
  final lower = url.toLowerCase().split(RegExp('[?#]')).first;
  final format = switch (lower) {
    _ when lower.endsWith('.woff2') => ' format("woff2")',
    _ when lower.endsWith('.woff') => ' format("woff")',
    _ when lower.endsWith('.ttf') => ' format("truetype")',
    _ when lower.endsWith('.otf') => ' format("opentype")',
    _ => '',
  };
  final escaped = url.replaceAll(r'\', r'\\').replaceAll('"', r'\"');
  return '@font-face{font-family:"SkribbleNoto";src:url("$escaped")$format;'
      'font-display:swap;unicode-range:$kSkribbleFontRestUnicodeRange}';
}

/// An inline script, like [kSkribbleFontLoaderScript], that adds any small
/// font from its [woff2] bytes before the first frame: a code face such as
/// Recursive Mono, or another lettering subset your site builds.
///
/// Keep the bytes small (a Latin subset of 10 to 20 KB), because every page
/// carries them, and set [unicodeRange] to the characters they cover so the
/// browser still loads other faces of the [family] for the rest.
String skribbleInlineFontScript({
  required String family,
  required List<int> woff2,
  String? unicodeRange,
  String weight = 'normal',
  String style = 'normal',
}) {
  String quoted(String value) => jsonEncode(value).replaceAll('<', r'\u003c');
  final descriptors = {
    'weight': weight,
    'style': style,
    'display': 'swap',
    'unicodeRange': ?unicodeRange,
  };
  final options = descriptors.entries
      .map((entry) => '${entry.key}:${quoted(entry.value)}')
      .join(',');
  return [
    '(function(){try{var d=document,w=window;',
    'if(!w.FontFace||!d.fonts||!w.atob)return;',
    'var s=atob("${base64.encode(woff2)}"),n=s.length,',
    'b=new Uint8Array(n),i=0;for(;i<n;i++)b[i]=s.charCodeAt(i);',
    'd.fonts.add(new FontFace(${quoted(family)},b,{$options}))',
    '}catch(e){}})();',
  ].join();
}

/// skribble's lettering, ready for the first frame.
///
/// Put it in the document's `<head>`. It renders an inline script that adds
/// the Latin core of skribble Noto (about 14 KB) from bytes embedded in the
/// page, so the browser letters the first frame by hand: no invisible text,
/// no swap from a system font, and no layout shift. Without JavaScript the
/// text keeps the metric-matched fallback from [skribbleCss], which takes up
/// the same room.
///
/// Set [fontUrl] to the full font on your own server to letter characters
/// outside the core, and [nonce] when a Content Security Policy only allows
/// inline scripts and styles that carry one.
class SkribbleFonts extends StatelessComponent {
  /// Creates the lettering for a page's `<head>`.
  const SkribbleFonts({this.fontUrl, this.nonce, super.key});

  /// The full skribble Noto on your own server, for characters outside the
  /// inline Latin core. See [skribbleFontFaceCss].
  final String? fontUrl;

  /// A Content Security Policy nonce for the inline script and style.
  final String? nonce;

  @override
  Component build(BuildContext context) {
    final attributes = {'nonce': ?nonce};
    return Component.fragment([
      Component.element(
        tag: 'script',
        attributes: attributes,
        children: const [RawText(kSkribbleFontLoaderScript)],
      ),
      if (fontUrl case final url?)
        Component.element(
          tag: 'style',
          attributes: attributes,
          children: [RawText(skribbleFontFaceCss(url))],
        ),
    ]);
  }
}

/// Everything a page's `<head>` needs for skribble: [skribbleCss] inline,
/// then [SkribbleFonts].
///
/// ```dart
/// Document(
///   head: [const SkribbleHead()],
///   body: App(),
/// )
/// ```
///
/// Inline styles and the embedded font mean the first frame is already
/// sketched and lettered: nothing waits on a stylesheet or a font request,
/// and nothing moves when they finish.
class SkribbleHead extends StatelessComponent {
  /// Creates the skribble `<head>` content.
  const SkribbleHead({this.fontUrl, this.nonce, super.key});

  /// The full skribble Noto on your own server. See [SkribbleFonts.fontUrl].
  final String? fontUrl;

  /// A Content Security Policy nonce for the inline script and styles.
  final String? nonce;

  @override
  Component build(BuildContext context) {
    return Component.fragment([
      Component.element(
        tag: 'style',
        attributes: {'nonce': ?nonce},
        children: const [RawText(skribbleCss)],
      ),
      SkribbleFonts(fontUrl: fontUrl, nonce: nonce),
    ]);
  }
}
