import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:markdown/markdown.dart' as md;
import 'package:skribble/skribble.dart';
import 'package:skribble_docs_site/src/article.dart';
import 'package:skribble_docs_site/src/comparison_fonts.dart';
import 'package:skribble_docs_site/src/docs_keys.dart';
import 'package:skribble_docs_site/src/docs_scene.dart';
import 'package:skribble_docs_site/src/docs_surface.dart';
import 'package:skribble_docs_site/src/document.dart';
import 'package:skribble_docs_site/src/doodle_playground.dart';
import 'package:skribble_docs_site/src/find_in_page.dart';
import 'package:skribble_docs_site/src/font_comparison.dart';
import 'package:skribble_docs_site/src/loading_playground.dart';
import 'package:skribble_docs_site/src/playground.dart';
import 'package:url_launcher/url_launcher.dart';

/// Documentation built from the same Wired components it teaches.
class DocsApp extends HookWidget {
  /// Creates the app with a preloaded, immutable document catalog.
  const DocsApp({required this.documents, super.key, this.initialLocation});

  /// Every canonical content page, parsed before navigation begins.
  final List<DocDocument> documents;

  /// Optional initial route for embedded previews and tests.
  final String? initialLocation;

  @override
  Widget build(BuildContext context) {
    final roughness = useState(WiredRoughness.playful);
    // Null follows the reader's device.
    final brightness = useState<Brightness?>(null);
    final menuOffset = useRef<double>(0);
    final router = useMemoized(
      () => GoRouter(
        initialLocation: initialLocation,
        routes: [
          for (final document in documents)
            GoRoute(
              path: document.path,
              builder: (context, state) => _DocsPage(
                key: ValueKey(document.path),
                document: document,
                documents: documents,
                fragment: state.uri.fragment,
              ),
            ),
        ],
        errorBuilder: (context, state) => const _LostPage(),
      ),
      [documents, initialLocation],
    );
    useEffect(() => router.dispose, [router]);

    // Noto has no arrows (the "Next →" links, the find buttons), so
    // they come from the Mono face that is already loaded for code instead
    // of a 380 KB symbols font downloaded from Google Fonts.
    WiredThemeData theme(Brightness brightness) => WiredThemeData.cuddly(
      brightness: brightness,
      roughnessLevel: roughness.value,
    ).copyWith(fontFamilyFallback: const [_arrowFallback]);

    return WiredMaterialApp.router(
      routerConfig: router,
      title: 'skribble — make something delightful',
      wiredTheme: theme(
        brightness.value ?? MediaQuery.platformBrightnessOf(context),
      ),
      builder: (context, child) => DefaultTextStyle(
        style: TextStyle(
          // The theme's typeface by its full asset name, whichever package
          // bundles it (Noto by default).
          fontFamily: WiredTheme.of(context).qualifiedFontFamily,
          fontFamilyFallback: const [_arrowFallback],
          color: WiredTheme.of(context).textColor,
          fontSize: 16,
          height: 1.65,
        ),
        child: _DocsSettings(
          roughness: roughness,
          brightness: brightness,
          menuOffset: menuOffset,
          child: child!,
        ),
      ),
    );
  }
}

/// The loaded font that draws the arrows Noto lacks.
const _arrowFallback = 'SkribbleMonoPlayful';

/// What a reader can change about every page.
class _DocsSettings extends InheritedWidget {
  const _DocsSettings({
    required this.roughness,
    required this.brightness,
    required this.menuOffset,
    required super.child,
  });

  final ValueNotifier<WiredRoughness> roughness;

  /// Day or night, or null to follow the reader's device.
  final ValueNotifier<Brightness?> brightness;

  /// How far the menu is scrolled, so it stays put from page to page.
  final ObjectRef<double> menuOffset;

  static _DocsSettings of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_DocsSettings>()!;

  @override
  bool updateShouldNotify(_DocsSettings oldWidget) =>
      roughness != oldWidget.roughness || brightness != oldWidget.brightness;
}

/// Turns day to night, and back.
class _DayNightSwitch extends HookWidget {
  const _DayNightSwitch();

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final night = theme.isNight;
    return SelectionContainer.disabled(
      child: DocsAction(
        key: DocsKeys.dayNight,
        onPressed: () => _DocsSettings.of(context).brightness.value = night
            ? Brightness.light
            : Brightness.dark,
        child: Semantics(
          label: night ? 'Switch to day' : 'Switch to night',
          child: WiredDoodle(
            kind: night ? WiredDoodleKind.sun : WiredDoodleKind.moon,
            size: 26,
            seed: 3,
            fillColor: theme.markerColor,
          ),
        ),
      ),
    );
  }
}

