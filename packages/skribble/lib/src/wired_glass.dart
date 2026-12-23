import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'canvas/wired_canvas.dart';
import 'canvas/wired_painter_base.dart';
import 'rough/skribble_rough.dart';
import 'wired_base.dart';
import 'wired_palette.dart';
import 'wired_theme.dart';
import 'wired_theme_scope.dart';

/// The kind of glass a [WiredGlass] pane is made of.
///
/// The names follow Apple's Liquid Glass variants, so a pane can later be
/// handed to the platform's own material without changing its meaning.
enum WiredGlassVariant {
  /// Frosted glass for bars, sidebars, and floating controls. The default.
  regular,

  /// Nearly clear glass for panes over photos, maps, and other bold media.
  /// Put a dim layer behind its labels when what shows through is bright.
  clear,

  /// Regular glass washed with [WiredGlass.tint], like a highlighter on the
  /// glass. The wash is even, so no stroke crosses the label. Use
  /// `theme.accentAt(i)` to colour-code panes.
  tinted,

  /// The one loud action: glass filled with [WiredGlass.tint], or the
  /// theme's `accentColor`. Its label is inked with `theme.inkOn`.
  prominent,
}

/// How skribble glass is made: the frost, the colour boost, and the ink.
///
/// Install one with [WiredGlassTheme] to change every [WiredGlass] below it.
/// Without one, [WiredGlassStyle.of] returns the defaults, which suit both
/// light and dark themes.
@immutable
class WiredGlassStyle {
  /// Creates a glass style. Every value has a default.
  const WiredGlassStyle({
    this.blurSigma = 3.2,
    this.saturation = 1.7,
    this.frost,
    this.rimStrength = 0.62,
    this.glint = true,
    this.labelHalo = true,
    this.reduceTransparency = false,
  }) : assert(blurSigma >= 0, 'blurSigma must not be negative'),
       assert(saturation >= 0, 'saturation must not be negative'),
       assert(
         frost == null || (frost >= 0 && frost <= 1),
         'frost must be between 0 and 1',
       ),
       assert(
         rimStrength >= 0 && rimStrength <= 1,
         'rimStrength must be between 0 and 1',
       );

  /// How far the backdrop is blurred, in logical pixels. Zero keeps it sharp.
  /// [WiredGlassVariant.clear] blurs only a little of this.
  final double blurSigma;

  /// How much the backdrop's colour is boosted, so content stays vivid
  /// through the glass. One leaves it as it is.
  final double saturation;

  /// How much paper is mixed into the glass, from 0 (clear) to 1 (opaque).
  /// Null picks 0.58 on light paper and 0.55 on dark paper.
  final double? frost;

  /// The opacity of the hand-drawn rim relative to a card's outline. The
  /// rim is lighter than a card's, so a pane reads as glass, not a sticker.
  final double rimStrength;

  /// Whether to draw the glint: two quick white pen strokes where light
  /// catches the top-left and bottom-right of the pane.
  final bool glint;

  /// Whether labels get a soft paper halo, so they read over any colour
  /// that shows through the glass.
  final bool labelHalo;

  /// Whether to swap the glass for frosted paper, with the same rim and no
  /// blur. Set it when the platform asks for reduced transparency.
  final bool reduceTransparency;

  /// The nearest [WiredGlassTheme]'s style, or the defaults.
  static WiredGlassStyle of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<WiredGlassTheme>()?.data ??
      const WiredGlassStyle();

