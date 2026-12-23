import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:skribble/skribble.dart';

import 'package:skribble_storybook/components/meadow_friend.dart';

/// A reusable showcase wrapper that displays a component with a title
/// and optional description.
class ComponentShowcase extends HookWidget {
  /// Bold heading shown above the component, or null where the component
  /// carries a label of its own.
  final String? title;

  /// Optional caption under the [title].
  final String? description;

  /// The component being shown.
  final Widget child;

  /// Whether [child] runs to the panel's sides. A list tile brings its own
  /// side padding, so its words line up with the heading this way.
  final bool edgeToEdge;

  /// Whether [child] is plain words, which line up with the heading's rather
  /// than with a control's ink.
  final bool prose;

  /// How much of [child]'s foot is empty, such as the lower half of a tap
  /// target or of a tile's own padding. The showcase takes it off its own
  /// room, so every panel ends the same distance under its last ink. At most
  /// 12.
  final double tail;

  /// Creates a showcase for [child] headed by [title].
  const ComponentShowcase({
    required this.child,
    super.key,
    this.title,
    this.description,
    this.edgeToEdge = false,
    this.prose = false,
    this.tail = 0,
  }) : assert(
         tail >= 0 && tail <= _room,
         'A showcase has no more than $_room of its own to give.',
       );

  static const double _room = 12;

  @override
  Widget build(BuildContext context) {
    final title = this.title;
    final headed =
        title != null &&
        !(_PanelHeading.of(context)?.speaksFor(title) ?? false);
    // A control's ink is drawn a little inside its box, so the words over it
    // start where its line does.
    Widget inset(Widget child, {double ink = 0}) => Padding(
      padding: EdgeInsetsDirectional.only(start: 16 + ink, end: 16),
      child: child,
    );
    return Padding(
      padding: EdgeInsets.only(top: _room, bottom: _room - tail),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // A panel's only demo needs no heading of its own, and under
          // "WiredCheckbox" one reading "Checkbox" says nothing new.
          if (headed) ...[
            inset(
              BalancedText(
                title,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              ink: 3,
            ),
            if (description != null) const SizedBox(height: 4),
          ],
          if (description != null) ...[
            inset(
              ShowcaseCaption(description!),
              ink: 3,
            ),
          ],
          // A tile that runs edge to edge brings its own room above.
          if (title != null || description != null)
            SizedBox(height: edgeToEdge ? 6 : 16),
          DefaultTextStyle.merge(
            style: const TextStyle(fontSize: 16),
            child: edgeToEdge
                ? Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: child,
                  )
                : inset(child, ink: prose ? 3 : 0),
          ),
        ],
      ),
    );
  }
}

/// A line or two about the heading over it.
///
/// Written in the theme's quieter ink, so the heading leads by day and white
/// words do not glow at night.
class ShowcaseCaption extends StatelessWidget {
  /// Creates a caption.
  const ShowcaseCaption(this.text, {super.key, this.fontSize = 16});

  /// The words.
  final String text;

  /// How big they are.
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final ink = WiredTheme.of(context).secondaryTextColor;
    return BalancedText.pretty(
      text,
      style: TextStyle(
        fontSize: fontSize,
        color: ink,
      ),
    );
  }
}

/// Text whose lines are about as long as each other, as `text-wrap: balance`
/// sets them on the web.
class BalancedText extends StatelessWidget {
  /// Creates balanced [text].
  const BalancedText(this.text, {super.key, this.style}) : _lastLine = null;

  /// Creates [text] that fills its measure, and only gives some up when its
  /// last line would be left with a stranded word or two, as
  /// `text-wrap: pretty` does.
  const BalancedText.pretty(this.text, {super.key, this.style})
    : _lastLine = .55;

  /// The shortest the last line may be, as a part of the measure, or null to
  /// balance every line.
  final double? _lastLine;

  /// The words.
  final String text;

  /// How they are written, over the ambient style.
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => _Balanced(
    lastLine: _lastLine,
    child: Text(
      // A hyphenated word, or a number and what it counts, keeps together.
      text
          .replaceAllMapped(_hyphen, (match) => '\u2011')
          .replaceAllMapped(_count, (match) => '${match[1]}\u00a0'),
      semanticsLabel: text,
      style: style,
    ),
  );

  static final _hyphen = RegExp(r'(?<=\w)-(?=\w)');
  static final _count = RegExp(r'(\d) (?=\w)');
}

/// Lays its paragraph out in the narrowest measure that needs no extra line,
/// or only as narrow as [lastLine] asks for.
class _Balanced extends SingleChildRenderObjectWidget {
  const _Balanced({required super.child, this.lastLine});

  final double? lastLine;

  @override
  _RenderBalanced createRenderObject(BuildContext context) =>
      _RenderBalanced(lastLine);