/// What a link to nowhere finds.
class _LostPage extends HookWidget {
  const _LostPage();

  @override
  Widget build(BuildContext context) => WiredScaffold(
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820, maxHeight: 380),
          child: DocsHero(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'This page wandered off.',
                  style: TextStyle(
                    fontSize: MediaQuery.sizeOf(context).width < 720 ? 32 : 40,
                    height: 1.15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'It may have moved. The home page has a menu of them all.',
                  style: TextStyle(fontSize: 18, height: 1.45),
                ),
                const SizedBox(height: 18),
                WiredFilledButton(
                  onPressed: () => context.go('/'),
                  child: const Text('Back to Skribble'),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _RoughnessPicker extends StatelessWidget {
  const _RoughnessPicker({this.dense = false});

  /// Whether the choices are for a pointer rather than a finger.
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final state = _DocsSettings.of(context);
    final theme = WiredTheme.of(context);

    return SelectionContainer.disabled(
      child: Semantics(
        container: true,
        label: 'Pen roughness',
        child: Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 2,
          children: [
            ExcludeSemantics(
              child: Padding(
                padding: const EdgeInsets.only(right: 6),
                child: Text(
                  'Pen',
                  style: TextStyle(fontSize: 13, color: theme.docsQuietInk),
                ),
              ),
            ),
            for (final level in WiredRoughness.values)
              DocsAction(
                key: DocsKeys.roughness(level.name),
                dense: dense,
                selected: theme.roughnessLevel == level,
                onPressed: () {
                  state.roughness.value = level;
                  unawaited(loadMonoFontsFor(level));
                },
                child: Text(
                  '${level.name[0].toUpperCase()}${level.name.substring(1)}',
                  style: const TextStyle(fontSize: 13),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DocsPage extends HookWidget {
  const _DocsPage({
    required this.document,
    required this.documents,
    required this.fragment,
    super.key,
  });
  final DocDocument document;
  final List<DocDocument> documents;
  final String fragment;

  @override
  Widget build(BuildContext context) {
    final scroll = useScrollController();
    final navigationOpen = useState(false);
    final query = useState('');
    final copied = useState(false);
    final findOpen = useState(false);
    final findController = useTextEditingController();
    final findFocus = useFocusNode();
    final pageFocus = useFocusNode();

    final findIndex = useState(0);
    useListenable(findController);
    final findQuery = findController.text;
    final blockKeys = useMemoized(
      () => List.generate(document.nodes.length, (_) => GlobalKey()),
      [document],
    );
    final matches = useMemoized(
      () => [
        for (var index = 0; index < document.nodes.length; index++)
          if (findTextMatches(
            _searchableBlock(document.nodes[index]),
            findQuery,
          ).isNotEmpty)
            index,
      ],
      [document, findQuery],
    );
    final headings = useMemoized(
      () => document.nodes
          .whereType<md.Element>()
          .where((node) => node.tag == 'h2' || node.tag == 'h3')
          .toList(),
      [document],
    );
    final anchors = useMemoized(
      () => {
        for (final node in document.nodes.whereType<md.Element>().where(
          (node) => RegExp(r'^h[1-6]$').hasMatch(node.tag),
        ))
          document.headingIds[node]!: GlobalKey(),
      },
      [document],
    );
    final theme = WiredTheme.of(context);
    final section = DocsSection.of(document);
    final width = MediaQuery.sizeOf(context).width;
    final wide = width >= 1050;
    final showContents = width >= 1440 && headings.isNotEmpty;
    final reading = useMemoized(() => docsReadingOrder(documents), [documents]);
    final readingIndex = reading.indexOf(document);
    final activeHeading = useState<String?>(null);

    // Highlights the last contents entry whose heading has scrolled past the
    // top of the reading column.
    useEffect(() {
      if (!showContents) return null;
      void track() {
        final viewport = scroll.position.context.notificationContext
            ?.findRenderObject();
        if (viewport is! RenderBox) return;
        final top = viewport.localToGlobal(Offset.zero).dy + 96;
        String? active;
        for (final heading in headings) {
          final id = document.headingIds[heading]!;
          final box = anchors[id]?.currentContext?.findRenderObject();
          if (box is! RenderBox || !box.attached) continue;
          if (box.localToGlobal(Offset.zero).dy > top) break;
          active = id;
        }

        // The last sections of a page may never reach the top edge.
        if (scroll.position.extentAfter < 4) {
          active = document.headingIds[headings.last];
        }

        activeHeading.value = active;
      }

      scroll.addListener(track);
      return () => scroll.removeListener(track);
    }, [scroll, showContents, document]);

    void jump(String anchor) {
      final target = anchors[anchor]?.currentContext;

      if (target != null) {
        Scrollable.ensureVisible(
          target,
          alignment: .04,
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 220),
        );
      }
    }

    useEffect(() {
      if (fragment.isNotEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (context.mounted) jump(fragment);
        });
      }
      return null;
    }, [fragment]);

    useEffect(() {
      if (!findOpen.value || matches.isEmpty) return null;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted) return;
        final target =
            blockKeys[matches[findIndex.value % matches.length]].currentContext;
        if (target != null) {
          Scrollable.ensureVisible(
            target,
            alignment: .15,
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 180),
          );
        }
      });
      return null;
    }, [findOpen.value, findQuery, findIndex.value, matches]);

    void openFind() {
      navigationOpen.value = false;
      findOpen.value = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted) return;
        findFocus.requestFocus();
        findController.selection = TextSelection(
          baseOffset: 0,
          extentOffset: findController.text.length,
        );
      });
    }

