import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_example/models/sketch_settings.dart';
import 'package:skribble_example/widgets/meadow_page.dart';
import 'package:skribble_example/widgets/panel_title.dart';
import 'package:skribble_example/widgets/sketch_notes_about.dart';
import 'package:skribble_example/widgets/tinted_card.dart';

/// How a setting's name is written, as a form's field labels are.
const _name = TextStyle(fontSize: 16, fontWeight: FontWeight.bold);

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
        // The back button's ink stands over the page's left edge.
        contentWidth: 728,
        leading: WiredIconButton(
          icon: Icons.arrow_back,
          onPressed: () => Navigator.pop(context),
          semanticLabel: 'Go back',
        ),
        title: const Text('Settings'),
      ),
      body: MeadowPage(
        maxWidth: 720,
        // Each section brings eight pixels of its own above it.
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
        seed: 5,
        children: [
          _Section(
            title: 'Appearance',
            // Not the sky that a switch fills with when it is on.
            wash: 0,
            doodle: current.night ? WiredDoodleKind.moon : WiredDoodleKind.sun,
            children: [
              WiredSwitchListTile(
                value: current.night,
                onChanged: (value) =>
                    settings.value = current.copyWith(night: value),
                title: const Text('Dark mode', style: _name),
                subtitle: Text(
                  current.night
                      ? 'White ink under the moon'
                      : 'Indigo ink in the sunshine',
                ),
                showDivider: false,
              ),
              const _Rule(),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Roughness', style: _name),
                        Text(
                          current.hand,
                          style: TextStyle(
                            fontSize: 16,
                            color: theme.secondaryTextColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'How much every line wobbles',
                      style: TextStyle(
                        color: theme.secondaryTextColor,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 16),
                    // The end of the track stands under the words.
                    _Outdent(
                      by: 5,
                      child: WiredSlider(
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
                    ),
                  ],
                ),
              ),
              const _Rule(above: 20),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Text size', style: _name),
                    const SizedBox(height: 12),
                    _Outdent(
                      by: 2,
                      child: WiredSegmentedButton<NoteTextSize>(
                        expanded: true,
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
            doodle: WiredDoodleKind.butterfly,
            children: [
              WiredListTile(
                leading: const WiredIcon(icon: Icons.info_outline, size: 22),
                title: const Text('About', style: _name),
                subtitle: const Text('Version $sketchNotesVersion'),
                showDivider: false,
                onTap: () => showSketchNotesAbout(context),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The line between two settings, with the same room on either side.
class _Rule extends StatelessWidget {
  const _Rule({this.above = 4});

  /// The room over it, which the setting above brings some of itself.
  final double above;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(14, above, 14, 14),
    child: const WiredDivider(),
  );
}

/// Lets a control's box reach [by] pixels past the words on both sides, so
/// its ink lines up with them.
class _Outdent extends StatelessWidget {
  const _Outdent({required this.by, required this.child});

  final double by;
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => Transform.translate(
      offset: Offset(
        Directionality.of(context) == TextDirection.rtl ? by : -by,
        0,
      ),
      child: OverflowBox(
        fit: OverflowBoxFit.deferToChild,
        alignment: AlignmentDirectional.centerStart,
        minWidth: box.maxWidth + by * 2,
        maxWidth: box.maxWidth + by * 2,
        child: child,
      ),
    ),
  );
}

/// A group of settings on a panel tinted with one of the theme's washes,
/// under its [PanelTitle].
class _Section extends HookWidget {
  const _Section({
    required this.title,
    required this.wash,
    required this.doodle,
    required this.children,
  });

  final String title;
  final int wash;
  final WiredDoodleKind doodle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TintedCard(
        wash: wash,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 14, end: 12),
              child: PanelTitle(title, wash: wash, doodle: doodle),
            ),
            const SizedBox(height: 4),
            ...children,
          ],
        ),
      ),
    );
  }
}
