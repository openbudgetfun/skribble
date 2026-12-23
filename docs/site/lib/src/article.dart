import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:markdown/markdown.dart' as md;
import 'package:skribble/skribble.dart';
import 'package:skribble_docs_site/src/code_view.dart';
import 'package:skribble_docs_site/src/docs_keys.dart';
import 'package:skribble_docs_site/src/docs_scene.dart';
import 'package:skribble_docs_site/src/docs_surface.dart';
import 'package:skribble_docs_site/src/document.dart';
import 'package:skribble_docs_site/src/examples/catalog.dart'
    deferred as catalog;
import 'package:skribble_docs_site/src/examples/example.dart';
import 'package:skribble_docs_site/src/find_in_page.dart';
import 'package:skribble_docs_site/src/storybook_postcards.dart';

/// Renders cached Markdown using Flutter's native text selection machinery.
class DocArticle extends HookWidget {
  /// Creates a document with explicit navigation and heading anchors.
  const DocArticle({
    required this.document,
    required this.onLink,
    required this.anchors,
    this.findQuery = '',
    this.blockKeys,
    this.lead,
    super.key,
  });

  /// Parsed document to display.
  final DocDocument document;

  /// Resolves both local and external links in the surrounding router.
  final ValueChanged<String> onLink;

  /// Stable keys used for table-of-contents and URL fragment navigation.
  final Map<String, GlobalKey> anchors;

  /// Current page search term, highlighted in rendered prose and code.
  final String findQuery;

  /// Something to try, under the page's title.
  final Widget? lead;

  /// Optional keys for scrolling to top-level search matches.
  final List<GlobalKey>? blockKeys;

