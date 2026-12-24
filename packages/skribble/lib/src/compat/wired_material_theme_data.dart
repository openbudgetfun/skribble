// COMPATIBILITY LAYER -- transitional, sanctioned Material/Cupertino import.
//
// See `wired_theme_interop.dart` and docs/site/content/core/material-bridge.md
// for why this directory is the one place allowed to import Material.

import 'package:flutter/material.dart';

import '../design_tokens.g.dart';
import '../wired_day_mark.dart';
import '../wired_menu_paper.dart';
import '../wired_paint.dart';
import '../wired_palette.dart';
import '../wired_tap_target.dart';
import '../wired_theme.dart';
import 'material_ink.dart';
import 'rough_input_border.dart';

/// Converts skribble's tokens into a Material theme.
///
/// `WiredMaterialApp` and `WiredMaterialTheme` install the result, so an app
/// that still has Material widgets in it gets them in skribble's ink, colours,
/// and shapes until it replaces them.
extension WiredMaterialThemeData on WiredThemeData {
  /// Whether the ink is lighter than the paper.
  Brightness get _brightness =>
      textColor.computeLuminance() > fillColor.computeLuminance()
      ? Brightness.dark
      : Brightness.light;

  /// Builds a Material [ColorScheme] from skribble theme colors.
  ///
  /// The [brightness] follows the paper unless it is given.
  ColorScheme toColorScheme({Brightness? brightness}) {
    final base = ColorScheme.fromSeed(
      seedColor: borderColor,
      brightness: brightness ?? _brightness,
      surface: fillColor,
    );

    return base.copyWith(
      primary: borderColor,
      onPrimary: onColor(borderColor),
      secondary: textColor,
      onSecondary: onColor(textColor),
      primaryContainer: markerColor,
      onPrimaryContainer: onMarkerColor,
      secondaryContainer: markerColor,
      onSecondaryContainer: onMarkerColor,
      tertiary: accentColor,
      onTertiary: onAccentColor,
      tertiaryContainer: accentColor,
      onTertiaryContainer: onAccentColor,
      surface: fillColor,
      onSurface: textColor,
      onSurfaceVariant: disabledTextColor,
      // Material tints these with the seed colour, which turned menus and
      // pickers lavender by day and pale grey behind white ink at night.
      surfaceDim: fillColor,
      surfaceBright: fillColor,
      surfaceContainerLowest: fillColor,
      surfaceContainerLow: fillColor,
      surfaceContainer: fillColor,
      surfaceContainerHigh: fillColor,
      surfaceContainerHighest: tintAt(1),
      inverseSurface: textColor,
      onInverseSurface: fillColor,
      inversePrimary: markerColor,
      error: errorColor,
      onError: _bestContrastingColor(errorColor),
      errorContainer: errorPaper,
      onErrorContainer: textColor,
      outline: borderColor.withValues(alpha: 0.7),
      outlineVariant: surfaceBorderColor(),
      surfaceTint: borderColor,
      shadow: borderColor.withValues(alpha: 0.12),
      scrim: scrimColor,
    );
  }

  /// Builds a Material [ThemeData] aligned with the active skribble palette.
  ///
  /// Material's own buttons, fields, chips, cards, menus, and dialogs take
  /// skribble's outlines, washes, and lettering. They keep Material's sizes and
  /// behaviour, so a screen can move to `Wired*` widgets one at a time. Use
  /// `copyWith` on the result to change a single component.
  ///
  /// The [brightness] follows the paper unless it is given.
  ThemeData toThemeData({
    Brightness? brightness,
    bool useMaterial3 = true,
    TextTheme? textTheme,
  }) {
    final light = brightness ?? _brightness;
    final colorScheme = toColorScheme(brightness: light);
    final baseTextTheme =
        textTheme ??
        ThemeData(brightness: light, useMaterial3: useMaterial3).textTheme;
    final themedTextTheme = baseTextTheme
        .apply(
          fontFamily: qualifiedFontFamily,
          fontFamilyFallback: fontFamilyFallback,
        )
        .apply(bodyColor: textColor, displayColor: textColor);

    return _Parts(this).dress(
      ThemeData(
        brightness: light,
        useMaterial3: useMaterial3,
        colorScheme: colorScheme,
        fontFamily: qualifiedFontFamily,
        fontFamilyFallback: fontFamilyFallback,
        scaffoldBackgroundColor: paperBackgroundColor,
        canvasColor: fillColor,
        dividerColor: surfaceBorderColor(),
        // The Noto hands are lettered with room of their own, so Material's
        // extra tracking would set them too loose to read as words.
        textTheme: fontPackage == null
            ? themedTextTheme
            : _withTracking(themedTextTheme, -.2),
        iconTheme: IconThemeData(color: textColor),
        primaryIconTheme: IconThemeData(color: colorScheme.onPrimary),
      ),
    );
  }
}

