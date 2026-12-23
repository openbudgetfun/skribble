import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_icons/skribble_icons.dart';
import 'package:skribble_storybook/components/component_showcase.dart';
import 'package:skribble_storybook/components/page_scene.dart';
import 'package:skribble_storybook/components/page_title.dart';
import 'package:skribble_storybook/components/showcase_gallery.dart';
import 'package:skribble_storybook/widgets/storybook_back_button.dart';

/// The space between two cards.
const double _gap = 16;

/// Lazy-rendered gallery of every precomputed roughened Material icon.
///
/// Each icon has a card with its four styles side by side. Only the visible
/// rows of the grid are built, so the full catalogue stays scrollable on
/// low-end devices. Pressing a style opens a hand-drawn preview dialog with
/// it drawn at 24/48/96 px alongside its identifier.
class RoughIconsPage extends HookWidget {
  /// Creates the page.
  const RoughIconsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final searchQuery = useState('');

    final families = useMemoized(_iconFamilies);
    final total = useMemoized(
      () => families.fold(0, (sum, family) => sum + family.styles.length),
      [families],
    );
    final query = searchQuery.value.trim();
    final shown = useMemoized(
      () {
        final wanted = query.toLowerCase().replaceAll(' ', '_');
        return [
          for (final family in families)
            if (wanted.isEmpty ||
                family.styles.any(
                  (style) => _matchesQuery(style.id, style.codePoint, wanted),
                ))
              family,
        ];
      },
      [query, families],
    );
    final scaler = MediaQuery.textScalerOf(context);

