import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// The smallest touch area, in logical pixels, that a padded control keeps
/// on each side.
///
/// 48 matches Android's and Material's minimum touch target and clears
/// Apple's 44 point minimum.
const double kWiredMinTapTarget = 48.0;

/// How much room a small control claims for taps.
///
/// Corresponds to Material's `MaterialTapTargetSize`.
enum WiredTapTargetSize {
  /// Pads the control out to at least [kWiredMinTapTarget] square. The
  /// drawing keeps its size and sits in the middle, and a tap anywhere in
  /// the padding counts as a tap on the control.
  padded,

  /// Claims only the drawing itself. Use it where something else already
  /// takes the tap, such as a list tile, or in a dense layout that gives
  /// each control its own large target.
  shrinkWrap,
}

/// Gives a small control a touch area of at least [minSize] without
/// changing how it draws.
///
/// The [child] keeps its own size and is centred in the padded area. A tap
/// anywhere in the padding is passed to the child's centre, so the child's
/// own gesture detector, focus, and semantics handle it. When [size] is
/// [WiredTapTargetSize.shrinkWrap], this widget lays out and hit-tests
/// exactly like its child.
///
/// `WiredSwitch`, `WiredCheckbox`, `WiredCupertinoSwitch`, and `WiredToggle`
/// use it. Wrap your own hand-drawn controls in it the same way:
///
/// ```dart
/// WiredTapTarget(
///   child: GestureDetector(
///     onTap: onTap,
///     child: const SkribbleIcon(data: SkribbleGlyphs.star, size: 20),
///   ),
/// )
/// ```
class WiredTapTarget extends SingleChildRenderObjectWidget {
  /// Pads [child] to at least [minSize] when [size] is
  /// [WiredTapTargetSize.padded].
  const WiredTapTarget({
    super.key,
    this.size = WiredTapTargetSize.padded,
    this.minSize = const Size.square(kWiredMinTapTarget),
    super.child,
  });

  /// Whether to pad the child or claim only its own area.
  final WiredTapTargetSize size;

  /// The smallest area the padded target claims. Defaults to
  /// [kWiredMinTapTarget] square.
  final Size minSize;

  Size get _effectiveMinSize =>
      size == WiredTapTargetSize.padded ? minSize : Size.zero;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderWiredTapTarget(_effectiveMinSize);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderObject renderObject,
  ) {
    (renderObject as _RenderWiredTapTarget).minSize = _effectiveMinSize;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<WiredTapTargetSize>('size', size))
      ..add(DiagnosticsProperty<Size>('minSize', minSize));
  }
}

class _RenderWiredTapTarget extends RenderShiftedBox {
  _RenderWiredTapTarget(this._minSize) : super(null);

  Size get minSize => _minSize;
  Size _minSize;
  set minSize(Size value) {
    if (_minSize == value) return;
    _minSize = value;
    markNeedsLayout();
  }

  @override
  double computeMinIntrinsicWidth(double height) => math.max(
    child?.getMinIntrinsicWidth(height) ?? 0,
    minSize.width,
  );

  @override
  double computeMaxIntrinsicWidth(double height) => math.max(
    child?.getMaxIntrinsicWidth(height) ?? 0,
    minSize.width,
  );

  @override
  double computeMinIntrinsicHeight(double width) => math.max(
    child?.getMinIntrinsicHeight(width) ?? 0,
    minSize.height,
  );

  @override
  double computeMaxIntrinsicHeight(double width) => math.max(
    child?.getMaxIntrinsicHeight(width) ?? 0,
    minSize.height,
  );

  Size _sizeFor(BoxConstraints constraints, Size? childSize) {
    final child = childSize ?? Size.zero;

    return constraints.constrain(
      Size(
        math.max(child.width, minSize.width),
        math.max(child.height, minSize.height),
      ),
    );
  }

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) => _sizeFor(
    constraints,
    child?.getDryLayout(constraints.loosen()),
  );

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = _sizeFor(constraints, null);
      return;
    }

    // Loosen so a tight parent stretches the target, not the drawing.
    child.layout(constraints.loosen(), parentUsesSize: true);
    size = _sizeFor(constraints, child.size);
    final childParentData = child.parentData! as BoxParentData;
    childParentData.offset = Alignment.center.alongOffset(
      size - child.size as Offset,
    );
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (!size.contains(position)) return false;
    if (super.hitTest(result, position: position)) return true;

    final child = this.child;
    if (child == null) return false;

    // A tap in the padding lands on the drawing's centre, so the control's
    // own detector takes it exactly as if the finger had hit the ink.
    final center = child.size.center(Offset.zero);

    return result.addWithRawTransform(
      transform: MatrixUtils.forceToPoint(center),
      position: center,
      hitTest: (result, position) => child.hitTest(result, position: center),
    );
  }
}
