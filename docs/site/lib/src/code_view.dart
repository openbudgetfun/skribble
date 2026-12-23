import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:highlight/highlight_core.dart' as syntax;
import 'package:highlight/languages/bash.dart';
import 'package:highlight/languages/css.dart';
import 'package:highlight/languages/dart.dart';
import 'package:highlight/languages/javascript.dart';
import 'package:highlight/languages/json.dart';
import 'package:highlight/languages/swift.dart';
import 'package:highlight/languages/xml.dart';
import 'package:highlight/languages/yaml.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_docs_site/src/docs_keys.dart';
import 'package:skribble_docs_site/src/docs_surface.dart';
import 'package:skribble_docs_site/src/find_in_page.dart';

final _syntax = syntax.Highlight()
  ..registerLanguage('dart', dart)
  ..registerLanguage('bash', bash)
  ..registerLanguage('css', css)
  ..registerLanguage('javascript', javascript)
  ..registerLanguage('json', json)
  ..registerLanguage('swift', swift)
  ..registerLanguage('xml', xml)
  ..registerLanguage('yaml', yaml);

/// Highlights source without changing its selectable or copied text, in inks
/// for day paper or, with [night], for night paper.
TextSpan highlightCode(String code, String language, {bool night = false}) {
  final canonical = switch (language) {
    'js' || 'jsx' => 'javascript',
    'html' => 'xml',
    'sh' || 'shell' => 'bash',
    _ => language,
  };
  if (!{
    'dart',
    'bash',
    'css',
    'javascript',
    'json',
    'swift',
    'xml',
    'yaml',
  }.contains(canonical)) {
    return TextSpan(text: code);
  }

  return TextSpan(
    children: _syntax
        .parse(code, language: canonical)
        .nodes!
        .map((node) => _span(node, night: night))
        .toList(),
  );
}

// The inks of the code on the landing page.
TextSpan _span(syntax.Node node, {required bool night}) => TextSpan(
  text: node.value,
  style: TextStyle(
    color: switch (node.className) {
      'keyword' ||
      'literal' => night ? const Color(0xfff0a6e4) : const Color(0xff8a2f86),
      'string' ||
      'regexp' => night ? const Color(0xff8ae6b4) : const Color(0xff1d6a45),
      'number' => night ? const Color(0xffffb08a) : const Color(0xffa83d1c),
      'comment' => night ? const Color(0xffbcb1d3) : const Color(0xff6c5984),
      'title' ||
      'built_in' ||
      'type' => night ? const Color(0xff8fd0ff) : const Color(0xff1f5f99),
      _ => null,
    },
  ),
  children: [
    for (final child in node.children ?? const <syntax.Node>[])
      _span(child, night: night),
  ],
);

/// Selectable source with syntax colour and an exact-source copy action.
class CodeView extends HookWidget {
  /// Displays code in its declared language; unknown languages remain readable.
  const CodeView({
    required this.code,
    this.language = 'dart',
    this.findQuery = '',
    this.margin = const EdgeInsets.only(top: 4, bottom: 24),
    super.key,
  });

  /// Space around the panel; live examples tighten it inside their frame.
  final EdgeInsetsGeometry margin;

  /// Complete source copied to the clipboard.
  final String code;

  /// Markdown fence language.
  final String language;

  /// Current page search term, highlighted without changing copied source.
  final String findQuery;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final copied = useState(false);
    // A fenced block's closing newline would render as an empty last line;
    // the copy action still copies [code] exactly.
    final spans = useMemoized(
      () => highlightCode(
        code.endsWith('\n') ? code.substring(0, code.length - 1) : code,
        language,
        night: theme.isNight,
      ),
      [code, language, theme.isNight],
    );
    useEffect(() {
      copied.value = false;
      return null;
    }, [code]);
    final panel = theme.docsCodePaper;
    // The part of its lines that shows, from 0 to 1, or null when all of it
    // does.
    final shown = useState<(double, double)?>(null);
    bool measure(ScrollMetrics metrics) {
      final whole = metrics.maxScrollExtent + metrics.viewportDimension;
      shown.value = metrics.maxScrollExtent <= 12
          ? null
          : (
              metrics.extentBefore / whole,
              (metrics.extentBefore + metrics.viewportDimension) / whole,
            );
      return false;
    }

    return Container(
      margin: margin,
      padding: const EdgeInsets.fromLTRB(18, 8, 8, 18),
      decoration: docsSurface(context, color: panel),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SelectionContainer.disabled(
            child: Row(
              children: [
                Expanded(
                  child: ExcludeSemantics(
                    child: Text(
                      language.isEmpty ? 'text' : language,
                      style: TextStyle(
                        fontSize: 13,
                        color: theme.docsQuietInk,
                      ),
                    ),
                  ),
                ),
                DocsAction(
                  key: DocsKeys.copyCode,
                  dense: true,
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: code));
                    if (context.mounted) copied.value = true;
                  },
                  child: Text(
                    copied.value ? 'Copied!' : 'Copy code',
                    style: const TextStyle(fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          NotificationListener<ScrollMetricsNotification>(
            onNotification: (notification) => measure(notification.metrics),
            child: NotificationListener<ScrollUpdateNotification>(
              onNotification: (notification) => measure(notification.metrics),
              child: Stack(
                children: [
                  SingleChildScrollView(
                    padding: const EdgeInsets.only(right: 10),
                    scrollDirection: Axis.horizontal,
                    child: Text.rich(
                      markTextMatches(
                        spans,
                        findQuery,
                        marker: theme.markerColor,
                        ink: theme.onMarkerColor,
                      ),
                      style: TextStyle(
                        fontFamily: WiredFont.mono.familyFor(
                          theme.roughnessLevel,
                        ),
                        fontSize: 14,
                        height: 1.7,
                      ),
                    ),
                  ),
                  if (shown.value case (_, final end) when end < .99)
                    Positioned(
                      top: 0,
                      right: 0,
                      bottom: 0,
                      width: 36,
                      // A line that fades says there is more of it.
                      child: IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [panel.withValues(alpha: 0), panel],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (shown.value case (final start, final end))
            _ScrollCue(start: start, end: end),
        ],
      ),
    );
  }
}

/// Which part of a long line shows, for anyone who can't see that it runs on.
class _ScrollCue extends StatelessWidget {
  const _ScrollCue({required this.start, required this.end});

  final double start;
  final double end;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    return ExcludeSemantics(
      child: Padding(
        padding: const EdgeInsets.only(top: 10, right: 10),
        child: SizedBox(
          height: 5,
          child: LayoutBuilder(
            builder: (context, track) => Stack(
              children: [
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: theme.docsPanel(4),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
                Positioned(
                  left: track.maxWidth * start.clamp(0, 1),
                  width: track.maxWidth * (end.clamp(0, 1) - start.clamp(0, 1)),
                  top: 0,
                  bottom: 0,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: theme.accentAt(4),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