  @override
  Widget build(BuildContext context) {
    final selection = useMemoized(_ArticleSelection.new);
    useEffect(() => selection.dispose, [selection]);
    return WiredSelectionArea(
      child: SelectionContainer(
        delegate: selection,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (index, node) in document.nodes.indexed) ...[
              RepaintBoundary(
                key: blockKeys?[index],
                child: _block(context, node),
              ),
              if (lead case final lead?
                  when identical(node, document.titleNode))
                SelectionContainer.disabled(child: lead),
            ],
          ],
        ),
      ),
    );
  }

  Widget _block(BuildContext context, md.Node node) {
    // Notes to the documentation's own tools, and the space around them.
    if (node.textContent
            .replaceAll(RegExp('<!--[^>]*-->'), '')
            .trim()
            .isEmpty &&
        node is! md.Element) {
      return const SizedBox.shrink();
    }

    if (node is! md.Element) {
      return _Paragraph(nodes: [node], onLink: onLink, findQuery: findQuery);
    }

    final children = node.children ?? const <md.Node>[];
    final heading = RegExp(r'^h([1-6])$').firstMatch(node.tag);

    if (heading != null) {
      final level = int.parse(heading.group(1)!);
      final sizes = [42.0, 29.0, 23.0, 20.0, 18.0, 18.0];
      // The home page has already opened on a meadow.
      final titled =
          identical(node, document.titleNode) && document.path != '/';
      final text = Semantics(
        header: true,
        headingLevel: level,
        child: _Paragraph(
          nodes: children,
          onLink: onLink,
          findQuery: findQuery,
          style: TextStyle(
            fontSize: titled && MediaQuery.sizeOf(context).width < 600
                ? 32
                : sizes[level - 1],
            fontWeight: FontWeight.w700,
            height: 1.25,
          ),
        ),
      );

      return Padding(
        key: anchors[document.headingIds[node]],
        padding: titled
            ? const EdgeInsets.only(top: 6, bottom: 26)
            : EdgeInsets.only(top: level == 1 ? 8 : 32, bottom: 14),
        child: titled ? DocsBanner(document: document, child: text) : text,
      );
    }

    return switch (node.tag) {
      'pre' => _code(node),
      'ul' || 'ol' => _Measure(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var index = 0; index < children.length; index++)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 28,
                      child: node.tag == 'ol'
                          ? Text('${index + 1}.')
                          : const _Bullet(),
                    ),
                    Expanded(child: _block(context, children[index])),
                  ],
                ),
              ),
          ],
        ),
      ),
      'li' => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (children.any(
            (child) =>
                child is md.Element && {'p', 'ul', 'ol'}.contains(child.tag),
          ))
            for (final child in children) _block(context, child)
          else
            _Paragraph(nodes: children, onLink: onLink, findQuery: findQuery),
        ],
      ),
      'blockquote' => Container(
        margin: const EdgeInsets.symmetric(vertical: 12),
        padding: const EdgeInsets.all(20),
        decoration: docsSurface(
          context,
          color: WiredTheme.of(context).docsPanel(3),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children.map((child) => _block(context, child)).toList(),
        ),
      ),
      'table' => _DocTable(
        document: document,
        table: node,
        onLink: onLink,
        findQuery: findQuery,
      ),
      // Headings already part the sections, so a rule adds only a breath.
      'hr' => const SizedBox(height: 4),
      'p' => _Measure(
        padding: const EdgeInsets.only(bottom: 16),
        child: switch (_action(children)) {
          null => _Paragraph(
            nodes: children,
            onLink: onLink,
            findQuery: findQuery,
          ),
          final link => Align(
            alignment: AlignmentDirectional.centerStart,
            child: WiredFilledButton(
              key: DocsKeys.action,
              onPressed: () => onLink(link.attributes['href']!),
              child: Text(link.textContent),
            ),
          ),
        },
      ),
      // Generated MDT markers and old HTML embeds have no readable prose.
      'html' => const SizedBox.shrink(),
      _ => _Paragraph(nodes: children, onLink: onLink, findQuery: findQuery),
    };
  }

  /// The link of a paragraph that is nothing but a link in bold, which is the
  /// one thing to do on its page.
  static md.Element? _action(List<md.Node> nodes) => switch (nodes) {
    [
      md.Element(
        tag: 'strong',
        children: [final md.Element link && md.Element(tag: 'a')],
      ),
    ]
        when link.attributes['href'] != null =>
      link,
    _ => null,
  };

  Widget _code(md.Element node) {
    final id = RegExp(r'^// Live example: ([a-z0-9-]+)\n')
        .firstMatch(node.textContent)
        ?.group(1);

    if (id != null) {
      return _DeferredLiveExample(key: ValueKey(id), id: id);
    }

    return CodeView(
      code: node.textContent.replaceFirst(
        RegExp(r'^// Static example: [a-z-]+\n'),
        '',
      ),
      language:
          node.children
              ?.whereType<md.Element>()
              .firstOrNull
              ?.attributes['class']
              ?.replaceFirst('language-', '') ??
          '',
      findQuery: findQuery,
    );
  }
}

/// A table, as wide as the page has room for.
class _DocTable extends HookWidget {
  const _DocTable({
    required this.document,
    required this.table,
    required this.onLink,
    required this.findQuery,
  });

  final DocDocument document;
  final md.Element table;
  final ValueChanged<String> onLink;
  final String findQuery;

  /// The size of the words in a cell, and in a cell of a crowded table.
  static const (double, double) _sizes = (15, 13.5);

  /// The space either side of a cell's words.
  static const double _gutter = 12;

  /// The room between a table's frame and its cells.
  static const double _inset = 2.5;