  /// Returns a copy with the given values replaced.
  WiredGlassStyle copyWith({
    double? blurSigma,
    double? saturation,
    double? frost,
    double? rimStrength,
    bool? glint,
    bool? labelHalo,
    bool? reduceTransparency,
  }) => WiredGlassStyle(
    blurSigma: blurSigma ?? this.blurSigma,
    saturation: saturation ?? this.saturation,
    frost: frost ?? this.frost,
    rimStrength: rimStrength ?? this.rimStrength,
    glint: glint ?? this.glint,
    labelHalo: labelHalo ?? this.labelHalo,
    reduceTransparency: reduceTransparency ?? this.reduceTransparency,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WiredGlassStyle &&
          blurSigma == other.blurSigma &&
          saturation == other.saturation &&
          frost == other.frost &&
          rimStrength == other.rimStrength &&
          glint == other.glint &&
          labelHalo == other.labelHalo &&
          reduceTransparency == other.reduceTransparency;

  @override
  int get hashCode => Object.hash(
    blurSigma,
    saturation,
    frost,
    rimStrength,
    glint,
    labelHalo,
    reduceTransparency,
  );
}

/// Sets the [WiredGlassStyle] for every [WiredGlass] below it.
///
/// ```dart
/// WiredGlassTheme(
///   data: const WiredGlassStyle(reduceTransparency: true),
///   child: app,
/// )
/// ```
class WiredGlassTheme extends InheritedWidget {
  /// Installs [data] for [child].
  const WiredGlassTheme({super.key, required this.data, required super.child});

  /// The glass style for this subtree.
  final WiredGlassStyle data;

  @override
  bool updateShouldNotify(WiredGlassTheme oldWidget) => data != oldWidget.data;
}

/// Groups nearby [WiredGlass] panes so they share one read of the backdrop.
///
/// Every glass pane blurs what is behind it, and each one reads the screen
/// back on its own unless it is grouped. Wrap a toolbar's or a sidebar's
/// panes in one group, the way Apple's `GlassEffectContainer` groups Liquid
/// Glass. The group draws nothing itself.
class WiredGlassGroup extends HookWidget {
  /// Groups the glass panes in [child].
  const WiredGlassGroup({super.key, required this.child});

  /// The subtree whose panes share a backdrop.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final key = useMemoized(BackdropKey.new);
    return BackdropGroup(backdropKey: key, child: child);
  }
}

/// A pane of hand-drawn glass: it blurs and brightens what is behind it,
/// and skribble inks a rough rim and a two-stroke glint on top.
///
/// Glass belongs to the navigation layer, floating over content: sidebars,
/// toolbars, tab bars, inspectors, action bars, and sheets. Content such as
/// cards and list rows stays opaque, so keep glass to a few panes a screen
/// and never put a pane on another pane.
///
/// ```dart
/// WiredGlassGroup(
///   child: Row(
///     children: [
///       WiredGlass(child: Text('Board')),
///       WiredGlass(
///         variant: WiredGlassVariant.prominent,
///         child: Text('New plan'),
///       ),
///     ],
///   ),
/// )
/// ```
///
/// The pane is a capsule unless [borderRadius] is set. Its [child] sits
/// [padding] inside the ink, and the pane grows with its content. Glass
/// needs something to show through, so place it over colour: a sketched
/// hero, doodles, or content that scrolls beneath it.
///
/// The look comes from [WiredGlassStyle], read from the nearest
/// [WiredGlassTheme]. With `reduceTransparency` it turns into frosted paper,
/// and when the platform asks for high contrast the rim is drawn solid.
class WiredGlass extends HookWidget {
  /// Creates a glass pane around [child].
  const WiredGlass({
    super.key,
    this.child,
    this.variant = WiredGlassVariant.regular,
    this.tint,
    this.borderRadius,
    this.padding = kWiredInkPadding,
    this.seed,
  });

  /// The pane's content, drawn crisp above the glass.
  final Widget? child;

  /// Which glass the pane is made of.
  final WiredGlassVariant variant;

  /// The colour of a [WiredGlassVariant.tinted] wash or a
  /// [WiredGlassVariant.prominent] fill. Null uses the theme's
  /// `markerColor` for tinted glass and its `accentColor` for prominent
  /// glass. Ignored by the other variants.
  final Color? tint;

  /// The pane's corners. Null draws a capsule, the shape of Apple's glass
  /// controls; pass `BorderRadius.circular(24)` for a sidebar or a sheet.
  final BorderRadius? borderRadius;

  /// The space between the rim and [child]. Defaults to [kWiredInkPadding];
  /// use [kWiredButtonPadding] for a capsule that holds a label.
  final EdgeInsetsGeometry padding;

