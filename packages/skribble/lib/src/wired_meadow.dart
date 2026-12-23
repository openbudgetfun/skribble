import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'design_tokens.g.dart';
import 'doodles/doodle_geometry.dart';
import 'doodles/doodle_raster.dart';
import 'doodles/landmark_geometry.dart';
import 'doodles/meadow_breeze.dart';
import 'motion/wired_boil.dart';
import 'motion/wired_curves.dart';
import 'motion/wired_motion.dart';
import 'rough/skribble_rough.dart';
import 'wired_base.dart';
import 'wired_doodle_kind.dart';
import 'wired_hue.dart';
import 'wired_meadow_landmark.dart';
import 'wired_paint.dart';
import 'wired_palette.dart';
import 'wired_theme.dart';
import 'wired_theme_scope.dart';

/// A hand-drawn spring meadow: rolling hills, flowers, and a rising sun.
///
/// By day the sky is blue, the sun comes up behind the hills, and a
/// butterfly visits the flowers. On night paper the same meadow sleeps
/// under a crescent moon, with stars and fireflies. Every colour comes from
/// the theme's own washes, so the scene follows any colourway.
///
/// Use it as the scenery of one focal place on a screen: a home page's
/// header, an empty state, a welcome card, or the foot of a page. Give it a
/// [child] and the content sits in the sky, above the hills, inked to read
/// on it:
///
/// ```dart
/// WiredMeadow(
///   child: Text('Good morning', style: TextStyle(fontSize: 28)),
/// )
/// ```
///
/// With [sky] false the sun and the frame are left out, and the sky fades
/// into whatever paper is behind the scene, for the foot of a page. Deep air
/// over the hills fills with clouds by day and stars by night.
///
/// The sun rises and the flowers spring up once when the meadow first
/// appears, then it rests. With motion off ([WiredMotion] or the platform's
/// reduced-motion setting) it is simply there. A pointer that brushes past
/// sways the flowers. A tap sends a gust through them, throws up a few petals,
/// and makes the [guest] jump. The scenery
/// never takes a pointer event from anything else, and it stays silent to
/// assistive technology unless it has a [semanticLabel].
class WiredMeadow extends HookWidget {
  /// Creates a meadow.
  const WiredMeadow({
    super.key,
    this.child,
    this.height = 180,
    this.groundHeight = 84,
    this.sky = true,
    this.hills = true,
    this.sunPosition = .82,
    this.flowerDensity = 1,
    this.trees = 0,
    this.clouds,
    this.visitors = true,
    this.breeze = true,
    this.rainbow = false,
    this.skyWash,
    this.guest,
    this.guestPosition = .55,
    this.landmark,
    this.landmarkPosition = .7,
    this.seed = 1,
    this.borderRadius = const BorderRadius.all(
      Radius.circular(kSkribbleRadiusCard),
    ),
    this.padding = const EdgeInsets.all(16),
    this.duration = const Duration(milliseconds: 1400),
    this.semanticLabel,
  }) : assert(height >= 0 && height < double.infinity),
       assert(groundHeight > 0 && groundHeight < double.infinity),
       assert(sunPosition >= 0 && sunPosition <= 1),
       assert(flowerDensity >= 0 && flowerDensity <= 4),
       assert(trees >= 0 && trees <= 12),
       assert(guestPosition >= 0 && guestPosition <= 1),
       assert(landmarkPosition >= 0 && landmarkPosition <= 1);

  /// Content in the sky, above the hills. Null leaves the sky to the
  /// clouds.
  final Widget? child;

  /// The meadow's least height. It grows to keep [child] above the hills.
  final double height;

  /// How tall the hills are, in logical pixels. The flowers, sun, and
  /// clouds scale with them.
  final double groundHeight;

  /// Whether to draw the sky, its sun or moon, and the frame around it.
  final bool sky;

  /// Whether hills roll behind the front lawn. Without them, and with [sky]
  /// false, the scene is one strip of grass with a few flowers, under
  /// whatever air the box leaves above it: the foot of a page that already
  /// opens on a meadow.
  final bool hills;

  /// Where the sun or moon stands, as a fraction of the width from the
  /// start edge.
  final double sunPosition;

  /// How thickly the flowers grow. Zero leaves bare hills; two plants
  /// twice as many flowers as usual.
  final double flowerDensity;

  /// How many blossom trees to grow on the middle hill. The first few keep
  /// to the end half of the scene, clear of content at the start. A narrow
  /// scene grows only the trees that have room.
  final int trees;

  /// Whether clouds drift in the sky, with a few birds by day. Null draws
  /// them only without a [child]. With one, clouds keep to the end half of
  /// the sky, so turn them on when the content sits at the start.
  final bool? clouds;

  /// Whether a butterfly and birds visit by day, and fireflies by night.
  /// Turn them off in a small scene, or one of several side by side.
  final bool visitors;

  /// Whether the flowers sway as a pointer brushes past them, and a tap sends
  /// a gust and a few petals through the meadow and makes the [guest] jump. The air is always still with motion off.
  final bool breeze;

  /// Whether a rainbow of the theme's washes stands behind the hills by day.
  /// It keeps to the end half of the scene, on the side with more sky, and
  /// stays away where there is too little sky to stand it in.
  final bool rainbow;

  /// The wash that colours the sky, such as `theme.accentAt(0)` for a pink
  /// dawn. Null picks the bluest wash by day and the most violet by night.
  final Color? skyWash;

  /// Something of your own standing on the middle hill, such as a bicycle
  /// from `package:skribble_emoji`. The flowers and trees leave it room, and
  /// it is scaled to a little under [groundHeight]. It keeps its own
  /// semantics.
  final Widget? guest;

  /// Where the [guest] stands, as a fraction of the width from the start
  /// edge.
  final double guestPosition;

  /// A cottage, a windmill, a pond, or another sight of its own for this
  /// meadow. The flowers and trees leave it room. Beside a [child] that fills
  /// the sky it is drawn smaller, below the last line.
  final WiredMeadowLandmark? landmark;

  /// Where the [landmark] stands, as a fraction of the width from the start
  /// edge. Keep it clear of [sunPosition] and [guestPosition].
  final double landmarkPosition;

  /// Which meadow to draw. The same seed always grows the same flowers.
  final int seed;

  /// The corners of the framed sky. [BorderRadius.zero] leaves the frame
  /// off, for a scene that fills a window or a header.
  final BorderRadius borderRadius;

  /// The space between the frame and [child].
  final EdgeInsets padding;

  /// How long the sunrise and the flowers take. Zero draws them at rest.
  final Duration duration;

  /// A meaningful description, or null for purely decorative scenery.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final growth = useAnimationController();
    final scenes = useMemoized(_SceneCache.new);
    final arrival = useMemoized<Animation<double>>(
      () => growth.drive(
        CurveTween(
          curve: const Interval(.4, .85, curve: WiredCurves.springy),
        ),
      ),
      [growth],
    );
    final grows = WiredMotion.enabledOf(context) && duration > Duration.zero;

    useEffect(() {
      if (!grows) {
        growth.value = 1;
      } else if (growth.value < 1) {
        growth
          ..duration = duration
          ..forward();
      }
      return null;
    }, [grows]);

    final vsync = useSingleTickerProvider();
    final air = useMemoized(() => MeadowBreeze(vsync), [vsync]);
    useEffect(() => air.dispose, [air]);
    final blows = breeze && WiredMotion.enabledOf(context);
    useEffect(() {
      if (!blows) air.calm();
      return null;
    }, [air, blows]);

    final theme = WiredTheme.of(context);
    final colors = _MeadowColors.of(theme, skyWash);
    final child = this.child;
    final rtl = Directionality.maybeOf(context) == TextDirection.rtl;

    final spec = _MeadowSpec(
      ground: groundHeight,
      sky: sky,
      hills: hills,
      clouds: clouds ?? child == null,
      crowded: child != null,
      cloudsFrom: child == null ? 0 : (rtl ? -.6 : .6),
      sunPosition: rtl ? 1 - sunPosition : sunPosition,
      density: flowerDensity,
      trees: trees,
      visitors: visitors,
      rainbow: rainbow,
      guest: switch (guest) {
        null => null,
        _ when rtl => 1 - guestPosition,
        _ => guestPosition,
      },
      landmark: landmark,
      landmarkPosition: rtl ? 1 - landmarkPosition : landmarkPosition,
      rtl: rtl,
      seed: seed + WiredBoil.seedOffsetOf(context),
      corners: borderRadius,
      drawConfig: theme.drawConfig,
      strokeWidth: theme.strokeWidth,
      frameWidth: theme.surfaceStrokeWidth,
      colors: colors,
    );

