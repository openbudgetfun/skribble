import 'package:flutter/material.dart';

import 'canvas/wired_canvas.dart';
import 'motion/wired_ink_response.dart';
import 'wired_base.dart';
import 'wired_button_base.dart';
import 'wired_focus_frame.dart';
import 'wired_scaffold.dart';
import 'wired_theme.dart';

/// A text button with a hand-drawn underline.
class WiredTextButton extends WiredButtonBase {
  /// Creates a text button. See [WiredButtonBase] for the shared parameters.
  const WiredTextButton({
    super.key,
    required super.child,
    super.onPressed,
    super.semanticLabel,
    super.inkInteraction,
  });

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final lettering = bareLettering(context);
    return WiredInkResponse(
      interaction: inkInteraction,
      builder: (context, states) => wiredButtonSemantics(
        label: semanticLabel,
        enabled: onPressed != null,
        labelChild: child,
        control: (label) => buildWiredElement(
          child: WiredBacking(
            gap: 0,
            enabled: onPressed != null,
            child: TextButton(
              statesController: states,
              style: wiredBareButtonStyle.merge(
                TextButton.styleFrom(
                  foregroundColor: theme.textColor,
                  disabledForegroundColor: theme.disabledTextColor,
                  // The same room around the label on every platform and at
                  // every text scale. (Material shrinks its own padding to
                  // nothing at large text scales and on desktop densities.)
                  padding: kWiredInkPadding,
                  visualDensity: VisualDensity.standard,
                ),
              ),
              onPressed: onPressed,
              // The underline sits a fixed gap under the label, inside the
              // tap target, so it stays close to the words at every text
              // scale without touching them.
              child: IntrinsicWidth(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // The same size and weight as every other button's label.
                    DefaultTextStyle.merge(
                      style: TextStyle(
                        fontFamily: lettering?.qualifiedFontFamily,
                        fontFamilyFallback: lettering?.fontFamilyFallback,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0,
                      ),
                      textAlign: TextAlign.center,
                      child: label,
                    ),
                    // The line keeps a little room at each end for its pen, so
                    // it starts that much early and still underlines the
                    // whole word.
                    SizedBox(
                      height: theme.inkExtent,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Positioned(
                            left: -4,
                            right: -4,
                            // Close under the letters, but clear of their tails.
                            top: 1.8,
                            bottom: -1.8,
                            child: IgnorePointer(
                              child: WiredCanvas(
                                painter: WiredLineBase(
                                  strokeWidth: theme.controlStrokeWidth,
                                  x1: 0,
                                  y1: 0,
                                  x2: double.infinity,
                                  y2: 0,
                                  borderColor: onPressed == null
                                      ? theme.disabledBorderColor
                                      : theme.controlBorderColor,
                                ),
                                fillerType: RoughFilter.noFiller,
                              ),
                            ),
                          ),
                        ],
                      ),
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
