import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_docs_site/src/docs_surface.dart';
import 'package:skribble_docs_site/src/document.dart';
import 'package:skribble_emoji/skribble_emoji.dart';

/// A part of the documentation, with a name, a wash, and a small drawing to
/// know it by.
enum DocsSection {
  /// The home page.
  welcome('', 'Welcome', wash: 1, doodle: WiredDoodleKind.sun, drawing: 2),

  /// Installing skribble and building a first screen.
  start(
    'getting-started',
    'Start making',
    wash: 3,
    doodle: WiredDoodleKind.sprout,
  ),

  /// How the theme, the pen, and the motion work.
  core('core', 'The good stuff', wash: 4, doodle: WiredDoodleKind.heart),

  /// The widget catalogue.
  widgets(
    'widgets',
    'Your toolbox',
    wash: 1,
    doodle: WiredDoodleKind.butterfly,
  ),

  /// Longer recipes.
  guides(
    'guides',
    'Go a little further',
    wash: 5,
    doodle: WiredDoodleKind.balloon,
  ),

  /// The live storybook.
  showcase(
    'showcase',
    'Made of possibilities',
    wash: 0,
    doodle: WiredDoodleKind.flower,
  ),

  /// Reference material, and notes for contributors.
  reference(
    'reference',
    'Under the hood',
    wash: 2,
    doodle: WiredDoodleKind.mushroom,
  );

  const DocsSection(
    this.segment,
    this.title, {
    required this.wash,
    required this.doodle,
    int? drawing,
  }) : drawing = drawing ?? wash;

  /// The section a [document] belongs to.
  factory DocsSection.of(DocDocument document) {
    final segment = document.path
        .split('/')
        .firstWhere((part) => part.isNotEmpty, orElse: () => '');
    return values.firstWhere(
      (section) => section.segment == segment,
      orElse: () => reference,
    );
  }

  /// The first segment of its pages' paths.
  final String segment;

  /// The name the menu shows.
  final String title;

  /// Which of the theme's washes colours its pages.
  final int wash;

  /// The drawing beside its name.
  final WiredDoodleKind doodle;

  /// Which of the theme's washes fills the [doodle].
  final int drawing;
}

/// The widget pages share their animal with the storybook page of the same
/// widgets, so a reader who follows a link there finds the same friend.
const Map<String, MeadowFriend> _friends = {
  '/': MeadowFriend.rabbit,
  '/widgets/buttons': MeadowFriend.rabbit,
  '/widgets/charts': MeadowFriend.bull,
  '/widgets/emoji': MeadowFriend.cat,
  '/widgets/feedback': MeadowFriend.chick,
  '/widgets/flourishes': MeadowFriend.peacock,
  '/widgets/glass': MeadowFriend.frog,
  '/widgets/icons': MeadowFriend.owl,
  '/widgets/inputs': MeadowFriend.mailbox,
  '/widgets/layout': MeadowFriend.hedgehog,
  '/widgets/loading': MeadowFriend.tortoise,
  '/widgets/maps': MeadowFriend.dog,
  '/widgets/navigation': MeadowFriend.snail,
  '/widgets/selection': MeadowFriend.squirrel,
  '/core/motion': MeadowFriend.horse,
  '/core/font-comparison': MeadowFriend.flamingo,
  '/showcase/overview': MeadowFriend.giraffe,
};

/// Who meets the reader at the top of the page at [path].
MeadowFriend docsFriend(String path) =>
    _friends[path] ??
    // The same page always meets the same animal.
    MeadowFriend.values[path.codeUnits.fold(7, (sum, unit) => sum + unit) %
        MeadowFriend.values.length];

/// Where a [friend] lives.
WiredMeadowLandmark? _homeOf(MeadowFriend friend) => switch (friend) {
  MeadowFriend.mailbox || MeadowFriend.cat => WiredMeadowLandmark.cottage,
  MeadowFriend.snail ||
  MeadowFriend.tortoise ||
  MeadowFriend.dog => WiredMeadowLandmark.path,
  MeadowFriend.squirrel || MeadowFriend.owl => WiredMeadowLandmark.pines,
  MeadowFriend.chick || MeadowFriend.horse => WiredMeadowLandmark.balloon,
  MeadowFriend.hedgehog || MeadowFriend.rooster => WiredMeadowLandmark.windmill,
  MeadowFriend.frog || MeadowFriend.flamingo => WiredMeadowLandmark.pond,
  MeadowFriend.sheep || MeadowFriend.giraffe => WiredMeadowLandmark.fence,
  MeadowFriend.bull => WiredMeadowLandmark.stall,
  MeadowFriend.rabbit || MeadowFriend.peacock => null,
};

/// The meadow a page opens on, with the page's title in its sky.
class DocsBanner extends HookWidget {
  /// Creates the banner of [document], with [child] as its title.
  const DocsBanner({required this.document, required this.child, super.key});

