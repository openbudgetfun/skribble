import 'dart:math' as math;

import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'canvas/wired_canvas.dart';
import 'wired_base.dart';
import 'wired_picker_band.dart';
import 'wired_theme.dart';

/// A hand-drawn picker wheel, corresponding to Flutter's [CupertinoPicker].
///
/// Wraps [CupertinoPicker] with a sketchy border and selection highlight.
/// Supports mouse dragging as well as the surrounding scroll policy's input
/// devices. Labels use the Wired theme's font family and roughness variant;
/// explicit text styles on children still take precedence.
class WiredCupertinoPicker extends HookWidget {
  /// The list of items to display in the picker.
  final List<Widget> children;

  /// Called when the selected item changes.
  final ValueChanged<int> onSelectedItemChanged;

  /// Height of each item in the picker.
  final double itemExtent;

  /// Total height of the picker widget.
  final double height;

  /// Initial selected item index.
  final int initialItem;

  /// Creates a hand-drawn picker wheel.
  const WiredCupertinoPicker({
    super.key,
    required this.children,
    required this.onSelectedItemChanged,
    this.itemExtent = 40,
    this.height = 200,
    this.initialItem = 0,
  });

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final controller = useMemoized(
      () => FixedExtentScrollController(initialItem: initialItem),
    );

    // The row on the marker takes the marker's own ink.
    final selected = useState(initialItem);

    useEffect(() => controller.dispose, [controller]);

    // The paper goes under the wheel and the ink over it, so the rows fade
    // out before they reach the line.
    Widget frame({required bool filled}) => WiredCanvas(
      painter: WiredRoundedRectangleBase(
        strokeWidth: theme.surfaceStrokeWidth,
        borderRadius: BorderRadius.circular(12),
        fillColor: theme.fillColor,
        borderColor: theme.surfaceBorderColor(),
      ),
      fillerType: filled ? RoughFilter.solidFiller : RoughFilter.noFiller,
    );

    // How many rows fit whole on either side of the middle one. Whatever is
    // left over fades out instead of being cut by the frame.
    final whole = math.max(0, ((height / itemExtent - 1) / 2).floor());

    return buildWiredElement(
      child: SizedBox(
        height: height,
        child: Stack(
          children: [
            Positioned.fill(child: frame(filled: true)),
            Center(child: WiredPickerBand(itemExtent: itemExtent)),
            // Rows have a fixed height, so the wheel holds its text at the
            // size it was designed for, as iOS pickers do.
            ClipRRect(
              clipper: const WiredPickerWindow(),
              child: MediaQuery.withNoTextScaling(
                child: ScrollConfiguration(
                  behavior: ScrollConfiguration.of(context).copyWith(
                    dragDevices: {
                      ...ScrollConfiguration.of(context).dragDevices,
                      PointerDeviceKind.mouse,
                    },
                  ),
                  child: WiredPickerInk(
                    child: CupertinoPicker(
                      scrollController: controller,
                      itemExtent: itemExtent,
                      // A shallower wheel than Cupertino's, so the outer rows
                      // keep the shape of their letters.
                      diameterRatio: 4,
                      squeeze: 1,
                      onSelectedItemChanged: (index) {
                        selected.value = index;
                        onSelectedItemChanged(index);
                      },
                      selectionOverlay: const SizedBox.shrink(),
                      backgroundColor: const Color(0x00000000),
                      children: [
                        for (final (i, child) in children.indexed)
                          Center(
                            child: DefaultTextStyle.merge(
                              style: TextStyle(
                                color: i == selected.value
                                    ? theme.onMarkerColor
                                    : theme.textColor,
                                fontSize: 18,
                                // Qualify the family without inheriting a package
                                // prefix into a child's explicit custom font.
                                fontFamily: theme.qualifiedFontFamily,
                                fontFamilyFallback: theme.fontFamilyFallback,
                              ),
                              child: child,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: WiredPickerFade(
                clear: (whole + .4) * itemExtent,
                gone: (whole + .75) * itemExtent,
              ),
            ),
            Positioned.fill(child: IgnorePointer(child: frame(filled: false))),
          ],
        ),
      ),
    );
  }
}