  @override
  Widget build(BuildContext context) {
    final rows = useMemoized(
      () => [
        for (final section in table.children ?? const <md.Node>[])
          if (section is md.Element)
            ...?section.children?.whereType<md.Element>(),
      ],
      [table],
    );
    final columns = rows.fold(
      0,
      (count, row) => math.max(count, row.children?.length ?? 0),
    );
    final style = DefaultTextStyle.of(context).style;
    final scaler = MediaQuery.textScalerOf(context);
    final longestWords = useMemoized(
      () => [
        for (var column = 0; column < columns; column++)
          _longestWord(
            rows,
            column,
            style.copyWith(fontSize: _sizes.$1),
            scaler,
          ),
      ],
      [rows, style, scaler],
    );

    if (_postcards(rows) case final cards?) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: StorybookPostcards(cards: cards, onOpen: onLink),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth - 2 * _inset;
          // No word breaks, so a table that is too wide for that takes smaller
          // words, and one that is still too wide stacks its rows.
          double least(double size) => longestWords.fold(
            0,
            (sum, word) => sum + word * size / _sizes.$1 + 2 * _gutter,
          );
          final size = least(_sizes.$1) <= width ? _sizes.$1 : _sizes.$2;
          final fits = columns * 150 <= width && least(size) <= width;
          return Container(
            foregroundDecoration: docsFrame(context),
            // Inside the line, wherever it wanders.
            padding: const EdgeInsets.all(_inset),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(11),
              child: fits
                  ? _grid(context, rows, columns, width, size)
                  : _stack(WiredTheme.of(context), rows),
            ),
          );
        },
      ),
    );
  }

  Widget _grid(
    BuildContext context,
    List<md.Element> rows,
    int columns,
    double width,
    double size,
  ) {
    final theme = WiredTheme.of(context);
    final widths = _columnWidths(rows, columns, width);
    return Table(
      columnWidths: {
        for (var column = 0; column < columns; column++)
          column: _ColumnWidth(widths[column]),
      },
      border: TableBorder(
        horizontalInside: BorderSide(color: theme.docsRule),
      ),
      children: [
        for (final (index, row) in rows.indexed)
          TableRow(
            decoration: index == 0
                ? BoxDecoration(
                    color: theme.docsPanel(DocsSection.of(document).wash),
                  )
                : null,
            children: [
              for (final cell in row.children ?? <md.Node>[])
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: _gutter,
                    vertical: 10,
                  ),
                  child: _Paragraph(
                    nodes: cell is md.Element ? cell.children ?? [] : [cell],
                    onLink: onLink,
                    findQuery: findQuery,
                    codeSize: size,
                    style: cell is md.Element && cell.tag == 'th'
                        ? TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: size - 1,
                          )
                        : TextStyle(fontSize: size),
                  ),
                ),
            ],
          ),
      ],
    );
  }

  /// How wide the longest word in [column] is.
  static double _longestWord(
    List<md.Element> rows,
    int column,
    TextStyle style,
    TextScaler scaler,
  ) {
    int longest(String text) => text
        .split(RegExp(r'\s'))
        .fold(0, (n, word) => math.max(n, word.length));
    // The widest word is one of the longest, so only those are measured.
    final texts = [
      for (final row in rows)
        row.children?.elementAtOrNull(column)?.textContent ?? '',
    ]..sort((a, b) => longest(b).compareTo(longest(a)));
    return texts.take(3).fold(0, (width, text) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: TextDirection.ltr,
        textScaler: scaler,
      )..layout();
      final word = painter.minIntrinsicWidth;
      painter.dispose();
      return math.max(width, word);
    });
  }

  /// How a table [width] wide is shared between its columns.
  ///
  /// Names and types keep to one line. The columns of prose share what is left
  /// by the square root of their length, so a long one has more lines than a
  /// short one but not all of them. When everything fits, longer columns take
  /// more of the space left over.
  static List<double> _columnWidths(
    List<md.Element> rows,
    int columns,
    double width,
  ) {
    final whole = <double>[];
    final least = <double>[];
    for (var column = 0; column < columns; column++) {
      final texts = [
        for (final row in rows)
          row.children?.elementAtOrNull(column)?.textContent ?? '',
      ];
      double room(Iterable<String> texts) =>
          24 + 8.4 * texts.map((text) => text.length).fold(1, math.max);
      whole.add(room(texts));
      least.add(room(texts.expand((text) => text.split(RegExp(r'\s')))));
    }
    final needed = whole.fold<double>(0, (sum, room) => sum + room);
    if (needed <= width) {
      return [for (final room in whole) room * width / needed];
    }

    final widths = List<double?>.filled(columns, null);
    for (var settled = false; !settled;) {
      settled = true;
      final open = [
        for (var column = 0; column < columns; column++)
          if (widths[column] == null) column,
      ];
      final left = widths.fold(width, (left, taken) => left - (taken ?? 0));
      final share =
          left / open.fold(0, (sum, column) => sum + math.sqrt(whole[column]));
      for (final column in open) {
        final part = share * math.sqrt(whole[column]);
        if (part >= whole[column] || part <= least[column]) {
          widths[column] = part >= whole[column]
              ? whole[column]
              : least[column];
          settled = false;
          break;
        }
      }
      if (settled) {
        for (final column in open) {
          widths[column] = share * math.sqrt(whole[column]);
        }
      }
    }

    return [for (final share in widths) share!];
  }

  /// A table as a list, for a column too narrow to hold it: each row under the
  /// name in its first cell, and every other cell beside its own heading.
  Widget _stack(WiredThemeData theme, List<md.Element> rows) {
    List<md.Node> cells(md.Element row) => row.children ?? const [];
    Widget cell(md.Node node, TextStyle style) => _Paragraph(
      nodes: node is md.Element ? node.children ?? const [] : [node],
      onLink: onLink,
      findQuery: findQuery,
      style: style,
    );
    final headings = cells(rows.first);
    // With one cell to a name, the heading would only repeat itself.
    final labelled = headings.length > 2;
    // A name says what it is by its place, so it needs no ink of its own.
    List<md.Node> plain(md.Node node) => [
      for (final child
          in node is md.Element ? node.children ?? const <md.Node>[] : [node])
        if (child is md.Element && child.tag == 'code')
          ...?child.children
        else
          child,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final row in rows.skip(1)) ...[
          Container(
            color: theme.docsPanel(DocsSection.of(document).wash),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: _Paragraph(
              nodes: plain(cells(row).first),
              onLink: onLink,
              findQuery: findQuery,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (index, node) in cells(row).indexed.skip(1))
                  if (node.textContent.trim().isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (labelled)
                            SizedBox(
                              width: 96,
                              child: Padding(
                                // Level with the first line beside it.
                                padding: const EdgeInsetsDirectional.only(
                                  top: 3,
                                  end: 12,
                                ),
                                child: cell(
                                  headings[index],
                                  TextStyle(
                                    fontSize: 13,
                                    height: 1.5,
                                    color: theme.docsQuietInk,
                                  ),
                                ),
                              ),
                            ),
                          Expanded(
                            child: cell(node, const TextStyle(fontSize: 15)),
                          ),
                        ],
                      ),
                    ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  /// The pages of the storybook that a table lists, or null for any other
  /// table.
  static List<StorybookPostcard>? _postcards(List<md.Element> rows) {
    final cards = <StorybookPostcard>[];
    for (final row in rows.skip(1)) {
      final cells = row.children;
      if (cells == null || cells.length != 3) return null;
      final link = cells[1] is md.Element
          ? (cells[1] as md.Element).children
                ?.whereType<md.Element>()
                .firstOrNull
          : null;
      final href = link?.attributes['href'];
      final friend = storybookFriend(href);
      if (friend == null) return null;
      cards.add((
        title: cells.first.textContent,
        note: cells.last.textContent,
        href: href!,
        friend: friend,
      ));
    }
    return cards.isEmpty ? null : cards;
  }
}

/// A column with a [share] of the table, which it goes past only for a word
/// that would break.
class _ColumnWidth extends IntrinsicColumnWidth {
  const _ColumnWidth(this.share) : super(flex: share);

  final double share;

  @override
  double maxIntrinsicWidth(Iterable<RenderBox> cells, double containerWidth) =>
      math.max(
        minIntrinsicWidth(cells, containerWidth),
        math.min(share, super.maxIntrinsicWidth(cells, containerWidth)),
      );
}

/// Keeps running text to a line that is easy to follow, while tables, code,
/// and live examples take the whole column.
class _Measure extends StatelessWidget {
  const _Measure({required this.padding, required this.child});

  final EdgeInsets padding;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: padding,
    child: Align(
      alignment: AlignmentDirectional.topStart,
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: SizedBox(width: double.infinity, child: child),
      ),
    ),
  );
}

