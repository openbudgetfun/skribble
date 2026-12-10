import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:skribble/skribble.dart';

import 'package:skribble_storybook/components/component_showcase.dart';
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
        leading: const StorybookBackButton(),
        title: const Text('Feedback'),
      ),
      body: ShowcaseList(
        children: [
          ShowcaseSection(
            index: 0,
            title: 'WiredAnimatedIcon',
            children: [
              ComponentShowcase(
                title: 'Animated Icon',
                description: 'Morphing icon with hand-drawn styling.',
                child: _AnimatedIconDemo(),
              ),
            ],
          ),
          ShowcaseSection(
            index: 1,
            title: 'WiredMaterialBanner',
            children: [
              ComponentShowcase(
                title: 'Banner',
                description: 'Persistent top-of-screen message.',
                child: WiredMaterialBanner(
                  leading: const WiredIcon(icon: Icons.warning_amber),
                  content: const Text('Your account is about to expire.'),
                  actions: [
                    WiredOutlinedButton(
                      onPressed: () {},
                      child: const Text('Dismiss'),
                    ),
                    WiredFilledButton(
                      onPressed: () {},
                      child: const Text('Renew'),
                    ),
                  ],
                ),
              ),
              ComponentShowcase(
                title: 'Actions Below',
                child: WiredMaterialBanner(
                  forceActionsBelow: true,
                  leading: const WiredIcon(icon: Icons.info_outline),
                  content: const Text('A new update is available.'),
                  actions: [
                    WiredOutlinedButton(
                      onPressed: () {},
                      child: const Text('Update now'),
                    ),
                  ],
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 2,
            title: 'WiredProgress',
            children: [
              ComponentShowcase(
                title: 'Linear Progress',
                description:
                    'A sky-blue fill that glides to each new value. Without a '
                    'value it sweeps, for work of unknown length.',
                child: Column(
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
                    const SizedBox(height: 20),
                    // An indeterminate bar sweeps until the work is done.
                    WiredProgress(
                      value: working.value ? null : 1,
                      semanticLabel: 'Working',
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
            index: 3,
            title: 'WiredCircularProgress',
            children: [
              ComponentShowcase(
                title: 'Circular Progress',
                description: 'Hand-drawn arc animation.',
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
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
            index: 4,
            title: 'WiredCupertinoActivityIndicator',
            children: [
              ComponentShowcase(
                title: 'Activity Indicator',
                description:
                    'iOS-style sunburst spinner with hand-drawn strokes. '
                    'Flip the animation toggle to watch it spin.',
                child: Column(
                  children: [
                    WiredCupertinoActivityIndicator(
                      animating: indicatorAnimating.value,
                    ),
                    const SizedBox(height: 12),
                    TextButton.icon(
                      onPressed: () =>
                          indicatorAnimating.value = !indicatorAnimating.value,
                      icon: WiredIcon(
                        icon: indicatorAnimating.value
                            ? Icons.pause
                            : Icons.play_arrow,
                      ),
                      label: Text(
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
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    WiredCupertinoActivityIndicator(
                      radius: 7,
                      animating: false,
                    ),
                    WiredCupertinoActivityIndicator(
                      animating: false,
                    ),
                    WiredCupertinoActivityIndicator(
                      radius: 16,
                      animating: false,
                    ),
                    WiredCupertinoActivityIndicator(
                      radius: 22,
                      animating: false,
                    ),
                  ],
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 5,
            title: 'WiredDialog',
            children: [
              ComponentShowcase(
                title: 'Dialog',
                description: 'Hand-drawn rectangle dialog.',
                child: WiredButton(
                  onPressed: () {
                    unawaited(
                      showDialog<void>(
                        context: context,
                        builder: (ctx) => WiredDialog(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                'Hello!',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 12),
                              const Text('This is a hand-drawn dialog.'),
                              const SizedBox(height: 16),
                              WiredButton(
                                onPressed: () => Navigator.pop(ctx),
                                child: const Text('Close'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                  child: const Text('Show Dialog'),
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 6,
            title: 'WiredSnackBar',
            children: [
              ComponentShowcase(
                title: 'Snack Bar',
                description: 'Hand-drawn snack bar content.',
                child: WiredButton(
                  onPressed: () {
                    showWiredSnackBar(
                      context,
                      content: const Text('This is a wired snack bar!'),
                    );
                  },
                  child: const Text('Show Snack Bar'),
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 7,
            title: 'WiredBottomSheet',
            children: [
              ComponentShowcase(
                title: 'Bottom Sheet',
                description: 'Hand-drawn top border bottom sheet.',
                child: WiredButton(
                  onPressed: () {
                    unawaited(
                      showWiredBottomSheet<void>(
                        context: context,
                        builder: (ctx) => SizedBox(
                          height: 200,
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text(
                                  'Bottom Sheet',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                WiredButton(
                                  onPressed: () => Navigator.pop(ctx),
                                  child: const Text('Close'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                  child: const Text('Show Bottom Sheet'),
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 8,
            title: 'WiredTooltip',
            children: [
              ComponentShowcase(
                title: 'Tooltip',
                description: 'Tooltip with hand-drawn decoration.',
                child: const WiredTooltip(
                  message: 'This is a tooltip!',
                  child: Text('Hover or long-press me'),
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 9,
            title: 'WiredBadge',
            children: [
              ComponentShowcase(
                title: 'Badge',
                description: 'Small circle overlay on child.',
                child: const Row(
                  children: [
                    WiredBadge(
                      label: '3',
                      child: WiredIcon(icon: Icons.mail, size: 32),
                    ),
                    SizedBox(width: 24),
                    WiredBadge(
                      child: WiredIcon(icon: Icons.notifications, size: 32),
                    ),
                  ],
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 10,
            title: 'WiredCupertinoAlertDialog',
            children: [
              ComponentShowcase(
                title: 'Cupertino Alert Dialog',
                description: 'iOS-style alert with sketchy borders.',
                child: WiredButton(
                  onPressed: () {
                    unawaited(
                      showWiredCupertinoDialog<void>(
                        context: context,
                        title: const Text('Delete Photo'),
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
                  child: const Text('Show Alert Dialog'),
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 11,
            title: 'WiredCupertinoActionSheet',
            children: [
              ComponentShowcase(
                title: 'Cupertino Action Sheet',
                description: 'iOS-style action sheet with sketchy borders.',
                child: WiredButton(
                  onPressed: () {
                    unawaited(
                      showWiredCupertinoActionSheet<void>(
                        context: context,
                        title: const Text('Share Photo'),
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
                  child: const Text('Show Action Sheet'),
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 12,
            title: 'WiredContextMenu',
            children: [
              ComponentShowcase(
                title: 'Context Menu',
                description: 'Long press to show hand-drawn menu overlay.',
                child: WiredContextMenu(
                  actions: const [
                    WiredContextMenuAction(label: 'Copy', icon: Icons.copy),
                    WiredContextMenuAction(label: 'Share', icon: Icons.share),
                    WiredContextMenuAction(
                      label: 'Delete',
                      icon: Icons.delete,
                      isDestructive: true,
                    ),
                  ],
                  child: WiredCard(
                    child: const Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('Long press this card'),
                    ),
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
                description: 'Styled scrollbar with sketchy thumb.',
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
            index: 14,
            title: 'WiredAboutDialog',
            children: [
              ComponentShowcase(
                title: 'About Dialog',
                description: 'Hand-drawn about dialog with app info.',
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
                  child: const Text('Show About'),
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 15,
            title: 'WiredLicensePage',
            children: [
              ComponentShowcase(
                title: 'License Page',
                description:
                    'Full-screen page listing packages from LicenseRegistry.',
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
                  child: const Text('Show Licenses'),
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 16,
            title: 'WiredLoadingScreen',
            children: [
              ComponentShowcase(
                title: 'Getting the pens ready',
                description:
                    'Full-screen wait for app startup. The default mark style '
                    'sketches the brand mark, then hands over to WiredLogo.',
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

class _AnimatedIconDemo extends HookWidget {
  @override
  Widget build(BuildContext context) {
    final controller = useAnimationController(
      duration: const Duration(milliseconds: 500),
    );
    final isForward = useState(false);

    return Row(
      children: [
        GestureDetector(
          onTap: () {
            if (isForward.value) {
              controller.reverse();
            } else {
              controller.forward();
            }

            isForward.value = !isForward.value;
          },
          child: WiredAnimatedIcon(
            icon: AnimatedIcons.menu_arrow,
            progress: controller,
            size: 36,
          ),
        ),
        const SizedBox(width: 16),
        const Text('Tap to animate'),
      ],
    );
  }
}