/// [theme] with [tracking] on every style that doesn't set its own.
TextTheme _withTracking(TextTheme theme, double tracking) {
  TextStyle track(TextStyle? style) => (style ?? const TextStyle()).copyWith(
    letterSpacing: style?.letterSpacing ?? tracking,
  );
  return TextTheme(
    displayLarge: track(theme.displayLarge),
    displayMedium: track(theme.displayMedium),
    displaySmall: track(theme.displaySmall),
    headlineLarge: track(theme.headlineLarge),
    headlineMedium: track(theme.headlineMedium),
    headlineSmall: track(theme.headlineSmall),
    titleLarge: track(theme.titleLarge),
    titleMedium: track(theme.titleMedium),
    titleSmall: track(theme.titleSmall),
    bodyLarge: track(theme.bodyLarge),
    bodyMedium: track(theme.bodyMedium),
    bodySmall: track(theme.bodySmall),
    labelLarge: track(theme.labelLarge),
    labelMedium: track(theme.labelMedium),
    labelSmall: track(theme.labelSmall),
  );
}

Color _bestContrastingColor(Color color) {
  return ThemeData.estimateBrightnessForColor(color) == Brightness.dark
      ? Colors.white
      : Colors.black;
}

typedef _States = Set<WidgetState>;

/// The component themes, drawn from one set of tokens.
class _Parts {
  _Parts(this.theme);

  final WiredThemeData theme;

  static const Color _clear = Color(0x00000000);
  static const double _pill = 999;

  BorderSide get _surfacePen => BorderSide(
    color: theme.surfaceBorderColor(),
    width: theme.surfaceStrokeWidth,
  );

  BorderSide get _controlPen => BorderSide(
    color: theme.controlBorderColor,
    width: theme.controlStrokeWidth,
  );

  BorderSide get _floatingPen =>
      BorderSide(color: theme.borderColor, width: theme.controlStrokeWidth);

  BorderSide get _fullPen =>
      BorderSide(color: theme.borderColor, width: theme.strokeWidth);

  MaterialInk _ink(
    double radius, {
    BorderSide side = BorderSide.none,
    EdgeInsets room = EdgeInsets.zero,
    bool flush = false,
    double shadow = 0,
    bool focused = false,
  }) => MaterialInk(
    side: side,
    borderRadius: BorderRadius.circular(radius),
    drawConfig: theme.drawConfig,
    room: room,
    flush: flush,
    shadow: shadow,
    ring: focused ? theme : null,
  );

  /// [fill], or bare paper, as it answers a pointer: half way to
  /// `pressedColor` under the mouse, and all the way while held.
  Color _answer(_States states, [Color? fill]) {
    final pressed = theme.pressedColor(fill);
    if (states.contains(WidgetState.pressed)) return pressed;
    if (states.contains(WidgetState.hovered)) {
      return WiredPalette.mix(pressed, fill ?? theme.fillColor, .5);
    }
    return fill ?? theme.fillColor;
  }

  static bool _off(_States states) => states.contains(WidgetState.disabled);
  static bool _picked(_States states) => states.contains(WidgetState.selected);
  static bool _focused(_States states) => states.contains(WidgetState.focused);

  Color _label(_States states, Color color) =>
      _off(states) ? theme.disabledTextColor : color;

  /// The part of a progress bar still to go.
  Color get _toGo =>
      WiredPalette.mix(theme.disabledBorderColor, theme.fillColor, .5);

  /// The marker laid thinly over the paper, behind a picked row.
  Color get _pickedPaper =>
      theme.textColor.computeLuminance() > theme.fillColor.computeLuminance()
      ? WiredPalette.nightTint(theme.markerColor, theme.fillColor)
      : WiredPalette.mix(theme.markerColor, theme.fillColor, .5);