class _DeferredLiveExample extends HookWidget {
  const _DeferredLiveExample({required this.id, super.key});

  final String id;

  @override
  Widget build(BuildContext context) {
    final library = useMemoized(
      () => catalog.loadLibrary().then((_) => catalog.registerExampleIcons()),
    );
    final load = useFuture(library);

    if (load.hasError) {
      return Text('Could not load live example: ${load.error}');
    }

    if (load.connectionState != ConnectionState.done) {
      return const Text('Preparing live example…');
    }

    final definition = catalog.examples[id];

    if (definition == null) throw StateError('Unknown live example: $id');

    return LiveExample(id: id, definition: definition);
  }
}

/// A dot of the marker before a list entry.
class _Bullet extends StatelessWidget {
  const _Bullet();

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    return Align(
      alignment: AlignmentDirectional.topStart,
      child: Container(
        width: 9,
        height: 9,
        // Level with the middle of the first line.
        margin: const EdgeInsets.only(top: 9),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: theme.accentAt(0),
          border: Border.all(color: theme.surfaceBorderColor()),
        ),
      ),
    );
  }
}

class _Paragraph extends HookWidget {
  const _Paragraph({
    required this.nodes,
    required this.onLink,
    required this.findQuery,
    this.style,
    this.codeSize = 15,
  });
  final List<md.Node> nodes;
  final ValueChanged<String> onLink;
  final String findQuery;
  final TextStyle? style;

