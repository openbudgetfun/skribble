import 'package:flutter/widgets.dart';

import 'design_tokens.g.dart';
import 'rough/rough_border.dart';
import 'wired_theme.dart';

/// The hand-drawn edge every open menu shares: the control pen in full ink
/// around rounded corners, as on every sheet that floats over the page.
RoughOutlinedBorder wiredMenuShape(WiredThemeData theme) => RoughOutlinedBorder(
  side: BorderSide(
    color: theme.borderColor,
    width: theme.controlStrokeWidth,
  ),
  borderRadius: const BorderRadius.all(Radius.circular(kSkribbleRadiusInput)),
  drawConfig: theme.drawConfig,
);

/// The space above the first item of an open menu and below its last.
const EdgeInsets kWiredMenuPadding = EdgeInsets.symmetric(vertical: 6);
