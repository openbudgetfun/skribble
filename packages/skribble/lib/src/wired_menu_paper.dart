import 'package:flutter/widgets.dart';

import 'design_tokens.g.dart';
import 'rough/rough_border.dart';
import 'wired_theme.dart';

/// The hand-drawn edge every open menu shares: the theme's surface pen around
/// rounded corners.
RoughOutlinedBorder wiredMenuShape(WiredThemeData theme) => RoughOutlinedBorder(
  side: BorderSide(
    color: theme.surfaceBorderColor(),
    width: theme.surfaceStrokeWidth,
  ),
  borderRadius: const BorderRadius.all(Radius.circular(kSkribbleRadiusInput)),
  drawConfig: theme.drawConfig,
);

/// The space above the first item of an open menu and below its last.
const EdgeInsets kWiredMenuPadding = EdgeInsets.symmetric(vertical: 6);