  /// The size of names from code.
  final double codeSize;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final content = useMemoized(
      () => _InlineContent(nodes, onLink, theme, codeSize),
      [nodes, onLink, theme, codeSize],
    );
    useEffect(() => content.dispose, [content]);

    return Text.rich(
      markTextMatches(
        TextSpan(children: content.spans),
        findQuery,
        marker: theme.markerColor,
        ink: theme.onMarkerColor,
      ),
      style: style,
      // Every line the same height, whatever is written on it.
      strutStyle: StrutStyle.fromTextStyle(
        DefaultTextStyle.of(context).style.merge(style),
        forceStrutHeight: true,
      ),
    );
  }
}

// Keep copied blocks separate without putting blank lines into text layout.
class _ArticleSelection extends StaticSelectionContainerDelegate {
  @override
  SelectedContent? getSelectedContent() {
    final parts = [
      for (final selectable in selectables)
        if (selectable.getSelectedContent() case final SelectedContent content)
          content.plainText,
    ];

    return parts.isEmpty ? null : SelectedContent(plainText: parts.join('\n'));
  }
}

class _InlineContent {
  _InlineContent(
    List<md.Node> nodes,
    ValueChanged<String> onLink,
    this._theme,
    this._codeSize,
  ) {
    spans = nodes.map((node) => _span(node, onLink)).toList();
  }
  final WiredThemeData _theme;
  final double _codeSize;
  late final List<InlineSpan> spans;
  final _recognizers = <TapGestureRecognizer>[];

  InlineSpan _span(
    md.Node node,
    ValueChanged<String> onLink, [
    TapGestureRecognizer? link,
  ]) {
    if (node is! md.Element) {
      return TextSpan(text: node.textContent, recognizer: link);
    }

    if (node.tag == 'br') return const TextSpan(text: '\n');

    final style = switch (node.tag) {
      'strong' => const TextStyle(fontWeight: FontWeight.w700),
      'em' => const TextStyle(fontStyle: FontStyle.italic),
      'code' => TextStyle(
        // A link says so by its colour, whatever it is written in.
        color: link == null ? _theme.docsCodeInk : null,
        fontSize: _codeSize,
      ),
      'a' => TextStyle(
        color: _theme.docsLinkInk,
        decoration: TextDecoration.underline,
        decorationColor: _theme.docsLinkInk,
      ),
      'del' => const TextStyle(decoration: TextDecoration.lineThrough),
      _ => null,
    };

    var recognizer = link;

    if ((node.tag, node.attributes['href']) case ('a', final String href)) {
      recognizer = TapGestureRecognizer()..onTap = () => onLink(href);
      _recognizers.add(recognizer);
    }

    return TextSpan(
      style: style,
      recognizer: recognizer,
      text: node.tag == 'img' ? node.attributes['alt'] : null,
      children: node.children
          ?.map((child) => _span(child, onLink, recognizer))
          .toList(),
    );
  }

  void dispose() {
    for (final recognizer in _recognizers) {
      recognizer.dispose();
    }
  }
}