  /// <!-- {=dartInkSeed|trim|linePrefix:"  /// "} -->
  /// Varies the hand behind this widget's ink. The same seed always draws
  /// the same wobble, so neighbouring shapes of the same size need different
  /// seeds to stop them reading as copies of each other. Null keeps the
  /// theme's seed.
  /// <!-- {/dartInkSeed} -->
  final int? seed;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final style = WiredGlassStyle.of(context);
    final highContrast = MediaQuery.maybeHighContrastOf(context) ?? false;
    final dark = theme.fillColor.computeLuminance() < 0.2;
    final frosted = style.reduceTransparency;

    final frost = frosted ? 0.94 : style.frost ?? (dark ? 0.55 : 0.58);
    final paper = theme.fillColor;
    final Color surface;
    Color? wash;
    switch (variant) {
      case WiredGlassVariant.regular:
        // On night paper the frost is moonlit, or the pane would look like
        // clear glass over a dark sky.
        surface = (dark ? WiredPalette.mix(theme.textColor, paper, .24) : paper)
            .withValues(alpha: frost);
      case WiredGlassVariant.clear:
        // White ink needs a little more of the night behind it than ink needs
        // of day, but not so much that the pane looks frosted.
        surface = paper.withValues(alpha: frosted ? frost : (dark ? .2 : .12));
      case WiredGlassVariant.tinted:
        // A clean tint of the wash, mixed as pigment before the page shows
        // through. On night paper a mix would go muddy, so the wash stays
        // whole.
        final colour = tint ?? theme.markerColor;
        wash = dark ? colour : WiredPalette.mix(colour, paper, 0.84);
        surface = wash.withValues(alpha: math.max(frost, 0.92));
      case WiredGlassVariant.prominent:
        surface = (tint ?? theme.accentColor).withValues(
          alpha: frosted ? 1 : 0.97,
        );
    }

    final shape = borderRadius == null
        ? const StadiumBorder()
        : RoundedRectangleBorder(borderRadius: borderRadius!);
    // Prominent glass is a primary action, so it is ruled as every other one
    // is, in the page's own ink.
    final rimColor = theme.borderColor;
    final rimAlpha = highContrast || variant == WiredGlassVariant.prominent
        ? 1.0
        : style.rimStrength;

    final groupKey = BackdropGroup.of(context)?.backdropKey;
    // Clear glass only softens what is behind it, so shapes stay shapes.
    final blur =
        style.blurSigma *
        (highContrast
            ? 2
            : variant == WiredGlassVariant.clear
            ? .3
            : 1);
    final filter = ui.ImageFilter.compose(
      outer: ColorFilter.matrix(_saturation(style.saturation)),
      inner: ui.ImageFilter.blur(
        sigmaX: blur,
        sigmaY: blur,
        tileMode: TileMode.mirror,
      ),
    );

    // The label is inked for what it sits on: the prominent fill, the tint
    // the glass shows, or the paper that frosts it. Clear glass sits on the
    // page's own scenery, so its label keeps the page's ink inside a denser
    // halo of its paper.
    final clear = variant == WiredGlassVariant.clear && !frosted;
    final ink = switch (variant) {
      WiredGlassVariant.prominent => theme.inkOn(surface.withValues(alpha: 1)),
      WiredGlassVariant.tinted => theme.inkOn(wash!),
      _ => theme,
    };
    Widget content = Padding(padding: padding, child: child);
    if (style.labelHalo && variant != WiredGlassVariant.prominent) {
      // The halo is whichever of ink and paper the label is not. Clear glass
      // barely frosts what is behind it, so its halo is denser.
      final haloBase = ink.textColor == theme.textColor
          ? paper
          : theme.textColor;
      final halo = haloBase.withValues(alpha: clear ? 1 : 0.85);
      content = DefaultTextStyle.merge(
        style: TextStyle(
          shadows: [
            Shadow(color: halo, blurRadius: 5),
            Shadow(color: halo, blurRadius: 1.5),
            if (clear) ...[
              Shadow(color: halo, blurRadius: 3),
              Shadow(color: halo, blurRadius: 8),
            ],
          ],
        ),
        child: content,
      );
    }
    if (!identical(ink, theme)) {
      content = WiredThemeScope(data: ink, child: content);
    }