    void closeFind() {
      findOpen.value = false;
      findController.clear();
      findIndex.value = 0;
      findFocus.unfocus();
      pageFocus.requestFocus();
    }

    void nextMatch(int direction) {
      if (matches.isEmpty) return;
      findIndex.value =
          (findIndex.value + direction + matches.length) % matches.length;
    }

    Future<void> navigate(String href) async {
      final uri = Uri.parse(href);

      if (uri.hasScheme || href.startsWith('//')) {
        await launchUrl(uri);

        return;
      }

      final resolved = Uri(path: document.path).resolveUri(uri);
      if (resolved.path == '/storybook' ||
          resolved.path.startsWith('/storybook/')) {
        await launchUrl(
          Uri(
            path: resolved.path.substring(1),
            fragment: resolved.hasFragment ? resolved.fragment : null,
          ),
        );

        return;
      }
      final path = resolved.path
          .replaceFirst(RegExp(r'\.md$'), '')
          .replaceFirst(RegExp(r'/index$'), '');
      context.go(
        Uri(
          path: path.isEmpty ? '/' : path,
          fragment: resolved.hasFragment ? resolved.fragment : null,
        ).toString(),
      );
      navigationOpen.value = false;
    }

    final navigation = _Navigation(
      documents: reading,
      currentPath: document.path,
      dense: wide,
      query: query.value,
      onQuery: (value) => query.value = value,
      onNavigate: navigate,
    );

