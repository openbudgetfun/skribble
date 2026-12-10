import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:skribble/skribble.dart';

import 'package:skribble_example/models/sketch_settings.dart';
import 'package:skribble_example/pages/edit_page.dart';
import 'package:skribble_example/pages/home_page.dart';
import 'package:skribble_example/pages/settings_page.dart';

/// The pages of Sketch Notes by route name.
///
/// The edit page takes the note to edit as its route argument, or nothing
/// for a new note, and pops with the saved note.
final Map<String, WidgetBuilder> sketchNotesRoutes = {
  '/': (context) => const HomePage(),
  '/edit': (context) => const EditPage(),
  '/settings': (context) => const SettingsPage(),
};

/// Day paper: indigo ink on clean paper, in skribble's sunny colourway.
///
/// A [WiredThemeData] is the whole look of a skribble app: the ink, the
/// paper, the marker behind selections, the accent on the one loud action,
/// the washes that colour-code notes, and how rough every line is.
WiredThemeData dayPaper({required double roughness}) => WiredThemeData.colorway(
  WiredColorway.sunny,
).copyWith(roughness: roughness);

/// Night paper: paper ink on a deep indigo night, with the same washes
/// glowing on it.
WiredThemeData nightPaper({required double roughness}) =>
    WiredThemeData.colorway(
      WiredColorway.sunny,
      brightness: Brightness.dark,
    ).copyWith(roughness: roughness);

/// The root widget for the Sketch Notes app.
///
/// Holds the [SketchSettings] in a notifier that the settings page writes
/// through [SketchSettingsScope], and redraws the whole app when they
/// change: day or night paper, the roughness of the ink, and the text
/// size.
class SketchNotesApp extends HookWidget {
  /// Creates the Sketch Notes app.
  const SketchNotesApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = useValueNotifier(const SketchSettings());
    final current = useValueListenable(settings);

    return SketchSettingsScope(
      notifier: settings,
      // SkribbleApp is built on WidgetsApp, with no MaterialApp above it.
      // A few skribble widgets still wrap Material ones (WiredInput's text
      // field, the snack bar's ScaffoldMessenger), and WiredMaterialTheme
      // gives them the theme, localizations, and ancestors they need.
      child: SkribbleApp(
        title: 'Sketch Notes',
        wiredTheme: dayPaper(roughness: current.roughness),
        darkWiredTheme: nightPaper(roughness: current.roughness),
        // The app's own switch decides, rather than the system brightness.
        themeMode: current.night
            ? SkribbleThemeMode.dark
            : SkribbleThemeMode.light,
        builder: (context, child) => WiredMaterialTheme(
          child: NoteTextSizeScope(size: current.textSize, child: child!),
        ),
        routes: sketchNotesRoutes,
      ),
    );
  }
}

/// Applies a [NoteTextSize] on top of the reader's system text size.
///
/// skribble controls take their heights as minimums, so every button, field,
/// and tile grows with the text instead of clipping it.
class NoteTextSizeScope extends HookWidget {
  /// Scales the text below [child] by [size].
  const NoteTextSizeScope({required this.size, required this.child, super.key});

  /// How much larger or smaller to write.
  final NoteTextSize size;

  /// The app below this scope.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (size == NoteTextSize.medium) return child;
    final system = MediaQuery.textScalerOf(context);
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(
        // Multiply the reader's own text size rather than replacing it, so
        // the setting never undoes an accessibility preference. Body text
        // (14 pixels) sets the factor when the system scales nonlinearly.
        textScaler: TextScaler.linear(system.scale(14) / 14 * size.scale),
      ),
      child: child,
    );
  }
}
