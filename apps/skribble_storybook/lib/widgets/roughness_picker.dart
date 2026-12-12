import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:skribble/skribble.dart';

/// Changes the storybook's app-wide ink, typeface, and paper.
class WiredRoughnessPicker extends HookWidget {
  /// Creates a picker that reports a level without owning application state.
  const WiredRoughnessPicker({
    required this.value,
    required this.onChanged,
    this.font = WiredFont.notoSketch,
    this.onFontChanged,
    this.night = false,
    this.onNightChanged,
    super.key,
  });

  /// The currently active level.
  final WiredRoughness value;

  /// Called when a level is selected.
  final ValueChanged<WiredRoughness> onChanged;

  /// The bundled font family used throughout the storybook.
  final WiredFont font;

  /// Called when a different bundled font is selected.
  final ValueChanged<WiredFont>? onFontChanged;

  /// Whether the storybook is drawn on night paper.
  final bool night;

  /// Called when day or night paper is chosen.
  final ValueChanged<bool>? onNightChanged;

  @override
  Widget build(BuildContext context) {
    final expanded = useState(false);
    final theme = WiredTheme.of(context);
    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    final ink = [
      for (final level in WiredRoughness.values)
        WiredChoiceChip(
          key: ValueKey('roughness-${level.name}'),
          selected: level == value,
          semanticLabel: _label(level),
          onSelected: (_) => onChanged(level),
          label: Text(_label(level)),
        ),
    ];
    final type = [
      if (onFontChanged case final change?)
        for (final family in WiredFont.values)
          WiredChoiceChip(
            key: ValueKey('font-${family.name}'),
            label: Text(_fontLabel(family)),
            selected: family == font,
            onSelected: (_) => change(family),
          ),
    ];
    final paper = [
      if (onNightChanged case final change?)
        for (final (dark, label) in const [(false, 'Day'), (true, 'Night')])
          WiredChoiceChip(
            key: ValueKey('paper-$label'),
            label: Text(label),
            selected: dark == night,
            onSelected: (_) => change(dark),
          ),
    ];

    Widget disclosure({required bool showSummary}) {
      final summary = [
        _label(value),
        if (type.isNotEmpty) _fontLabel(font),
      ].join(' · ');
      return MergeSemantics(
        key: const ValueKey('appearance-toggle'),
        child: Semantics(
          expanded: expanded.value,
          value: summary,
          child: WiredTextButton(
            semanticLabel: type.isEmpty ? 'Ink style' : 'Ink and typeface',
            onPressed: () => expanded.value = !expanded.value,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      WiredFitText(
                        type.isEmpty ? 'Ink' : 'Ink & type',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (showSummary)
                        WiredFitText(
                          summary,
                          style: const TextStyle(fontSize: 13),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                WiredSvgIcon(
                  data: expanded.value
                      ? SkribbleGlyphs.chevronUp
                      : SkribbleGlyphs.chevronDown,
                  color: theme.textColor,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      );
    }

    Widget buildBar(BuildContext context, BoxConstraints constraints) {
      final width = constraints.maxWidth / scale;
      final standalone = type.isEmpty && paper.isEmpty;
      if (standalone || width >= 1120) {
        return Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 28,
          children: [
            _group('Ink style', ink, stacked: width < 480),
            if (type.isNotEmpty) _group('Typeface', type),
            if (paper.isNotEmpty) _group('Paper', paper),
          ],
        );
      }

      final stacked = width < 280;
      final papers = Wrap(spacing: 6, children: paper);
      // Keep the disclosure and paper switches in place while the
      // choices below them wrap or scroll within the height cap.
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (stacked) ...[
            disclosure(showSummary: false),
            papers,
          ] else
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(child: disclosure(showSummary: true)),
                papers,
              ],
            ),
          if (expanded.value)
            Flexible(
              child: SingleChildScrollView(
                primary: false,
                padding: const EdgeInsets.all(4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _group('Ink style', ink, stacked: true),
                    if (type.isNotEmpty)
                      _group('Typeface', type, stacked: true),
                  ],
                ),
              ),
            ),
        ],
      );
    }

    return ColoredBox(
      color: theme.fillColor,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height / 2,
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: LayoutBuilder(builder: buildBar),
          ),
        ),
      ),
    );
  }
}

Widget _group(String label, List<Widget> choices, {bool stacked = false}) {
  final heading = Semantics(
    header: true,
    child: Text(
      label,
      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
    ),
  );
  final chips = Wrap(spacing: 6, children: choices);
  if (stacked) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [heading, chips],
    );
  }
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      heading,
      const SizedBox(width: 8),
      Flexible(child: chips),
    ],
  );
}

String _label(WiredRoughness level) => switch (level) {
  WiredRoughness.gentle => 'Gentle',
  WiredRoughness.playful => 'Playful',
  WiredRoughness.expressive => 'Expressive',
};

String _fontLabel(WiredFont family) => switch (family) {
  WiredFont.casual => 'Casual',
  WiredFont.linear => 'Linear',
  WiredFont.mono => 'Mono',
  WiredFont.noto => 'Noto',
  WiredFont.notoSketch => 'Sketch',
  WiredFont.notoLively => 'Lively',
};