  ThemeData dress(ThemeData base) {
    final text = base.textTheme;
    // A ThemeData's own text styles have no sizes until a widget reads them, so
    // every one used here is given Material's.
    final label = text.bodyMedium!.copyWith(fontSize: 14);
    final entry = text.bodyLarge!.copyWith(fontSize: 16);
    // Set as the words on a page are, a size up.
    final body = text.bodyMedium!.copyWith(
      fontSize: 16,
      height: 1.43,
      letterSpacing: text.bodyMedium!.letterSpacing ?? .25,
    );
    final strong = label.copyWith(fontWeight: FontWeight.bold);
    final title = text.titleLarge!.copyWith(
      fontSize: 20,
      fontWeight: FontWeight.bold,
    );
    final menuShape = wiredMenuShape(theme);
    final paperShape = wiredMenuShape(
      theme,
    ).copyWith(borderRadius: BorderRadius.circular(kSkribbleRadiusCard));

    return base.copyWith(
      appBarTheme: AppBarTheme(
        backgroundColor: theme.paperBackgroundColor,
        foregroundColor: theme.textColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        shadowColor: _clear,
        surfaceTintColor: _clear,
        titleTextStyle: title,
        shape: Border(bottom: _surfacePen),
      ),
      cardTheme: CardThemeData(
        color: theme.fillColor,
        elevation: 0,
        surfaceTintColor: _clear,
        margin: EdgeInsets.zero,
        shape: _ink(kSkribbleRadiusCard, side: _surfacePen),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: theme.fillColor,
        modalBarrierColor: theme.scrimColor,
        surfaceTintColor: _clear,
        elevation: 0,
        shape: paperShape,
        clipBehavior: Clip.antiAlias,
        dragHandleColor: theme.controlBorderColor,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: theme.fillColor,
        barrierColor: theme.scrimColor,
        surfaceTintColor: _clear,
        elevation: 0,
        shape: paperShape,
        titleTextStyle: title,
        contentTextStyle: body,
      ),
      dividerTheme: DividerThemeData(
        color: _surfacePen.color,
        thickness: _surfacePen.width,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: theme.fillColor,
        contentTextStyle: body,
        actionTextColor: theme.textColor,
        closeIconColor: theme.textColor,
        elevation: 0,
        behavior: SnackBarBehavior.floating,
        shape: paperShape,
      ),
      bannerTheme: MaterialBannerThemeData(
        backgroundColor: _pickedPaper,
        surfaceTintColor: _clear,
        shadowColor: _clear,
        dividerColor: _surfacePen.color,
        // A size down from the page, so a notice stays on one line.
        contentTextStyle: label.copyWith(
          height: 1.43,
          color: theme.onColor(_pickedPaper),
        ),
      ),
      inputDecorationTheme: _fields(text),
      filledButtonTheme: FilledButtonThemeData(
        style: _button(
          text,
          fill: theme.accentColor,
          side: _fullPen,
          weight: FontWeight.bold,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: _button(text, side: _controlPen, shadow: 3),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: _button(
          text,
          side: BorderSide(
            color: theme.outlinedButtonBorderColor,
            width: theme.controlStrokeWidth,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(style: _textButton(text)),
      iconButtonTheme: IconButtonThemeData(style: _iconButton()),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: theme.accentColor,
        foregroundColor: theme.onAccentColor,
        hoverColor: _answer({WidgetState.hovered}, theme.accentColor),
        focusColor: theme.accentColor,
        splashColor: theme.pressedColor(theme.accentColor),
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        disabledElevation: 0,
        shape: _ink(_pill, side: _fullPen),
        extendedTextStyle: body.copyWith(fontWeight: FontWeight.bold),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(style: _segments(text)),
      toggleButtonsTheme: ToggleButtonsThemeData(
        color: theme.idleLabelColor,
        selectedColor: theme.onMarkerColor,
        disabledColor: theme.disabledTextColor,
        fillColor: theme.markerColor,
        hoverColor: _answer({WidgetState.hovered}),
        splashColor: theme.pressedColor(),
        borderColor: _controlPen.color,
        selectedBorderColor: _controlPen.color,
        disabledBorderColor: theme.disabledBorderColor,
        borderWidth: _controlPen.width,
        borderRadius: BorderRadius.circular(8),
        textStyle: strong,
      ),
      chipTheme: _chips(label),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) => _off(states)
              ? _clear
              : _picked(states)
              ? theme.activeColor
              : theme.fillColor,
        ),
        checkColor: WidgetStateProperty.resolveWith(
          (states) => _label(states, theme.onActiveColor),
        ),
        side: WidgetStateBorderSide.resolveWith(_boxPen),
        shape: _ink(kSkribbleRadiusCheckbox, flush: true),
        overlayColor: _halo,
        splashRadius: 18,
      ),
      radioTheme: RadioThemeData(
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => _off(states)
              ? _clear
              : _picked(states)
              ? theme.activeColor
              : theme.fillColor,
        ),
        fillColor: WidgetStateProperty.resolveWith(
          (states) => _picked(states)
              ? _label(states, theme.onActiveColor)
              : _boxPen(states).color,
        ),
        side: WidgetStateBorderSide.resolveWith(_boxPen),
        overlayColor: _halo,
        splashRadius: 18,
      ),
      switchTheme: SwitchThemeData(
        trackColor: WidgetStateProperty.resolveWith(
          (states) => _off(states)
              ? _clear
              : _picked(states)
              ? theme.activeColor
              : theme.fillColor,
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (states) => _boxPen(states).color,
        ),
        trackOutlineWidth: WidgetStateProperty.resolveWith(
          (states) => _boxPen(states).width,
        ),
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => _off(states)
              ? theme.disabledTextColor
              : _picked(states)
              ? theme.onActiveColor
              : theme.controlBorderColor,
        ),
        overlayColor: _halo,
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: theme.activeColor,
        inactiveTrackColor: theme.controlBorderColor,
        disabledInactiveTrackColor: theme.disabledBorderColor,
        thumbColor: theme.fillColor,
        trackShape: MaterialTrack(theme),
        rangeTrackShape: MaterialRangeTrack(theme),
        thumbShape: MaterialThumb(theme),
        rangeThumbShape: MaterialRangeThumb(theme),
        tickMarkShape: SliderTickMarkShape.noTickMark,
        overlayColor: WidgetStateColor.resolveWith(
          (states) => _halo.resolve(states) ?? _clear,
        ),
        // As tall as a finger needs. Nothing is drawn there.
        overlayShape: const RoundSliderOverlayShape(
          overlayRadius: kWiredMinTapTarget / 2,
        ),
        valueIndicatorColor: theme.textColor,
        valueIndicatorTextStyle: strong.copyWith(color: theme.fillColor),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: theme.borderColor,
        // The part still to go is ink too, only fainter, so it never looks like
        // the part that is done.
        linearTrackColor: _toGo,
        circularTrackColor: _toGo,
        refreshBackgroundColor: theme.fillColor,
        linearMinHeight: 6,
        borderRadius: BorderRadius.circular(3),
        strokeCap: StrokeCap.round,
      ),
      listTileTheme: ListTileThemeData(
        iconColor: theme.textColor,
        subtitleTextStyle: label.copyWith(color: theme.secondaryTextColor),
        selectedColor: theme.onColor(_pickedPaper),
        selectedTileColor: _pickedPaper,
        // Clear of the outline of a card around the row.
        shape: _ink(kSkribbleRadiusInput, room: const EdgeInsets.all(5)),
      ),
      expansionTileTheme: ExpansionTileThemeData(
        iconColor: theme.textColor,
        collapsedIconColor: theme.textColor,
        textColor: theme.textColor,
        collapsedTextColor: theme.textColor,
        shape: Border(top: _surfacePen, bottom: _surfacePen),
        collapsedShape: const Border(),
      ),
      dataTableTheme: DataTableThemeData(
        headingTextStyle: strong,
        dataTextStyle: label,
        dividerThickness: _surfacePen.width,
        dataRowColor: WidgetStateProperty.resolveWith(
          (states) => _picked(states)
              ? _pickedPaper
              : states.contains(WidgetState.hovered)
              ? _answer(states)
              : null,
        ),
      ),
      tabBarTheme: TabBarThemeData(
        indicator: ShapeDecoration(
          color: theme.markerColor,
          shape: _ink(
            14,
            side: _fullPen,
            // The tabs' own room between labels is 16 pixels at each side.
            room: const EdgeInsets.symmetric(horizontal: -14, vertical: 5),
          ),
        ),
        indicatorSize: TabBarIndicatorSize.label,
        dividerColor: _surfacePen.color,
        dividerHeight: _surfacePen.width,
        labelColor: theme.onMarkerColor,
        labelStyle: strong,
        unselectedLabelColor: theme.secondaryTextColor,
        unselectedLabelStyle: label,
        overlayColor: const WidgetStatePropertyAll(_clear),
        splashFactory: NoSplash.splashFactory,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: theme.fillColor,
        surfaceTintColor: _clear,
        shadowColor: _clear,
        elevation: 0,
        indicatorColor: theme.markerColor,
        indicatorShape: _ink(_pill, side: _fullPen),
        iconTheme: WidgetStateProperty.resolveWith(_destinationIcon),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => (_picked(states) ? strong : label).copyWith(
            color: _label(states, theme.textColor),
          ),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: theme.fillColor,
        elevation: 0,
        indicatorColor: theme.markerColor,
        indicatorShape: _ink(_pill, side: _fullPen),
        selectedIconTheme: _destinationIcon({WidgetState.selected}),
        unselectedIconTheme: _destinationIcon({}),
        selectedLabelTextStyle: strong,
        unselectedLabelTextStyle: label,
      ),
      navigationDrawerTheme: NavigationDrawerThemeData(
        backgroundColor: theme.fillColor,
        surfaceTintColor: _clear,
        shadowColor: _clear,
        elevation: 0,
        indicatorColor: theme.markerColor,
        indicatorShape: _ink(_pill, side: _fullPen),
        iconTheme: WidgetStateProperty.resolveWith(_destinationIcon),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => (_picked(states) ? strong : label).copyWith(
            color: _picked(states)
                ? theme.onMarkerColor
                : _label(states, theme.textColor),
          ),
        ),
      ),
      drawerTheme: DrawerThemeData(
        backgroundColor: theme.fillColor,
        scrimColor: theme.scrimColor,
        surfaceTintColor: _clear,
        shadowColor: _clear,
        elevation: 0,
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: theme.fillColor,
        elevation: 0,
        selectedItemColor: theme.textColor,
        unselectedItemColor: theme.secondaryTextColor,
        selectedLabelStyle: strong,
        unselectedLabelStyle: label,
      ),
      bottomAppBarTheme: BottomAppBarThemeData(
        color: theme.fillColor,
        surfaceTintColor: _clear,
        shadowColor: _clear,
        elevation: 0,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: theme.fillColor,
        surfaceTintColor: _clear,
        shadowColor: _clear,
        elevation: 0,
        // The dividers between items run the menu's whole width.
        shape: _ink(kSkribbleRadiusInput, side: _floatingPen, flush: true),
        menuPadding: kWiredMenuPadding,
        iconColor: theme.textColor,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => body.copyWith(color: _label(states, theme.textColor)),
        ),
      ),
      menuTheme: MenuThemeData(style: _menu(menuShape)),
      menuBarTheme: MenuBarThemeData(
        style: _menu(_ink(kSkribbleRadiusButton, side: _controlPen)),
      ),
      menuButtonTheme: MenuButtonThemeData(
        style: ButtonStyle(
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => _label(states, theme.textColor),
          ),
          iconColor: WidgetStateProperty.resolveWith(
            (states) => _label(states, theme.textColor),
          ),
          textStyle: WidgetStatePropertyAll(body),
          overlayColor: const WidgetStatePropertyAll(_clear),
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => _focused(states) && !_off(states)
                ? _answer({...states, WidgetState.hovered})
                : _off(states)
                ? _clear
                : _answer(states),
          ),
        ),
      ),
      dropdownMenuTheme: DropdownMenuThemeData(
        textStyle: entry,
        menuStyle: _menu(menuShape),
      ),
      searchBarTheme: SearchBarThemeData(
        backgroundColor: WidgetStateProperty.resolveWith(_answer),
        surfaceTintColor: const WidgetStatePropertyAll(_clear),
        shadowColor: const WidgetStatePropertyAll(_clear),
        overlayColor: const WidgetStatePropertyAll(_clear),
        elevation: const WidgetStatePropertyAll(0),
        side: WidgetStatePropertyAll(_controlPen),
        shape: WidgetStateProperty.resolveWith(
          (states) => _ink(24, focused: _focused(states)),
        ),
        textStyle: WidgetStatePropertyAll(entry),
        hintStyle: WidgetStatePropertyAll(
          entry.copyWith(color: theme.disabledTextColor),
        ),
      ),
      searchViewTheme: SearchViewThemeData(
        backgroundColor: theme.fillColor,
        surfaceTintColor: _clear,
        elevation: 0,
        side: _floatingPen,
        shape: menuShape,
        dividerColor: _surfacePen.color,
        headerTextStyle: entry,
        headerHintStyle: entry.copyWith(
          color: theme.disabledTextColor,
        ),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: ShapeDecoration(
          color: theme.fillColor,
          shape: _ink(8, side: _floatingPen),
        ),
        textStyle: label,
        padding: kWiredInkPadding,
      ),
      badgeTheme: BadgeThemeData(
        backgroundColor: theme.accentColor,
        textColor: theme.onAccentColor,
        textStyle: strong.copyWith(fontSize: 13, height: 1.1),
        largeSize: 20,
        padding: const EdgeInsets.symmetric(horizontal: 6),
      ),
      datePickerTheme: _dates(text, paperShape, title, strong, label),
      timePickerTheme: _times(text, paperShape, label),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: theme.borderColor,
        selectionColor: theme.textColor.withValues(alpha: .2),
        selectionHandleColor: theme.borderColor,
      ),
    );
  }

  BorderSide _boxPen(_States states) => _off(states)
      ? BorderSide(color: theme.disabledTextColor, width: theme.strokeWidth)
      : _picked(states)
      ? _fullPen
      : _controlPen;

  /// The disc behind a small control: the active colour with the keyboard's
  /// focus, and soaked paper under a pointer.
  WidgetStateProperty<Color?> get _halo => WidgetStateProperty.resolveWith(
    (states) => _off(states)
        ? _clear
        : _focused(states)
        ? theme.activeColor
        : states.contains(WidgetState.pressed) ||
              states.contains(WidgetState.hovered)
        ? _answer(states)
        : null,
  );

  IconThemeData _destinationIcon(_States states) => IconThemeData(
    size: 24,
    color: _picked(states)
        ? theme.onMarkerColor
        : _label(states, theme.textColor),
  );

  ButtonStyle _button(
    TextTheme text, {
    Color? fill,
    required BorderSide side,
    double shadow = 0,
    FontWeight weight = FontWeight.w500,
  }) => ButtonStyle(
    // Switched off, a button keeps its outline and lets the page through.
    backgroundColor: WidgetStateProperty.resolveWith(
      (states) => _off(states) ? _clear : _answer(states, fill),
    ),
    foregroundColor: WidgetStateProperty.resolveWith(
      (states) => _label(
        states,
        fill == null ? theme.textColor : theme.onColor(fill),
      ),
    ),
    iconColor: WidgetStateProperty.resolveWith(
      (states) => _label(
        states,
        fill == null ? theme.textColor : theme.onColor(fill),
      ),
    ),
    side: WidgetStateProperty.resolveWith(
      (states) => _off(states)
          ? BorderSide(color: theme.disabledBorderColor, width: side.width)
          : side,
    ),
    shape: WidgetStateProperty.resolveWith(
      (states) => _ink(
        kSkribbleRadiusButton,
        shadow: _off(states) ? 0 : shadow,
        focused: _focused(states),
      ),
    ),
    textStyle: WidgetStatePropertyAll(
      text.labelLarge!.copyWith(
        fontSize: 16,
        fontWeight: weight,
        letterSpacing: 0,
      ),
    ),
    padding: const WidgetStatePropertyAll(kWiredButtonPadding),
    minimumSize: const WidgetStatePropertyAll(Size(64, kWiredButtonHeight)),
    visualDensity: VisualDensity.standard,
    elevation: const WidgetStatePropertyAll(0),
    shadowColor: const WidgetStatePropertyAll(_clear),
    surfaceTintColor: const WidgetStatePropertyAll(_clear),
    overlayColor: const WidgetStatePropertyAll(_clear),
    splashFactory: NoSplash.splashFactory,
  );

  ButtonStyle _textButton(TextTheme text) {
    // The padding alone sets the height, so the line stays as close to the
    // label at every text size.
    const room = 11.0;
    return ButtonStyle(
      backgroundColor: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.hovered) ||
                states.contains(WidgetState.pressed)
            ? _answer(states)
            : _clear,
      ),
      foregroundColor: WidgetStateProperty.resolveWith(
        (states) => _label(states, theme.textColor),
      ),
      iconColor: WidgetStateProperty.resolveWith(
        (states) => _label(states, theme.textColor),
      ),
      shape: WidgetStateProperty.resolveWith(
        (states) => MaterialUnderline(
          line: _off(states)
              ? BorderSide(
                  color: theme.disabledBorderColor,
                  width: _controlPen.width,
                )
              : _controlPen,
          rise: room - 2,
          indent: 8,
          radius: kSkribbleRadiusButton,
          drawConfig: theme.drawConfig,
          ring: _focused(states) ? theme : null,
        ),
      ),
      textStyle: WidgetStatePropertyAll(
        text.labelLarge!.copyWith(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          letterSpacing: 0,
        ),
      ),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 12, vertical: room),
      ),
      minimumSize: const WidgetStatePropertyAll(Size(0, kWiredButtonHeight)),
      visualDensity: VisualDensity.standard,
      overlayColor: const WidgetStatePropertyAll(_clear),
      splashFactory: NoSplash.splashFactory,
    );
  }

  ButtonStyle _iconButton() => ButtonStyle(
    // Flutter puts the surrounding icon colour ahead of a button's own, so the
    // page's ink would reach a filled icon button, which is ink itself, and
    // hide its icon. Null leaves the colour to each kind of button.
    foregroundColor: WidgetStateProperty.resolveWith((_) => null),
    // A plain one is then Material's muted ink. It takes the ink of whatever it
    // lies on instead, such as a coloured card's.
    foregroundBuilder: (context, _, icon) {
      final around = IconTheme.of(context).color;
      return Builder(
        builder: (context) =>
            IconTheme.of(context).color == theme.disabledTextColor
            ? IconTheme.merge(
                data: IconThemeData(color: around),
                child: icon!,
              )
            : icon!,
      );
    },
    shape: WidgetStateProperty.resolveWith(
      (states) => _ink(_pill, focused: _focused(states)),
    ),
  );

  ButtonStyle _segments(TextTheme text) => ButtonStyle(
    backgroundColor: WidgetStateProperty.resolveWith(
      (states) => _off(states)
          ? _clear
          : _answer(states, _picked(states) ? theme.markerColor : null),
    ),
    foregroundColor: WidgetStateProperty.resolveWith(
      (states) => _label(
        states,
        _picked(states) ? theme.onMarkerColor : theme.idleLabelColor,
      ),
    ),
    iconColor: WidgetStateProperty.resolveWith(
      (states) => _label(
        states,
        _picked(states) ? theme.onMarkerColor : theme.idleLabelColor,
      ),
    ),
    side: WidgetStateProperty.resolveWith(
      (states) => _off(states)
          ? BorderSide(
              color: theme.disabledBorderColor,
              width: _controlPen.width,
            )
          : _controlPen,
    ),
    shape: WidgetStatePropertyAll(_ink(8, flush: true)),
    textStyle: WidgetStateProperty.resolveWith(
      (states) => text.labelLarge!.copyWith(
        fontSize: 14,
        letterSpacing: 0,
        fontWeight: _picked(states) ? FontWeight.bold : FontWeight.w500,
      ),
    ),
    overlayColor: const WidgetStatePropertyAll(_clear),
    splashFactory: NoSplash.splashFactory,
  );

  ChipThemeData _chips(TextStyle label) => ChipThemeData(
    color: WidgetStateProperty.resolveWith(
      (states) => _off(states)
          ? (_picked(states) ? theme.fillColor : _clear)
          : _answer(states, _picked(states) ? theme.markerColor : null),
    ),
    side: WidgetStateBorderSide.resolveWith(
      (states) => _off(states)
          ? BorderSide(
              color: theme.disabledBorderColor,
              width: _controlPen.width,
            )
          : _picked(states)
          ? _fullPen
          : _controlPen,
    ),
    shape: WidgetStateOutlinedBorder.resolveWith(
      (states) => _ink(kWiredChipHeight / 2, focused: _focused(states)),
    ),
    labelStyle: label.copyWith(
      color: WidgetStateColor.resolveWith(
        (states) => _label(
          states,
          _picked(states) ? theme.onMarkerColor : theme.idleLabelColor,
        ),
      ),
    ),
    checkmarkColor: theme.onMarkerColor,
    deleteIconColor: theme.textColor,
    iconTheme: IconThemeData(color: theme.textColor, size: 18),
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
    elevation: 0,
    pressElevation: 0,
    shadowColor: _clear,
    selectedShadowColor: _clear,
    surfaceTintColor: _clear,
  );

  MenuStyle _menu(OutlinedBorder shape) => MenuStyle(
    backgroundColor: WidgetStatePropertyAll(theme.fillColor),
    surfaceTintColor: const WidgetStatePropertyAll(_clear),
    shadowColor: const WidgetStatePropertyAll(_clear),
    elevation: const WidgetStatePropertyAll(0),
    padding: const WidgetStatePropertyAll(kWiredMenuPadding),
    shape: WidgetStatePropertyAll(shape),
  );

  InputDecorationThemeData _fields(TextTheme text) {
    RoughInputBorder line(BorderSide side) => RoughInputBorder(
      borderRadius: BorderRadius.circular(kSkribbleRadiusInput),
      borderSide: side,
      drawConfig: theme.drawConfig,
    );
    RoughInputBorder ringed(BorderSide side) => FocusedInputBorder(
      borderRadius: BorderRadius.circular(kSkribbleRadiusInput),
      borderSide: side,
      drawConfig: theme.drawConfig,
      ring: theme,
    );
    final wrong = BorderSide(color: theme.errorColor, width: _controlPen.width);

    return InputDecorationThemeData(
      filled: true,
      fillColor: WidgetStateColor.resolveWith(
        (states) => _off(states)
            ? _clear
            : states.contains(WidgetState.error)
            ? theme.errorPaper
            : theme.fillColor,
      ),
      hoverColor: _answer({WidgetState.hovered}),
      // As tall as a WiredInput. A label moves inside the field, over the
      // text, and makes it taller.
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      // Labels and hints in the theme's secondary ink, which keeps 4.5:1
      // on the paper in light and dark themes.
      labelStyle: TextStyle(color: theme.disabledTextColor),
      hintStyle: TextStyle(color: theme.disabledTextColor),
      helperStyle: text.bodySmall!.copyWith(
        fontSize: 13,
        color: theme.secondaryTextColor,
      ),
      errorStyle: text.bodySmall!.copyWith(
        fontSize: 13,
        color: theme.errorColor,
      ),
      floatingLabelStyle: TextStyle(color: theme.textColor),
      prefixIconColor: theme.textColor,
      suffixIconColor: theme.textColor,
      border: line(_controlPen),
      enabledBorder: line(_controlPen),
      disabledBorder: line(
        BorderSide(color: theme.disabledBorderColor, width: _controlPen.width),
      ),
      focusedBorder: ringed(_controlPen),
      errorBorder: line(wrong),
      focusedErrorBorder: ringed(wrong),
    );
  }

  DatePickerThemeData _dates(
    TextTheme text,
    OutlinedBorder shape,
    TextStyle title,
    TextStyle strong,
    TextStyle label,
  ) {
    WidgetStateProperty<Color?> number({Color? idle}) =>
        WidgetStateProperty.resolveWith(
          (states) => _picked(states)
              ? theme.onMarkerColor
              : _label(states, idle ?? theme.textColor),
        );
    WidgetStateProperty<Color?> paper() => WidgetStateProperty.resolveWith(
      (states) => _picked(states)
          ? theme.markerColor
          : states.contains(WidgetState.hovered) ||
                states.contains(WidgetState.pressed) ||
                _focused(states)
          ? _answer({...states, WidgetState.hovered})
          : _clear,
    );
    final mark = WidgetStateProperty.resolveWith<OutlinedBorder?>(
      (states) => WiredDayMark(
        ring: _picked(states)
            ? BorderSide(color: theme.borderColor, width: _controlPen.width)
            : BorderSide.none,
      ),
    );

    return DatePickerThemeData(
      backgroundColor: theme.fillColor,
      surfaceTintColor: _clear,
      shadowColor: _clear,
      elevation: 0,
      shape: shape,
      headerForegroundColor: theme.textColor,
      headerHeadlineStyle: title.copyWith(fontSize: 24),
      headerHelpStyle: label,
      weekdayStyle: strong,
      dayStyle: label,
      dayForegroundColor: number(),
      dayBackgroundColor: paper(),
      dayOverlayColor: const WidgetStatePropertyAll(_clear),
      dayShape: mark,
      todayForegroundColor: number(),
      todayBackgroundColor: paper(),
      todayBorder: BorderSide(color: theme.borderColor, width: 2),
      yearStyle: label,
      yearForegroundColor: number(),
      yearBackgroundColor: paper(),
      yearOverlayColor: const WidgetStatePropertyAll(_clear),
      rangePickerBackgroundColor: theme.fillColor,
      rangePickerSurfaceTintColor: _clear,
      rangePickerShadowColor: _clear,
      rangePickerElevation: 0,
      rangeSelectionBackgroundColor: _pickedPaper,
      dividerColor: _surfacePen.color,
      subHeaderForegroundColor: theme.textColor,
    );
  }

  TimePickerThemeData _times(
    TextTheme text,
    OutlinedBorder shape,
    TextStyle label,
  ) {
    Color paper(_States states) =>
        _picked(states) ? theme.markerColor : theme.fillColor;
    Color ink(_States states) =>
        _picked(states) ? theme.onMarkerColor : theme.textColor;
    final sky = theme.tintAt(1);

    return TimePickerThemeData(
      backgroundColor: theme.fillColor,
      elevation: 0,
      shape: shape,
      helpTextStyle: label,
      hourMinuteColor: WidgetStateColor.resolveWith(paper),
      hourMinuteTextColor: WidgetStateColor.resolveWith(ink),
      hourMinuteShape: _ink(kSkribbleRadiusInput, side: _controlPen),
      dayPeriodColor: WidgetStateColor.resolveWith(paper),
      dayPeriodTextColor: WidgetStateColor.resolveWith(ink),
      dayPeriodBorderSide: _controlPen,
      dayPeriodShape: _ink(8, side: _controlPen),
      dialBackgroundColor: sky,
      // Ink, like the hands of WiredTimePicker's clock.
      dialHandColor: theme.borderColor,
      dialTextColor: WidgetStateColor.resolveWith(
        (states) => theme.onColor(_picked(states) ? theme.borderColor : sky),
      ),
      entryModeIconColor: theme.textColor,
      timeSelectorSeparatorColor: WidgetStatePropertyAll(theme.textColor),
    );
  }
}
