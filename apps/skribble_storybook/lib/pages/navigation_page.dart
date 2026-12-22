import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:skribble/skribble.dart';

import 'package:skribble_storybook/components/component_showcase.dart';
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
        title: const Text('Navigation'),
      ),
      body: ShowcaseList(
        sky: 4,
        seed: 4,
        guest: '🐌',
        rainbow: true,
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
                child: WiredNavigationBar(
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
              ComponentShowcase(
                title: 'Colour-coded, badges, primary action',
                description:
                    'Each tab takes its own accent wash, and Create stays '
                    'loud.',
                child: WiredNavigationBar(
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
            ],
          ),
          ShowcaseSection(
            index: 1,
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
            index: 0,
            title: 'WiredBottomNavigationBar',
            children: [
              ComponentShowcase(
                title: 'Bottom nav',
                description: 'The marker follows wherever you go.',
                child: WiredBottomNavigationBar(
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
            ],
          ),
          ShowcaseSection(
            index: 5,
            title: 'WiredTabBar',
            children: [
              ComponentShowcase(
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
                    SizedBox(
                      height: 60,
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: HangingInk(
                          by: -3,
                          child: Text(
                            const [
                              'Six packets to sow this week.',
                              'Three pots on the windowsill.',
                              'Tulips, daisies and one late rose.',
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
            index: 4,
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
                description:
                    'Labels beside the icons. The menu button springs it '
                    'open and closed.',
                child: SizedBox(
                  height: MediaQuery.textScalerOf(context).scale(300),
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
                            tooltip: railExtended.value ? 'Collapse' : 'Expand',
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
                              icon: Icons.archive_outlined,
                              label: 'Archive',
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
            ],
          ),
          ShowcaseSection(
            index: 2,
            title: 'WiredPopupMenuButton',
            children: [
              ComponentShowcase(
                title: 'Popup menu',
                description: 'A few more choices, tucked away.',
                child: HangingInk(
                  by: 18,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 4,
                    children: [
                      WiredPopupMenuButton<String>(
                        icon: const WiredIcon(icon: Icons.more_vert),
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
                      SizedBox(
                        width: 184,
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
            index: 6,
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
            index: 7,
            title: 'WiredCupertinoTabBar',
            children: [
              ComponentShowcase(
                title: 'Cupertino tab bar',
                description:
                    'The iOS layout, with the open tab on a marker wash.',
                child: WiredCupertinoTabBar(
                  // Clear, so the bar sits on the section's tint like the
                  // other bars here; an app's bar keeps its paper.
                  backgroundColor: const Color(0x00000000),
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
            ],
          ),
          ShowcaseSection(
            index: 8,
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
                              icon: const WiredIcon(icon: Icons.menu),
                            ),
                            const Spacer(),
                            IconButton(
                              onPressed: () {},
                              icon: const WiredIcon(icon: Icons.search),
                            ),
                            IconButton(
                              onPressed: () {},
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
            index: 9,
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
            index: 10,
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
            index: 11,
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
            index: 12,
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
            index: 13,
            title: 'WiredDrawer',
            children: [
              ComponentShowcase(
                title: 'Drawer',
                description: 'A page that slides in from the side.',
                child: WiredButton(
                  onPressed: () {
                    unawaited(
                      showDialog<void>(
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
            index: 14,
            title: 'WiredNavigationDrawer',
            children: [
              ComponentShowcase(
                title: 'Navigation drawer',
                description: 'A drawer that marks where you are.',
                child: WiredButton(
                  onPressed: () {
                    unawaited(
                      showDialog<void>(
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
class _OpenMenu extends StatelessWidget {
  const _OpenMenu({required this.items, required this.picked});

  final List<String> items;
  final String picked;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    return WiredCard(
      height: null,
      color: theme.fillColor,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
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
    );
  }
}