    final article = Padding(
      padding: EdgeInsets.fromLTRB(wide ? 46 : 22, 28, wide ? 46 : 22, 28),
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (document.path == '/') Playground(onNavigate: navigate),
              Row(
                children: [
                  Expanded(
                    child: document.path == '/'
                        ? const SizedBox.shrink()
                        : DocsSectionName(section),
                  ),
                  DocsAction(
                    key: DocsKeys.copyPage,
                    onPressed: () async {
                      await Clipboard.setData(
                        ClipboardData(text: document.source),
                      );
                      if (context.mounted) copied.value = true;
                    },
                    child: Text(copied.value ? 'Copied!' : 'Copy page'),
                  ),
                ],
              ),
              DocArticle(
                document: document,
                onLink: navigate,
                anchors: anchors,
                findQuery: findOpen.value ? findQuery : '',
                blockKeys: blockKeys,
                // What a page is about comes before its words.
                lead: switch (document.path) {
                  '/core/font-comparison' => const FontComparison(),
                  '/core/motion' => const MotionPlayground(),
                  '/widgets/loading' => const LoadingPlayground(),
                  '/widgets/flourishes' => const DoodlePlayground(),
                  _ => null,
                },
              ),
              const SizedBox(height: 40),
              _Pager(
                previous: readingIndex > 0 ? reading[readingIndex - 1] : null,
                next: readingIndex >= 0 && readingIndex < reading.length - 1
                    ? reading[readingIndex + 1]
                    : null,
                onNavigate: navigate,
              ),
              const SizedBox(height: 28),
              Text(
                'Made with Skribble. Including this page.',
                style: TextStyle(fontSize: 14, color: theme.docsQuietInk),
              ),
            ],
          ),
        ),
      ),
    );

    final findInput = WiredCupertinoSearchTextField(
      key: DocsKeys.findInput,
      controller: findController,
      focusNode: findFocus,
      placeholder: 'Find in this article',
      semanticLabel: 'Find in this article',
      onChanged: (_) => findIndex.value = 0,
      onSubmitted: (_) => nextMatch(1),
    );
    final findControls = <Widget>[
      Text(
        key: DocsKeys.findCount,
        findQuery.isEmpty
            ? '0 matches'
            : matches.isEmpty
            ? 'No matches'
            : '${findIndex.value % matches.length + 1} of ${matches.length} sections',
        style: const TextStyle(fontSize: 13),
      ),
      DocsAction(
        key: DocsKeys.findPrevious,
        onPressed: () => nextMatch(-1),
        child: Semantics(label: 'Previous match', child: const Text('↑')),
      ),
      DocsAction(
        key: DocsKeys.findNext,
        onPressed: () => nextMatch(1),
        child: Semantics(label: 'Next match', child: const Text('↓')),
      ),
      DocsAction(
        key: DocsKeys.findClose,
        onPressed: closeFind,
        child: Semantics(label: 'Close find', child: const Text('×')),
      ),
    ];

    final page = WiredScaffold(
      bodyPadding: EdgeInsets.zero,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              height: _headerHeight,
              padding: EdgeInsets.symmetric(horizontal: wide ? 24 : 18),
              child: LayoutBuilder(
                builder: (context, header) => Row(
                  children: [
                    // The brand takes the free space so the actions sit at the
                    // far edge; it scales down rather than overflowing phones.
                    Expanded(
                      child: Row(
                        children: [
                          Flexible(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 180),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: _NavigationLink(
                                  onActivate: () => navigate('/'),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      WiredLogo(size: 40, semanticLabel: null),
                                      SizedBox(width: 8),
                                      Text(
                                        'skribble',
                                        style: TextStyle(
                                          fontSize: 31,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: -1.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          if (width >= 1200) ...[
                            const SizedBox(width: 18),
                            Flexible(
                              child: Text(
                                'A little ink. A lot of possibility.',
                                maxLines: 1,
                                overflow: TextOverflow.fade,
                                softWrap: false,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: theme.docsQuietInk,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    // Large text scales the actions down instead of pushing
                    // them past the edge; the brand keeps a small minimum.
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: math.max(0, header.maxWidth - 64),
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (wide) ...[
                              const _RoughnessPicker(dense: true),
                              const SizedBox(width: 12),
                              const _HeaderRule(),
                              const SizedBox(width: 8),
                              const _DayNightSwitch(),
                            ],
                            DocsAction(
                              key: DocsKeys.find,
                              onPressed: openFind,
                              child: const Text('Find'),
                            ),
                            if (wide)
                              DocsAction(
                                onPressed: () => launchUrl(
                                  Uri.parse(
                                    'https://github.com/openbudgetfun/skribble',
                                  ),
                                ),
                                child: const Text('GitHub'),
                              ),
                            if (!wide)
                              DocsAction(
                                key: DocsKeys.menu,
                                onPressed: () => navigationOpen.value =
                                    !navigationOpen.value,
                                child: Text(
                                  navigationOpen.value
                                      ? 'Close menu'
                                      : 'Explore',
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const DocsRule(),
            if (!wide)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 2),
                child: Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [_RoughnessPicker(), _DayNightSwitch()],
                ),
              ),
            if (findOpen.value)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: width < 600
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          findInput,
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: findControls,
                          ),
                        ],
                      )
                    : Row(
                        children: [
                          Expanded(child: findInput),
                          const SizedBox(width: 8),
                          ...findControls,
                        ],
                      ),
              ),
            if (findOpen.value) const DocsRule(),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (wide) ...[
                    SizedBox(width: 254, child: navigation),
                    const DocsRule(vertical: true),
                  ],
                  Expanded(
                    child: !wide && navigationOpen.value
                        ? navigation
                        : LayoutBuilder(
                            builder: (context, column) => SingleChildScrollView(
                              key: const ValueKey('document-scroll'),
                              controller: scroll,
                              child: ConstrainedBox(
                                // A short page still ends at the foot of the
                                // window.
                                constraints: BoxConstraints(
                                  minHeight: column.maxHeight,
                                ),
                                child: Column(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    article,
                                    DocsLawn(seed: document.path.length),
                                  ],
                                ),
                              ),
                            ),
                          ),
                  ),
                  if (showContents)
                    SizedBox(
                      width: 240,
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(8, 34, 20, 16),
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(
                              left: 8,
                              bottom: 10,
                            ),
                            child: Text(
                              'On this page',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                color: theme.docsQuietInk,
                              ),
                            ),
                          ),
                          for (final heading in headings)
                            _ContentsEntry(
                              key: DocsKeys.contents(
                                document.headingIds[heading]!,
                              ),
                              label: heading.textContent,
                              nested: heading.tag == 'h3',
                              active:
                                  activeHeading.value ==
                                  document.headingIds[heading],
                              onActivate: () => navigate(
                                '#${document.headingIds[heading]}',
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyF, meta: true): openFind,
        const SingleActivator(LogicalKeyboardKey.keyF, control: true): openFind,
        if (findOpen.value)
          const SingleActivator(LogicalKeyboardKey.escape): closeFind,
      },
      child: Focus(autofocus: true, focusNode: pageFocus, child: page),
    );
  }
}

String _searchableBlock(md.Node node) {
  if (node is md.Text && node.textContent.trimLeft().startsWith('<!--')) {
    return '';
  }

  if (node is md.Element) {
    if (node.tag == 'html' ||
        (node.tag == 'pre' &&
            node.textContent.startsWith('// Live example:'))) {
      return '';
    }
  }
  return node.textContent.replaceFirst(
    RegExp(r'^// Static example: [a-z-]+\n'),
    '',
  );
}

/// Documents in the order the sidebar lists them, which is also the order the
/// previous and next links walk through.
List<DocDocument> docsReadingOrder(List<DocDocument> documents) => [
  for (final section in DocsSection.values)
    ..._inPageOrder(
      documents.where((document) => DocsSection.of(document) == section),
    ),
];

/// Orders one sidebar group by frontmatter `order`, keeping the incoming order
/// for pages that tie or have none.
List<DocDocument> _inPageOrder(Iterable<DocDocument> pages) {
  final indexed = pages.indexed.toList()
    ..sort((a, b) {
      final byOrder = (a.$2.order ?? double.infinity).compareTo(
        b.$2.order ?? double.infinity,
      );
      return byOrder != 0 ? byOrder : a.$1.compareTo(b.$1);
    });
  return [for (final (_, page) in indexed) page];
}

/// Short label used for a document in the sidebar and the pager.
String docsNavigationTitle(DocDocument document) => document.path == '/'
    ? 'Hello, Skribble'
    : document.title.split(' — ').first;

class _Navigation extends HookWidget {
  const _Navigation({
    required this.documents,
    required this.currentPath,
    required this.dense,
    required this.query,
    required this.onQuery,
    required this.onNavigate,
  });
  final List<DocDocument> documents;
  final String currentPath;

  /// Whether the rows are for a pointer rather than a finger.
  final bool dense;
  final String query;
  final ValueChanged<String> onQuery;
  final ValueChanged<String> onNavigate;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final offset = _DocsSettings.of(context).menuOffset;
    final scroll = useScrollController(initialScrollOffset: offset.value);
    final current = useMemoized(GlobalKey.new);
    useEffect(() {
      void remember() => offset.value = scroll.offset;
      scroll.addListener(remember);
      // A page opened by its address may lie further down the menu.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final page = current.currentContext?.findRenderObject();
        if (page == null || !scroll.hasClients) return;
        final viewport = RenderAbstractViewport.of(page);
        double reveal(double alignment) =>
            viewport.getOffsetToReveal(page, alignment).offset;
        if (scroll.offset > reveal(0) || scroll.offset < reveal(1)) {
          scroll.jumpTo(
            reveal(.5).clamp(0, scroll.position.maxScrollExtent),
          );
        }
      });
      return () => scroll.removeListener(remember);
    }, [scroll]);

    final pages = SingleChildScrollView(
      controller: scroll,
      padding: const EdgeInsets.fromLTRB(18, 0, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final section in DocsSection.values) ...[
            if (documents.any((document) => _matches(document, section))) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 20, 0, 4),
                child: DocsSectionName(section),
              ),
              for (final document in documents.where(
                (document) => _matches(document, section),
              ))
                Padding(
                  key: document.path == currentPath ? current : null,
                  padding: const EdgeInsets.symmetric(vertical: 1),
                  child: DocsAction(
                    key: DocsKeys.page(document.path),
                    dense: dense,
                    selected: currentPath == document.path,
                    link: true,
                    onPressed: () => onNavigate(document.path),
                    child: Text(
                      docsNavigationTitle(document),
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                ),
            ],
          ],
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Search stays in reach, however far down the menu a page is.
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 18, 16, 14),
          child: WiredInput(
            key: DocsKeys.search,
            hintText: 'Find a page…',
            hintStyle: TextStyle(color: theme.docsQuietInk),
            semanticLabel: 'Find a documentation page',
            onChanged: onQuery,
          ),
        ),
        const DocsRule(),
        Expanded(child: pages),
      ],
    );
  }

  bool _matches(DocDocument document, DocsSection section) =>
      DocsSection.of(document) == section &&
      '${document.title} ${document.source}'.toLowerCase().contains(
        query.toLowerCase(),
      );
}