  @override
  void updateRenderObject(BuildContext context, _RenderBalanced renderObject) =>
      renderObject.lastLine = lastLine;
}

class _RenderBalanced extends RenderProxyBox {
  _RenderBalanced(this._lastLine);

  double? _lastLine;
  double? get lastLine => _lastLine;
  set lastLine(double? value) {
    if (value == _lastLine) return;
    _lastLine = value;
    markNeedsLayout();
  }

  /// The widest measure up to [width] that leaves the last line at least
  /// [least] as long as the longest, without another line.
  double? _pretty(double width, double least) {
    RenderParagraph? paragraph;
    void find(RenderObject object) {
      if (object is RenderParagraph) paragraph ??= object;
      if (paragraph == null) object.visitChildren(find);
    }

    find(child!);
    if (paragraph == null) return null;
    final painter = TextPainter(
      text: paragraph!.text,
      textDirection: paragraph!.textDirection,
      textScaler: paragraph!.textScaler,
    );
    double? found;
    int? lines;
    for (var measure = width; measure > width / 2; measure -= 6) {
      final metrics = (painter..layout(maxWidth: measure)).computeLineMetrics();
      lines ??= metrics.length;
      if (metrics.length > lines) break;
      final longest = metrics.map((line) => line.width).reduce(math.max);
      if (metrics.last.width >= longest * least) {
        found = measure;
        break;
      }
    }
    painter.dispose();
    return found;
  }

  BoxConstraints _balance(BoxConstraints constraints) {
    final child = this.child;
    if (child == null || !constraints.hasBoundedWidth) return constraints;
    var wide = constraints.maxWidth;
    final height = child.getMaxIntrinsicHeight(wide);
    final line = child.getMaxIntrinsicHeight(double.infinity);
    if (height < line * 1.5) return constraints;
    if (_lastLine case final least?) {
      final measure = _pretty(constraints.maxWidth, least);
      if (measure != null) {
        return constraints.copyWith(
          maxWidth: math.max(measure, constraints.minWidth),
        );
      }
    }
    var narrow = math.max(wide / 2, constraints.minWidth);
    while (wide - narrow > 1) {
      final middle = (wide + narrow) / 2;
      if (child.getMaxIntrinsicHeight(middle) > height) {
        narrow = middle;
      } else {
        wide = middle;
      }
    }
    return constraints.copyWith(maxWidth: wide.ceilToDouble());
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      super.computeDryLayout(_balance(constraints));

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(_balance(constraints), parentUsesSize: true);
    size = constraints.constrain(child.size);
  }
}

/// Lets a control's empty tap room hang past the panel's margin, so its ink
/// lines up with the heading above.
class HangingInk extends StatelessWidget {
  /// Creates a row whose [child] starts [by] pixels early.
  const HangingInk({required this.by, required this.child, super.key});

  /// The room between the control's edge and its ink.
  final double by;

  /// The control, or a row that starts with one.
  final Widget child;

  @override
  Widget build(BuildContext context) => Transform.translate(
    offset: Offset(
      Directionality.of(context) == TextDirection.rtl ? by : -by,
      0,
    ),
    child: child,
  );
}

/// The name at the head of a panel, in a swipe of marker, with a little
/// drawing in the corner.
///
/// The drawing keeps the same size and the same corner in every panel, and the
/// name has the rest of the line. A name is the same size in every panel. One
/// too long for its line breaks between words, or between the words inside a
/// class name, into lines about as long as each other, each with a swipe of
/// its own.
class ShowcaseTitle extends StatelessWidget {
  /// Creates a panel's heading.
  const ShowcaseTitle(
    this.title, {
    required this.mark,
    required this.seed,
    this.doodle,
    super.key,
  });

  /// The name.
  final String title;

  /// The colour of the swipe and of the drawing.
  final Color mark;

  /// What is drawn in the corner, or null where something else stands there.
  final WiredDoodleKind? doodle;

  /// Which hand draws them.
  final int seed;

  static final _humps = RegExp('(?<=[a-z0-9])(?=[A-Z])| ');

  /// The room between the words and the edge of their swipe.
  static const _swipe = EdgeInsets.symmetric(horizontal: 4, vertical: 1);