    return WiredScaffold(
      appBar: WiredAppBar(
        contentWidth: kShowcaseBarWidth,
        leading: const StorybookBackButton(),
        title: const PageTitle('Rough icons'),
      ),
      body: ShowcaseGallery(
        scene: PageScene.roughIcons,
        tagline: 'Material icons, with the edges roughed up',
        caption:
            '${_grouped(families.length)} icons, ${_grouped(total)} drawings',
        index: 2,
        controls: WiredInput(
          hintText: 'Search icons by name or codepoint…',
          semanticLabel: 'Search rough Material icons',
          onChanged: (value) => searchQuery.value = value,
        ),
        slivers: [
          if (shown.isEmpty)
            SliverToBoxAdapter(
              child: GalleryEmpty(
                'No icons match "$query"',
              ),
            )
          else
            SliverLayoutBuilder(
              builder: (context, constraints) => SliverGrid.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  // As many as leave every style name room in its card.
                  crossAxisCount: math.max(
                    1,
                    (constraints.crossAxisExtent + _gap) ~/
                        (scaler.scale(_FamilyCard.minWidth) + _gap),
                  ),
                  mainAxisExtent:
                      _FamilyCard.chrome +
                      scaler.scale(_FamilyCard.nameSize * 1.3) +
                      scaler.scale(_FamilyCard.styleSize * 1.3),
                  crossAxisSpacing: _gap,
                  mainAxisSpacing: _gap,
                ),
                itemCount: shown.length,
                itemBuilder: (context, index) => _FamilyCard(
                  shown[index],
                  onOpen: (style) => _showPreview(
                    context,
                    style,
                    wash: shown[index].wash,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// Opens a hand-drawn preview dialog showing [style] at 24/48/96 px.
  void _showPreview(
    BuildContext context,
    _IconStyle style, {
    required int wash,
  }) {
    unawaited(
      showWiredDialog<void>(
        context: context,
        builder: (dialogContext) => GalleryPreview(
          title: style.id,
          detail: _formatCodePoint(style.codePoint),
          children: [
            PreviewRow(
              index: wash,
              drawings: [
                for (final size in const [24.0, 48.0, 96.0])
                  (
                    _RoughIcon(
                      style.codePoint,
                      size: size,
                      wash: wash,
                      semanticLabel: style.id,
                    ),
                    '${size.round()}px',
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// The Material icon at [codePoint], coloured in with one of the washes.
class _RoughIcon extends StatelessWidget {
  const _RoughIcon(
    this.codePoint, {
    required this.size,
    required this.wash,
    this.semanticLabel,
  });

  final int codePoint;
  final double size;
  final int wash;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => WiredIcon(
    icon: IconData(
      // The storybook renders every catalogued codepoint at runtime, so the
      // icon tree-shaking that const evaluation enables does not apply here.
      // ignore: non_const_argument_for_const_parameter
      codePoint,
      fontFamily: 'MaterialIcons',
    ),
    size: size,
    markerColor: WiredTheme.of(context).accentAt(wash),
    semanticLabel: semanticLabel,
  );
}

/// One icon on a card of its own, in each of the styles it is drawn in.
class _FamilyCard extends StatelessWidget {
  const _FamilyCard(this.family, {required this.onOpen});

  /// The card's height, less its two lines of text.
  static const double chrome = 14 + 8 + _StyleButton.chrome + 8;

  /// The narrowest card with room for four style names side by side.
  static const double minWidth = 272;

  static const double nameSize = 16;
  static const double styleSize = 13;

  final _IconFamily family;

  /// Opens a closer look at one style.
  final ValueChanged<_IconStyle> onOpen;

  @override
  Widget build(BuildContext context) => ShowcasePanel(
    index: family.wash,
    padding: const EdgeInsets.fromLTRB(12, 14, 12, 8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            family.name,
            style: const TextStyle(
              fontSize: nameSize,
              fontWeight: FontWeight.bold,
              height: 1.3,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: Row(
            children: [
              for (final style in family.styles)
                Expanded(
                  child: _StyleButton(
                    style,
                    family: family,
                    // An icon drawn only one way has the card to itself.
                    alone: family.styles.length == 1,
                    onTap: () => onOpen(style),
                  ),
                ),
            ],
          ),
        ),
      ],
    ),
  );
}

/// One style of an icon, with its name under it.
class _StyleButton extends HookWidget {
  const _StyleButton(
    this.style, {
    required this.family,
    required this.alone,
    required this.onTap,
  });

  /// The button's height, less its line of text.
  static const double chrome = 8 + _iconSize + 6 + 8;

  static const double _iconSize = 40;

  final _IconStyle style;
  final _IconFamily family;

  /// Whether the icon has no other style, so it needs no name for this one.
  final bool alone;

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final lit = useState(false);
    return Semantics(
      button: true,
      label: '${family.name}, ${style.name}',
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
          child: Stack(
            children: [
              if (lit.value)
                Positioned.fill(
                  child: WiredCanvas(
                    painter: WiredRoundedRectangleBase(
                      borderRadius: BorderRadius.circular(12),
                      strokeWidth: theme.controlStrokeWidth,
                      borderColor: theme.borderColor,
                      fillColor: theme.fillColor,
                    ),
                    fillerType: RoughFilter.solidFiller,
                    seed: family.wash + 1,
                  ),
                ),
              Center(
                child: ExcludeSemantics(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 6,
                    children: [
                      _RoughIcon(
                        style.codePoint,
                        size: alone ? 1.4 * _iconSize : _iconSize,
                        wash: family.wash,
                      ),
                      if (!alone)
                        Text(
                          style.name,
                          style: TextStyle(
                            fontSize: _FamilyCard.styleSize,
                            height: 1.3,
                            color: theme.secondaryTextColor,
                          ),
                          maxLines: 1,
                          softWrap: false,
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One drawing of an icon: its identifier, such as `alarm_outlined`, the
/// name of its style, and its codepoint.
typedef _IconStyle = ({String id, String name, int codePoint});

/// An icon in every style it is drawn in, with the wash its card takes. The
/// wash stays the same when a search moves the card.
typedef _IconFamily = ({String name, int wash, List<_IconStyle> styles});

const Map<String, String> _styleNames = {
  'outlined': 'Outlined',
  'rounded': 'Rounded',
  'sharp': 'Sharp',
};

/// The catalogue by name, with an icon's styles together.
List<_IconFamily> _iconFamilies() {
  final styles = <String, List<_IconStyle>>{};
  for (final MapEntry(key: id, value: codePoint)
      in materialRoughFontCodePoints.entries) {
    final split = id.lastIndexOf('_');
    final style = _styleNames[id.substring(split + 1)];
    final icon = style == null || split < 0 ? id : id.substring(0, split);
    (styles[icon] ??= []).add(
      (id: id, name: style ?? 'Regular', codePoint: codePoint),
    );
  }
  const order = ['Regular', 'Outlined', 'Rounded', 'Sharp'];
  return [
    for (final (index, icon) in (styles.keys.toList()..sort()).indexed)
      (
        name: icon[0].toUpperCase() + icon.substring(1).replaceAll('_', ' '),
        wash: index % 6,
        styles: styles[icon]!
          ..sort(
            (a, b) => order.indexOf(a.name).compareTo(order.indexOf(b.name)),
          ),
      ),
  ];
}

/// [count] with a comma between its thousands.
String _grouped(int count) => '$count'.replaceAllMapped(
  RegExp(r'(\d)(?=(\d{3})+$)'),
  (digits) => '${digits[1]},',
);

/// Returns whether [query] matches the icon [identifier] or its raw
/// [codePoint] (with or without the `0x` prefix).
bool _matchesQuery(String identifier, int codePoint, String query) {
  if (identifier.toLowerCase().contains(query)) {
    return true;
  }

  final hexQuery = query.replaceFirst('0x', '');

  return hexQuery.isNotEmpty && codePoint.toRadixString(16).contains(hexQuery);
}

String _formatCodePoint(int codePoint) {
  final hex = codePoint.toRadixString(16);

  return '0x${hex.toUpperCase()}';
}