class _NavigationLink extends HookWidget {
  const _NavigationLink({
    required this.onActivate,
    required this.child,
    this.selected,
  });

  final VoidCallback onActivate;
  final Widget child;

  /// Whether the link marks the current location, or null when it cannot.
  final bool? selected;

  @override
  Widget build(BuildContext context) {
    final focused = useState(false);
    return FocusableActionDetector(
      mouseCursor: SystemMouseCursors.click,
      onShowFocusHighlight: (value) => focused.value = value,
      actions: {
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) {
            onActivate();
            return null;
          },
        ),
      },
      child: Semantics(
        link: true,
        selected: selected,
        onTap: onActivate,
        child: GestureDetector(
          // The enclosing Semantics already exposes the tap, so the label
          // merges into one link node instead of a nested tappable child.
          excludeFromSemantics: true,
          onTap: onActivate,
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: focused.value
                ? RoughBoxDecoration(
                    drawConfig: WiredTheme.of(context).drawConfig,
                    borderStyle: RoughDrawingStyle(
                      color: WiredTheme.of(context).borderColor,
                      width: 2,
                    ),
                  )
                : null,
            child: child,
          ),
        ),
      ),
    );
  }
}

const double _headerHeight = 72;

/// A short vertical hairline separating header control groups.
class _HeaderRule extends StatelessWidget {
  const _HeaderRule();

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 1,
    height: 24,
    child: ColoredBox(color: WiredTheme.of(context).docsRule),
  );
}