    final scenery = IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.infinite,
          painter: _MeadowPainter(
            growth: growth,
            air: air,
            cache: scenes,
            spec: spec,
          ),
        ),
      ),
    );

    final label = semanticLabel;

    /// Where [event] is along the width, and a ground height as a part of it.
    /// Null above the flowers, where nothing would feel it.
    (double, double)? touched(PointerEvent event) {
      final size = context.size;
      if (size == null || size.isEmpty) return null;
      final at = event.localPosition;
      if (at.dy < size.height - groundHeight * 1.2) return null;
      return (at.dx / size.width, groundHeight / size.width);
    }

    void brush(PointerEvent event) {
      if (touched(event) case (final x, final reach)) {
        air.brush(x, event.localDelta.dx / groundHeight, reach: reach);
      }
    }

    final meadow = ConstrainedBox(
      constraints: BoxConstraints(minHeight: height),
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          Positioned.fill(
            child: label == null
                ? ExcludeSemantics(child: scenery)
                : Semantics(image: true, label: label, child: scenery),
          ),
          if (blows)
            Positioned.fill(
              child: IgnorePointer(
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: _PetalPainter(air: air, cache: scenes, spec: spec),
                  ),
                ),
              ),
            ),
          if (guest case final guest?)
            Positioned.fill(
              child: Align(
                alignment: AlignmentDirectional(
                  guestPosition * 2 - 1,
                  1,
                ),
                child: Padding(
                  // On the nearest hill, a step in front of its crest.
                  padding: EdgeInsets.only(bottom: groundHeight * .13),
                  child: ScaleTransition(
                    scale: arrival,
                    alignment: Alignment.bottomCenter,
                    child: SizedBox.square(
                      dimension: groundHeight * _guestSize,
                      child: CustomPaint(
                        foregroundPainter: _GuestGrass(
                          color: colors.blade,
                          field: colors.hills.last,
                          strokeWidth: theme.controlStrokeWidth,
                          seed: seed,
                        ),
                        // It rocks on its feet, which the grass hides.
                        child: ListenableBuilder(
                          listenable: air,
                          builder: (context, child) {
                            final at = rtl ? 1 - guestPosition : guestPosition;
                            return Transform.translate(
                              offset: Offset(0, -air.hopAt(at) * groundHeight),
                              child: Transform.rotate(
                                angle: air.leanAt(at) * .3,
                                alignment: Alignment.bottomCenter,
                                child: child,
                              ),
                            );
                          },
                          child: FittedBox(child: guest),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          if (child == null)
            SizedBox(width: double.infinity, height: height)
          else
            Padding(
              // The sun or moon stands in a band of sky of its own, below the
              // content.
              padding: padding.copyWith(
                bottom: padding.bottom + groundHeight * (sky ? 1.36 : 1.1),
              ),
              child: WiredThemeScope(
                data: sky ? theme.inkOn(colors.sky) : theme,
                child: child,
              ),
            ),
        ],
      ),
    );

    return Listener(
      // It feels pointers without taking them from whatever is behind.
      behavior: HitTestBehavior.translucent,
      onPointerHover: blows ? brush : null,
      onPointerMove: blows ? brush : null,
      onPointerDown: blows
          ? (event) {
              if (touched(event) case (final x, final reach)) {
                final up = context.size!.height - event.localPosition.dy;
                air
                  ..gust(x, reach: reach)
                  ..scatter(x, up / groundHeight);
              }
            }
          : null,
      child: meadow,
    );
  }
}

/// The grass a guest stands in: a fringe of the field's own green over its
/// feet, and three uneven tufts, so it looks planted instead of stuck on top.
class _GuestGrass extends CustomPainter {
  const _GuestGrass({
    required this.color,
    required this.field,
    required this.strokeWidth,
    required this.seed,
  });

  /// The colour of the blades.
  final Color color;

  /// The colour of the hill it stands on.
  final Color field;
  final double strokeWidth;
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(seed);
    final unit = size.width;
    final pen = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth * .85
      ..strokeCap = StrokeCap.round;
    // Blades with no outline, each leaning its own way.
    final fringe = Path()..moveTo(-unit * .06, size.height + unit * .03);
    for (var x = -.02; x < 1; x += .055) {
      final tip = x + .02 + (random.nextDouble() - .5) * .05;
      fringe
        ..lineTo(unit * x, size.height - unit * .04)
        ..lineTo(
          unit * tip,
          size.height - unit * (.07 + random.nextDouble() * .05),
        );
    }
    fringe
      ..lineTo(unit * 1.06, size.height + unit * .03)
      ..close();
    canvas.drawPath(fringe, Paint()..color = field);
    // Where each tuft stands, how tall it is, and how its blades lean.
    const tufts = [
      (at: .1, tall: .12, blades: [-.8, -.25, .35]),
      (at: .52, tall: .09, blades: [-.6, 0.0, .5, .95]),
      (at: .9, tall: .14, blades: [-.35, .2, .8]),
    ];
    for (final tuft in tufts) {
      final x = unit * (tuft.at + (random.nextDouble() - .5) * .08);
      final y = size.height + unit * (.02 + random.nextDouble() * .03);
      for (final lean in tuft.blades) {
        final blade =
            unit *
            tuft.tall *
            (1.1 - lean.abs() * .45 + random.nextDouble() * .15);
        canvas.drawPath(
          Path()
            ..moveTo(x + lean * unit * .03, y)
            ..quadraticBezierTo(
              x + lean * unit * .05,
              y - blade * .6,
              x + lean * unit * .1,
              y - blade,
            ),
          pen,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_GuestGrass oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.field != field ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.seed != seed;
}

/// How tall a guest stands, in ground heights.
const double _guestSize = 1.24;

/// The scene's colours, each picked from the theme's washes by hue.
@immutable
class _MeadowColors {
  const _MeadowColors({
    required this.night,
    required this.sky,
    required this.frame,
    required this.sun,
    required this.glow,
    required this.cloud,
    required this.hills,
    required this.ridge,
    required this.stem,
    required this.leaf,
    required this.ink,
    required this.flowers,
    required this.blossom,
    required this.rainbow,
    required this.wall,
    required this.water,
    required this.violet,
    required this.orange,
  });

  factory _MeadowColors.of(WiredThemeData theme, Color? skyWash) {
    final paper = theme.fillColor;
    final night = paper.computeLuminance() < .2;
    final grass = wiredNearestHue(theme.accents, 150);
    // A little ink turns a pale green grey, so a pastel theme's leaves are
    // painted over twice first.
    final foliage = HSVColor.fromColor(grass).saturation < .4
        ? Color.from(
            alpha: grass.a,
            red: grass.r * grass.r,
            green: grass.g * grass.g,
            blue: grass.b * grass.b,
          )
        : grass;
    // Blue before aqua by day, and midnight blue before grape by night.
    final blue = skyWash ?? wiredNearestHue(theme.accents, 210);
    final violet = skyWash ?? wiredNearestHue(theme.accents, 238);
    final sun = theme.accentLike(WiredPalette.sunshine);
    // Grass in an orange light is olive, so only a yellow sun warms it.
    final light = wiredHueGap(sun, 50) < 20 ? sun : grass;
    final sky = night
        ? WiredPalette.nightTint(
            violet,
            paper,
            amount: skyWash == null ? .2 : .32,
          )
        : WiredPalette.mix(blue, paper, .42);
    final flowers = [
      for (final wash in theme.accents)
        if (wash != grass && (night || wash != blue)) wash,
      if (!night) paper,
    ];

    return _MeadowColors(
      night: night,
      sky: sky,
      frame: theme.surfaceBorderColor(sky),
      sun: sun,
      glow: night
          ? [
              WiredPalette.mix(violet, sky, .1),
              WiredPalette.mix(violet, sky, .24),
            ]
          : [
              WiredPalette.mix(paper, sky, .3),
              WiredPalette.mix(paper, sky, .58),
            ],
      cloud: night ? WiredPalette.mix(theme.textColor, sky, .16) : paper,
      hills: night
          ? [
              WiredPalette.nightTint(grass, paper, amount: .22),
              WiredPalette.nightTint(grass, paper, amount: .33),
              WiredPalette.nightTint(grass, paper, amount: .45),
            ]
          : [
              // Hazier with distance, so the nearest grass is the greenest.
              // The haze is blue under any sky: pink or lilac turns it grey.
              WiredPalette.mix(
                grass,
                WiredPalette.mix(
                  wiredNearestHue(theme.accents, 200),
                  paper,
                  .42,
                ),
                .42,
              ),
              WiredPalette.mix(WiredPalette.mix(grass, light, .8), paper, .74),
              WiredPalette.mix(grass, light, .66),
            ],
      ridge: night ? WiredPalette.mix(grass, sky, .8) : theme.borderColor,
      stem: night ? grass : theme.borderColor,
      leaf: night ? grass : WiredPalette.mix(foliage, theme.borderColor, .8),
      ink: night ? theme.onColor(sun) : theme.borderColor,
      flowers: flowers.isEmpty ? [sun] : flowers,
      blossom: theme.accentLike(WiredPalette.bubblegum),
      rainbow: [
        // Red outside to violet inside, whatever order the washes come in.
        theme.accentLike(WiredPalette.bubblegum),
        sun,
        theme.accentLike(WiredPalette.sky),
      ],
      wall: night ? WiredPalette.mix(theme.textColor, sky, .84) : paper,
      water: night
          ? WiredPalette.mix(wiredNearestHue(theme.accents, 200), sky, .6)
          : WiredPalette.mix(wiredNearestHue(theme.accents, 200), paper, .82),
      violet: theme.accentLike(WiredPalette.grape),
      orange: theme.accentLike(WiredPalette.tangerine),
    );
  }

  final bool night;
  final Color sky;
  final Color frame;
  final Color sun;

  /// The rings of light around the sun or moon, from the outside in.
  final List<Color> glow;
  final Color cloud;

  /// The far, middle, and near hill.
  final List<Color> hills;
  final Color ridge;
  final Color stem;
  final Color leaf;

  /// The outline of the flowers and other small, bright things.
  final Color ink;
  final List<Color> flowers;

  /// What the trees are out in, whatever colour the sky is.
  final Color blossom;

  /// The colour of the grass blades on the nearest hill.
  Color get tuft => night ? hills[1] : WiredPalette.mix(ink, hills[2], .5);

  /// The grass a guest stands in: the leaves' own green, deep enough to draw a
  /// line with.
  Color get blade => night ? leaf : WiredPalette.mix(ink, leaf, .45);

  /// The rainbow's bands, from the outside in.
  final List<Color> rainbow;

  /// The walls and washes of a landmark.
  final Color wall;
  final Color water;
  final Color violet;
  final Color orange;

  /// The trunks of the trees, and anything else made of wood.
  Color get bark => night
      ? WiredPalette.mix(cloud, ink, .6)
      : WiredPalette.mix(ink, blossom, .72);

  /// The wash for a part of a landmark.
  Color landmark(LandmarkPaint paint) => switch (paint) {
    LandmarkPaint.paper => wall,
    LandmarkPaint.wood => bark,
    LandmarkPaint.sand => WiredPalette.mix(sun, wall, night ? .5 : .3),
    LandmarkPaint.light => sun,
    LandmarkPaint.water => water,
    LandmarkPaint.leaf => leaf,
    LandmarkPaint.pink => blossom,
    LandmarkPaint.violet => violet,
    LandmarkPaint.orange => orange,
    LandmarkPaint.ink => ink,
  };

  @override
  bool operator ==(Object other) =>
      other is _MeadowColors &&
      other.night == night &&
      other.sky == sky &&
      other.frame == frame &&
      other.sun == sun &&
      _same(other.glow, glow) &&
      other.cloud == cloud &&
      _same(other.hills, hills) &&
      other.ridge == ridge &&
      other.stem == stem &&
      other.leaf == leaf &&
      other.ink == ink &&
      _same(other.flowers, flowers) &&
      other.blossom == blossom &&
      _same(other.rainbow, rainbow) &&
      other.wall == wall &&
      other.water == water &&
      other.violet == violet &&
      other.orange == orange;

  static bool _same(List<Color> a, List<Color> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(
    night,
    sky,
    frame,
    sun,
    Object.hashAll(glow),
    cloud,
    Object.hashAll(hills),
    ridge,
    stem,
    leaf,
    ink,
    blossom,
    Object.hashAll(flowers),
    Object.hashAll(rainbow),
    wall,
    water,
    violet,
    orange,
  );
}

/// Everything that decides a meadow's ink, besides its size.
@immutable
class _MeadowSpec {
  const _MeadowSpec({
    required this.ground,
    required this.sky,
    required this.hills,
    required this.clouds,
    required this.crowded,
    required this.cloudsFrom,
    required this.sunPosition,
    required this.density,
    required this.trees,
    required this.visitors,
    required this.rainbow,
    required this.guest,
    required this.landmark,
    required this.landmarkPosition,
    required this.rtl,
    required this.seed,
    required this.corners,
    required this.drawConfig,
    required this.strokeWidth,
    required this.frameWidth,
    required this.colors,
  });

  final double ground;
  final bool sky;
  final bool hills;
  final bool clouds;

  /// Whether content fills the sky above the hills.
  final bool crowded;

  /// Where the open sky begins, as a fraction of the width. Negative
  /// measures from the right edge.
  final double cloudsFrom;
  final double sunPosition;
  final double density;
  final int trees;
  final bool visitors;
  final bool rainbow;

  /// Where a guest stands, as a fraction of the width from the left, or null
  /// without one.
  final double? guest;
  final WiredMeadowLandmark? landmark;

  /// Where the landmark stands, as a fraction of the width from the left.
  final double landmarkPosition;
  final bool rtl;
  final int seed;
  final BorderRadius corners;
  final DrawConfig drawConfig;
  final double strokeWidth;
  final double frameWidth;
  final _MeadowColors colors;

  @override
  bool operator ==(Object other) =>
      other is _MeadowSpec &&
      other.ground == ground &&
      other.sky == sky &&
      other.hills == hills &&
      other.clouds == clouds &&
      other.crowded == crowded &&
      other.cloudsFrom == cloudsFrom &&
      other.sunPosition == sunPosition &&
      other.density == density &&
      other.trees == trees &&
      other.visitors == visitors &&
      other.rainbow == rainbow &&
      other.guest == guest &&
      other.landmark == landmark &&
      other.landmarkPosition == landmarkPosition &&
      other.rtl == rtl &&
      other.seed == seed &&
      other.corners == corners &&
      other.drawConfig == drawConfig &&
      other.strokeWidth == strokeWidth &&
      other.frameWidth == frameWidth &&
      other.colors == colors;

  @override
  int get hashCode => Object.hashAll([
    ground,
    sky,
    hills,
    clouds,
    crowded,
    cloudsFrom,
    sunPosition,
    density,
    trees,
    visitors,
    rainbow,
    guest,
    landmark,
    landmarkPosition,
    rtl,
    seed,
    corners,
    drawConfig,
    strokeWidth,
    frameWidth,
    colors,
  ]);
}

/// Keeps the last few prepared scenes, enough for a `WiredBoil` cycle, so
/// growing flowers and rebuilt parents never regenerate ink.
class _SceneCache {
  static const _capacity = 4;
  final _scenes = <(_MeadowSpec, Size), _Scene>{};

  _Scene of(_MeadowSpec spec, Size size) {
    final key = (spec, size);
    final scene = _scenes.remove(key) ?? _Scene(spec, size);
    _scenes[key] = scene;
    if (_scenes.length > _capacity) _scenes.remove(_scenes.keys.first);
    return scene;
  }
}

class _MeadowPainter extends CustomPainter {
  _MeadowPainter({
    required this.growth,
    required this.air,
    required this.cache,
    required this.spec,
  }) : super(repaint: Listenable.merge([growth, air]));

  final Animation<double> growth;
  final MeadowBreeze air;
  final _SceneCache cache;
  final _MeadowSpec spec;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    cache.of(spec, size).paint(canvas, size, growth.value, air);
  }

  @override
  bool shouldRepaint(_MeadowPainter oldDelegate) => oldDelegate.spec != spec;
}

/// The petals in the air, over the scene and behind the guest, so they never
/// hide its face.
class _PetalPainter extends CustomPainter {
  _PetalPainter({required this.air, required this.cache, required this.spec})
    : super(repaint: air);

  final MeadowBreeze air;
  final _SceneCache cache;
  final _MeadowSpec spec;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || air.petals.isEmpty) return;
    cache.of(spec, size).paintPetals(canvas, air);
  }

  @override
  bool shouldRepaint(_PetalPainter oldDelegate) => oldDelegate.spec != spec;
}

/// One prepared drawing that moves into place as the meadow grows.
class _Actor {
  const _Actor(
    this.ink,
    this.at, {
    this.start = 0,
    this.end = 1,
    this.from = Offset.zero,
    this.grows = false,
    this.lean = 0,
    this.flex = 0,
    this.drift = 0,
    this.turns = false,
  });

  final RoughDrawing ink;

  /// Where the drawing's origin rests.
  final Offset at;

  /// The part of the meadow's growth this drawing moves in.
  final double start;
  final double end;

  /// The offset it travels in from.
  final Offset from;

  /// Whether it springs up from its origin.
  final bool grows;

  /// Its resting tilt, in radians.
  final double lean;

  /// How much of the breeze's lean it takes, from 0 for something stiff.
  final double flex;

  /// How far a full lean of the breeze carries it sideways, for something in
  /// the air.
  final double drift;

  /// Whether the breeze turns it about its origin, as it does a sail.
  final bool turns;

  void paint(Canvas canvas, double growth, double width, MeadowBreeze air) {
    final t = ((growth - start) / (end - start)).clamp(0.0, 1.0);
    if (grows && t == 0) return;
    final eased = WiredCurves.springy.transform(t);
    final blown = flex == 0 && drift == 0 ? 0.0 : air.leanAt(at.dx / width);
    final position =
        at + from * (1 - eased) + Offset(blown, -blown.abs() * .4) * drift;
    canvas
      ..save()
      ..translate(position.dx, position.dy)
      ..rotate((lean + blown * flex) * eased + (turns ? air.turn : 0));
    if (grows) canvas.scale(eased);
    ink.paint(canvas);
    canvas.restore();
  }
}

/// The meadow's ink for one size, prepared once and painted each frame.
class _Scene {
  _Scene(this.spec, this.size)
    : _random = math.Random(spec.seed),
      _wobble = spec.drawConfig.roughness.clamp(0, 3).toDouble() {
    if (_landmark case final landmark?) {
      final box = landmark.box;
      // With some air over it, so nothing perches on top.
      _taken.add(
        Rect.fromLTRB(box.left, box.top - _g * .14, box.right, box.bottom),
      );
    }
    if (spec.sky) {
      _drawSky();
    } else if (spec.hills && size.height > _g * 2.4) {
      _drawOpenAir();
    }
    _drawHills();
  }

  final _MeadowSpec spec;
  final Size size;

  /// The hand every line is drawn with.
  math.Random _random;
  final double _wobble;
  final _actors = <_Actor>[];

  /// The room already spoken for by the sun, clouds, crowns, and flower
  /// heads, so later drawings settle where the sky is clear.
  final _taken = <Rect>[];
  RoughDrawing? _frame;
  RoughDrawing? _paper;

  double get _g => spec.ground;
  double get _horizon => size.height - _g;
  _MeadowColors get _colors => spec.colors;

  void paint(Canvas canvas, Size size, double growth, MeadowBreeze air) {
    canvas.save();
    if (spec.sky) {
      canvas.clipRRect(spec.corners.toRRect((Offset.zero & size).deflate(1)));
      _paper?.paint(canvas);
    } else {
      // Without a sky to hold them in, tall flowers may stand above the box.
      canvas.clipRect(Rect.fromLTRB(0, -_g, size.width, size.height));
      if (_horizon > 0) _paintAir(canvas, size);
    }
    for (final actor in _actors) {
      actor.paint(canvas, growth, size.width, air);
    }
    canvas.restore();
    _frame?.paint(canvas);
  }

  /// One petal in each of the flowers' colours, drawn with its tip upwards.
  late final List<RoughDrawing> _loose = [
    for (final color in _colors.flowers)
      _ink(
        [
          _smooth(
            [
              for (final (x, y) in const [
                (0.0, 1.0),
                (-.62, .1),
                (-.5, -.72),
                (0.0, -1.0),
                (.5, -.72),
                (.62, .1),
              ])
                Offset(x, y) * _g * .08,
            ],
            closed: true,
            wobble: .2,
          ),
        ],
        fill: color,
        color: _colors.ink,
        width: .7,
      ),
  ];

  /// The petals a tap knocked loose, in front of the flowers.
  void paintPetals(Canvas canvas, MeadowBreeze air) {
    canvas.save();
    if (spec.sky) {
      canvas.clipRRect(spec.corners.toRRect((Offset.zero & size).deflate(1)));
    }
    for (final petal in air.petals) {
      canvas
        ..save()
        ..translate(
          petal.x * size.width + petal.aside * _g,
          size.height - petal.up * _g,
        )
        ..rotate(petal.angle)
        ..scale(petal.size);
      _loose[petal.wash % _loose.length].paint(canvas);
      canvas.restore();
    }
    canvas.restore();
  }

  /// A breath of the sky's colour, brightest along the hills and gone well
  /// before the top of the box, so a meadow at the foot of a page never grows
  /// out of bare paper. Deep air is coloured most of the way up.
  void _paintAir(Canvas canvas, Size size) {
    final top = math.max(0.0, _horizon - math.max(_g * 2.6, _horizon * .85));
    final air = Rect.fromLTRB(0, top, size.width, size.height);
    canvas.drawRect(
      air,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_colors.sky.withValues(alpha: 0), _colors.sky],
          stops: [0, ((_horizon + _g * .1 - top) / air.height).clamp(.01, 1)],
        ).createShader(air),
    );
  }

  double _between(double low, double high) =>
      low + _random.nextDouble() * (high - low);

  /// How far [box] stands from the nearest drawing already placed, or a
  /// negative depth when they overlap.
  double _clearance(Rect box) {
    var least = double.infinity;
    for (final other in _taken) {
      final dx = math.max(other.left - box.right, box.left - other.right);
      final dy = math.max(other.top - box.bottom, box.top - other.bottom);
      least = math.min(
        least,
        dx > 0 && dy > 0 ? math.sqrt(dx * dx + dy * dy) : math.max(dx, dy),
      );
    }
    return least;
  }

  // ----- Ink -----

  /// A drawing of [fill] washed inside [closed] contours and outlined, with
  /// extra open [strokes] on top.
  RoughDrawing _ink(
    List<List<Op>> closed, {
    Color? fill,
    required Color color,
    double width = 1,
    List<List<Op>> strokes = const [],
    bool outlined = true,
  }) => RoughDrawing(
    Drawable(
      options: spec.drawConfig,
      sets: [
        if (fill != null)
          for (final ops in closed) OpSet(type: OpSetType.fillPath, ops: ops),
        if (outlined)
          for (final ops in closed) OpSet(type: OpSetType.path, ops: ops),
        for (final ops in strokes) OpSet(type: OpSetType.path, ops: ops),
      ],
    ),
    WiredBase.pathPainter(spec.strokeWidth * width, color: color),
    Paint()..color = fill ?? const Color(0x00000000),
  );

  /// A smooth contour through [points], each nudged by an unsteady hand.
  List<Op> _smooth(
    List<Offset> points, {
    bool closed = false,
    double wobble = .6,
  }) {
    final reach = _wobble * wobble;
    final hand = [
      for (final point in points)
        point + Offset(_between(-reach, reach), _between(-reach, reach)),
    ];
    Offset at(int i) =>
        closed ? hand[i % hand.length] : hand[i.clamp(0, hand.length - 1)];
    PointD point(Offset o) => PointD(o.dx, o.dy);

    return [
      Op.move(point(hand.first)),
      for (var i = 0; i < hand.length - (closed ? 0 : 1); i++)
        Op.curveTo(
          point(
            at(i) + (at(i + 1) - at(i - 1 + hand.length * _one(closed))) / 6,
          ),
          point(at(i + 1) - (at(i + 2) - at(i)) / 6),
          point(at(i + 1)),
        ),
    ];
  }

  int _one(bool closed) => closed ? 1 : 0;

  /// Straight sides between [corners], each bowed a little by the hand that
  /// drew it.
  List<Op> _sides(List<Offset> corners, {bool closed = false}) {
    final reach = _wobble * .4;
    final hand = [
      for (final corner in corners)
        corner + Offset(_between(-reach, reach), _between(-reach, reach)),
    ];
    return [
      Op.move(_d(hand.first)),
      for (var i = 0; i < hand.length - (closed ? 0 : 1); i++)
        () {
          final (from, to) = (hand[i], hand[(i + 1) % hand.length]);
          final way = to - from;
          final bow = Offset(-way.dy, way.dx) * (_between(-.02, .02) * _wobble);
          return Op.curveTo(
            _d(from + way / 3 + bow),
            _d(from + way * 2 / 3 + bow),
            _d(to),
          );
        }(),
    ];
  }

  List<Offset> _circle(Offset centre, double radius, {double squash = 1}) => [
    for (var i = 0; i < 8; i++)
      centre +
          Offset(
            math.cos(i * math.pi / 4) * radius,
            math.sin(i * math.pi / 4) * radius * squash,
          ),
  ];

  RoughDrawing _doodle(
    WiredDoodleKind kind,
    double side, {
    required Color fill,
    required Color color,
    double width = .75,
  }) {
    final scale = side / 100;
    PointD point(DoodlePoint p) =>
        PointD((p.x - 50) * scale, (p.y - 50) * scale);
    final closed = <List<Op>>[];
    final open = <List<Op>>[];
    for (final stroke in doodleGeometry(
      kind,
      seed: spec.seed + _random.nextInt(1000),
      amplitude: _wobble,
    )) {
      final ops = <Op>[];
      walkDoodleStroke(
        stroke,
        moveTo: (start) => ops.add(Op.move(point(start))),
        curveTo: (curve) => ops.add(
          Op.curveTo(point(curve.first), point(curve.second), point(curve.end)),
        ),
      );
      (stroke.closed ? closed : open).add(ops);
    }
    return _ink(closed, fill: fill, color: color, width: width, strokes: open);
  }

  // ----- Sky -----

  /// The middle of the sun or moon, kept inside the frame.
  double get _sunX {
    final margin = _g * .56;
    return (size.width * spec.sunPosition)
        .clamp(margin, math.max(margin, size.width - margin))
        .toDouble();
  }

  double get _moonY =>
      math.max(_g * .44, _horizon - _g * (spec.crowded ? .24 : .42));

  void _drawSky() {
    final w = size.width;
    final h = size.height;
    final corners = spec.corners;
    // Square corners belong to a scene that fills something else, such as a
    // window, so it has no frame of its own.
    if (corners != BorderRadius.zero) {
      // The theme's own stream, which whatever was drawn last has moved on.
      spec.drawConfig.randomizer.reset();
      _frame = RoughDrawing(
        Generator(spec.drawConfig, NoFiller()).roundedRectangle(
          1,
          1,
          math.max(1, w - 2),
          math.max(1, h - 2),
          corners.topLeft.x,
          corners.topRight.x,
          corners.bottomRight.x,
          corners.bottomLeft.x,
        ),
        WiredBase.pathPainter(spec.frameWidth, color: _colors.frame),
        Paint(),
      );
    }
    _paper = _ink(
      [
        [
          Op.move(PointD(0, 0)),
          Op.lineTo(PointD(w, 0)),
          Op.lineTo(PointD(w, h)),
          Op.lineTo(PointD(0, h)),
        ],
      ],
      fill: _colors.sky,
      color: _colors.frame,
      outlined: false,
    );

    final x = _sunX;
    _taken.add(
      Rect.fromCircle(
        center: Offset(x, _colors.night ? _moonY : _horizon + _g * .12),
        radius: _g * (_colors.night ? .34 : .66),
      ),
    );
    if (_colors.night) {
      _drawStars(x);
      final radius = _g * (spec.crowded ? .27 : .34);
      _actors.add(
        _Actor(
          RoughDrawing.layers([_glow(radius * 1.5), _moon(radius)]),
          Offset(x, _moonY),
          end: .7,
          from: Offset(0, _g * .8),
        ),
      );
    } else {
      _sunrise = _actors.length;
      _actors.add(
        _Actor(
          RoughDrawing.layers([_glow(_g * .82), _sun(_g * .38)]),
          Offset(x, _horizon + _g * .12),
          end: .7,
          from: Offset(0, _g * .9),
        ),
      );
    }
    if (spec.rainbow && !_colors.night) _drawRainbow();
    if (spec.clouds) _drawClouds(x);
  }

  /// Where the sun stands among the [_actors], when there is one.
  int? _sunrise;

  /// Lifts the sun where the far hill swells in front of it, so at least half
  /// of it shows over [crest]. Under words that fill the width it stays low.
  void _raiseSun(double Function(double x) crest) {
    final index = _sunrise;
    if (index == null || _under) return;
    final sun = _actors[index];
    final up = crest(sun.at.dx) - _g * .02;
    if (up >= sun.at.dy) return;
    final at = Offset(sun.at.dx, up);
    _actors[index] = _Actor(sun.ink, at, end: sun.end, from: sun.from);
    _taken.add(Rect.fromCircle(center: at, radius: _g * .66));
  }

  /// Above a meadow with no sky of its own, a tall scene still has stars at
  /// night and a few clouds by day, so the paper over the hills is not bare.
  void _drawOpenAir() {
    // The deeper the air, the more there is in it, all the way up.
    final layers = (_horizon / (_g * 1.8)).floor().clamp(1, 4);
    if (_colors.night) {
      _drawStars(-_g, layers: layers);
    } else if (spec.clouds && (spec.visitors || layers > 1)) {
      _drawClouds(-_g * 4, layers: layers);
    }
  }

  /// Where the rainbow stands: on the side of the sun with more open sky.
  /// Null without one, or where the sky has no room for it.
  late final ({double middle, double outer, double band})? _bow = () {
    if (!spec.rainbow || !spec.sky) return null;
    final sun = _sunX;
    final band = _g * .15;
    final outer = math.min(
      _g * 1.5,
      // On a phone the words fill the sky, so the bow keeps under them.
      size.width < _g * 6.5
          ? (_horizon + _g * .2) * .42
          : _horizon + _g * .2 - _g * .1,
    );
    if (outer < band * (_colors.rainbow.length + 2)) return null;
    final open = spec.cloudsFrom < 0
        ? (0.0, size.width * -spec.cloudsFrom)
        : (size.width * spec.cloudsFrom, size.width);
    final middle = sun - open.$1 > open.$2 - sun
        ? math.max(open.$1 + outer * .7, sun - outer - _g * 1.1)
        : math.min(open.$2 - outer * .7, sun + outer + _g * 1.1);
    return (middle: middle, outer: outer, band: band);
  }();

  /// A bow over the hills in the colours of the washes.
  void _drawRainbow() {
    final bow = _bow;
    if (bow == null) return;
    final (:middle, :outer, :band) = bow;
    final count = _colors.rainbow.length;
    final foot = _horizon + _g * .2;
    List<Op> arc(double radius) => _smooth([
      for (var step = 0; step <= 12; step++)
        Offset.fromDirection(math.pi + math.pi * step / 12, radius),
    ], wobble: .5);
    _actors.add(
      _Actor(
        RoughDrawing.layers([
          for (final (i, color) in _colors.rainbow.indexed)
            _ink(
              const [],
              color: color,
              // A little overlap, so no sky shows between the bands.
              width: band * 1.12 / spec.strokeWidth,
              strokes: [arc(outer - band * (i + .5))],
            ),
          // Inked like everything else in the scene, band by band.
          _ink(
            const [],
            color: _colors.ink,
            strokes: [
              for (var i = 0; i <= count; i++) arc(outer - band * i),
            ],
          ),
        ]),
        Offset(middle, foot),
        start: .15,
        end: .8,
        from: Offset(0, _g * .7),
      ),
    );
    _taken.add(
      Rect.fromLTRB(middle - outer, foot - outer, middle + outer, foot),
    );
  }

  /// Two soft rings of light, the outer one [reach] and a half across.
  RoughDrawing _glow(double reach) => RoughDrawing.layers([
    for (final (i, color) in _colors.glow.indexed)
      _ink(
        [
          _smooth(
            _circle(Offset.zero, reach * (i == 0 ? 1.5 : 1)),
            closed: true,
          ),
        ],
        fill: color,
        color: color,
        outlined: false,
      ),
  ]);

  RoughDrawing _sun(double radius) {
    const rays = 14;
    return RoughDrawing.layers([
      _ink(
        const [],
        color: _colors.sun,
        width: 2.1,
        strokes: [
          for (var i = 0; i < rays; i++)
            () {
              final angle = i * 2 * math.pi / rays;
              final way = Offset(math.cos(angle), math.sin(angle));
              final long = i.isEven ? 1.72 : 1.5;
              return _smooth([way * radius * 1.26, way * radius * long]);
            }(),
        ],
      ),
      _ink(
        [_smooth(_circle(Offset.zero, radius), closed: true)],
        fill: _colors.sun,
        color: _colors.ink,
      ),
    ]);
  }

  /// A crescent: a round outer edge and a shallower inner one.
  RoughDrawing _moon(double radius) {
    final points = [
      for (var i = 0; i <= 8; i++)
        Offset.fromDirection(math.pi * (.28 + i * 1.24 / 8), radius),
      for (var i = 1; i < 6; i++)
        Offset(radius * .42, -radius * .16) +
            Offset.fromDirection(
              math.pi * (1.42 - i * .86 / 6),
              radius * .86,
            ),
    ];
    return _ink(
      [_smooth(points, closed: true, wobble: .3)],
      fill: _colors.sun,
      color: _colors.ink,
    );
  }

  void _drawStars(double moon, {int layers = 1}) {
    final across = (size.width / 90).clamp(3, 14).round();
    for (var i = 0; i < across * layers; i++) {
      final x = size.width * (i % across + _between(.2, .8)) / across;
      if ((x - moon).abs() < _g * .55) continue;
      final side = _g * _between(.1, .2);
      _actors.add(
        _Actor(
          _doodle(
            WiredDoodleKind.sparkle,
            side,
            fill: _colors.sun,
            color: _colors.sun,
            width: .4,
          ),
          Offset(
            x,
            !spec.crowded
                ? _layer(
                    i ~/ across,
                    layers,
                    _g * .16,
                    math.max(_g * .2, _horizon - _g * .1),
                  )
                : _horizon - _g * _between(.14, .32),
          ),
          start: .2 + i % across * .02,
          end: .6 + i % across * .02,
          grows: true,
        ),
      );
    }
  }

  /// Somewhere in the [index]th of so many [layers] of air from [low] to
  /// [high].
  double _layer(int index, int layers, double low, double high) {
    final deep = (high - low) / layers;
    return low + deep * (index + _random.nextDouble());
  }

  void _drawClouds(double sun, {int layers = 1}) {
    final room = _horizon - _g * .1;
    if (room < _g * .4) return;
    final from = spec.cloudsFrom;
    final left = from > 0 ? size.width * from : 0.0;
    final span = size.width * (1 - from.abs());
    final count = (span / 300).clamp(1, 4).round();
    final crowns = _treePlaces.map(_crown).toList();
    _taken.addAll(crowns);
    for (var i = 0; i < count * layers; i++) {
      final wide = math.min(_g * _between(.62, .95), size.width * .3);
      // Try a few places in this cloud's part of the sky, and leave the
      // cloud out when a tree or the sun fills them all.
      for (var attempt = 0; attempt < 8; attempt++) {
        final at = Offset(
          left + span * (i % count + _between(.2, .8)) / count,
          // Well under the top edge, never grazing it.
          _layer(
            i ~/ count,
            layers,
            wide * .29 + _g * .12,
            math.max(
              wide * .31 + _g * .12,
              room * (layers == 1 ? .5 : .85),
            ),
          ),
        );
        final box = Rect.fromLTRB(
          at.dx - wide * .5,
          at.dy - wide * .28,
          at.dx + wide * .5,
          at.dy + wide * .2,
        );
        if (_clearance(box) < _g * .14) continue;
        _taken.add(box);
        _actors.add(
          _Actor(
            _cloud(wide),
            at,
            end: .8,
            from: Offset(at.dx < size.width / 2 ? -_g * .5 : _g * .5, 0),
          ),
        );
        break;
      }
    }
    if (!_colors.night && spec.visitors && span > _g * 4) {
      // Clear of the sun and its rays, on whichever side has more sky.
      final after = sun + _g * 1.1;
      final x = after + _g * 1.2 < size.width ? after : sun - _g * 1.7;
      final flock = Rect.fromLTWH(
        x - _g * .1,
        _horizon - _g * .56,
        _g * .7,
        _g * .36,
      );
      if (_clearance(flock) > 0) {
        _taken.add(flock);
        _drawBirds(x);
      }
    }
    // The trees claim their own room as they grow.
    crowns.forEach(_taken.remove);
  }

  /// Three far birds, each two strokes of the pen.
  void _drawBirds(double x) {
    for (final (dx, dy, scale) in const [
      (0.0, 0.0, 1.0),
      (.3, -.12, .8),
      (.46, .1, .7),
    ]) {
      final wing = _g * .1 * scale;
      _actors.add(
        _Actor(
          _ink(
            const [],
            color: _colors.ink,
            width: .8,
            strokes: [
              _smooth([
                Offset(-wing, -wing * .3),
                Offset(-wing * .5, -wing * .62),
                Offset.zero,
                Offset(wing * .5, -wing * .62),
                Offset(wing, -wing * .3),
              ], wobble: .3),
            ],
          ),
          Offset(x + dx * _g, _horizon - _g * .34 + dy * _g),
          end: .9,
          from: Offset(-_g * .8, -_g * .2),
        ),
      );
    }
  }

  RoughDrawing _cloud(double width) => _ink(
    [
      _smooth(
        [
          // Four round puffs on a flat foot.
          for (final (x, y) in const [
            (-.31, .21),
            (-.41, .18),
            (-.47, .1),
            (-.47, 0),
            (-.41, -.09),
            (-.32, -.12),
            (-.26, -.23),
            (-.16, -.29),
            (-.04, -.28),
            (.05, -.2),
            (.14, -.22),
            (.23, -.2),
            (.29, -.14),
            (.32, -.06),
            (.4, -.04),
            (.46, .02),
            (.47, .11),
            (.42, .18),
            (.34, .21),
            (0, .2),
          ])
            Offset(x * width, y * width),
        ],
        closed: true,
        wobble: .4,
      ),
    ],
    fill: _colors.cloud,
    color: _colors.night ? _colors.cloud : _colors.ink,
    width: .75,
  );

  // ----- Ground -----

  /// Whether words fill the width of the sky, so a landmark has to stay below
  /// the last line and leaves no room for one in the air.
  bool get _under => spec.crowded && !spec.clouds;

  /// The landmark, how tall it is drawn, where its foot stands, and the room
  /// it takes. Null without one, or where the scene has no room for it.
  late final ({
    LandmarkGeometry shape,
    double tall,
    double x,
    Rect box,
  })?
  _landmark = () {
    final kind = spec.landmark;
    if (kind == null) return null;
    final shape = landmarkGeometry(kind);
    if (!spec.hills && shape.ground != LandmarkGround.lawn) return null;
    if (_under && shape.ground == LandmarkGround.sky) return null;
    final foot = switch (shape.ground) {
      LandmarkGround.sky => _horizon - _g * .25,
      LandmarkGround.lawn => size.height - _g * .2,
      LandmarkGround.hill || LandmarkGround.crest => size.height - _g * .68,
    };
    final tall = math.min(
      _g * (shape.ground == LandmarkGround.sky ? .8 : 1) * (_under ? .62 : 1),
      // Never past the top of a low scene.
      (foot - _g * .1) / shape.top,
    );
    if (tall < _g * .3) return null;
    final half = shape.half * tall;
    final x = (size.width * spec.landmarkPosition)
        .clamp(half, math.max(half, size.width - half))
        .toDouble();
    return (
      shape: shape,
      tall: tall,
      x: x,
      box: Rect.fromLTRB(x - half, foot - shape.top * tall, x + half, foot),
    );
  }();

  /// Draws the landmark with its foot on [crest], when it stands on [ground].
  void _build(LandmarkGround ground, double Function(double x) crest) {
    final landmark = _landmark;
    if (landmark == null || landmark.shape.ground != ground) return;
    final (:shape, :tall, :x, box: _) = landmark;
    final foot = crest(x);
    // Drawn by a hand of its own, so putting one in redraws nothing else.
    final hand = _random;
    _random = math.Random(spec.seed);
    final airborne = ground == LandmarkGround.sky;
    _actors.add(
      _Actor(
        _parts(shape.shapes, (p) {
          final bend = ground == LandmarkGround.crest
              ? crest(x + p.$1 * tall) - foot
              : 0.0;
          return Offset(p.$1 * tall, -p.$2 * tall + bend);
        }),
        Offset(x, foot),
        start: .15,
        end: .75,
        from: airborne ? Offset(_g, 0) : Offset.zero,
        grows: !airborne,
        drift: airborne ? _g * .5 : 0,
      ),
    );
    if (shape.sails.isNotEmpty) {
      final hub = Offset(shape.hub.$1, -shape.hub.$2) * tall;
      _actors.add(
        _Actor(
          _parts(shape.sails, (p) => Offset(p.$1, -p.$2) * tall),
          Offset(x, foot) + hub,
          start: .15,
          end: .75,
          // Up from the foot, along with what holds them.
          from: -hub,
          grows: true,
          turns: true,
        ),
      );
    }
    _random = hand;
  }

  /// The ink of a landmark's [shapes], with each point placed by [at].
  RoughDrawing _parts(
    List<LandmarkShape> shapes,
    Offset Function(LandmarkPoint point) at,
  ) => RoughDrawing.layers([
    for (final part in shapes)
      () {
        final points = [for (final point in part.points) at(point)];
        final ops = part.smooth
            ? _smooth(points, closed: part.closed, wobble: .3)
            : _sides(points, closed: part.closed);
        final color = _colors.landmark(part.paint);
        return part.closed
            ? _ink(
                [ops],
                fill: color,
                color: _colors.ink,
                width: part.width,
                outlined: part.outlined,
              )
            : _ink(
                const [],
                color: color,
                width: part.width,
                strokes: [ops],
              );
      }(),
  ]);

  void _drawHills() {
    if (spec.hills) _drawFarHills();
    final near = _hill(crest: .38, sway: .1, span: 7.4, fill: 2);
    _actors.add(
      _Actor(near.ink, Offset.zero, end: .6, from: Offset(0, _g * .5)),
    );
    _build(LandmarkGround.lawn, (x) => near.crest(x) + _g * .14);
    _tufts(near.crest);
    _daisies(near.crest);
    _plant(
      near.crest,
      [for (final clump in _drifts) ...clump],
      height: (.38, .7),
      start: .35,
    );
    if (spec.visitors) _visit();
  }

  /// The two hills behind the lawn, with the trees and the smaller flowers.
  void _drawFarHills() {
    final far = _hill(crest: .96, sway: .13, span: 4.6, fill: 0);
    _actors.add(
      _Actor(far.ink, Offset.zero, end: .5, from: Offset(0, _g * .3)),
    );
    _raiseSun(far.crest);
    // In the air, with a little of it between the basket and the hill.
    _build(
      LandmarkGround.sky,
      (x) => math.min(_horizon, far.crest(x)) - _g * .1,
    );

    final middle = _hill(crest: .7, sway: .12, span: 5.8, fill: 1);
    _actors.add(
      _Actor(middle.ink, Offset.zero, end: .55, from: Offset(0, _g * .4)),
    );
    _build(LandmarkGround.hill, (x) => middle.crest(x) + _g * .06);
    _growTrees(middle.crest);
    _build(LandmarkGround.crest, (x) => middle.crest(x) + _g * .04);
    // Small flowers further away fill the gaps between the near clumps.
    final clumps = _drifts;
    _plant(
      middle.crest,
      [
        for (final (i, clump) in clumps.indexed)
          if (i > 0)
            for (final step in i.isEven ? const [.5] : const [.36, .66])
              (
                x: clumps[i - 1].last.x * (1 - step) + clump.first.x * step,
                tall: _between(0, 1),
              ),
      ],
      height: (.26, .36),
      start: .25,
      away: true,
    );
  }

  /// A hill whose crest stands [crest] of the ground's height, swaying by
  /// [sway] over waves [span] ground heights long.
  ({RoughDrawing ink, double Function(double x) crest}) _hill({
    required double crest,
    required double sway,
    required double span,
    required int fill,
  }) {
    final phase = _between(0, math.pi * 2);
    final slope = _between(-.05, .05);
    double height(double x) {
      final u = x / (_g * span) * math.pi * 2 + phase;
      final lift =
          math.sin(u) * sway +
          math.sin(u * 2.3 + phase) * sway * .3 +
          slope * (x / size.width - .5);
      return size.height - _g * (crest + lift);
    }

    final step = _g * .5;
    final ridge = [
      for (var x = -step; x < size.width + step * 2; x += step)
        Offset(x, height(x)),
    ];
    final contour = _smooth(ridge);
    final color = _colors.hills[fill];

    return (
      ink: RoughDrawing.layers([
        _ink(
          [
            [
              ...contour,
              Op.lineTo(PointD(ridge.last.dx, size.height + _g)),
              Op.lineTo(PointD(ridge.first.dx, size.height + _g)),
            ],
          ],
          fill: color,
          color: color,
          outlined: false,
        ),
        _ink(const [], color: _colors.ridge, width: .8, strokes: [contour]),
      ]),
      crest: height,
    );
  }

  /// Where trees may stand along the hill, in the order they are grown: the
  /// end half first, away from content at the start.
  static const _treeSpots = [
    .63, .94, .71, .87, .79, .55, .47, .39, .31, .23, .15, .07, //
  ];

  /// The trees with room to stand: where, and how tall.
  late final List<({double x, double tall})> _treePlaces = () {
    final places = <({double x, double tall})>[];
    for (final spot in _treeSpots) {
      if (places.length == spec.trees) break;
      final x = size.width * (spec.rtl ? 1 - spot : spot);
      // Under content, which fills the width or keeps to its start, a tree
      // stays below the last line.
      final under = spec.crowded && (!spec.clouds || spot < .5);
      final tall = _g * (under ? .58 : .98);
      if (spec.sky && (x - _sunX).abs() < _g * .95) continue;
      if (_guestX case final guest? when (x - guest).abs() < _g * 1.15) {
        continue;
      }
      if (_landmark case final landmark?
          when (x - landmark.x).abs() <
              landmark.shape.half * landmark.tall + tall * .42) {
        continue;
      }
      // Under the middle of a rainbow or clear of it, never across its foot.
      if (_bow case final bow?) {
        final away = (x - bow.middle).abs();
        if (away > bow.outer * .3 && away < bow.outer + tall * .5) continue;
      }
      if (places.any((other) => (x - other.x).abs() < tall * .8)) continue;
      places.add((x: x, tall: tall * (places.length.isEven ? 1 : .82)));
    }
    return places;
  }();

  /// The middle of the guest, which keeps within the scene's sides.
  late final double? _guestX = switch (spec.guest) {
    null => null,
    final at => at * (size.width - _g * _guestSize) + _g * _guestSize / 2,
  };

  /// What stands on the hills already, and how far flowers keep from the
  /// middle of each: the trunks and the guest.
  late final List<({double x, double reach})> _standing = [
    for (final tree in _treePlaces) (x: tree.x, reach: tree.tall * .28),
    if (_guestX case final guest?) (x: guest, reach: _g * .84),
    // Flowers may lean over the edge of a landmark, but would hide a small one.
    if (_landmark case final landmark?
        when _under && landmark.shape.ground != LandmarkGround.lawn)
      (x: landmark.x, reach: landmark.shape.half * landmark.tall + _g * .1)
    else if (_landmark case final landmark? when landmark.shape.clear > 0)
      (
        x: landmark.x,
        reach: landmark.shape.clear * landmark.tall + (_under ? _g * .14 : 0),
      ),
  ];

  /// Whether the lawn at [x] is under a pond or a path.
  bool _paved(double x) => switch (_landmark) {
    final landmark? when landmark.shape.ground == LandmarkGround.lawn =>
      (x - landmark.x).abs() < landmark.shape.half * landmark.tall,
    _ => false,
  };

  /// The room a tree's crown takes, on a hill about as tall as the middle
  /// one.
  Rect _crown(({double x, double tall}) tree) {
    final root = size.height - _g * .7;
    return Rect.fromLTRB(
      tree.x - tree.tall * .46,
      root - tree.tall - _g * .1,
      tree.x + tree.tall * .46,
      root - tree.tall * .36,
    );
  }

  /// Blossom trees along the middle hill.
  void _growTrees(double Function(double x) crest) {
    for (final (i, tree) in _treePlaces.indexed) {
      _taken.add(_crown(tree));
      _actors.add(
        _Actor(
          _tree(tree.tall, pale: i.isOdd),
          Offset(tree.x, crest(tree.x) + _g * .06),
          start: .2 + i * .04,
          end: (.75 + i * .04).clamp(.75, 1.0),
          grows: true,
          flex: .16,
        ),
      );
    }
  }

  /// A tree in blossom, [tall] from its root at the origin to its crown. A
  /// [pale] one is nearly white by day.
  RoughDrawing _tree(double tall, {required bool pale}) {
    Offset p(double x, double y) => Offset(x * tall, -y * tall);
    final blossom = _colors.blossom;
    final crown = _colors.night
        ? WiredPalette.mix(blossom, _colors.sky, .78)
        : WiredPalette.mix(blossom, _colors.cloud, pale ? .24 : .72);
    final bark = _colors.bark;

    return RoughDrawing.layers([
      _ink(
        [
          _smooth(
            [
              p(-.09, 0),
              p(-.045, .2),
              p(-.05, .5),
              p(.05, .5),
              p(.04, .2),
              p(.09, 0),
            ],
            closed: true,
            wobble: .3,
          ),
        ],
        fill: bark,
        color: _colors.ink,
        width: .75,
      ),
      _ink(
        [
          _smooth(
            [
              for (final (x, y) in const [
                (-.36, .42),
                (-.45, .56),
                (-.38, .7),
                (-.28, .74),
                (-.24, .9),
                (-.06, 1.0),
                (.1, .93),
                (.27, .92),
                (.36, .77),
                (.46, .68),
                (.43, .5),
                (.28, .42),
                (.1, .4),
                (-.1, .36),
              ])
                p(x, y),
            ],
            closed: true,
          ),
        ],
        fill: crown,
        color: _colors.ink,
        width: .8,
      ),
      // Loose blossoms on the crown, and a few on the grass.
      for (final (x, y) in const [
        (-.24, .58),
        (-.1, .82),
        (.06, .62),
        (.24, .76),
        (.28, .54),
        (-.2, .06),
        (.2, -.02),
        (.3, .1),
      ])
        _ink(
          [
            _smooth(
              _circle(p(x, y), tall * (y > .2 ? .05 : .03)),
              closed: true,
              wobble: .3,
            ),
          ],
          fill: blossom,
          color: _colors.ink,
          outlined: false,
        ),
    ]);
  }

  void _tufts(double Function(double x) crest) {
    final color = _colors.tuft;
    for (
      var x = _g * _between(.2, .5);
      x < size.width;
      x += _g * _between(.5, 1.1)
    ) {
      final blade = _g * _between(.07, .11);
      // The guest's own grass covers these.
      if (_guestX case final guest? when (x - guest).abs() < _g * .8) continue;
      if (_paved(x)) continue;
      _actors.add(
        _Actor(
          _ink(
            const [],
            color: color,
            width: .75,
            strokes: [
              for (final lean in const [-.7, 0.0, .7])
                _smooth([
                  Offset(lean * blade * .4, 0),
                  Offset(lean * blade * .6, -blade * .6),
                  Offset(lean * blade * 1.3, -blade * (1.2 - lean.abs() * .3)),
                ], wobble: .3),
            ],
          ),
          Offset(x, crest(x) + _g * _between(.1, .28)),
          start: .3,
          end: .7,
          grows: true,
        ),
      );
    }
  }

  late final List<List<({double x, double tall})>> _drifts = _clumps();

  /// The room each near flower gets, in ground heights.
  static const _flowerSpacing = .8;

  /// Where the near flowers grow: in drifts with open grass between them, the
  /// way seeds fall. Each has a height from 0, low, to 1, tall: a drift
  /// rises to a tall bloom or two and falls away again at its ends.
  List<List<({double x, double tall})>> _clumps() {
    if (spec.density == 0) return const [];
    final gap = _g * _flowerSpacing / spec.density;
    // No flower is cut in half by the end of the scene.
    final end = size.width - _g * .3;
    // A wide field has room for a proper lawn between its drifts; a phone's
    // keeps them closer.
    final lawn = (size.width / (_g * 13)).clamp(.45, 1.0);
    final clumps = <List<({double x, double tall})>>[];
    var x = _g * _between(.3, .5);
    while (x < end) {
      final count = 3 + _random.nextInt(3);
      final peak = 1 + _random.nextInt(count - 2);
      clumps.add([
        for (var i = 0; i < count && (i == 0 || x < end); i++)
          () {
            final at = x;
            x += gap * _between(.46, .62);
            return (
              x: at,
              tall: i == peak
                  ? 1.0
                  : (i - peak).isOdd
                  ? _between(0, .3)
                  : _between(.4, .7),
            );
          }(),
      ]);
      x += gap * lawn * _between(1.5, 2.9);
    }
    return clumps;
  }

  /// Tiny lawn daisies on the near hill, too small for the pen to outline.
  void _daisies(double Function(double x) crest) {
    if (spec.density == 0) return;
    final petals = _colors.night
        ? WiredPalette.mix(_colors.sun, _colors.hills[2], .6)
        : _colors.cloud;
    for (
      var x = _g * _between(.1, .5);
      x < size.width;
      x += _g * _between(.3, .9) / spec.density
    ) {
      if (_paved(x)) continue;
      final radius = _g * _between(.022, .032);
      _actors.add(
        _Actor(
          RoughDrawing.layers([
            for (final (size, color) in [
              (radius, petals),
              if (!_colors.night) (radius * .45, _colors.sun),
            ])
              _ink(
                [
                  _smooth(
                    _circle(Offset.zero, size),
                    closed: true,
                    wobble: .1,
                  ),
                ],
                fill: color,
                color: color,
                outlined: false,
              ),
          ]),
          Offset(x, crest(x) + _g * _between(.12, .32)),
          start: .4,
          end: .8,
          grows: true,
        ),
      );
    }
  }

  /// Where every flower so far holds its head.
  final List<Offset> _heads = [];

  /// Grows a flower at each of [places] along a hill, a little unevenly, like
  /// seeds thrown by hand. [height] is the range between a low flower and a
  /// tall one, in ground heights. The smaller flowers of a hill further off
  /// are [away].
  void _plant(
    double Function(double x) crest,
    List<({double x, double tall})> places, {
    required (double, double) height,
    required double start,
    bool away = false,
  }) {
    if (places.isEmpty) return;
    final palette = _colors.flowers;
    var turn = _random.nextInt(palette.length);
    var index = _random.nextInt(4);
    for (final place in places) {
      // A flower grows beside a trunk or the guest, never in front of it, and
      // leaves the sun or moon its face.
      var home = place.x;
      final kept = [
        ..._standing,
        if (spec.sky) (x: _sunX, reach: _g * .56),
        // One further away would peep between the pickets of a fence.
        if (_landmark case final landmark?
            when away && landmark.shape.ground == LandmarkGround.crest)
          (x: landmark.x, reach: landmark.shape.half * landmark.tall + _g * .2),
      ];
      for (final (:x, :reach) in kept) {
        if ((home - x).abs() < reach) home = home < x ? x - reach : x + reach;
      }
      // Two that stand close leave no room between them.
      if (kept.any((it) => (home - it.x).abs() < it.reach - _g * .08)) continue;
      // Of a few places near its own, a flower takes the clearest, so one
      // rarely hides another's face.
      var at = home;
      var room = double.negativeInfinity;
      for (var attempt = 0; attempt < 5; attempt++) {
        final candidate = math.min(
          math.max(home + _g * _between(-.1, .1), _g * .3),
          math.max(_g * .3, size.width - _g * .3),
        );
        final clear = math.min(
          _g * .04,
          _clearance(
            Rect.fromCircle(
              center: Offset(
                candidate,
                crest(candidate) - _g * (height.$1 + height.$2) / 2,
              ),
              radius: _g * .19,
            ),
          ),
        );
        if (clear <= room) continue;
        at = candidate;
        room = clear;
      }
      // Flowers in front of the sun, the moon, a tree, or a landmark on the
      // hills stay low, so its face is clear.
      final shaded =
          spec.sky && (at - _sunX).abs() < _g * .5 ||
          _treePlaces.any(
            (tree) => (at - tree.x).abs() < tree.tall * .46 + _g * .16,
          ) ||
          switch (_landmark) {
            final landmark?
                when landmark.shape.ground != LandmarkGround.sky &&
                    landmark.shape.ground != LandmarkGround.lawn =>
              (at - landmark.x).abs() <
                  landmark.shape.half * landmark.tall + _g * .26,
            _ => false,
          };
      final tall =
          _g *
          (shaded
              // One already far away would shrink to a speck.
              ? height.$1 * (away ? 1 : .8)
              : height.$1 + (height.$2 - height.$1) * place.tall);
      final sprout = start + .35 * (at / size.width).clamp(0.0, 1.0);
      final root = crest(at) + _g * _between(.05, .16);
      // Where every place is taken the seed does not sprout, so no flower
      // shares a stem with another or hides its face.
      final head = Offset(at, root - tall);
      if (_heads.any(
        (other) =>
            (other.dx - at).abs() < _g * .2 ||
            (other - head).distance < _g * .32,
      )) {
        continue;
      }
      _heads.add(head);
      _taken.add(Rect.fromCircle(center: head, radius: _g * .19));
      _actors.add(
        _Actor(
          _flower(tall, palette[turn++ % palette.length], index++ % 4),
          Offset(at, root),
          start: sprout.clamp(0.0, .7),
          end: (sprout + .3).clamp(.3, 1.0),
          grows: true,
          lean: _between(-.1, .1),
          // A tall flower bends further than a short one.
          flex: .5 + tall / _g * .7,
        ),
      );
    }
  }

  /// A flower [tall] from its root at the origin to the middle of its head.
  RoughDrawing _flower(double tall, Color petals, int kind) {
    final bend = _between(-.1, .1) * tall;
    final head = Offset(bend, -tall);
    final radius = (tall * _between(.3, .36)).clamp(4.0, _g * .19);
    final leaf = tall * .34;
    final side = _random.nextBool() ? 1.0 : -1.0;
    final leafAt = Offset(bend * .3, -tall * .32);
    final heart = petals == _colors.sun ? _colors.flowers.first : _colors.sun;

    return RoughDrawing.layers([
      _ink(
        const [],
        color: _colors.stem,
        width: .9,
        strokes: [
          _smooth([Offset.zero, Offset(bend * .3, -tall * .5), head]),
        ],
      ),
      _ink(
        [
          _smooth(
            [
              leafAt,
              leafAt + Offset(side * leaf * .45, -leaf * .5),
              leafAt + Offset(side * leaf, -leaf * .62),
              leafAt + Offset(side * leaf * .6, -leaf * .1),
            ],
            closed: true,
            wobble: .3,
          ),
        ],
        fill: _colors.leaf,
        color: _colors.ink,
        width: .7,
      ),
      if (kind == 1)
        _tulip(head, radius, petals)
      else ...[
        _ink(
          [_petals(head, radius, kind == 2 ? 5 : 6)],
          fill: petals,
          color: _colors.ink,
          width: .75,
        ),
        _ink(
          [_smooth(_circle(head, radius * .34), closed: true, wobble: .2)],
          fill: heart,
          color: _colors.ink,
          width: .7,
        ),
      ],
    ]);
  }

  /// A daisy with [count] round petals, plump at the tip and pinched where
  /// they meet, no two quite the same size.
  List<Op> _petals(Offset centre, double radius, int count) {
    final turn = _between(0, math.pi);
    final half = math.pi / count;
    PointD at(double angle, double reach) =>
        _d(centre + Offset.fromDirection(angle, radius * reach));
    final pinches = [
      for (var i = 0; i < count; i++)
        at(turn + (i * 2 - 1) * half + _between(-.05, .05), _between(.44, .5)),
    ];
    return [
      Op.move(pinches.first),
      for (var i = 0; i < count; i++)
        () {
          final angle = turn + i * 2 * half + _between(-.04, .04);
          final reach = _between(1.38, 1.54);
          return Op.curveTo(
            at(angle - half * .96, reach),
            at(angle + half * .96, reach),
            pinches[(i + 1) % count],
          );
        }(),
    ];
  }

  RoughDrawing _tulip(Offset at, double radius, Color petals) {
    Offset p(double x, double y) => at + Offset(x, y) * radius;
    return _ink(
      [
        [
          Op.move(_d(p(-.78, -.8))),
          Op.curveTo(_d(p(-1.02, .1)), _d(p(-.7, .86)), _d(p(0, .9))),
          Op.curveTo(_d(p(.7, .86)), _d(p(1.02, .1)), _d(p(.78, -.8))),
          Op.curveTo(_d(p(.62, -.62)), _d(p(.5, -.4)), _d(p(.4, -.24))),
          Op.curveTo(_d(p(.28, -.6)), _d(p(.12, -.86)), _d(p(0, -1.08))),
          Op.curveTo(_d(p(-.12, -.86)), _d(p(-.28, -.6)), _d(p(-.4, -.24))),
          Op.curveTo(_d(p(-.5, -.4)), _d(p(-.62, -.62)), _d(p(-.78, -.8))),
        ],
      ],
      fill: petals,
      color: _colors.ink,
      width: .75,
    );
  }

  PointD _d(Offset o) => PointD(o.dx, o.dy);

  /// A butterfly by day, fireflies by night, each where the air is clear.
  void _visit() {
    if (_colors.night) {
      final count = (size.width / 110).clamp(2, 12).round();
      for (var i = 0; i < count; i++) {
        final glow = _g * .075;
        for (var attempt = 0; attempt < 8; attempt++) {
          final at = Offset(
            size.width * (i + _random.nextDouble()) / count,
            size.height - _g * _between(.4, 1.2),
          );
          final box = Rect.fromCircle(center: at, radius: glow);
          if (_clearance(box) < _g * .04) continue;
          _taken.add(box);
          _actors.add(
            _Actor(
              RoughDrawing.layers([
                for (final (radius, alpha) in [(glow, .28), (_g * .032, 1.0)])
                  _ink(
                    [
                      _smooth(
                        _circle(Offset.zero, radius),
                        closed: true,
                        wobble: .1,
                      ),
                    ],
                    fill: _colors.sun.withValues(alpha: alpha),
                    color: _colors.sun,
                    outlined: false,
                  ),
              ]),
              at,
              start: .6,
              end: 1,
              grows: true,
            ),
          );
          break;
        }
      }
      return;
    }
    if (size.width < _g * 2 || size.height < _g * 1.5) return;

    // The butterfly hovers just above the flowers, in the clearest air near
    // the middle of the scene.
    final side = _g * .4;
    var best = Offset(size.width * .4, size.height - _g * 1.3);
    var bestRoom = double.negativeInfinity;
    // Beside content it keeps to the end half, low enough to stay below the
    // last line.
    for (var place = spec.crowded ? .46 : .3; place <= .9; place += .02) {
      // With content at the start, the sky past the end of its words is open.
      final open = !spec.crowded || (spec.clouds && place >= .58);
      for (final lift in open ? [1.22, 1.32, 1.44, 1.58] : [1.14, 1.02]) {
        final at = Offset(
          size.width * (spec.rtl ? 1 - place : place),
          size.height - _g * lift,
        );
        // It keeps off the guest's head.
        if (_guestX case final guest? when (at.dx - guest).abs() < _g * .9) {
          continue;
        }
        final room = math.min(
          _g * .3,
          _clearance(Rect.fromCircle(center: at, radius: side * .5)),
        );
        if (room > bestRoom) {
          best = at;
          bestRoom = room;
        }
      }
    }
    // Where it would settle on something it flies off instead.
    if (bestRoom < _g * .03) return;
    final wings = _colors.flowers.first;
    _actors.add(
      _Actor(
        _doodle(
          WiredDoodleKind.butterfly,
          side,
          fill: wings,
          color: _colors.ink,
        ),
        best,
        start: .45,
        from: Offset(-_g * 1.4, -_g * .5),
        lean: .35,
        flex: .8,
        drift: _g * .7,
      ),
    );
  }
}
