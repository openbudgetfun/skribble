import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'canvas/wired_canvas.dart';
import 'wired_base.dart';
import 'wired_theme.dart';

/// A drawer of the theme's paper with a hand-drawn border on the right edge.
class WiredDrawer extends HookWidget {
  /// The drawer's content, usually a list of navigation items.
  final Widget child;

  /// The width of the drawer, in logical pixels. Defaults to 304.
  final double width;

  /// Creates a drawer with a hand-drawn right edge.
  const WiredDrawer({super.key, required this.child, this.width = 304.0});

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    return Drawer(
      width: width,
      backgroundColor: theme.fillColor,
      child: Stack(
        children: [
          Positioned(
            right: 0,
            top: 0,
            bottom: 0,
            child: SizedBox(
              width: theme.inkExtent,
              child: WiredCanvas(
                painter: WiredLineBase(
                  x1: 0,
                  y1: 0,
                  x2: 0,
                  y2: double.infinity,
                  strokeWidth: theme.surfaceStrokeWidth,
                  borderColor: theme.surfaceBorderColor(),
                ),
                fillerType: RoughFilter.noFiller,
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}
