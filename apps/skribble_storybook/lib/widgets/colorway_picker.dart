import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_storybook/components/component_showcase.dart';
import 'package:skribble_storybook/components/page_scene.dart';

/// Changes the storybook's colours: one postcard for each of skribble's
/// colourways, drawn in that colourway.
class ColorwayPicker extends HookWidget {
  /// Creates a picker that reports a colourway without owning any state.
  const ColorwayPicker({
    required this.value,
    required this.onChanged,
    super.key,
  });

  /// The colourway the storybook is wearing.
  final WiredColorway value;

  /// Called when a postcard is picked.
  final ValueChanged<WiredColorway> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final brightness = isNightTheme(theme) ? Brightness.dark : Brightness.light;
    Widget card(WiredColorway way, {required bool stamp}) => WiredTheme(
      data: WiredThemeData.colorway(
        way,
        brightness: brightness,
        roughnessLevel: theme.roughnessLevel,
      ).copyWith(font: theme.font),
      child: _ColorwayCard(
        key: ValueKey('colorway-${way.name}'),
        way: way,
        stamp: stamp,
        selected: way == value,
        onTap: () => onChanged(way),
      ),
    );
    return LayoutBuilder(
      builder: (context, box) {
        final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
        // A postcard each where every name has room beside its paints, and
        // stamps on a phone, so the page still gets to its widgets soon.
        final stamps = box.maxWidth < 5 * 124 * scale + 4 * 14;
        final gap = stamps ? 6.0 : 14.0;
        final columns = !stamps || box.maxWidth >= 5 * 56 * scale + 4 * gap
            ? 5
            : 3;
        final width = (box.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final way in WiredColorway.values)
              SizedBox(
                width: width,
                child: card(way, stamp: stamps),
              ),
          ],
        );
      },
    );
  }
}

/// How each colourway introduces itself.
({String name, PageScene scene}) _about(WiredColorway way) => switch (way) {
  WiredColorway.sunny => (name: 'Sunny', scene: PageScene.buttons),
  WiredColorway.berry => (name: 'Berry', scene: PageScene.layout),
  WiredColorway.ocean => (name: 'Ocean', scene: PageScene.glass),
  WiredColorway.citrus => (name: 'Citrus', scene: PageScene.feedback),
  WiredColorway.quiet => (name: 'Quiet', scene: PageScene.dataDisplay),
};

class _ColorwayCard extends HookWidget {
  const _ColorwayCard({
    required this.way,
    required this.stamp,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final WiredColorway way;

  /// Whether to draw it small: a bit of sky and grass, and the name.
  final bool stamp;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final focused = useState(false);
    final (:name, :scene) = _about(way);
    // On a phone the picture is a stamp, with the name in the open under it.
    final child = stamp
        ? Column(
            spacing: 6,
            children: [
              _Framed(
                seed: way.index + 1,
                selected: selected,
                sketched: focused.value,
                child: _Picture(
                  child: WiredMeadow(
                    height: 60,
                    groundHeight: 28,
                    seed: scene.seed,
                    sunPosition: .5,
                    clouds: false,
                    visitors: false,
                    borderRadius: BorderRadius.zero,
                  ),
                ),
              ),
              _Name(name, selected: selected, size: 14),
            ],
          )
        : _Framed(
            seed: way.index + 1,
            selected: selected,
            sketched: focused.value,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Picture(square: true, child: ScenePostcard(scene, height: 92)),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                  child: Row(
                    spacing: 5,
                    children: [
                      Expanded(
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: _Name(name, selected: selected, size: 16),
                        ),
                      ),
                      for (final paint in [
                        theme.markerColor,
                        theme.accentColor,
                        theme.activeColor,
                      ])
                        _Dab(paint),
                    ],
                  ),
                ),
              ],
            ),
          );
    return Semantics(
      container: true,
      button: true,
      inMutuallyExclusiveGroup: true,
      checked: selected,
      label: '$name colours',
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        onFocusChange: (value) => focused.value = value,
        child: child,
      ),
    );
  }
}

/// A sheet of paper around [child], whose outline is drawn over it and is
/// heavier once it is picked.
class _Framed extends StatelessWidget {
  const _Framed({
    required this.seed,
    required this.selected,
    required this.sketched,
    required this.child,
  });

  final int seed;
  final bool selected;

  /// Whether to fill the paper with pencil strokes, as a card does while the
  /// keyboard is on it.
  final bool sketched;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    return Stack(
      children: [
        WiredCard(
          height: null,
          color: theme.fillColor,
          fill: sketched,
          seed: seed,
          padding: EdgeInsets.zero,
          child: child,
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: WiredCanvas(
              painter: WiredRoundedRectangleBase(
                strokeWidth: selected || sketched
                    ? theme.strokeWidth
                    : theme.surfaceStrokeWidth,
                borderColor: selected || sketched
                    ? theme.borderColor
                    : theme.surfaceBorderColor(theme.fillColor),
              ),
              fillerType: RoughFilter.noFiller,
              seed: seed,
            ),
          ),
        ),
      ],
    );
  }
}

/// A picture under its frame's outline, wherever the hand wanders.
class _Picture extends StatelessWidget {
  const _Picture({required this.child, this.square = false});

  /// Whether the picture has square feet, for words to stand under.
  final bool square;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    const corner = Radius.circular(13.5);
    return Padding(
      padding: EdgeInsets.fromLTRB(2.5, 2.5, 2.5, square ? 0 : 2.5),
      child: ClipRRect(
        borderRadius: BorderRadius.vertical(
          top: corner,
          bottom: square ? Radius.zero : corner,
        ),
        child: child,
      ),
    );
  }
}

/// The colourway's name, under its own highlighter once it is picked.
class _Name extends StatelessWidget {
  const _Name(this.name, {required this.selected, required this.size});

  final String name;
  final bool selected;
  final double size;

  @override
  Widget build(BuildContext context) {
    final padding = EdgeInsets.symmetric(
      horizontal: size < 16 ? 4 : 6,
      vertical: 1,
    );
    final text = Text(
      name,
      style: TextStyle(fontSize: size, fontWeight: FontWeight.bold),
    );
    return selected
        ? WiredHighlight(padding: padding, child: text)
        : Padding(padding: padding, child: text);
  }
}

/// A dab of one of the colourway's paints.
class _Dab extends StatelessWidget {
  const _Dab(this.color);

  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    return SizedBox.square(
      dimension: 16,
      child: WiredCanvas(
        painter: WiredCircleBase(
          diameterRatio: .96,
          strokeWidth: theme.surfaceStrokeWidth,
          fillColor: color,
          borderColor: theme.surfaceBorderColor(color),
        ),
        fillerType: RoughFilter.solidFiller,
      ),
    );
  }
}
