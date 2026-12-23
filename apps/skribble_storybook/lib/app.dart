import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_storybook/pages/buttons_page.dart';
import 'package:skribble_storybook/pages/charts_page.dart';
import 'package:skribble_storybook/pages/data_display_page.dart';
import 'package:skribble_storybook/pages/drawing_page.dart';
import 'package:skribble_storybook/pages/emoji_page.dart';
import 'package:skribble_storybook/pages/feedback_page.dart';
import 'package:skribble_storybook/pages/font_specimen_page.dart';
import 'package:skribble_storybook/pages/glass_page.dart';
import 'package:skribble_storybook/pages/home_page.dart';
import 'package:skribble_storybook/pages/inputs_page.dart';
import 'package:skribble_storybook/pages/layout_page.dart';
import 'package:skribble_storybook/pages/loading_page.dart';
import 'package:skribble_storybook/pages/maps_page.dart';
import 'package:skribble_storybook/pages/motion_page.dart';
import 'package:skribble_storybook/pages/navigation_page.dart';
import 'package:skribble_storybook/pages/promo_page.dart';
import 'package:skribble_storybook/pages/rough_icons_page.dart';
import 'package:skribble_storybook/pages/selection_page.dart';
import 'package:skribble_storybook/pages/skribble_icons_page.dart';
import 'package:skribble_storybook/pages/studio_page.dart';
import 'package:skribble_storybook/pages/variable_fonts_page.dart';
import 'package:skribble_storybook/widgets/roughness_picker.dart';

/// Root widget of the skribble storybook, which routes to every gallery page.
class SkribbleStorybookApp extends HookWidget {
  /// Creates the storybook app.
  const SkribbleStorybookApp({super.key});

  @override
  Widget build(BuildContext context) {
    final roughness = useState(WiredRoughness.playful);
    final font = useState(WiredFont.noto);
    final night = useState(false);
    final colorway = useState(WiredColorway.sunny);
    // skribble's own palettes, the same ones the docs and Figma kit use.
    WiredThemeData paper(Brightness brightness) => WiredThemeData.colorway(
      colorway.value,
      brightness: brightness,
      roughnessLevel: roughness.value,
    ).copyWith(font: font.value);

    return WiredMaterialApp(
      wiredTheme: paper(Brightness.light),
      darkWiredTheme: paper(Brightness.dark),
      themeMode: night.value ? ThemeMode.dark : ThemeMode.light,
      title: 'Skribble Storybook',
      initialRoute: const String.fromEnvironment(
        'STORYBOOK_ROUTE',
        defaultValue: '/',
      ),
      builder: (context, child) => DefaultTextStyle(
        style: Theme.of(context).textTheme.bodyMedium!,
        child: Column(
          // Paint the toolbar after the navigator so its route semantics do
          // not hide these app-wide controls from assistive technology.
          verticalDirection: VerticalDirection.up,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // The toolbar above already keeps clear of the status bar, so
            // the pages below must not inset for it a second time.
            Expanded(
              child: MediaQuery.removePadding(
                context: context,
                removeTop: true,
                child: child ?? const SizedBox.shrink(),
              ),
            ),
            WiredRoughnessPicker(
              value: roughness.value,
              onChanged: (value) => roughness.value = value,
              font: font.value,
              onFontChanged: (value) => font.value = value,
              night: night.value,
              onNightChanged: (value) => night.value = value,
            ),
          ],
        ),
      ),
      routes: {
        '/': (context) => ValueListenableBuilder(
          valueListenable: colorway,
          builder: (context, way, _) => HomePage(
            colorway: way,
            onColorwayChanged: (value) => colorway.value = value,
          ),
        ),
        '/motion': (context) => const WiredMotionPage(),
        '/drawing': (context) => const WiredDrawingPage(),
        '/loading': (context) => const WiredLoadingPage(),
        '/variable-fonts': (context) => const WiredVariableFontsPage(),
        '/studio': (context) => const WiredStudioPage.storybook(),
        '/buttons': (context) => const ButtonsPage(),
        '/inputs': (context) => const InputsPage(),
        '/navigation': (context) => const NavigationPage(),
        '/selection': (context) => const SelectionPage(),
        '/feedback': (context) => const FeedbackPage(),
        '/layout': (context) => const LayoutPage(),
        '/glass': (context) => const GlassPage(),
        '/maps': (context) => const MapsPage(),
        '/charts': (context) => const ChartsPage(),
        '/data-display': (context) => const DataDisplayPage(),
        '/rough-icons': (context) => const RoughIconsPage(),
        '/skribble-icons': (context) => const SkribbleIconsPage(),
        '/emoji': (context) => const EmojiPage(),
        '/font-specimen': (context) => const FontSpecimenPage(),
        '/promo': (context) => const PromoPage(),
      },
    );
  }
}
