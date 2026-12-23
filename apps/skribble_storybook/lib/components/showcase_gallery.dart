import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_storybook/components/component_showcase.dart';
import 'package:skribble_storybook/components/page_scene.dart';

/// A page that is mostly one long grid, such as every icon in a set: a spring
/// meadow, a panel of controls, and then [slivers] that are built as they
/// scroll into view.
class ShowcaseGallery extends HookWidget {
  /// Creates a gallery.
  const ShowcaseGallery({
    required this.tagline,
    required this.scene,
    required this.controls,
    required this.index,
    required this.slivers,
    super.key,
    this.caption,
  });

  /// The page's welcome, written in the meadow's sky.
  final String tagline;

  /// A smaller line under the [tagline].
  final String? caption;

  /// Where the page is set.
  final PageScene scene;

  /// What narrows or changes the grid.
  final Widget controls;

  /// Which of the theme's washes colours the panel of [controls].
  final int index;

  /// The grid, and any headings in it.
  final List<Widget> slivers;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, page) {
      final wide = page.maxWidth >= kShowcaseTwoColumnWidth;
      final edge = wide ? 24.0 : 16.0;
      // The same measure as a page of sections.
      final side = math.max(edge, (page.maxWidth - 1240) / 2);
      return CustomScrollView(
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(side, edge, side, 0),
            sliver: SliverList.list(
              children: [
                ShowcaseMeadow(
                  tagline: tagline,
                  caption: caption,
                  scene: scene,
                ),
                SizedBox(height: wide ? 24 : 20),
                ShowcasePanel(
                  index: index,
                  padding: const EdgeInsets.all(16),
                  child: controls,
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
          for (final sliver in slivers)
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: side),
              sliver: sliver,
            ),
          SliverPadding(
            padding: const EdgeInsets.only(top: 24),
            sliver: SliverFillRemaining(
              hasScrollBody: false,
              child: ShowcaseLawn(seed: scene.seed),
            ),
          ),
        ],
      );
    },
  );
}

/// A row of controls with a name in front of it, or over it on a phone.
class GalleryControl extends StatelessWidget {
  /// Creates a named row of [children].
  const GalleryControl({
    required this.label,
    required this.children,
    super.key,
    this.scrolls = false,
  });

  /// What the controls change.
  final String label;

  /// Whether the controls stay in one row on a phone and scroll sideways,
  /// instead of wrapping. For a longer run of small ones, which would push the
  /// gallery down the page.
  final bool scrolls;

  /// The controls, which wrap where they have to unless the row [scrolls].
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final name = Text(
        label,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      );
      final row = Wrap(spacing: 8, runSpacing: 4, children: children);
      if (box.maxWidth < 640) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [
            name,
            if (scrolls)
              // Out to the panel's own ink, so a control on its way out of
              // sight shows there is more.
              SizedBox(
                height: kWiredMinTapTarget,
                child: OverflowBox(
                  maxWidth: box.maxWidth + 24,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(children: children),
                  ),
                ),
              )
            else
              row,
          ],
        );
      }
      return Row(
        children: [
          SizedBox(
            width: MediaQuery.textScalerOf(context).scale(88),
            child: name,
          ),
          Expanded(child: row),
        ],
      );
    },
  );
}

/// One drawing in a gallery: something to look at on a soft tile of a wash,
/// with its name under it. Pressing it opens a closer look.
///
/// A drawing with plenty of colour of its own needs no tile until the pointer
/// or the keyboard is on it.
class GalleryTile extends HookWidget {
  /// Creates a tile.
  const GalleryTile({
    required this.index,
    required this.child,
    required this.onTap,
    super.key,
    this.quiet = false,
    this.label,
    this.detail,
  });

  /// How tall the tile over a [label] is.
  static const double height = 72;

  /// Which of the theme's washes colours the tile.
  final int index;

  /// Whether the tile waits for the pointer or the keyboard.
  final bool quiet;

  /// The drawing.
  final Widget child;

  /// Its name.
  final String? label;

  /// A quieter word after the [label], such as a style.
  final String? detail;

  /// Opens a closer look.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final lit = useState(false);
    final label = this.label;
    final tint = showcaseTint(theme, index);
    final tile = Stack(
      fit: StackFit.expand,
      children: [
        if (!quiet || lit.value)
          WiredCanvas(
            painter: WiredRoundedRectangleBase(
              borderRadius: BorderRadius.circular(14),
              strokeWidth: lit.value
                  ? theme.controlStrokeWidth
                  : theme.surfaceStrokeWidth,
              borderColor: lit.value ? theme.borderColor : tint,
              fillColor: tint,
            ),
            fillerType: RoughFilter.solidFiller,
            seed: index + 1,
          ),
        Center(child: child),
      ],
    );
    return Semantics(
      button: true,
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowHoverHighlight: (over) => lit.value = over,
        onShowFocusHighlight: (focused) => lit.value = focused,
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) => onTap(),
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Every tile in a row is as tall, however long its name.
              if (label == null)
                Expanded(child: tile)
              else ...[
                SizedBox(height: height, child: tile),
                const SizedBox(height: 6),
                Text(
                  label,
                  style: const TextStyle(fontSize: 13, height: 1.25),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              if (detail case final detail?)
                Text(
                  detail,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.25,
                    color: theme.secondaryTextColor,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The dialog that takes a closer look at one drawing from a gallery.
class GalleryPreview extends StatelessWidget {
  /// Creates a closer look at the drawing called [title].
  const GalleryPreview({
    required this.title,
    required this.children,
    super.key,
    this.detail,
  });

  /// The drawing's name, as code writes it.
  final String title;

  /// A quieter line under the [title], such as a codepoint.
  final String? detail;

  /// The drawing, in as many ways as there are to see it.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => WiredDialog(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            if (detail case final detail?) ...[
              const SizedBox(height: 4),
              Text(
                detail,
                style: TextStyle(
                  fontSize: 14,
                  color: WiredTheme.of(context).secondaryTextColor,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            const SizedBox(height: 16),
            ...children,
            const SizedBox(height: 16),
            Center(
              child: WiredOutlinedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Close'),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Drawings side by side on a tinted panel, each with its label under it.
class PreviewRow extends StatelessWidget {
  /// Creates a row of labelled [drawings].
  const PreviewRow({
    required this.index,
    required this.drawings,
    super.key,
    this.title,
  });

  /// Which of the theme's washes colours the panel.
  final int index;

  /// What the drawings have in common.
  final String? title;

  /// Each drawing and its label.
  final List<(Widget, String)> drawings;

  @override
  Widget build(BuildContext context) => ShowcasePanel(
    index: index,
    padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
    child: Column(
      spacing: 10,
      children: [
        if (title case final title?)
          Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.spaceEvenly,
            crossAxisAlignment: WrapCrossAlignment.end,
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final (drawing, label) in drawings)
                Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 6,
                  children: [
                    drawing,
                    Text(label, style: const TextStyle(fontSize: 14)),
                  ],
                ),
            ],
          ),
        ),
      ],
    ),
  );
}

/// What a gallery says when nothing matches the search.
class GalleryEmpty extends StatelessWidget {
  /// Creates the empty state, saying [message].
  const GalleryEmpty(this.message, {super.key});

  /// What was looked for.
  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        spacing: 12,
        children: [
          WiredDoodle(
            kind: WiredDoodleKind.butterfly,
            size: 88,
            color: theme.borderColor,
            fillColor: theme.accentAt(4),
          ),
          Text(
            message,
            style: const TextStyle(fontSize: 18),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
