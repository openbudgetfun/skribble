import 'dart:collection';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:skribble/skribble.dart';

import 'package:skribble_emoji/src/emoji_art.dart';
import 'package:skribble_emoji/src/emoji_catalog.dart';
import 'package:skribble_emoji/src/emoji_drawing.dart';
import 'package:skribble_emoji/src/emoji_palette.dart';

/// Draws an emoji by hand in skribble's own emoji style.
///
/// Pass the emoji itself, exactly as you would type it:
///
/// ```dart
/// const WiredEmoji('🎉')
/// const WiredEmoji('👩🏽‍💻', size: 48)
/// ```
///
/// Or pass a named constant from `SkribbleEmojis` via [WiredEmoji.entry] so
/// the compiler can tree-shake every unused emoji out of your app bundle:
///
/// ```dart
/// const WiredEmoji.entry(SkribbleEmojis.partyPopper, size: 32)
/// ```
///
/// Every fully-qualified Unicode 18 emoji is drawn, including skin tones,
/// gendered variants, keycaps, and flags. Outlines are inked by the theme's
/// pen and waver with its roughness level, so emoji match the rest of the
/// interface. Text that is not a known emoji is shown as plain text.
class WiredEmoji extends StatelessWidget {
  /// Draws [emoji], such as `'😀'` or `'🇯🇵'`.
  const WiredEmoji(
    String emoji, {
    super.key,
    this.size = 24,
    this.semanticLabel,
    this.palette = EmojiPalette.skribble,
    this.weight,
    this.drawConfig,
  }) : _emoji = emoji,
       _entry = null,
       _art = null,
       _builder = _buildString;

  /// Draws a pre-resolved [entry], such as a constant from `SkribbleEmojis`.
  ///
  /// Unlike the default constructor, which looks up strings in the full
  /// catalog, referencing constants from `SkribbleEmojis` lets the compiler
  /// tree-shake unused emoji entries and artwork out of the bundle.
  const WiredEmoji.entry(
    EmojiEntry entry, {
    super.key,
    this.size = 24,
    this.semanticLabel,
    this.palette = EmojiPalette.skribble,
    this.weight,
    this.drawConfig,
  }) : _emoji = '',
       _entry = entry,
       _art = null,
       _builder = _buildEntry;

  /// Draws standalone [art] in skribble's emoji style without referencing the
  /// Unicode emoji catalog.
  const WiredEmoji.art(
    EmojiArt art, {
    super.key,
    this.size = 24,
    this.semanticLabel,
    this.palette = EmojiPalette.skribble,
    this.weight,
    this.drawConfig,
  }) : _emoji = '',
       _entry = null,
       _art = art,
       _builder = _buildArt;

  /// Draws the emoji with Unicode short name [identifier] in snake case,
  /// such as `'party_popper'`. Unknown names draw nothing.
  WiredEmoji.named(
    String identifier, {
    Key? key,
    double size = 24,
    String? semanticLabel,
    EmojiPalette palette = EmojiPalette.skribble,
    double? weight,
    DrawConfig? drawConfig,
  }) : this(
         SkribbleEmoji.named(identifier)?.emoji ?? '',
         key: key,
         size: size,
         semanticLabel: semanticLabel,
         palette: palette,
         weight: weight,
         drawConfig: drawConfig,
       );

  final String _emoji;
  final EmojiEntry? _entry;
  final EmojiArt? _art;
  final Widget Function(BuildContext, WiredEmoji) _builder;

  /// The emoji to draw (empty when constructed with [WiredEmoji.art]).
  String get emoji => _entry?.emoji ?? _emoji;

  /// The side of the square the emoji fills, in logical pixels.
  final double size;

  /// Accessible description. Defaults to the emoji's Unicode name.
  ///
  /// Pass an empty string for a decorative emoji, such as one beside text
  /// that already says the same thing, to leave it out of semantics.
  final String? semanticLabel;

  /// The colours the emoji is drawn with.
  ///
  /// On a dark page, lines and dark shapes that would vanish take the theme's
  /// ink; see [EmojiPalette.bareInk].
  final EmojiPalette palette;

  /// Pen weight from 100 to 700, as for icons. Defaults to
  /// [IconThemeData.weight], then 400.
  final double? weight;

  /// Overrides the theme's wavering and pen.
  final DrawConfig? drawConfig;

  @override
  Widget build(BuildContext context) => _builder(context, this);

  static Widget _buildString(BuildContext context, WiredEmoji widget) {
    final entry = SkribbleEmoji.lookup(widget._emoji);
    if (entry == null) {
      final text = SizedBox.square(
        dimension: widget.size,
        child: FittedBox(child: Text(widget._emoji)),
      );
      return switch (widget.semanticLabel) {
        null => text,
        '' => ExcludeSemantics(child: text),
        final label => Semantics(
          label: label,
          child: ExcludeSemantics(child: text),
        ),
      };
    }
    return _paintEntry(context, widget, entry);
  }

  static Widget _buildEntry(BuildContext context, WiredEmoji widget) =>
      _paintEntry(context, widget, widget._entry!);

