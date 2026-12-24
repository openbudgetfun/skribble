import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_emoji/skribble_emoji.dart';
import 'package:skribble_storybook/components/component_showcase.dart';
import 'package:skribble_storybook/components/page_scene.dart';
import 'package:skribble_storybook/components/page_title.dart';
import 'package:skribble_storybook/widgets/storybook_back_button.dart';

/// Gallery of app bars, tab bars, navigation bars, menus and drawers.
class NavigationPage extends HookWidget {
  /// Creates the page.
  const NavigationPage({super.key});

  @override
  Widget build(BuildContext context) {
    final bottomNavIndex = useState(0);
    final showRulers = useState(true);
    final snapToGrid = useState(false);
    final themeMode = useState<String?>('light');
    final tabIndex = useState(0);
    final navBarIndex = useState(0);
    final railIndex = useState(0);
    final vividBarIndex = useState(0);
    final railExtended = useState(true);
    final popupSelection = useState('Profile');

    final cupertinoTabIndex = useState(0);

    return WiredScaffold(
      appBar: WiredAppBar(
        contentWidth: kShowcaseBarWidth,
        leading: const StorybookBackButton(),
        title: const PageTitle('Navigation'),
      ),
      body: ShowcaseList(
        scene: PageScene.navigation,
        tagline: 'Find your way, one path at a time.',
        children: [
          ShowcaseSection(
            index: 3,
            title: 'WiredNavigationBar',
            lead: true,
            children: [
              ComponentShowcase(
                title: 'Three places to be',
                description:
                    'Destinations with a marker pill under the selected one.',
                child: _BarPage(
                  title: 'Sunday stroll',
                  line: 'Two miles, one ice cream',
                  bar: WiredNavigationBar(
                    selectedIndex: navBarIndex.value,
                    onDestinationSelected: (i) => navBarIndex.value = i,
                    destinations: const [
                      WiredNavigationDestination(
                        icon: Icons.home_outlined,
                        label: 'Home',
                      ),
                      WiredNavigationDestination(
                        icon: Icons.explore_outlined,
                        label: 'Explore',
                      ),
                      WiredNavigationDestination(
                        icon: Icons.bookmark_border,
                        label: 'Saved',
                      ),
                    ],
                  ),
                ),
              ),
              ComponentShowcase(
                title: 'Colour-coded, badges, primary action',
                description:
                    'Each tab takes its own accent wash, and Create stays '
                    'loud.',
                child: _BarPage(
                  title: 'Window box',
                  line: 'Six pansies, watered at nine',
                  bar: WiredNavigationBar(
                    selectedIndex: vividBarIndex.value,
                    onDestinationSelected: (i) => vividBarIndex.value = i,
                    colorCoded: true,
                    destinations: const [
                      WiredNavigationDestination(
                        icon: Icons.home_outlined,
                        label: 'Home',
                      ),
                      WiredNavigationDestination(
                        icon: Icons.mail_outline,
                        selectedIcon: Icons.mail,
                        label: 'Inbox',
                        badge: '3',
                      ),
                      WiredNavigationDestination(
                        icon: Icons.notifications_none,
                        selectedIcon: Icons.notifications,
                        label: 'Alerts',
                        badge: '',
                      ),
                      WiredNavigationDestination(
                        icon: Icons.lock_outline,
                        label: 'Vault',
                        enabled: false,
                      ),
                      WiredNavigationDestination(
                        icon: Icons.auto_awesome_outlined,
                        label: 'Create',
                        isPrimaryAction: true,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 8,
            title: 'WiredAppBar',
            children: [
              ComponentShowcase(
                title: 'App bar',
                description: 'A title, its actions, and one ruled line.',
                child: DemoPage(
                  height: 128,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: MediaQuery.textScalerOf(context).scale(60),
                        child: WiredAppBar(
                          title: const Text('Sunday picnic'),
                          actions: [
                            WiredIconButton(
                              icon: Icons.settings_outlined,
                              tooltip: 'Settings',
                              onPressed: () {},
                            ),
                          ],
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.fromLTRB(16, 14, 16, 0),
                        child: Text('Noon, by the cherry tree.'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 40,
            title: 'WiredBottomNavigationBar',
            children: [
              ComponentShowcase(
                title: 'Bottom nav',
                description: 'The marker follows wherever you go.',
                child: _BarPage(
                  title: 'The orchard',
                  line: 'Blossom by the weekend',
                  bar: WiredBottomNavigationBar(
                    currentIndex: bottomNavIndex.value,
                    onTap: (i) => bottomNavIndex.value = i,
                    items: const [
                      WiredBottomNavItem(
                        icon: Icons.home_outlined,
                        label: 'Home',
                      ),
                      WiredBottomNavItem(icon: Icons.search, label: 'Search'),
                      WiredBottomNavItem(
                        icon: Icons.person_outline,
                        label: 'Profile',
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 48,
            title: 'WiredTabBar',
            visitor: MeadowFriend.snail,
            visitorPosition: .7,
            children: [
              ComponentShowcase(
                tail: 10,
                title: 'Tab bar',
                description: 'A marker pill sits on the open tab.',
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    WiredTabBar(
                      tabs: const ['Seeds', 'Sprouts', 'Blooms'],
                      selectedIndex: tabIndex.value,
                      onTap: (i) => tabIndex.value = i,
                    ),
                    ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 40),
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: HangingInk(
                          by: -3,
                          child: Text(
                            const [
                              'Six packets to sow this week.',
                              'Three pots on the windowsill.',
                              'Tulips, daisies, and one late rose.',
                            ][tabIndex.value],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 23,
            title: 'WiredNavigationRail',
            children: [
              ComponentShowcase(
                title: 'Navigation rail',
                description: 'The same places, down the side.',
                child: SizedBox(
                  height: MediaQuery.textScalerOf(context).scale(220),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      WiredNavigationRail(
                        selectedIndex: railIndex.value,
                        onDestinationSelected: (i) => railIndex.value = i,
                        destinations: const [
                          WiredNavigationRailDestination(
                            icon: Icons.inbox_outlined,
                            label: 'Inbox',
                          ),
                          WiredNavigationRailDestination(
                            icon: Icons.send_outlined,
                            label: 'Sent',
                          ),
                          WiredNavigationRailDestination(
                            icon: Icons.drafts_outlined,
                            label: 'Drafts',
                          ),
                        ],
                      ),
                      _RailPaneSlot(index: railIndex.value),
                    ],
                  ),
                ),
              ),
              ComponentShowcase(
                title: 'Extended navigation rail',
                tail: 12,
                description:
                    'Labels beside the icons. The menu button springs it '
                    'open and closed.',
                child: WiredCard(
                  height: null,
                  color: WiredTheme.of(context).fillColor,
                  seed: 7,
                  padding: const EdgeInsets.all(8),
                  child: SizedBox(
                    height: MediaQuery.textScalerOf(context).scale(297),
                    child: LayoutBuilder(
                      builder: (context, box) => Row(
                        children: [
                          WiredNavigationRail(
                            extended: railExtended.value,
                            showDivider:
                                !railExtended.value || box.maxWidth >= 480,
                            // On a phone the open rail takes the whole width, like
                            // a drawer, and closes to show the pane again.
                            minExtendedWidth: box.maxWidth < 480
                                ? box.maxWidth
                                : 220,
                            selectedIndex: railIndex.value,
                            onDestinationSelected: (i) => railIndex.value = i,
                            leading: WiredIconButton(
                              icon: Icons.menu,
                              tooltip: railExtended.value
                                  ? 'Collapse'
                                  : 'Expand',
                              onPressed: () =>
                                  railExtended.value = !railExtended.value,
                            ),
                            destinations: const [
                              WiredNavigationRailDestination(
                                icon: Icons.inbox_outlined,
                                label: 'Inbox',
                                badge: '12',
                              ),
                              WiredNavigationRailDestination(
                                icon: Icons.send_outlined,
                                label: 'Sent',
                              ),
                              WiredNavigationRailDestination(
                                icon: Icons.drafts_outlined,
                                label: 'Drafts',
                              ),
                              WiredNavigationRailDestination(
                                icon: Icons.lock_outline,
                                label: 'Locked',
                                disabled: true,
                              ),
                            ],
                          ),
                          _RailPaneSlot(index: railIndex.value),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 43,
            title: 'WiredPopupMenuButton',
            children: [
              ComponentShowcase(
                title: 'Popup menu',
                description: 'A few more choices, tucked away.',
                child: HangingInk(
                  by: 5,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 8,
                    children: [
                      WiredPopupMenuButton<String>(
                        icon: const _Ringed(
                          WiredSvgIcon(
                            data: SkribbleGlyphs.moreVertical,
                            size: 22,
                          ),
                        ),
                        initialValue: popupSelection.value,
                        onSelected: (value) => popupSelection.value = value,
                        items: const [
                          WiredPopupMenuItem(
                            value: 'Profile',
                            child: Text('Profile'),
                          ),
                          WiredPopupMenuItem(
                            value: 'Settings',
                            child: Text('Settings'),
                          ),
                          WiredPopupMenuItem(
                            value: 'Sign out',
                            child: Text('Sign out'),
                          ),
                        ],
                      ),
                      Expanded(
                        child: _OpenMenu(
                          items: const ['Profile', 'Settings', 'Sign out'],
                          picked: popupSelection.value,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 38,
            title: 'WiredCupertinoNavigationBar',
            children: [
              ComponentShowcase(
                title: 'Cupertino navigation bar',
                description: 'The iOS layout, ruled by hand.',
                child: DemoPage(
                  height: 150,
                  child: Column(
                    children: [
                      WiredCupertinoNavigationBar(
                        // The chevron's own room hangs past the text's margin.
                        leading: const HangingInk(
                          by: 7,
                          child: WiredSvgIcon(
                            data: SkribbleGlyphs.chevronLeft,
                            size: 24,
                          ),
                        ),
                        middle: const Text('Garden'),
                        trailing: const Text('Done'),
                        automaticallyImplyLeading: false,
                      ),
                      const Expanded(
                        child: WiredListTile(
                          title: Text('Water the seedlings'),
                          subtitle: Text('Every other morning'),
                          showDivider: false,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 42,
            title: 'WiredCupertinoTabBar',
            children: [
              ComponentShowcase(
                title: 'Cupertino tab bar',
                description:
                    'The iOS layout, with the open tab on a marker wash.',
                child: _BarPage(
                  title: 'Bird table',
                  line: 'Two finches and a robin',
                  bar: WiredCupertinoTabBar(
                    currentIndex: cupertinoTabIndex.value,
                    onTap: (i) => cupertinoTabIndex.value = i,
                    items: const [
                      BottomNavigationBarItem(
                        icon: WiredIcon(icon: Icons.home_outlined),
                        label: 'Home',
                      ),
                      BottomNavigationBarItem(
                        icon: WiredIcon(icon: Icons.search),
                        label: 'Search',
                      ),
                      BottomNavigationBarItem(
                        icon: WiredIcon(icon: Icons.settings_outlined),
                        label: 'Settings',
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 13,
            title: 'WiredBottomAppBar',
            children: [
              ComponentShowcase(
                title: 'Bottom app bar',
                description: 'Actions within reach of your thumb.',
                child: DemoPage(
                  height: 160,
                  child: Column(
                    children: [
                      const Expanded(
                        child: WiredListTile(
                          title: Text('Sweet peas'),
                          subtitle: Text('Sown on Sunday'),
                          showDivider: false,
                        ),
                      ),
                      WiredBottomAppBar(
                        child: Row(
                          children: [
                            IconButton(
                              onPressed: () {},
                              tooltip: 'Menu',
                              icon: const WiredIcon(icon: Icons.menu),
                            ),
                            const Spacer(),
                            IconButton(
                              onPressed: () {},
                              tooltip: 'Search',
                              icon: const WiredIcon(icon: Icons.search),
                            ),
                            IconButton(
                              onPressed: () {},
                              tooltip: 'More',
                              icon: const WiredIcon(icon: Icons.more_vert),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 22,
            title: 'WiredMenuBar',
            children: [
              ComponentShowcase(
                title: 'Menu bar',
                description: 'Menus that open into more menus.',
                child: WiredMenuBar(
                  children: [
                    WiredSubmenuButton(
                      menuChildren: [
                        WiredMenuItemButton(
                          leadingIcon: const WiredIcon(
                            icon: Icons.note_add_outlined,
                            size: 18,
                          ),
                          onPressed: () {},
                          child: const Text('New'),
                        ),
                        WiredMenuItemButton(
                          leadingIcon: const WiredIcon(
                            icon: Icons.folder_open,
                            size: 18,
                          ),
                          onPressed: () {},
                          child: const Text('Open'),
                        ),
                        WiredMenuItemButton(
                          leadingIcon: const WiredIcon(
                            icon: Icons.save_outlined,
                            size: 18,
                          ),
                          onPressed: () {},
                          child: const Text('Save'),
                        ),
                      ],
                      child: const Text('File'),
                    ),
                    WiredSubmenuButton(
                      menuChildren: [
                        WiredMenuItemButton(
                          onPressed: () {},
                          child: const Text('Cut'),
                        ),
                        WiredMenuItemButton(
                          onPressed: () {},
                          child: const Text('Copy'),
                        ),
                        WiredMenuItemButton(
                          onPressed: () {},
                          child: const Text('Paste'),
                        ),
                      ],
                      child: const Text('Edit'),
                    ),
                  ],
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 39,
            title: 'WiredCheckboxMenuButton',
            children: [
              ComponentShowcase(
                title: 'Checkable menu items',
                description:
                    'Tick a few, or choose one, without leaving the menu.',
                child: WiredMenuBar(
                  children: [
                    WiredSubmenuButton(
                      menuChildren: [
                        WiredCheckboxMenuButton(
                          value: showRulers.value,
                          onChanged: (v) => showRulers.value = v ?? false,
                          child: const Text('Show rulers'),
                        ),
                        WiredCheckboxMenuButton(
                          value: snapToGrid.value,
                          onChanged: (v) => snapToGrid.value = v ?? false,
                          child: const Text('Snap to grid'),
                        ),
                      ],
                      child: const Text('View'),
                    ),
                    WiredSubmenuButton(
                      menuChildren: [
                        WiredRadioMenuButton<String>(
                          value: 'light',
                          groupValue: themeMode.value,
                          onChanged: (v) => themeMode.value = v,
                          child: const Text('Light'),
                        ),
                        WiredRadioMenuButton<String>(
                          value: 'dark',
                          groupValue: themeMode.value,
                          onChanged: (v) => themeMode.value = v,
                          child: const Text('Dark'),
                        ),
                        WiredRadioMenuButton<String>(
                          value: 'paper',
                          groupValue: themeMode.value,
                          onChanged: (v) => themeMode.value = v,
                          child: const Text('Paper'),
                        ),
                      ],
                      child: const Text('Theme'),
                    ),
                  ],
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 36,
            title: 'WiredDropdownMenu',
            children: [
              ComponentShowcase(
                title: 'Dropdown menu',
                description: 'Type to narrow the list, or just pick.',
                child: WiredDropdownMenu<String>(
                  width: 280,
                  hintText: 'Choose a colour',
                  dropdownMenuEntries: const [
                    DropdownMenuEntry(value: 'red', label: 'Red'),
                    DropdownMenuEntry(value: 'green', label: 'Green'),
                    DropdownMenuEntry(value: 'blue', label: 'Blue'),
                  ],
                  onSelected: (v) {},
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 37,
            title: 'WiredDrawerHeader',
            children: [
              ComponentShowcase(
                title: 'Drawer header',
                description: 'A splash of colour at the top of a drawer.',
                child: DemoPage(
                  height: 130,
                  child: WiredDrawerHeader(
                    child: const Text(
                      'Garden diary',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
              ComponentShowcase(
                title: 'User accounts header',
                child: DemoPage(
                  height: 180,
                  child: WiredUserAccountsDrawerHeader(
                    currentAccountPicture: const WiredAvatar(
                      radius: 30,
                      child: Text('RF'),
                    ),
                    accountName: const Text('Robin Finch'),
                    accountEmail: const Text('robin@example.com'),
                  ),
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 52,
            title: 'WiredDrawer',
            children: [
              ComponentShowcase(
                title: 'Drawer',
                description: 'A page that slides in from the side.',
                child: WiredButton(
                  onPressed: () {
                    unawaited(
                      showWiredDialog<void>(
                        context: context,
                        builder: (ctx) => Dialog(
                          child: SizedBox(
                            width: 280,
                            height: 400,
                            child: WiredDrawer(
                              child: ListView(
                                children: [
                                  WiredListTile(
                                    leading: const WiredIcon(
                                      icon: Icons.home_outlined,
                                    ),
                                    title: const Text('Home'),
                                    onTap: () => Navigator.pop(ctx),
                                  ),
                                  WiredListTile(
                                    leading: const WiredIcon(
                                      icon: Icons.settings_outlined,
                                    ),
                                    title: const Text('Settings'),
                                    onTap: () => Navigator.pop(ctx),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                  child: const Text('Open drawer preview'),
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 23,
            title: 'WiredNavigationDrawer',
            children: [
              ComponentShowcase(
                title: 'Navigation drawer',
                description: 'A drawer that marks where you are.',
                child: WiredButton(
                  onPressed: () {
                    unawaited(
                      showWiredDialog<void>(
                        context: context,
                        builder: (ctx) => Dialog(
                          child: SizedBox(
                            width: 300,
                            height: 420,
                            child: WiredNavigationDrawer(
                              header: const Text(
                                'Skribble',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              destinations: const [
                                WiredNavigationDrawerDestination(
                                  icon: Icons.inbox_outlined,
                                  selectedIcon: Icons.inbox,
                                  label: 'Inbox',
                                ),
                                WiredNavigationDrawerDestination(
                                  icon: Icons.send_outlined,
                                  selectedIcon: Icons.send,
                                  label: 'Sent',
                                ),
                                WiredNavigationDrawerDestination(
                                  icon: Icons.drafts_outlined,
                                  selectedIcon: Icons.drafts,
                                  label: 'Drafts',
                                ),
                                WiredNavigationDrawerDestination(
                                  icon: Icons.delete_outline,
                                  selectedIcon: Icons.delete,
                                  label: 'Trash',
                                ),
                              ],
                              onDestinationSelected: (_) => Navigator.pop(ctx),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                  child: const Text('Open navigation drawer'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The pane beside a rail. It takes the room the rail leaves, and only
/// The room beside a rail demo: a mailbox pane where there is space for one,
/// and a little drawing where there is not.
class _RailPaneSlot extends StatelessWidget {
  const _RailPaneSlot({required this.index});

  final int index;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: LayoutBuilder(
        builder: (context, box) => box.maxWidth < 180
            ? const SizedBox.shrink()
            : _RailPane(index: index),
      ),
    );
  }
}

/// A sample mailbox pane beside the rail demos, so the rail sits in a
/// layout instead of an empty card.
class _RailPane extends StatelessWidget {
  const _RailPane({required this.index});

  final int index;

  static const _boxes = ['Inbox', 'Sent', 'Drafts'];
  static const _lines = [
    ['Lunch on Friday?', 'Sketch review notes', 'Parcel on its way'],
    ['Re: colour roles', 'Storybook screenshots'],
    ['Release notes (half written)'],
  ];

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final box = index.clamp(0, _boxes.length - 1);
    final lines = _lines[box];

    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 12),
      child: Align(
        alignment: AlignmentDirectional.topStart,
        child: WiredCard(
          height: 0,
          color: theme.fillColor,
          seed: box + 1,
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              WiredHighlight(
                color: theme.accentAt(box),
                child: Text(
                  _boxes[box],
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              for (final (i, line) in lines.indexed) ...[
                if (i > 0) const WiredDivider(),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    line,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// What a menu shows while it is open, with the choice made last marked.
/// An icon in the loop of ink every icon button has.
class _Ringed extends StatelessWidget {
  const _Ringed(this.icon);

  final Widget icon;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    return SizedBox.square(
      dimension: 40,
      child: Stack(
        fit: StackFit.expand,
        children: [
          WiredCanvas(
            painter: WiredCircleBase(
              strokeWidth: theme.controlStrokeWidth,
              fillColor: theme.fillColor,
              borderColor: theme.controlBorderColor,
            ),
            fillerType: RoughFilter.solidFiller,
          ),
          Center(child: icon),
        ],
      ),
    );
  }
}

class _OpenMenu extends StatelessWidget {
  const _OpenMenu({required this.items, required this.picked});

  final List<String> items;
  final String picked;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    // The pen every floating sheet has.
    return DecoratedBox(
      decoration: RoughBoxDecoration(
        drawConfig: theme.drawConfig,
        shape: RoughBoxShape.roundedRectangle,
        borderRadius: BorderRadius.circular(12),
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
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (index, item) in items.indexed)
              Semantics(
                selected: item == picked,
                child: SizedBox(
                  height: 44,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (item == picked)
                        WiredCanvas(
                          painter: WiredRoundedRectangleBase(
                            borderRadius: BorderRadius.circular(10),
                            strokeWidth: theme.strokeWidth,
                            fillColor: theme.markerColor,
                            borderColor: theme.borderColor,
                          ),
                          seed: index + 1,
                          fillerType: RoughFilter.solidFiller,
                        ),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            item,
                            style: item == picked
                                ? TextStyle(
                                    color: theme.onMarkerColor,
                                    fontWeight: FontWeight.bold,
                                  )
                                : null,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A [bar] at the foot of a little page, where an app would keep it.
class _BarPage extends StatelessWidget {
  const _BarPage({required this.title, required this.line, required this.bar});

  /// What the page is about.
  final String title;

  /// A few words under the [title].
  final String line;

  final Widget bar;

  @override
  Widget build(BuildContext context) => DemoPage(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        WiredListTile(
          title: Text(title),
          subtitle: Text(line),
          showDivider: false,
        ),
        bar,
      ],
    ),
  );
}