  /// How far the swipe runs on past each end of the words.
  static const double _overrun = 12;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final wide = MediaQuery.sizeOf(context).width >= 768;
    // Small enough that most class names stay on one line of a card, large
    // enough to stand over the demos' own headings, and a step under the
    // page's welcome on a phone.
    final size = wide ? 21.0 : 19.0;
    const drawing = 38.0;
    final doodle = this.doodle;
    return LayoutBuilder(
      builder: (context, box) {
        final painter = TextPainter(
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        );
        final ambient = DefaultTextStyle.of(context).style;
        final room =
            box.maxWidth - _overrun * 2 - (doodle == null ? 0 : drawing + 4);
        final style = TextStyle(fontSize: size, fontWeight: FontWeight.bold);
        Size sizeOf(String text) {
          painter
            ..text = TextSpan(text: text, style: ambient.merge(style))
            ..layout();
          return painter.size;
        }

        double measure(String text) => sizeOf(text).width;

        final breaks = [
          for (final match in _humps.allMatches(title)) match.start,
          title.length,
        ];
        List<String> wrap(double measureTo) {
          final lines = <String>[];
          var from = 0;
          var last = 0;
          for (final end in breaks) {
            if (last > from &&
                measure(title.substring(from, end).trim()) > measureTo) {
              lines.add(title.substring(from, last).trim());
              from = last;
            }
            last = end;
          }
          return lines..add(title.substring(from).trim());
        }

        // The narrowest measure that needs no extra line leaves its lines
        // about as long as each other.
        var lines = wrap(room);
        for (var narrower = room - 8; narrower > room / 3; narrower -= 8) {
          final tried = wrap(narrower);
          if (tried.length > lines.length ||
              tried.any((line) => measure(line) > narrower)) {
            break;
          }
          lines = tried;
        }
        final sizes = [for (final line in lines) sizeOf(line)];
        painter.dispose();

        final heading = Semantics(
          label: title,
          child: ExcludeSemantics(
            // The swipes run into each other, so a name on two lines is one
            // mark, and every word stands over all of them.
            child: Stack(
              children: [
                _TitleLines([
                  for (final (i, size) in sizes.indexed)
                    WiredHighlight(
                      color: mark,
                      seed: seed + i,
                      // As much room as the words take, without a second copy
                      // of them for a test or a reader to find.
                      child: SizedBox.fromSize(size: size),
                    ),
                ]),
                WiredThemeScope(
                  data: theme.inkOn(mark),
                  child: _TitleLines([
                    for (final line in lines)
                      Padding(
                        padding: _swipe,
                        child: Text(line, style: style),
                      ),
                  ]),
                ),
              ],
            ),
          ),
        );
        if (doodle == null) return heading;
        return SizedBox(
          width: box.maxWidth,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Align(
                alignment: AlignmentDirectional.centerStart,
                heightFactor: 1,
                child: heading,
              ),
              PositionedDirectional(
                end: 2,
                top: wide ? -4 : -5,
                child: WiredDoodle(
                  kind: doodle,
                  size: drawing,
                  seed: seed + 1,
                  strokeWidth: theme.controlStrokeWidth,
                  color: theme.borderColor,
                  fillColor: mark,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// The lines of a heading, set close enough that their swipes meet.
class _TitleLines extends StatelessWidget {
  const _TitleLines(this.lines);

  final List<Widget> lines;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      for (final (i, line) in lines.indexed)
        Align(
          alignment: AlignmentDirectional.topStart,
          widthFactor: 1,
          heightFactor: i == lines.length - 1 ? 1 : .84,
          child: line,
        ),
    ],
  );
}

/// Tells the showcases in a panel which class name heads it.
class _PanelHeading extends InheritedWidget {
  const _PanelHeading({
    required this.name,
    required this.alone,
    required this.lead,
    required super.child,
  });

  /// Whether the panel holds a single demo.
  final bool alone;

  /// Whether its demos stand side by side, so each keeps a heading.
  final bool lead;

  /// The widget class in the panel's heading.
  final String name;

  static _PanelHeading? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_PanelHeading>();

  /// Whether a demo needs no [title] under [name]: it is the only one, or its
  /// title only repeats the name, as "Elevated" does under
  /// "WiredElevatedButton".
  bool speaksFor(String title) {
    if (alone) return true;
    String letters(String text) => text.toLowerCase().replaceAll(' ', '');
    final (whole, part) = (letters(name), letters(title));
    return lead
        ? whole == 'wired$part'
        : whole.startsWith('wired$part') || whole.endsWith(part);
  }

  @override
  bool updateShouldNotify(_PanelHeading oldWidget) =>
      name != oldWidget.name ||
      alone != oldWidget.alone ||
      lead != oldWidget.lead;
}

/// The widest a [ShowcaseSection] grows, so demos stay grouped on a wide
/// screen instead of stretching from edge to edge.
const double kShowcaseMaxWidth = 960;

/// The width at which a [ShowcaseList] sets its sections in two columns.
const double kShowcaseTwoColumnWidth = 1000;

/// The width at which a [ShowcaseList] sets its sections in three columns,
/// as many as the storybook's home page has.
const double kShowcaseThreeColumnWidth = 1200;

/// How far an app bar spreads over a page of sections, so its button stands
/// over the page's left edge on a wide window.
const double kShowcaseBarWidth = 1244;

/// The low hills every storybook page ends in. On a short page they stand at
/// the foot of the window, so no page trails off into bare paper. The sun, the
/// trees, and the page's animal keep to the banner at its head; here a few
/// flowers grow.
class ShowcaseLawn extends HookWidget {
  /// Creates a page's closing lawn.
  const ShowcaseLawn({required this.seed, super.key});

  /// Which flowers grow here.
  final int seed;

  @override
  Widget build(BuildContext context) => WiredMeadow(
    sky: false,
    height: 96,
    groundHeight: 54,
    flowerDensity: .3,
    visitors: false,
    borderRadius: BorderRadius.zero,
    seed: seed + 40,
  );
}

/// A scrolling page of [children] over a [ShowcaseLawn].
class ShowcasePage extends HookWidget {
  /// Creates a page.
  const ShowcasePage({
    required this.seed,
    required this.children,
    super.key,
    this.padding = const EdgeInsets.fromLTRB(16, 16, 16, 24),
  });

  /// Which flowers grow at the foot of the page.
  final int seed;

  /// The space around the content.
  final EdgeInsets padding;

  /// The page's content, stacked from the top.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => CustomScrollView(
    slivers: [
      SliverPadding(
        padding: padding,
        sliver: SliverList.list(children: children),
      ),
      SliverFillRemaining(
        hasScrollBody: false,
        child: ShowcaseLawn(seed: seed),
      ),
    ],
  );
}

/// A page of [ShowcaseSection]s under a spring meadow: one column on a phone
/// or tablet, two or three balanced columns on a wide screen so no panel is
/// mostly empty paper.
class ShowcaseList extends HookWidget {
  /// The page's welcome, written in the meadow's sky.
  final String tagline;

  /// Which meadow grows at the top of the page.
  final int seed;

  /// Who stands in that meadow.
  final MeadowFriend? guest;

  /// What else is to be seen there.
  final WiredMeadowLandmark? landmark;

  /// The sections, in reading order.
  final List<Widget> children;

  /// Creates a page of sections.
  const ShowcaseList({
    required this.tagline,
    required this.seed,
    required this.children,
    super.key,
    this.guest,
    this.landmark,
    this.sky,
    this.rainbow = false,
  });

  /// Which of the theme's washes colours that meadow's sky, or null for blue.
  final int? sky;

  /// Whether a rainbow stands over it.
  final bool rainbow;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= kShowcaseTwoColumnWidth;
        final meadow = ShowcaseMeadow(
          tagline: tagline,
          seed: seed,
          guest: guest,
          landmark: landmark,
          sky: sky,
          rainbow: rainbow,
        );
        if (!wide) {
          return ShowcasePage(
            seed: seed,
            children: [meadow, const SizedBox(height: 10), ...children],
          );
        }
        return ShowcasePage(
          seed: seed,
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1240),
                child: Column(
                  children: [
                    meadow,
                    const SizedBox(height: 14),
                    _Columns(
                      count: constraints.maxWidth >= kShowcaseThreeColumnWidth
                          ? 3
                          : 2,
                      seed: seed,
                      sections: children,
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// A flower bed seen from above, at the foot of a short column, or nothing
/// where there is no room for one.
class _Garden extends HookWidget {
  const _Garden({required this.seed});

  final int seed;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final height = constraints.maxHeight;
        if (height <= 0) return const SizedBox.shrink();
        final bloom = math.min(height * .62, constraints.maxWidth * .42);
        Widget flower(Alignment at, double scale, int wash) => Align(
          alignment: at,
          child: WiredDoodle(
            kind: WiredDoodleKind.flower,
            size: bloom * scale,
            seed: seed + wash,
            strokeWidth: theme.controlStrokeWidth,
            color: theme.borderColor,
            fillColor: theme.accentAt(wash),
          ),
        );
        return WiredCard(
          height: height,
          color: showcaseTint(theme, 3),
          seed: seed,
          padding: const EdgeInsets.all(20),
          child: WiredTheme(
            data: theme,
            child: Stack(
              children: [
                flower(const Alignment(-.9, .7), .8, 0),
                flower(const Alignment(0, -.6), 1, seed.isEven ? 4 : 5),
                flower(const Alignment(.9, .8), .7, 1),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Stacks its sections in [count] columns, each under whichever column is the
/// shortest so far, so the columns end near the same place.
///
/// A page's lead section spans two of them. Where a column still ends well
/// above the longest one, a patch of meadow grows in the room it leaves.
class _Columns extends MultiChildRenderObjectWidget {
  _Columns({
    required this.count,
    required int seed,
    required List<Widget> sections,
  }) : _spans = [
         for (final section in sections)
           if (section is ShowcaseSection && section.lead) 2 else 1,
       ],
       super(
         children: [
           ...sections,
           for (var i = 1; i < count; i++) _Garden(seed: seed * 5 + i),
         ],
       );

  final int count;
  final List<int> _spans;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderColumns(count, _spans);

  @override
  void updateRenderObject(BuildContext context, _RenderColumns renderObject) =>
      renderObject
        ..count = count
        ..spans = _spans;
}

class _ColumnsParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderColumns extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _ColumnsParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _ColumnsParentData> {
  _RenderColumns(this._count, this._spans);

  static const _gap = 24.0;

  /// The room a section leaves above and below its panel.
  static const _margin = 12.0;

  /// The least room worth planting at the foot of a column.
  static const _garden = 150.0;

  int get count => _count;
  int _count;
  set count(int value) {
    if (value == _count) return;
    _count = value;
    markNeedsLayout();
  }

  /// How many columns each section spans. The children after the sections are
  /// gardens, one for each column but the longest.
  List<int> get spans => _spans;
  List<int> _spans;
  set spans(List<int> value) {
    if (listEquals(value, _spans)) return;
    _spans = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _ColumnsParentData) {
      child.parentData = _ColumnsParentData();
    }
  }

  @override
  void performLayout() {
    final width = (constraints.maxWidth - _gap * (count - 1)) / count;
    final heights = List<double>.filled(count, 0);
    var child = firstChild;
    for (var i = 0; child != null && i < _spans.length; i++) {
      final data = child.parentData! as _ColumnsParentData;
      final span = math.min(_spans[i], count);
      child.layout(
        BoxConstraints.tightFor(width: width * span + _gap * (span - 1)),
        parentUsesSize: true,
      );
      // Under the shortest column, or the shortest neighbours it can span.
      double top(int column) =>
          heights.sublist(column, column + span).reduce(math.max);
      var column = 0;
      for (var other = 1; other + span <= count; other++) {
        if (top(other) < top(column)) column = other;
      }
      data.offset = Offset(column * (width + _gap), top(column));
      heights.fillRange(
        column,
        column + span,
        top(column) + child.size.height,
      );
      child = data.nextSibling;
    }
    final height = heights.reduce(math.max);
    final longest = heights.indexOf(height);
    for (var column = 0; child != null && column < count; column++) {
      if (column == longest) continue;
      final data = child.parentData! as _ColumnsParentData;
      final room = height - heights[column] - 2 * _margin;
      child.layout(
        BoxConstraints.tight(
          room < _garden ? Size.zero : Size(width, room),
        ),
      );
      data.offset = Offset(
        column * (width + _gap),
        heights[column] + _margin,
      );
      child = data.nextSibling;
    }
    size = constraints.constrain(Size(constraints.maxWidth, height));
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
}

/// The spring meadow at the top of a storybook page, with the page's welcome
/// written in its sky.
class ShowcaseMeadow extends HookWidget {
  /// Creates a page's meadow.
  const ShowcaseMeadow({
    required this.tagline,
    required this.seed,
    super.key,
    this.caption,
    this.guest,
    this.landmark,
    this.sky,
    this.rainbow = false,
  });

  /// Which of the theme's washes colours the sky, or null for blue.
  final int? sky;

  /// Whether it has just stopped raining.
  final bool rainbow;

  /// The page's welcome.
  final String tagline;

  /// A smaller line under the [tagline].
  final String? caption;

  /// Which meadow grows here.
  final int seed;

  /// Who stands in the grass, so each page has a view of its own.
  final MeadowFriend? guest;

  /// Where that friend lives: a pond for the frog, a market for the bull.
  final WiredMeadowLandmark? landmark;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = constraints.maxWidth;
      final wide = width >= 900;
      final roomy = width >= 640;
      return WiredMeadow(
        seed: seed,
        height: 0,
        groundHeight: wide ? 92 : 68,
        clouds: roomy,
        // No two pages share a sky: the sun wanders, some mornings are pink
        // or lilac, and some have had a shower.
        // On a phone it keeps to the right, clear of the headline.
        sunPosition: (roomy
            ? const [.84, .74, .9, .66]
            : const [.84, .8, .9, .8])[seed % 4],
        trees: switch (landmark) {
          WiredMeadowLandmark.pines || WiredMeadowLandmark.windmill => 0,
          _ => wide ? 1 : 0,
        },
        rainbow: rainbow,
        skyWash: switch (sky) {
          null => null,
          // A peach sunrise turns to a rosy dusk, where its own tint would be
          // a red sky.
          5 when isNightTheme(WiredTheme.of(context)) => WiredPalette.mix(
            WiredTheme.of(context).accentAt(0),
            WiredTheme.of(context).accentAt(5),
            .6,
          ),
          final index => WiredTheme.of(context).accentAt(index),
        },
        guest: switch (guest) {
          null => null,
          // The page's title already says where you are.
          final guest => ExcludeSemantics(
            child: MeadowFriendDrawing(guest, size: wide ? 114 : 84),
          ),
        },
        landmark: landmark,
        landmarkPosition: switch (landmark) {
          // A fence is long, so it starts beside the friend it keeps in.
          WiredMeadowLandmark.fence => wide ? .67 : .59,
          WiredMeadowLandmark.balloon => wide ? .7 : .62,
          _ => wide ? const [.7, .6, .72, .84][seed % 4] : .5,
        },
        // Between the words and the trees, or in the clear corner a phone
        // leaves opposite the sun.
        guestPosition: wide ? const [.5, .4, .52, .45][seed % 4] : .1,
        padding: EdgeInsets.fromLTRB(
          wide ? 24 : 16,
          wide ? 24 : 16,
          16,
          wide ? 8 : 14,
        ),
        child: Align(
          alignment: AlignmentDirectional.topStart,
          heightFactor: 1,
          child: ConstrainedBox(
            // On a wide page the rest of the sky belongs to the trees, the
            // clouds and the sun.
            constraints: BoxConstraints(maxWidth: roomy ? width * .56 : width),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BalancedText(
                  tagline,
                  style: TextStyle(
                    fontSize: wide ? 36 : 22,
                    height: 1.2,
                    letterSpacing: wide ? -.8 : -.4,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (caption case final caption?) ...[
                  const SizedBox(height: 4),
                  Text(caption, style: TextStyle(fontSize: wide ? 18 : 16)),
                ],
              ],
            ),
          ),
        ),
      );
    },
  );
}

/// A little screen on its own inked sheet of paper, for the demo of a widget
/// that lays out a whole page.
class DemoPage extends HookWidget {
  /// Creates a screen around [child], [height] tall when it is given.
  const DemoPage({required this.child, super.key, this.height});

  /// How tall the screen is with text at its regular size. It grows with the
  /// reader's text scale, so larger text still fits. Null makes it as tall as
  /// its page.
  final double? height;

  /// The page, drawn to the edges of the sheet.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    // The paper follows the pen's own line, and the outline goes over the page
    // as well, so whatever the page paints runs up to the ink, never past it.
    Widget sheet({required bool filled}) => WiredCanvas(
      painter: WiredRoundedRectangleBase(
        borderRadius: BorderRadius.circular(14),
        strokeWidth: theme.surfaceStrokeWidth,
        fillColor: theme.fillColor,
        borderColor: theme.controlBorderColor,
      ),
      fillerType: filled ? RoughFilter.solidFiller : RoughFilter.noFiller,
    );
    return SizedBox(
      height: switch (height) {
        final height? => MediaQuery.textScalerOf(context).scale(height),
        null => null,
      },
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          Positioned.fill(child: sheet(filled: true)),
          Padding(
            // Under the line wherever the hand wanders.
            padding: const EdgeInsets.all(3),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(11),
              child: WiredThemeScope(data: theme, child: child),
            ),
          ),
          Positioned.fill(child: IgnorePointer(child: sheet(filled: false))),
        ],
      ),
    );
  }
}

/// Whether [theme] draws on night paper.
bool isNightTheme(WiredThemeData theme) =>
    theme.fillColor.computeLuminance() < 0.2;

/// The storybook's one recipe for a tinted surface (a section panel, a
/// demo pane, a scene's floor) coloured by wash [index].
///
/// On day paper it is `theme.tintAt(index)`. On night paper it is
/// [WiredPalette.nightTint], which glows faintly in the wash's hue instead
/// of greying (or, for warm washes, turning olive).
Color showcaseTint(WiredThemeData theme, int index) {
  final wash = theme.accentAt(index);
  final warm = switch (HSVColor.fromColor(wash).hue) {
    > 15 && < 70 => true,
    _ => false,
  };
  if (isNightTheme(theme)) {
    return WiredPalette.nightTint(wash, theme.fillColor);
  }
  // Yellow and orange are the palest inks, so it takes more of them to look
  // as sunny as the rest instead of beige.
  return warm ? theme.tintAt(index, amount: .5) : theme.tintAt(index);
}

/// A panel tinted with one of the theme's washes, for the demos of one
/// widget. On night paper its outline glows in the full wash.
class ShowcasePanel extends HookWidget {
  /// Creates a panel around [child].
  const ShowcasePanel({
    required this.index,
    required this.child,
    super.key,
    this.padding = _panelPadding,
    this.sketched = false,
    this.vivid = false,
    this.framed = false,
  });

  /// Which of the theme's washes colours the panel.
  final int index;

  /// Whether to draw the outline over [child], for one that reaches it.
  final bool framed;

  /// The room around [child].
  final EdgeInsets padding;

  /// Whether to fill the panel with pencil strokes, as a card does while the
  /// keyboard is on it.
  final bool sketched;

  /// Whether the panel takes the whole wash rather than a tint of it. After
  /// dark it keeps the tint, so it doesn't shine like a window left open.
  final bool vivid;

  /// The demos inside, which keep the page's own ink.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final night = isNightTheme(theme);
    final bright = vivid && !night;
    final panel = bright ? theme.accentAt(index) : showcaseTint(theme, index);
    final card = WiredCard(
      height: null,
      color: panel,
      fill: sketched,
      seed: index + 1,
      padding: padding,
      child: WiredTheme(
        data: bright || night ? theme.inkOn(panel) : theme,
        child: child,
      ),
    );
    // After dark the outline is what says which wash the panel is.
    final outlined = night
        ? theme.copyWith(borderColor: theme.accentAt(index))
        : theme;
    return WiredTheme(
      data: outlined,
      child: framed
          ? Stack(
              children: [
                card,
                Positioned.fill(
                  child: IgnorePointer(
                    child: WiredCanvas(
                      // The card's own outline, in the same hand.
                      painter: WiredRoundedRectangleBase(
                        borderRadius: card.borderRadius,
                        strokeWidth: outlined.surfaceStrokeWidth,
                        borderColor: outlined.surfaceBorderColor(panel),
                      ),
                      fillerType: RoughFilter.noFiller,
                      seed: index + 1,
                    ),
                  ),
                ),
              ],
            )
          : card,
    );
  }
}

const _panelPadding = EdgeInsets.fromLTRB(4, 16, 4, 12);

/// The demos of a page's feature: one under another on a phone, and side by
/// side on a wide page.
class _LeadDemos extends StatelessWidget {
  const _LeadDemos({required this.children, this.aside});

  final List<Widget> children;
  final Widget? aside;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final wide = box.maxWidth >= 640;
      final all = [...children, if (wide) ?aside];
      if (!wide || all.length == 1) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: all,
        );
      }
      final columns = all.length == 3 ? 3 : 2;
      final each = (all.length / columns).ceil();
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        // The gutter between the page's columns, so the second one starts where
        // the words of the card under it do. Three share the room instead.
        spacing: columns == 3 ? 0 : 32,
        children: [
          for (var from = 0; from < all.length; from += each)
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: all.sublist(
                  from,
                  math.min(from + each, all.length),
                ),
              ),
            ),
        ],
      );
    },
  );
}