  static Widget _paintEntry(
    BuildContext context,
    WiredEmoji widget,
    EmojiEntry entry,
  ) {
    final theme = WiredTheme.of(context);
    final drawing = emojiDrawingFor(
      entry,
      size: widget.size,
      config: widget.drawConfig ?? emojiDrawConfig(theme, widget.size),
      palette: widget.palette.on(theme),
      weight: emojiPenWeight(context, theme, widget.weight),
    );
    return emojiSemantics(
      label: widget.semanticLabel ?? entry.name,
      child: SizedBox.square(
        dimension: widget.size,
        child: CustomPaint(painter: _EmojiPainter(drawing)),
      ),
    );
  }

  static Widget _buildArt(BuildContext context, WiredEmoji widget) {
    final theme = WiredTheme.of(context);
    final drawing = emojiDrawingForArt(
      widget._art!,
      size: widget.size,
      config: widget.drawConfig ?? emojiDrawConfig(theme, widget.size),
      palette: widget.palette.on(theme),
      weight: emojiPenWeight(context, theme, widget.weight),
    );
    return emojiSemantics(
      label: widget.semanticLabel ?? '',
      child: SizedBox.square(
        dimension: widget.size,
        child: CustomPaint(painter: _EmojiPainter(drawing)),
      ),
    );
  }
}

/// Labels a drawn emoji as an image, or leaves it out of semantics when
/// [label] is empty.
///
/// Not exported: `WiredEmoji` and `WiredAnimatedEmoji` share it.
Widget emojiSemantics({required String label, required Widget child}) =>
    label.isEmpty
    ? ExcludeSemantics(child: child)
    : Semantics(label: label, image: true, child: child);

/// The pen width multiplier for an emoji [weight] from 100 to 700, falling
/// back to [IconThemeData.weight] and then 400, scaled with the theme pen.
///
/// Not exported: `WiredEmoji` and `WiredAnimatedEmoji` share it.
double emojiPenWeight(
  BuildContext context,
  WiredThemeData theme,
  double? weight,
) =>
    wiredIconWeightFactor(weight ?? IconTheme.of(context).weight ?? 400) *
    theme.strokeWidth /
    2.4;

const int _configCacheSize = 64;
final LinkedHashMap<(DrawConfig, double), DrawConfig> _configCache =
    LinkedHashMap<(DrawConfig, double), DrawConfig>();

/// The wavering and pen emoji use under [theme] at [size].
///
/// Small drawings need more separation between roughness levels than
/// borders do, the same treatment icons receive. Derived configurations are
/// cached per `(theme.drawConfig, size)` to avoid per-build allocations.
DrawConfig emojiDrawConfig(WiredThemeData theme, double size) {
  final config = theme.drawConfig;
  final key = (config, size);
  final cached = _configCache.remove(key);
  if (cached != null) {
    _configCache[key] = cached;
    return cached;
  }
  final built = DrawConfig.build(
    maxRandomnessOffset:
        config.maxRandomnessOffset *
        (1 + 1.5 * config.lineWobble) *
        math.min(2.0, size / 24),
    roughness: config.roughness,
    lineWobble: config.lineWobble,
    seed: config.seed,
    pen: config.pen,
  );
  _configCache[key] = built;
  if (_configCache.length > _configCacheSize) {
    _configCache.remove(_configCache.keys.first);
  }
  return built;
}

/// A prepared drawing for [entry], shared with every other widget asking for
/// the same emoji, size, configuration, palette, and weight.
///
/// Preparing an emoji parses, wavers, and inks every shape, so pickers and
/// chat lists reuse recent drawings from a small least-recently-used cache.
EmojiDrawing emojiDrawingFor(
  EmojiEntry entry, {
  required double size,
  required DrawConfig config,
  EmojiPalette palette = EmojiPalette.skribble,
  double weight = 1,
  int inking = 0,
}) {
  final key = (entry.emoji, size, config, palette, weight, inking);
  final cached = _cache.remove(key);
  if (cached != null) {
    _cache[key] = cached;
    return cached;
  }
  final drawing = EmojiDrawing(
    entry,
    size: size,
    config: config,
    palette: palette,
    weight: weight,
    inking: inking,
  );
  _cache[key] = drawing;
  if (_cache.length > _cacheSize) _cache.remove(_cache.keys.first);
  return drawing;
}

/// A prepared drawing for standalone [art], cached across rebuilds by identity.
EmojiDrawing emojiDrawingForArt(
  EmojiArt art, {
  required double size,
  required DrawConfig config,
  EmojiPalette palette = EmojiPalette.skribble,
  double weight = 1,
  int inking = 0,
}) {
  final key = (art, size, config, palette, weight, inking);
  final cached = _cache.remove(key);
  if (cached != null) {
    _cache[key] = cached;
    return cached;
  }
  final drawing = EmojiDrawing.art(
    art,
    size: size,
    config: config,
    palette: palette,
    weight: weight,
    inking: inking,
  );
  _cache[key] = drawing;
  if (_cache.length > _cacheSize) _cache.remove(_cache.keys.first);
  return drawing;
}

const int _cacheSize = 512;

final LinkedHashMap<Object, EmojiDrawing> _cache =
    LinkedHashMap<Object, EmojiDrawing>();

class _EmojiPainter extends CustomPainter {
  _EmojiPainter(this.drawing);

  final EmojiDrawing drawing;

  @override
  void paint(Canvas canvas, Size size) => drawing.paint(canvas);

  @override
  bool shouldRepaint(_EmojiPainter oldDelegate) =>
      !identical(oldDelegate.drawing, drawing);
}