    return CustomPaint(
      // The shadow is drawn only outside the pane: under translucent glass
      // it would grey the backdrop.
      painter: _GlassShadowPainter(
        shape: shape,
        color: WiredPalette.ink,
        textDirection: Directionality.maybeOf(context),
      ),
      child: Stack(
        // The pane's constraints reach the content, which the glass frames.
        fit: StackFit.passthrough,
        children: [
          Positioned.fill(
            child: ClipPath(
              clipper: ShapeBorderClipper(shape: shape),
              child: frosted
                  ? ColoredBox(color: surface)
                  : BackdropFilter(
                      filter: filter,
                      backdropGroupKey: groupKey,
                      child: ColoredBox(color: surface),
                    ),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: ExcludeSemantics(
                child: WiredCanvas(
                  painter: WiredGlassInkBase(
                    borderRadius: borderRadius,
                    rimColor: rimColor.withValues(alpha: rimAlpha),
                    strokeWidth: highContrast
                        ? theme.strokeWidth * 1.5
                        : theme.strokeWidth,
                    // The tint is in the surface: strokes would cross the
                    // label.
                    washColor: null,
                    glint: style.glint && !frosted,
                  ),
                  fillerType: RoughFilter.noFiller,
                  seed: seed,
                ),
              ),
            ),
          ),
          content,
        ],
      ),
    );
  }
}

/// Paints a soft drop shadow around a glass pane, clipped to the outside
/// of the pane so it never shows through the glass.
class _GlassShadowPainter extends CustomPainter {
  const _GlassShadowPainter({
    required this.shape,
    required this.color,
    this.textDirection,
  });

  final ShapeBorder shape;
  final Color color;
  final TextDirection? textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final bounds = Offset.zero & size;
    final pane = shape.getOuterPath(bounds, textDirection: textDirection);
    canvas
      ..save()
      ..clipPath(
        Path.combine(
          PathOperation.difference,
          Path()..addRect(bounds.inflate(80)),
          pane,
        ),
      );
    for (final (offset, blur, alpha) in const [
      (10.0, 15.0, 0.16),
      (1.0, 1.5, 0.12),
    ]) {
      canvas.drawPath(
        pane.shift(Offset(0, offset)),
        Paint()
          ..color = color.withValues(alpha: alpha)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_GlassShadowPainter oldDelegate) =>
      shape != oldDelegate.shape ||
      color != oldDelegate.color ||
      textDirection != oldDelegate.textDirection;
}

/// A colour matrix that scales saturation by [s], keeping luminance.
List<double> _saturation(double s) {
  const r = 0.2126;
  const g = 0.7152;
  const b = 0.0722;
  final i = 1 - s;
  return [
    r * i + s, g * i, b * i, 0, 0, //
    r * i, g * i + s, b * i, 0, 0, //
    r * i, g * i, b * i + s, 0, 0, //
    0, 0, 0, 1, 0, //
  ];
}

/// Inks a [WiredGlass] pane: an optional hachure wash, the rough rim, and
/// the two-stroke glint.
///
/// Exposed so custom glass surfaces, such as a glass knob, can share the
/// same ink. The rim sits a pen's width inside the pane, so the wobble never
/// crosses the pane's clip.
@immutable
class WiredGlassInkBase extends WiredPainterBase {
  /// Creates the ink for a glass pane.
  const WiredGlassInkBase({
    this.borderRadius,
    required this.rimColor,
    this.strokeWidth = kWiredStrokeWidth,
    this.washColor,
    this.glint = true,
  });

  /// The pane's corners, or null for a capsule.
  final BorderRadius? borderRadius;

  /// The rim's ink, usually the theme's `borderColor` at reduced opacity.
  final Color rimColor;

  /// The rim's pen width. The glint is drawn a little wider.
  final double strokeWidth;

  /// A hachure wash inside the rim, or null for none.
  final Color? washColor;

  /// Whether to draw the glint.
  final bool glint;

