import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'canvas/wired_canvas.dart';
import 'generated/skribble_glyphs.g.dart';
import 'wired_activatable.dart';
import 'wired_base.dart';
import 'wired_icon.dart';
import 'wired_tap_target.dart';
import 'wired_theme.dart';

/// A hand-drawn color picker with a grid of selectable color swatches.
///
/// Each swatch is rendered as a sketchy circle with hachure fill. Swatches
/// take keyboard focus, activate with Enter or Space, and are announced as
/// buttons named by their hex value, such as `Color #2196F3`, with their
/// selected state.
class WiredColorPicker extends HookWidget {
  /// The currently selected color.
  final Color selectedColor;

  /// Called when a color is selected.
  final ValueChanged<Color>? onColorChanged;

  /// The list of available colors.
  ///
  /// Defaults to the Material palette swatches, written as raw ARGB values so
  /// this file keeps a widgets-only import; the values match `Colors.red`,
  /// `Colors.pink`, and so on. A `MaterialColor` such as `Colors.blue` still
  /// compares equal to its entry because `Color` equality uses the resolved
  /// value.
  final List<Color> colors;

  /// Size of each color swatch.
  final double swatchSize;

  /// Spacing between swatches. A swatch answers taps in the half of it on
  /// each side, so the gaps between swatches aren't dead.
  final double spacing;

  /// The most swatches in a row. Narrower spaces wrap to fewer.
  final int crossAxisCount;

  /// Creates a hand-drawn colour picker.
  const WiredColorPicker({
    super.key,
    required this.selectedColor,
    required this.onColorChanged,
    this.colors = const [
      Color(0xFFF44336), // Colors.red
      Color(0xFFE91E63), // Colors.pink
      Color(0xFF9C27B0), // Colors.purple
      Color(0xFF673AB7), // Colors.deepPurple
      Color(0xFF3F51B5), // Colors.indigo
      Color(0xFF2196F3), // Colors.blue
      Color(0xFF03A9F4), // Colors.lightBlue
      Color(0xFF00BCD4), // Colors.cyan
      Color(0xFF009688), // Colors.teal
      Color(0xFF4CAF50), // Colors.green
      Color(0xFF8BC34A), // Colors.lightGreen
      Color(0xFFCDDC39), // Colors.lime
      Color(0xFFFFEB3B), // Colors.yellow
      Color(0xFFFFC107), // Colors.amber
      Color(0xFFFF9800), // Colors.orange
      Color(0xFFFF5722), // Colors.deepOrange
      Color(0xFF795548), // Colors.brown
      Color(0xFF9E9E9E), // Colors.grey
      Color(0xFF607D8B), // Colors.blueGrey
      Color(0xFF000000), // Colors.black
    ],
    this.swatchSize = 36,
    this.spacing = 8,
    this.crossAxisCount = 5,
  });

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final target = swatchSize + spacing;
    return buildWiredElement(
      child: Stack(
        children: [
          // Outer border
          Positioned.fill(
            child: WiredCanvas(
              painter: WiredRoundedRectangleBase(
                strokeWidth: theme.surfaceStrokeWidth,
                borderRadius: BorderRadius.circular(12),
                fillColor: theme.fillColor,
                borderColor: theme.surfaceBorderColor(),
              ),
              fillerType: RoughFilter.solidFiller,
            ),
          ),
          Padding(
            // Twelve round the swatches, less what their targets take.
            padding: EdgeInsets.all(math.max(0, 12 - spacing / 2)),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: crossAxisCount * target),
              child: Wrap(
                children: [
                  for (final color in colors)
                    _ColorSwatch(
                      color: color,
                      isSelected: color.toARGB32() == selectedColor.toARGB32(),
                      size: swatchSize,
                      target: target,
                      onTap: onColorChanged != null
                          ? () => onColorChanged!(color)
                          : null,
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ColorSwatch extends HookWidget {
  final Color color;
  final bool isSelected;
  final double size;
  final double target;
  final VoidCallback? onTap;

  const _ColorSwatch({
    required this.color,
    required this.isSelected,
    required this.size,
    required this.target,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final hex = (color.toARGB32() & 0xFFFFFF)
        .toRadixString(16)
        .padLeft(6, '0')
        .toUpperCase();
    return Semantics(
      container: true,
      button: true,
      selected: isSelected,
      label: 'Color #$hex',
      child: WiredTapTarget(
        minSize: Size.square(target),
        child: WiredActivatable(
          onActivate: onTap,
          ringRadius: size / 2,
          // Close round the swatch, so it stays clear of the next one.
          ringGap: 2,
          child: SizedBox(
            width: size,
            height: size,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Sketchy circle swatch
                WiredCanvas(
                  painter: WiredCircleBase(
                    fillColor: color,
                    strokeWidth: isSelected ? 3 : 1.5,
                    borderColor: theme.borderColor,
                  ),
                  fillerType: RoughFilter.solidFiller,
                ),
                // Check mark for selected
                if (isSelected)
                  WiredSvgIcon(
                    data: SkribbleGlyphs.check,
                    color: _contrastColor(color),
                    size: size * 0.5,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _contrastColor(Color color) {
    return color.computeLuminance() > 0.5
        ? const Color(0xFF000000)
        : const Color(0xFFFFFFFF);
  }
}