/// A band of a wash across the top of a panel, with a hand-cut edge.
class ShowcaseBand extends HookWidget {
  /// Creates the band across the top of the panel at [index].
  const ShowcaseBand({
    required this.title,
    required this.index,
    super.key,
    this.doodle,
  });

  /// What the panel shows, usually a widget's name.
  final String title;

  /// Which of the theme's washes colours the panel.
  final int index;

  /// The drawing at the far end. Defaults to the one the page would pick.
  final WiredDoodleKind? doodle;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final wash = theme.accentAt(index);
    final ink = theme.inkOn(wash);
    // A card's own corners, less the inset.
    const corners = BorderRadius.vertical(top: Radius.circular(13));
    return Padding(
      // Inside the panel's outline, wherever the hand wanders.
      padding: const EdgeInsets.fromLTRB(3, 3, 3, 6),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(color: wash, borderRadius: corners),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: -4,
            height: 8,
            child: WiredCanvas(
              painter: WiredLineBase(
                x1: 0,
                y1: 4,
                x2: double.infinity,
                y2: 4,
                strokeWidth: 4,
                borderColor: wash,
              ),
              seed: index,
              fillerType: RoughFilter.noFiller,
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 13, 13, 12),
            // As wide as the panel, whatever the heading measures.
            child: SizedBox(
              width: double.infinity,
              child: WiredThemeScope(
                data: ink,
                child: ShowcaseTitle(
                  title,
                  mark: ink.fillColor,
                  doodle: doodle ?? ShowcaseSection.doodleFor(index),
                  seed: index,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Groups multiple showcases under a section heading, on a panel coloured
/// with one of the theme's washes so every page carries colour.
///
/// The heading is a [ShowcaseTitle], in a swipe of marker with a drawing in
/// the corner. On night paper the outline glows in the wash.
class ShowcaseSection extends HookWidget {
  /// The little drawing in each panel's corner, in turn.
  static const List<WiredDoodleKind> _doodles = [
    WiredDoodleKind.flower,
    WiredDoodleKind.butterfly,
    WiredDoodleKind.sun,
    WiredDoodleKind.sprout,
    WiredDoodleKind.heart,
    WiredDoodleKind.bird,
    WiredDoodleKind.leaf,
    WiredDoodleKind.cloud,
    WiredDoodleKind.mushroom,
    WiredDoodleKind.balloon,
    WiredDoodleKind.cupcake,
  ];

  /// The drawing in the corner of the section at [index].
  static WiredDoodleKind doodleFor(int index) =>
      _doodles[index % _doodles.length];

  /// Section heading, usually the widget's class name.
  final String title;

  /// Which of the theme's washes colours the section, and which drawing sits
  /// in its corner. There are six washes and eleven drawings, so an index
  /// picks any pair of them. Sections that touch, in columns or down a phone,
  /// share neither.
  final int index;

  /// The showcases in this section.
  final List<Widget> children;

  /// Creates a section headed by [title].
  const ShowcaseSection({
    required this.title,
    required this.children,
    required this.index,
    super.key,
    this.lead = false,
    this.vivid = false,
    this.aside,
    this.visitor,
    this.visitorPosition = .84,
  });

  /// Whether this is the page's feature: a band of the full wash runs across
  /// the top of its panel, and on a wide page it spans two columns, its demos
  /// side by side. Each page has one, under the meadow.
  final bool lead;

  /// Whether the panel takes the whole wash by day rather than a tint of it. One
  /// panel further down each page does, so the eye has somewhere to land
  /// after the [lead].
  final bool vivid;

  /// What stands beside the demos of a [lead] where there is room for it.
  final Widget? aside;

  /// Who has wandered down from the meadow at the top of the page, to a strip
  /// of lawn along the foot of this panel. One panel a page has a visitor.
  final MeadowFriend? visitor;

  /// Where along the lawn the [visitor] stands, from 0 to 1. On the first half
  /// it turns to face the rest of the panel.
  final double visitorPosition;

  @override
  Widget build(BuildContext context) {
    final page = WiredTheme.of(context);
    final wash = page.accentAt(index);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: kShowcaseMaxWidth),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: SizedBox(
            width: double.infinity,
            child: ShowcasePanel(
              index: index,
              vivid: vivid,
              framed: visitor != null,
              padding: lead
                  ? EdgeInsets.zero
                  : visitor == null
                  ? _panelPadding
                  : EdgeInsets.only(top: _panelPadding.top),
              child: _PanelHeading(
                name: title,
                alone: children.length == 1,
                lead: lead,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (lead) ...[
                      ShowcaseBand(title: title, index: index),
                      Padding(
                        padding: _panelPadding.copyWith(top: 0),
                        child: _LeadDemos(aside: aside, children: children),
                      ),
                    ] else
                      Padding(
                        // What the panel leaves out, so a lawn can reach
                        // its sides.
                        padding: EdgeInsets.symmetric(
                          horizontal: visitor == null ? 0 : _panelPadding.left,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsetsDirectional.only(
                                start: 15,
                                end: 12,
                              ),
                              child: ShowcaseTitle(
                                title,
                                // On its own wash the name goes on paper, as
                                // it does on a lead's band.
                                mark: vivid && !isNightTheme(page)
                                    ? page.inkOn(wash).fillColor
                                    : wash,
                                doodle: doodleFor(index),
                                seed: index,
                              ),
                            ),
                            ...children,
                          ],
                        ),
                      ),
                    if (visitor case final visitor?)
                      _PanelLawn(
                        visitor: visitor,
                        position: visitorPosition,
                        index: index,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The lawn along the foot of a panel, with a few flowers and a [visitor].
class _PanelLawn extends HookWidget {
  const _PanelLawn({
    required this.visitor,
    required this.position,
    required this.index,
  });

  final MeadowFriend visitor;

  /// Where along the lawn the [visitor] stands.
  final double position;

  /// Which of the theme's washes colours the panel, and which flowers grow.
  final int index;

  @override
  Widget build(BuildContext context) => Padding(
    // Up to the panel's outline, which is drawn over it.
    padding: const EdgeInsets.fromLTRB(2.5, 0, 2.5, 2.5),
    child: ClipRRect(
      // A card's own corners, less the inset.
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(13.5)),
      child: WiredMeadow(
        sky: false,
        hills: false,
        height: 72,
        groundHeight: 46,
        visitors: false,
        clouds: false,
        borderRadius: BorderRadius.zero,
        seed: index + 20,
        skyWash: WiredTheme.of(context).accentAt(index),
        guestPosition: position,
        guest: ExcludeSemantics(
          child: Transform.flip(
            // Drawn looking left.
            flipX:
                position < .5 !=
                (Directionality.of(context) == TextDirection.rtl),
            child: MeadowFriendDrawing(visitor, size: 57),
          ),
        ),
      ),
    ),
  );
}