  @override
  RoughDrawing prepare(Size size, DrawConfig drawConfig, Filler filler) {
    if (size.width <= 4 || size.height <= 4) {
      return RoughDrawing.layers(const []);
    }
    final inset = strokeWidth;
    final rect = Rect.fromLTWH(
      inset,
      inset,
      size.width - inset * 2,
      size.height - inset * 2,
    );
    final capsule = rect.shortestSide / 2;
    double corner(Radius? r) => r == null ? capsule : r.x;
    final radii = [
      corner(borderRadius?.topLeft),
      corner(borderRadius?.topRight),
      corner(borderRadius?.bottomRight),
      corner(borderRadius?.bottomLeft),
    ];

    final layers = <RoughDrawing>[];

    final wash = washColor;
    if (wash != null) {
      final washConfig = drawConfig.copyWith(seed: drawConfig.seed + 11);
      final washFiller = HachureFiller(
        FillerConfig.build(drawConfig: washConfig, hachureGap: 6),
      );
      final washRect = rect.deflate(3);
      final shape = Generator(washConfig, washFiller).roundedRectangle(
        washRect.left,
        washRect.top,
        washRect.width,
        washRect.height,
        math.max(0, radii[0] - 3),
        math.max(0, radii[1] - 3),
        math.max(0, radii[2] - 3),
        math.max(0, radii[3] - 3),
      );
      layers.add(
        RoughDrawing(
          shape,
          WiredBase.pathPainter(strokeWidth, color: const Color(0x00000000)),
          WiredBase.fillPainter(wash)..strokeWidth = 1.4,
        ),
      );
    }

    final rim =
        Generator(
          drawConfig.copyWith(),
          NoFiller(),
        ).roundedRectangle(
          rect.left,
          rect.top,
          rect.width,
          rect.height,
          radii[0],
          radii[1],
          radii[2],
          radii[3],
        );
    layers.add(
      RoughDrawing(
        rim,
        WiredBase.pathPainter(strokeWidth, color: rimColor),
        WiredBase.fillPainter(const Color(0x00000000)),
      ),
    );

    if (glint && size.height >= 24 && size.width >= 32) {
      final w = size.width;
      final h = size.height;
      // The strokes run just inside the rim and turn with its corners, so
      // the ink outside them stays whole.
      final inset = strokeWidth * 1.4 + 3.4;
      final k = math.max(math.min(radii[0], h / 2), inset + 3);
      final turn = k - (k - inset) * math.sqrt1_2;
      final top = [
        PointD(inset + .4, math.min(h * 0.62, k * 1.5 + 10)),
        PointD(inset, k),
        PointD(turn, turn),
        PointD(k, inset),
        PointD(math.max(math.min(w * 0.36, k + 56), k + 4), inset + .6),
      ];
      final kb = math.max(math.min(radii[2], h / 2), inset + 3);
      final turnB = kb - (kb - inset) * math.sqrt1_2;
      final bottom = [
        PointD(w - math.max(math.min(w * 0.2, kb + 24), kb + 4), h - inset),
        PointD(w - kb, h - inset),
        PointD(w - turnB, h - turnB),
        PointD(w - inset, h - kb),
        PointD(w - inset - .4, h - math.min(h * 0.45, kb * 1.2 + 8)),
      ];
      final glintConfig = drawConfig.copyWith(
        pen: RoughPen.brush,
        roughness: drawConfig.roughness * 0.6,
        seed: drawConfig.seed + 23,
      );
      final glintPaint = WiredBase.pathPainter(
        strokeWidth * 1.2,
        color: WiredPalette.paper.withValues(alpha: 0.92),
      );
      final transparentFill = WiredBase.fillPainter(const Color(0x00000000));
      for (final stroke in [top, bottom]) {
        layers.add(
          RoughDrawing(
            Generator(glintConfig.copyWith(), NoFiller()).curvePath(stroke),
            glintPaint,
            transparentFill,
          ),
        );
      }
    }

    return RoughDrawing.layers(layers);
  }

  @override
  void paintRough(
    Canvas canvas,
    Size size,
    DrawConfig drawConfig,
    Filler filler,
  ) {
    prepare(size, drawConfig, filler).paint(canvas);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WiredGlassInkBase &&
          borderRadius == other.borderRadius &&
          rimColor == other.rimColor &&
          strokeWidth == other.strokeWidth &&
          washColor == other.washColor &&
          glint == other.glint;

  @override
  int get hashCode =>
      Object.hash(borderRadius, rimColor, strokeWidth, washColor, glint);
}
