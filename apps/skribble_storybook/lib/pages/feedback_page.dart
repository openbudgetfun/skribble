import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_emoji/skribble_emoji.dart';
import 'package:skribble_storybook/components/component_showcase.dart';
import 'package:skribble_storybook/components/page_scene.dart';
import 'package:skribble_storybook/components/page_title.dart';
import 'package:skribble_storybook/widgets/storybook_back_button.dart';

/// Gallery of progress indicators, dialogs, snack bars, tooltips and other feedback widgets.
class FeedbackPage extends HookWidget {
  /// Creates the page.
  const FeedbackPage({super.key});

  @override
  Widget build(BuildContext context) {
    final progress = useState(.3);
    final working = useState(false);
    final scrollbarController = useScrollController();
    final indicatorAnimating = useState(false);
    final loadingAnimating = useState(false);

    return WiredScaffold(
      appBar: WiredAppBar(
        contentWidth: kShowcaseBarWidth,
        leading: const StorybookBackButton(),
        title: const PageTitle('Feedback'),
      ),
      body: ShowcaseList(
        scene: PageScene.feedback,
        tagline: 'Little notes that say how it’s going.',
        children: [
          ShowcaseSection(
            index: 1,
            title: 'WiredMaterialBanner',
            lead: true,
            children: [
              ComponentShowcase(
                title: 'Banner',
                description: 'A message that stays until you answer it.',
                child: WiredMaterialBanner(
                  leading: WiredDoodle(
                    kind: WiredDoodleKind.cloud,
                    size: 40,
                    fillColor: WiredTheme.of(context).accentAt(1),
                  ),
                  content: const Text('Showers later on.'),
                  actions: [
                    WiredOutlinedButton(
                      onPressed: () {},
                      child: const Text('Not now'),
                    ),
                    WiredFilledButton(
                      onPressed: () {},
                      child: const Text('Pack a brolly'),
                    ),
                  ],
                ),
              ),
              ComponentShowcase(
                title: 'One thing to do',
                description: 'Its button sits below the words at any width.',
                child: WiredMaterialBanner(
                  forceActionsBelow: true,
                  leading: WiredDoodle(
                    kind: WiredDoodleKind.sprout,
                    size: 40,
                    fillColor: WiredTheme.of(context).accentAt(3),
                  ),
                  content: const Text('The seedlings are thirsty.'),
                  actions: [
                    WiredOutlinedButton(
                      onPressed: () {},
                      child: const Text('Water them'),
                    ),
                  ],
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 4,
            title: 'WiredProgress',
            children: [
              ComponentShowcase(
                title: 'Linear progress',
                description:
                    'A sky-blue fill that glides to each new value. Without a '
                    'value it sweeps, for work of unknown length.',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    WiredProgress(
                      value: progress.value,
                      semanticLabel: 'Example progress',
                    ),
                    const SizedBox(height: 12),
                    WiredButton(
                      onPressed: () => progress.value = progress.value >= 1
                          ? 0
                          : progress.value + .25,
                      child: const Text('Make progress'),
                    ),
                    const SizedBox(height: 32),
                    // An indeterminate bar sweeps until the work is done, and
                    // rests part of the way along before it starts.
                    WiredMotion(
                      enabled: working.value && WiredMotion.enabledOf(context),
                      child: const WiredProgress(semanticLabel: 'Working'),
                    ),
                    const SizedBox(height: 12),
                    WiredOutlinedButton(
                      onPressed: () => working.value = !working.value,
                      child: Text(working.value ? 'Finish work' : 'Start work'),
                    ),
                  ],
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 11,
            title: 'WiredAnimatedIcon',
            children: [
              ComponentShowcase(
                title: 'Animated icon',
                description: 'One icon turns into another.',
                child: const _AnimatedIconDemo(),
              ),
            ],
          ),
          ShowcaseSection(
            index: 21,
            title: 'WiredCircularProgress',
            children: [
              ComponentShowcase(
                title: 'Circular progress',
                description: 'A ring, coloured in as the work gets done.',
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    WiredCircularProgress(value: 0.25, size: 60),
                    WiredCircularProgress(value: 0.5, size: 60),
                    WiredCircularProgress(value: 0.75, size: 60),
                    WiredCircularProgress(value: 1, size: 60),
                  ],
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 6,
            title: 'WiredCupertinoActivityIndicator',
            children: [
              ComponentShowcase(
                title: 'Activity indicator',
                description: 'A sunburst that spins while you wait.',
                child: Row(
                  spacing: 20,
                  children: [
                    WiredCupertinoActivityIndicator(
                      radius: 22,
                      animating: indicatorAnimating.value,
                    ),
                    WiredOutlinedButton(
                      onPressed: () =>
                          indicatorAnimating.value = !indicatorAnimating.value,
                      child: Text(
                        indicatorAnimating.value
                            ? 'Stop animation'
                            : 'Start animation',
                      ),
                    ),
                  ],
                ),
              ),
              ComponentShowcase(
                title: 'Sizes',
                child: const Row(
                  spacing: 28,
                  children: [
                    WiredCupertinoActivityIndicator(animating: false),
                    WiredCupertinoActivityIndicator(
                      radius: 14,
                      animating: false,
                    ),
                    WiredCupertinoActivityIndicator(
                      radius: 20,
                      animating: false,
                    ),
                    WiredCupertinoActivityIndicator(
                      radius: 28,
                      animating: false,
                    ),
                  ],
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 13,
            title: 'WiredDialog',
            children: [
              ComponentShowcase(
                title: 'Dialog',
                description: 'A note that needs an answer.',
                child: _Preview(
                  stage: const _Stage(
                    seed: 31,
                    child: _Slip(
                      title: 'The daisies are out',
                      line: 'Shall we pick a bunch?',
                      answers: ['Leave them', 'Pick some'],
                    ),
                  ),
                  child: WiredButton(
                    onPressed: () {
                      unawaited(
                        showWiredDialog<void>(
                          context: context,
                          builder: (ctx) => WiredDialog(
                            art: const WiredMeadow(
                              height: 116,
                              groundHeight: 60,
                              seed: 31,
                              flowerDensity: 1.4,
                              guestPosition: .3,
                              guest: ExcludeSemantics(
                                child: WiredMeadowFriend(MeadowFriend.hedgehog),
                              ),
                            ),
                            title: const Text('The daisies are out'),
                            actions: [
                              WiredOutlinedButton(
                                onPressed: () => Navigator.pop(ctx),
                                child: const Text('Leave them'),
                              ),
                              WiredFilledButton(
                                onPressed: () => Navigator.pop(ctx),
                                child: const Text('Pick some'),
                              ),
                            ],
                            child: const Text('Shall we pick a bunch?'),
                          ),
                        ),
                      );
                    },
                    child: const Text('Show dialog'),
                  ),
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 62,
            title: 'WiredSnackBar',
            children: [
              ComponentShowcase(
                title: 'Snack bar',
                description: 'A quick word at the foot of the page.',
                child: _Preview(
                  stage: const _Stage(
                    seed: 32,
                    room: 76,
                    alignment: Alignment.bottomCenter,
                    child: WiredSnackBarContent(
                      leading: _LittleSun(),
                      child: Text('Picnic saved for Saturday.'),
                    ),
                  ),
                  child: WiredButton(
                    onPressed: () {
                      showWiredSnackBar(
                        context,
                        leading: const _LittleSun(),
                        content: const Text('Picnic saved for Saturday.'),
                      );
                    },
                    child: const Text('Show snack bar'),
                  ),
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 5,
            title: 'WiredBottomSheet',
            banded: true,
            children: [
              ComponentShowcase(
                title: 'Bottom sheet',
                description: 'A sheet of paper that slides up.',
                child: _Preview(
                  stage: const _Stage(
                    seed: 33,
                    alignment: Alignment.bottomCenter,
                    bleeds: true,
                    child: _Slip(
                      handle: true,
                      title: 'What shall we pack?',
                      line: 'Buns, lemonade, and a kite.',
                    ),
                  ),
                  child: WiredButton(
                    onPressed: () {
                      unawaited(
                        showWiredBottomSheet<void>(
                          context: context,
                          builder: (_) => const _Picnic(),
                        ),
                      );
                    },
                    child: const Text('Show bottom sheet'),
                  ),
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 9,
            title: 'WiredTooltip',
            children: [
              ComponentShowcase(
                title: 'Tooltip',
                description: 'A label that appears on hover or long press.',
                // One of them is open, over the icon it belongs to.
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 4,
                  children: [
                    const ExcludeSemantics(
                      child: _OpenTooltip('Meet by the big oak'),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 12,
                      children: [
                        WiredIconButton(
                          icon: Icons.wb_sunny_outlined,
                          tooltip: 'Hello, sunshine!',
                          onPressed: () {},
                        ),
                        WiredIconButton(
                          icon: Icons.park_outlined,
                          tooltip: 'Meet by the big oak',
                          onPressed: () {},
                        ),
                        WiredIconButton(
                          icon: Icons.umbrella_outlined,
                          tooltip: 'Just in case',
                          onPressed: () {},
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 25,
            title: 'WiredBadge',
            visitor: MeadowFriend.chick,
            visitorPosition: .56,
            children: [
              ComponentShowcase(
                title: 'Badge',
                description: 'A count or a dot on the corner of an icon.',
                // The count stands over its icon, towards the words above.
                child: const Padding(
                  padding: EdgeInsets.only(top: 10),
                  child: Row(
                    children: [
                      WiredBadge(
                        label: '3',
                        child: WiredIcon(icon: Icons.mail_outline, size: 32),
                      ),
                      SizedBox(width: 24),
                      WiredBadge(
                        child: WiredIcon(
                          icon: Icons.notifications_none,
                          size: 32,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 8,
            title: 'WiredCupertinoAlertDialog',
            children: [
              ComponentShowcase(
                title: 'Cupertino alert dialog',
                description: 'An alert in the iOS layout.',
                child: _Preview(
                  stage: _Stage(
                    seed: 44,
                    child: WiredCupertinoAlertDialog(
                      title: const Text('Rain by teatime'),
                      content: const Text('Shall we bring the picnic in?'),
                      actions: [
                        WiredCupertinoDialogAction(
                          onPressed: () {},
                          child: const Text('Stay out'),
                        ),
                        WiredCupertinoDialogAction(
                          onPressed: () {},
                          isDefaultAction: true,
                          child: const Text('Bring it in'),
                        ),
                      ],
                    ),
                  ),
                  child: WiredButton(
                    onPressed: () {
                      unawaited(
                        showWiredCupertinoDialog<void>(
                          context: context,
                          title: const Text('Delete photo?'),
                          content: const Text('This action cannot be undone.'),
                          actions: [
                            WiredCupertinoDialogAction(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Cancel'),
                            ),
                            WiredCupertinoDialogAction(
                              onPressed: () => Navigator.pop(context),
                              isDestructiveAction: true,
                              child: const Text('Delete'),
                            ),
                          ],
                        ),
                      );
                    },
                    child: const Text('Show alert dialog'),
                  ),
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 59,
            title: 'WiredCupertinoActionSheet',
            children: [
              ComponentShowcase(
                title: 'Cupertino action sheet',
                description: 'Choices from the foot of the screen.',
                child: _Preview(
                  stage: _Stage(
                    seed: 35,
                    room: 36,
                    child: WiredCupertinoActionSheet(
                      message: const Text('Send a postcard from the meadow'),
                      actions: [
                        WiredCupertinoActionSheetAction(
                          onPressed: () {},
                          child: const Text('To Grandma'),
                        ),
                        WiredCupertinoActionSheetAction(
                          onPressed: () {},
                          child: const Text('To the snail'),
                        ),
                      ],
                      cancelButton: WiredCupertinoActionSheetAction(
                        onPressed: () {},
                        isDefaultAction: true,
                        child: const Text('Not today'),
                      ),
                    ),
                  ),
                  child: WiredButton(
                    onPressed: () {
                      unawaited(
                        showWiredCupertinoActionSheet<void>(
                          context: context,
                          title: const Text('Share photo'),
                          message: const Text('Choose how to share'),
                          actions: [
                            WiredCupertinoActionSheetAction(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('AirDrop'),
                            ),
                            WiredCupertinoActionSheetAction(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Messages'),
                            ),
                            WiredCupertinoActionSheetAction(
                              onPressed: () => Navigator.pop(context),
                              isDestructiveAction: true,
                              child: const Text('Delete'),
                            ),
                          ],
                          cancelButton: WiredCupertinoActionSheetAction(
                            onPressed: () => Navigator.pop(context),
                            isDefaultAction: true,
                            child: const Text('Cancel'),
                          ),
                        ),
                      );
                    },
                    child: const Text('Show action sheet'),
                  ),
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 10,
            title: 'WiredContextMenu',
            children: [
              ComponentShowcase(
                title: 'Context menu',
                description: 'Press and hold for a menu of actions.',
                child: WiredContextMenu(
                  actions: const [
                    WiredContextMenuAction(
                      label: 'Copy',
                      icon: Icons.copy_outlined,
                    ),
                    WiredContextMenuAction(
                      label: 'Share',
                      icon: Icons.share_outlined,
                    ),
                    WiredContextMenuAction(
                      label: 'Delete',
                      icon: Icons.delete_outline,
                      isDestructive: true,
                    ),
                  ],
                  child: WiredCard(
                    height: null,
                    color: WiredTheme.of(context).accentAt(4),
                    padding: const EdgeInsets.all(16),
                    child: const Text('Press and hold this card'),
                  ),
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 13,
            title: 'WiredScrollbar',
            children: [
              ComponentShowcase(
                title: 'Scrollbar',
                description: 'A pencilled thumb that keeps your place.',
                child: SizedBox(
                  height: 120,
                  child: WiredScrollbar(
                    controller: scrollbarController,
                    thumbVisibility: true,
                    child: ListView.builder(
                      controller: scrollbarController,
                      itemCount: 20,
                      itemBuilder: (_, i) => Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 6,
                          horizontal: 12,
                        ),
                        child: Text('Scrollbar item $i'),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 64,
            title: 'WiredAboutDialog',
            children: [
              ComponentShowcase(
                title: 'About dialog',
                description: 'The name, the version, and the thanks.',
                child: WiredButton(
                  onPressed: () {
                    unawaited(
                      showWiredAboutDialog(
                        context: context,
                        applicationName: 'Skribble',
                        applicationVersion: '1.0.0',
                        applicationIcon: const FlutterLogo(size: 48),
                        applicationLegalese: '© 2026 OpenBudget',
                      ),
                    );
                  },
                  child: const Text('Show about'),
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 33,
            title: 'WiredLicensePage',
            children: [
              ComponentShowcase(
                title: 'Licence page',
                description: 'Every package that helped, on one page.',
                child: WiredButton(
                  onPressed: () {
                    unawaited(
                      showWiredLicensePage(
                        context: context,
                        applicationName: 'Skribble Storybook',
                        applicationVersion: '1.0.0',
                      ),
                    );
                  },
                  child: const Text('Show licences'),
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 30,
            title: 'WiredLoadingScreen',
            children: [
              ComponentShowcase(
                title: 'Getting the pens ready',
                description: 'The logo draws itself while your app wakes up.',
                child: Column(
                  children: [
                    SizedBox(
                      height: 320,
                      child: WiredLoadingScreen(
                        message: 'Getting the pens ready…',
                        animating: loadingAnimating.value,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () =>
                          loadingAnimating.value = !loadingAnimating.value,
                      icon: WiredIcon(
                        icon: loadingAnimating.value
                            ? Icons.pause
                            : Icons.play_arrow,
                      ),
                      label: Text(
                        loadingAnimating.value
                            ? 'Pause the pens'
                            : 'Start the pens',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A button that opens something, beside a small picture of what opens.
class _Preview extends HookWidget {
  const _Preview({required this.stage, required this.child});

  final Widget stage;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // The button already says what it opens. The picture's frame starts where
    // the words over it do.
    final picture = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 1),
      child: ExcludeSemantics(child: IgnorePointer(child: stage)),
    );
    return LayoutBuilder(
      builder: (context, constraints) => constraints.maxWidth >= 480
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                child,
                const SizedBox(width: 24),
                Expanded(child: picture),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [picture, const SizedBox(height: 16), child],
            ),
    );
  }
}

/// A small screen looking out on a meadow, with a slip of paper on it.
class _Stage extends HookWidget {
  const _Stage({
    required this.seed,
    required this.child,
    this.room = 20,
    this.alignment = Alignment.center,
    this.bleeds = false,
  });

  /// Which meadow lies behind the paper.
  final int seed;

  /// How much of the view shows above the paper.
  final double room;

  final Alignment alignment;

  /// Whether the paper runs off the bottom of the screen, as a sheet does.
  final bool bleeds;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: alignment,
      children: [
        Positioned.fill(
          child: WiredMeadow(
            height: 0,
            groundHeight: 64,
            seed: seed,
            sunPosition: .8,
            // A cloud half behind the paper would look stuck to it.
            clouds: bleeds || room > 40,
            visitors: false,
            // Open grass: a panel in front would cut every flower in half.
            flowerDensity: 0,
            duration: Duration.zero,
          ),
        ),
        if (bleeds) ...[
          ClipRect(
            clipper: const _Screen(),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 48, 12, 0),
              // Its foot is past the bottom of the screen.
              child: Transform.translate(
                offset: const Offset(0, 14),
                child: child,
              ),
            ),
          ),
          // The sheet covers the screen's own edge, so it is inked again.
          Positioned(
            left: 13,
            right: 13,
            bottom: 1,
            height: 1,
            child: ColoredBox(color: WiredTheme.of(context).borderColor),
          ),
        ] else
          Padding(padding: EdgeInsets.fromLTRB(12, room, 12, 20), child: child),
      ],
    );
  }
}

/// The part of a [_Stage] inside its frame.
class _Screen extends CustomClipper<Rect> {
  const _Screen();

  @override
  Rect getClip(Size size) => Offset.zero & Size(size.width, size.height - 1);

  @override
  bool shouldReclip(_Screen oldClipper) => false;
}

/// How a tooltip looks once it is open.
class _OpenTooltip extends HookWidget {
  const _OpenTooltip(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    return DecoratedBox(
      decoration: RoughBoxDecoration(
        drawConfig: theme.drawConfig,
        shape: RoughBoxShape.roundedRectangle,
        borderRadius: BorderRadius.circular(8),
        borderStyle: RoughDrawingStyle(
          width: theme.controlStrokeWidth,
          color: theme.borderColor,
        ),
        fillStyle: RoughDrawingStyle(color: theme.fillColor),
        filler: SolidFiller(
          FillerConfig.build(drawConfig: theme.drawConfig),
        ),
      ),
      child: Padding(
        padding: kWiredInkPadding,
        child: Text(message, style: const TextStyle(fontSize: 14)),
      ),
    );
  }
}

/// The sun that comes with good news, sized to stand beside a line of text.
class _LittleSun extends HookWidget {
  const _LittleSun();

  @override
  Widget build(BuildContext context) => WiredDoodle(
    kind: WiredDoodleKind.sun,
    size: 28,
    strokeWidth: 1.5,
    fillColor: WiredTheme.of(context).markerColor,
  );
}

/// The sheet that asks what to pack, with grass growing at its foot.
class _Picnic extends HookWidget {
  const _Picnic();

  @override
  Widget build(BuildContext context) {
    final packed = useState(const {'Buns'});
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: Text(
            'What shall we pack?',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ),
        for (final (i, thing) in const ['Buns', 'Lemonade', 'A kite'].indexed)
          WiredCheckboxListTile(
            title: Text(thing),
            value: packed.value.contains(thing),
            showDivider: i < 2,
            onChanged: (_) => packed.value = packed.value.contains(thing)
                ? packed.value.difference({thing})
                : {...packed.value, thing},
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: WiredFilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Off we go'),
          ),
        ),
        const Padding(
          // Clear of the sheet's ink at both sides.
          padding: EdgeInsets.symmetric(horizontal: 4),
          child: WiredMeadow(
            sky: false,
            hills: false,
            height: 56,
            groundHeight: 48,
            seed: 33,
          ),
        ),
      ],
    );
  }
}

/// The slip of paper on a [_Stage].
class _Slip extends HookWidget {
  const _Slip({
    required this.line,
    this.title,
    this.answers = const [],
    this.handle = false,
  });

  final String line;
  final String? title;

  /// The choices at its foot, the last of them the loud one.
  final List<String> answers;

  /// Whether it shows the grip a sheet is dragged by.
  final bool handle;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    // Paper that floats over the page is outlined with the control pen, as
    // WiredDialog and WiredSnackBarContent draw it.
    return WiredTheme(
      data: theme.copyWith(
        strokeWidth: theme.controlStrokeWidth,
        softenBorders: false,
      ),
      child: WiredCard(
        height: null,
        color: theme.fillColor,
        seed: line.length,
        padding: EdgeInsets.fromLTRB(
          16,
          handle ? 12 : 16,
          16,
          handle ? 30 : 16,
        ),
        child: WiredTheme(
          data: theme,
          child: SizedBox(
            width: double.infinity,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (handle) ...[
                  Center(
                    child: Container(
                      width: 36,
                      height: 5,
                      decoration: BoxDecoration(
                        color: theme.controlBorderColor,
                        borderRadius: BorderRadius.circular(2.5),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                if (title case final title?)
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                Text(line),
                if (answers.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: Wrap(
                      alignment: WrapAlignment.end,
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        for (final (i, answer) in answers.indexed)
                          if (i == answers.length - 1)
                            WiredFilledButton(
                              onPressed: () {},
                              child: Text(answer),
                            )
                          else
                            WiredOutlinedButton(
                              onPressed: () {},
                              child: Text(answer),
                            ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AnimatedIconDemo extends HookWidget {
  static const List<(AnimatedIconData, String, String)> _pairs = [
    (AnimatedIcons.menu_arrow, 'Menu', 'Back'),
    (AnimatedIcons.menu_close, 'Menu', 'Close'),
  ];

  const _AnimatedIconDemo();

  @override
  Widget build(BuildContext context) {
    final controller = useAnimationController(
      duration: const Duration(milliseconds: 500),
    );
    final turned = useState(false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 16,
      children: [
        // Each pair shows both ends of the change, whichever way it is turned.
        Wrap(
          spacing: 28,
          runSpacing: 12,
          children: [
            for (final (icon, from, to) in _pairs)
              Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 8,
                children: [
                  for (final reversed in const [false, true]) ...[
                    if (reversed)
                      const Padding(
                        // Level with the icons, over their names.
                        padding: EdgeInsets.only(bottom: 24),
                        child: WiredSvgIcon(
                          data: SkribbleGlyphs.arrowRight,
                          size: 22,
                        ),
                      ),
                    Column(
                      spacing: 4,
                      children: [
                        ExcludeSemantics(
                          child: WiredAnimatedIcon(
                            icon: icon,
                            progress: reversed
                                ? ReverseAnimation(controller)
                                : controller,
                            size: 40,
                          ),
                        ),
                        Text(reversed == turned.value ? from : to),
                      ],
                    ),
                  ],
                ],
              ),
          ],
        ),
        WiredOutlinedButton(
          onPressed: () {
            unawaited(
              turned.value ? controller.reverse() : controller.forward(),
            );
            turned.value = !turned.value;
          },
          child: Text(turned.value ? 'Turn them back' : 'Turn them over'),
        ),
      ],
    );
  }
}