  /// The page.
  final DocDocument document;

  /// The page's title.
  final Widget child;

  @override
  Widget build(BuildContext context) => _DocsMeadow(
    friend: docsFriend(document.path),
    seed: document.path.length,
    skyWash: DocsSection.of(document).wash,
    child: child,
  );
}

/// The home page's meadow, with more sky than a [DocsBanner].
class DocsHero extends HookWidget {
  /// Creates the hero with its headline as [child].
  const DocsHero({required this.child, super.key});

  /// The headline.
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      _DocsMeadow(friend: docsFriend('/'), seed: 2, tall: true, child: child);
}

class _DocsMeadow extends HookWidget {
  const _DocsMeadow({
    required this.friend,
    required this.seed,
    required this.child,
    this.skyWash,
    this.tall = false,
  });

  final MeadowFriend friend;
  final int seed;
  final int? skyWash;
  final bool tall;
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final theme = WiredTheme.of(context);
      final width = constraints.maxWidth;
      final roomy = width >= 640;
      final landmark = _homeOf(friend);
      return WiredMeadow(
        seed: seed,
        height: 0,
        groundHeight: tall && roomy ? 90 : 72,
        clouds: roomy,
        sunPosition: .86,
        trees: tall && roomy ? 1 : 0,
        // On a phone the hero's words need the whole sky.
        rainbow: landmark == null && (roomy || !tall),
        skyWash: _skyWash(theme, skyWash),
        guest: WiredMeadowFriend(friend, size: tall && roomy ? 108 : 84),
        guestPosition: roomy ? .5 : .1,
        landmark: landmark,
        landmarkPosition: switch (landmark) {
          WiredMeadowLandmark.fence => roomy ? .67 : .59,
          _ => roomy ? .7 : .5,
        },
        padding: EdgeInsets.fromLTRB(
          roomy ? 24 : 16,
          roomy ? 22 : 16,
          16,
          roomy ? 8 : 14,
        ),
        child: Align(
          alignment: AlignmentDirectional.topStart,
          heightFactor: 1,
          child: ConstrainedBox(
            // The rest of the sky belongs to the clouds and the sun.
            constraints: BoxConstraints(
              maxWidth: roomy ? width * .74 : width,
            ),
            child: child,
          ),
        ),
      );
    },
  );
}

/// A little picture of a [friend] at home, under a sky of the theme's
/// [wash].
class DocsStamp extends HookWidget {
  /// Creates a picture of [friend].
  const DocsStamp({
    required this.friend,
    required this.wash,
    this.width = 112,
    super.key,
  });

  /// Who is in the picture.
  final MeadowFriend friend;

  /// The colour of the sky, as an index into the theme's washes.
  final int wash;

  /// How wide the picture is.
  final double width;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    height: 84,
    child: WiredMeadow(
      seed: friend.index + 3,
      height: 84,
      groundHeight: 40,
      duration: Duration.zero,
      breeze: false,
      clouds: false,
      visitors: false,
      flowerDensity: .5,
      skyWash: _skyWash(WiredTheme.of(context), wash),
      borderRadius: BorderRadius.circular(8),
      guest: WiredMeadowFriend(friend, size: 56),
      guestPosition: .28,
      landmark: _homeOf(friend),
      landmarkPosition: .74,
      rainbow: _homeOf(friend) == null,
    ),
  );
}

/// The theme's [wash] as the colour of a sky, or null for the usual blue.
Color? _skyWash(WiredThemeData theme, int? wash) => switch (wash) {
  // Blue, which is what a sky is when nobody asks for more.
  null || 1 => null,
  // An orange sky is a fire by night, so it turns rosy.
  5 when theme.isNight => WiredPalette.mix(
    theme.accentAt(0),
    theme.accentAt(5),
    .6,
  ),
  final wash => theme.accentAt(wash),
};

/// The low hills every page ends in.
class DocsLawn extends HookWidget {
  /// Creates the foot of a page.
  const DocsLawn({required this.seed, super.key});

  /// Which flowers grow here.
  final int seed;

  @override
  Widget build(BuildContext context) => WiredMeadow(
    sky: false,
    height: 96,
    groundHeight: 54,
    flowerDensity: .4,
    visitors: false,
    borderRadius: BorderRadius.zero,
    seed: seed + 40,
  );
}

/// The name of a [section], beside its drawing.
class DocsSectionName extends HookWidget {
  /// Creates the name of [section].
  const DocsSectionName(this.section, {super.key});

  /// The section named.
  final DocsSection section;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    return Row(
      children: [
        WiredDoodle(
          kind: section.doodle,
          size: 24,
          seed: 2,
          strokeWidth: theme.surfaceStrokeWidth,
          fillColor: theme.accentAt(section.drawing),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            section.title,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}
