import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:skribble/skribble.dart';

import 'package:skribble_example/models/sketch_settings.dart';
import 'package:skribble_example/widgets/sketch_notes_about.dart';

/// The settings page for the Sketch Notes app.
///
/// Demonstrates [WiredSwitchListTile], [WiredSlider],
/// [WiredSegmentedButton], [WiredDivider], and [showWiredAboutDialog] in a
/// settings layout. Every control writes through [SketchSettingsScope], so
/// the whole app redraws as you change it.
class SettingsPage extends HookWidget {
  /// Creates the settings page.
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = SketchSettingsScope.of(context);
    final current = useValueListenable(settings);
    final theme = WiredTheme.of(context);

    return WiredScaffold(
      appBar: WiredAppBar(
        leading: WiredIconButton(
          icon: Icons.arrow_back,
          size: 40,
          onPressed: () => Navigator.pop(context),
          semanticLabel: 'Go back',
        ),
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 32),
        children: [
          _Section(
            title: 'Appearance',
            wash: 1,
            children: [
              WiredSwitchListTile(
                value: current.night,
                onChanged: (value) =>
                    settings.value = current.copyWith(night: value),
                title: const Text('Dark mode'),
                subtitle: Text(
                  current.night
                      ? 'Paper ink on a deep indigo night'
                      : 'Indigo ink on clean paper',
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Roughness: ${current.roughness.toStringAsFixed(1)}',
                      style: TextStyle(color: theme.textColor, fontSize: 16),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Adjust the sketchiness of drawn elements',
                      style: TextStyle(
                        color: theme.disabledTextColor,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 8),
                    WiredSlider(
                      value: current.roughness,
                      min: 0.5,
                      max: 2.5,
                      semanticLabel: 'Roughness',
                      // Returning true lets the slider move to the new value.
                      onChanged: (value) {
                        settings.value = current.copyWith(roughness: value);
                        return true;
                      },
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Text size',
                      style: TextStyle(color: theme.textColor, fontSize: 16),
                    ),
                    const SizedBox(height: 8),
                    // Scrolls sideways rather than clipping the sizes when
                    // the system text is very large.
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: WiredSegmentedButton<NoteTextSize>(
                        segments: [
                          for (final size in NoteTextSize.values)
                            WiredButtonSegment(
                              value: size,
                              label: Text(size.label),
                            ),
                        ],
                        selected: {current.textSize},
                        onSelectionChanged: (selection) => settings.value =
                            current.copyWith(textSize: selection.single),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          _Section(
            title: 'Information',
            wash: 4,
            children: [
              WiredListTile(
                leading: const WiredIcon(icon: Icons.info_outline, size: 22),
                title: const Text('About'),
                subtitle: const Text('Version $sketchNotesVersion'),
                showDivider: false,
                onTap: () => showSketchNotesAbout(context),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (final (wash, kind) in const [
                (0, WiredDoodleKind.heart),
                (2, WiredDoodleKind.sparkle),
                (3, WiredDoodleKind.flower),
              ])
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: WiredDoodle(
                    kind: kind,
                    size: 44,
                    seed: wash + 2,
                    color: theme.borderColor,
                    fillColor: theme.accentAt(wash),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A group of settings on a panel tinted with one of the theme's washes,
/// headed by its title marked with the full wash.
class _Section extends HookWidget {
  const _Section({
    required this.title,
    required this.wash,
    required this.children,
  });

  final String title;
  final int wash;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    // On night paper the panel takes a night tint, which glows in the
    // wash's hue instead of greying, and the full wash goes in its outline.
    final night = theme.fillColor.computeLuminance() < 0.2;
    final card = WiredCard(
      height: 0,
      color: night
          ? WiredPalette.nightTint(theme.accentAt(wash), theme.fillColor)
          : theme.tintAt(wash, amount: 0.22),
      seed: wash + 1,
      padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
      child: WiredTheme(
        data: theme,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Semantics(
                // Its own node, so the heading is not merged into the card.
                container: true,
                header: true,
                child: WiredHighlight(
                  color: theme.accentAt(wash),
                  seed: wash,
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 4),
            ...children,
          ],
        ),
      ),
    );
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: night
              ? WiredTheme(
                  data: theme.copyWith(borderColor: theme.accentAt(wash)),
                  child: card,
                )
              : card,
        ),
      ),
    );
  }
}
