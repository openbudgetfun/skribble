import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'motion/wired_motion.dart';
import 'wired_theme.dart';

/// Installs [WiredThemeData] for a widgets-only subtree.
///
/// This is the Material-free half of [WiredTheme]. It cascades the palette,
/// font, and motion policy to every descendant without depending on
/// `package:flutter/material.dart`, which makes it the theme boundary used by
/// `SkribbleApp`. It also sets the default text style (the theme's font and
/// `textColor`), the icon colour (`textColor`), and the caret and selection
/// colours for its subtree.
///
/// Use `WiredTheme` instead when the subtree also hosts Material widgets and
/// their `ThemeData` must stay in sync with the Skribble palette. A
/// [WiredThemeScope] nested inside a [WiredTheme] overrides the palette for
/// the subtree while leaving the surrounding Material theme untouched.
///
/// `WiredTheme.of(context)` finds both boundaries, so widgets do not need to
/// care which one is installed above them.
class WiredThemeScope extends HookWidget {
  /// Creates a theme boundary for a widgets-only subtree.
  const WiredThemeScope({super.key, required this.data, required this.child});

  /// The resolved theme for this subtree.
  final WiredThemeData data;

  /// The subtree that inherits this theme.
  final Widget child;

  /// Returns the nearest theme, or the playful default when none is installed.
  static WiredThemeData of(BuildContext context) =>
      maybeOf(context) ?? WiredThemeData.defaultTheme;

  /// Returns the nearest theme, or null when no boundary is installed.
  ///
  /// Prefer [of] unless you need to distinguish "no Skribble theme is
  /// installed" from "the default theme is installed".
  static WiredThemeData? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_WiredThemeScope>()?.data;

  /// Returns the theme of the page's own paper.
  ///
  /// A card or banner filled with a wash gives its content a theme from
  /// [WiredThemeData.inkOn], which on night paper swaps light ink for dark.
  /// What opens over the page, such as a menu or a dialog, is written on
  /// fresh paper instead, so it skips those themes and takes the nearest one
  /// that is not ink on a wash. A `WiredTheme` with another colourway round
  /// the same card is still followed.
  static WiredThemeData paperOf(BuildContext context) {
    final nearest = of(context);
    if (nearest.washInkColor == null) return nearest;
    var from = context;
    while (true) {
      final scope = from
          .getElementForInheritedWidgetOfExactType<_WiredThemeScope>();
      if (scope == null) return nearest;
      final data = (scope.widget as _WiredThemeScope).data;
      if (data.washInkColor == null) {
        context.dependOnInheritedElement(scope);
        return data;
      }
      Element? above;
      scope.visitAncestorElements((element) {
        above = element;
        return false;
      });
      if (above case final element?) {
        from = element;
      } else {
        return nearest;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return _WiredThemeScope(
      data: data,
      child: DefaultTextStyle.merge(
        // Qualified family, no package: a package here would also prefix any
        // fontFamilyFallback merged in below, hiding the app's own fonts.
        style: TextStyle(
          fontFamily: data.qualifiedFontFamily,
          fontFamilyFallback: data.fontFamilyFallback,
          color: data.textColor,
        ),
        // Icons follow the ink as text does. Without this, an icon with no
        // colour of its own is drawn in IconThemeData.fallback's black,
        // which vanishes on dark paper.
        child: IconTheme.merge(
          data: IconThemeData(color: data.textColor),
          // Selected words are washed with thin ink, which reads on paper and
          // on any card.
          child: DefaultSelectionStyle.merge(
            cursorColor: data.borderColor,
            selectionColor: data.textColor.withValues(alpha: .2),
            child: WiredMotion(enabled: data.motionEnabled, child: child),
          ),
        ),
      ),
    );
  }
}

class _WiredThemeScope extends InheritedTheme {
  const _WiredThemeScope({required this.data, required super.child});

  final WiredThemeData data;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      WiredThemeScope(data: data, child: child);

  @override
  bool updateShouldNotify(_WiredThemeScope oldWidget) => data != oldWidget.data;
}