/// One "On this page" link; subsections sit indented behind a hairline.
class _ContentsEntry extends StatelessWidget {
  const _ContentsEntry({
    required this.label,
    required this.nested,
    required this.active,
    required this.onActivate,
    super.key,
  });

  final String label;
  final bool nested;
  final bool active;
  final VoidCallback onActivate;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final entry = _NavigationLink(
      onActivate: onActivate,
      selected: active,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: active
            ? docsSurface(context, color: theme.markerColor, radius: 6)
            : null,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            height: 1.45,
            color: active ? theme.onMarkerColor : theme.docsQuietInk,
            fontWeight: nested ? FontWeight.normal : FontWeight.w600,
          ),
        ),
      ),
    );

    if (!nested) {
      return Padding(padding: const EdgeInsets.only(top: 8), child: entry);
    }
    return Container(
      margin: const EdgeInsets.only(left: 10),
      padding: const EdgeInsets.only(left: 6),
      decoration: BoxDecoration(
        border: Border(left: BorderSide(color: theme.docsRule)),
      ),
      child: entry,
    );
  }
}

/// Previous and next links that follow the sidebar's reading order.
class _Pager extends StatelessWidget {
  const _Pager({
    required this.previous,
    required this.next,
    required this.onNavigate,
  });

  final DocDocument? previous;
  final DocDocument? next;
  final ValueChanged<String> onNavigate;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    Widget card(DocDocument? document, {required bool forward}) {
      if (document == null) return const Expanded(child: SizedBox.shrink());
      return Expanded(
        child: Container(
          // In the colour of the section it leads to.
          decoration: docsFrame(
            context,
            color: theme.docsPanel(DocsSection.of(document).wash),
          ),
          child: DocsAction(
            key: forward ? DocsKeys.nextPage : DocsKeys.previousPage,
            link: true,
            onPressed: () => onNavigate(document.path),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              child: Column(
                crossAxisAlignment: forward
                    ? CrossAxisAlignment.end
                    : CrossAxisAlignment.start,
                children: [
                  Text(
                    forward ? 'Next →' : '← Previous',
                    style: TextStyle(
                      fontSize: 13,
                      color: theme.docsQuietInk,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    docsNavigationTitle(document),
                    textAlign: forward ? TextAlign.end : TextAlign.start,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return SelectionContainer.disabled(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          card(previous, forward: false),
          const SizedBox(width: 14),
          card(next, forward: true),
        ],
      ),
    );
  }
}
