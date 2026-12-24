import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_emoji/skribble_emoji.dart';
import 'package:skribble_storybook/components/component_showcase.dart';

/// Where a page of the storybook is set: which meadow, under what sky, and who
/// lives there.
///
/// The page opens on it, and its postcard on the home page shows the same
/// place, so a reader knows where a card leads and that they have arrived.
enum PageScene {
  /// A rabbit under a rainbow.
  buttons(seed: 2, sky: 1, guest: MeadowFriend.rabbit, rainbow: true),

  /// A mailbox outside a cottage.
  inputs(
    seed: 3,
    sky: 5,
    guest: MeadowFriend.mailbox,
    landmark: WiredMeadowLandmark.cottage,
  ),

  /// A snail setting out along a path.
  navigation(
    seed: 4,
    sky: 4,
    guest: MeadowFriend.snail,
    landmark: WiredMeadowLandmark.path,
  ),

  /// A squirrel choosing an acorn by the pines.
  selection(
    seed: 5,
    sky: 0,
    guest: MeadowFriend.squirrel,
    landmark: WiredMeadowLandmark.pines,
  ),

  /// A chick with news, and a balloon overhead.
  feedback(
    seed: 6,
    sky: 3,
    guest: MeadowFriend.chick,
    landmark: WiredMeadowLandmark.balloon,
  ),

  /// A hedgehog by a windmill.
  layout(
    seed: 7,
    sky: 2,
    guest: MeadowFriend.hedgehog,
    landmark: WiredMeadowLandmark.windmill,
  ),

  /// A frog blowing bubbles by its pond.
  glass(
    seed: 11,
    guest: MeadowFriend.frog,
    landmark: WiredMeadowLandmark.pond,
  ),

  /// Sheep to count, behind a fence.
  dataDisplay(
    seed: 8,
    sky: 4,
    guest: MeadowFriend.sheep,
    landmark: WiredMeadowLandmark.fence,
  ),

  /// A bull at the market.
  charts(
    seed: 9,
    sky: 4,
    guest: MeadowFriend.bull,
    landmark: WiredMeadowLandmark.stall,
  ),

  /// A tortoise in no hurry.
  loading(
    seed: 14,
    sky: 3,
    guest: MeadowFriend.tortoise,
    landmark: WiredMeadowLandmark.path,
  ),

  /// A peacock showing off its colours.
  drawing(
    seed: 13,
    sky: 0,
    guest: MeadowFriend.peacock,
    rainbow: true,
  ),

  /// A cat outside its cottage.
  emoji(
    seed: 17,
    sky: 1,
    guest: MeadowFriend.cat,
    landmark: WiredMeadowLandmark.cottage,
  ),

  /// An owl among the pines, where it can see everything.
  icons(
    seed: 18,
    sky: 5,
    guest: MeadowFriend.owl,
    landmark: WiredMeadowLandmark.pines,
  ),

  /// A rooster at the windmill.
  roughIcons(
    seed: 15,
    sky: 4,
    guest: MeadowFriend.rooster,
    landmark: WiredMeadowLandmark.windmill,
  ),

  /// A horse at a gallop.
  motion(
    seed: 16,
    sky: 2,
    guest: MeadowFriend.horse,
    landmark: WiredMeadowLandmark.balloon,
  ),

  /// A flamingo by the pond.
  fontSpecimen(
    seed: 19,
    sky: 3,
    guest: MeadowFriend.flamingo,
    landmark: WiredMeadowLandmark.pond,
  ),

  /// A giraffe, which knows about stretching.
  variableFonts(
    seed: 21,
    sky: 5,
    guest: MeadowFriend.giraffe,
    landmark: WiredMeadowLandmark.fence,
  ),

  /// A dog out for a wander.
  maps(
    seed: 22,
    sky: 1,
    guest: MeadowFriend.dog,
    landmark: WiredMeadowLandmark.path,
  );

  const PageScene({
    required this.seed,
    required this.guest,
    this.sky,
    this.landmark,
    this.rainbow = false,
  });

  /// Which meadow grows here.
  final int seed;

  /// Which of the theme's washes colours the sky, or null for blue.
  final int? sky;

  /// Who stands in the grass.
  final MeadowFriend guest;

  /// Where that friend lives: a pond for the frog, a market for the bull.
  final WiredMeadowLandmark? landmark;

  /// Whether it has just stopped raining.
  final bool rainbow;

  /// The colour of the [sky] in [theme], or null for blue.
  Color? skyWash(WiredThemeData theme) => switch (sky) {
    null => null,
    // A peach sunrise turns to a rosy dusk, where its own tint would be a red
    // sky.
    5 when isNightTheme(theme) => WiredPalette.mix(
      theme.accentAt(0),
      theme.accentAt(5),
      .6,
    ),
    final index => theme.accentAt(index),
  };
}

/// A small picture of a [scene], with no words in it.
class ScenePostcard extends HookWidget {
  /// Creates a picture of [scene].
  const ScenePostcard(this.scene, {super.key, this.height = 88});

  /// The place shown.
  final PageScene scene;

  /// How tall the picture is. It is as wide as its parent.
  final double height;

  @override
  Widget build(BuildContext context) {
    // Every other picture is the other way round, so a row of them isn't the
    // same field over and over.
    final turned = scene.index.isOdd;
    double at(double place) => turned ? 1 - place : place;
    final fenced = scene.landmark == WiredMeadowLandmark.fence;
    return WiredMeadow(
      seed: scene.seed,
      height: height,
      groundHeight: height * .42,
      skyWash: scene.skyWash(WiredTheme.of(context)),
      rainbow: scene.rainbow,
      sunPosition: at(.86),
      visitors: false,
      // Few enough that the guest and the landmark stand clear of them.
      flowerDensity: .4,
      borderRadius: BorderRadius.zero,
      guestPosition: at(.15),
      guest: ExcludeSemantics(
        child: WiredMeadowFriend(scene.guest, size: height * .84),
      ),
      landmark: scene.landmark,
      landmarkPosition: at(fenced ? .5 : .56),
    );
  }
}

/// A square window on a [scene], with its guest looking in, for a card with no
/// room for a [ScenePostcard].
class SceneWindow extends HookWidget {
  /// Creates a window on [scene].
  const SceneWindow(this.scene, {super.key, this.size = 76});

  /// The place shown.
  final PageScene scene;

  /// How wide and tall the window is.
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    const corners = BorderRadius.all(Radius.circular(14));
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          children: [
            Positioned.fill(
              // Under the frame, wherever the hand wanders.
              child: Padding(
                padding: const EdgeInsets.all(1.5),
                child: WiredMeadow(
                  seed: scene.seed,
                  height: size - 3,
                  groundHeight: size * .4,
                  // The guest's own wash would swallow it.
                  skyWash: theme.accentAt(1),
                  sunPosition: .84,
                  visitors: false,
                  clouds: false,
                  flowerDensity: 0,
                  borderRadius: corners,
                  guestPosition: .38,
                  guest: WiredMeadowFriend(scene.guest, size: size * .74),
                ),
              ),
            ),
            Positioned.fill(
              child: WiredCanvas(
                painter: WiredRoundedRectangleBase(
                  borderRadius: corners,
                  strokeWidth: theme.surfaceStrokeWidth,
                  borderColor: theme.surfaceBorderColor(),
                ),
                seed: scene.index,
                fillerType: RoughFilter.noFiller,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
