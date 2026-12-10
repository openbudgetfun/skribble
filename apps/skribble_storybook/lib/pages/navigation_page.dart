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
    final popupSelection = useState<String>('None');

    final cupertinoTabIndex = useState(0);

    return WiredScaffold(
      appBar: WiredAppBar(
        leading: const StorybookBackButton(),
        title: const Text('Navigation'),
      ),
      body: ShowcaseList(
        children: [
          ShowcaseSection(
            index: 0,
            title: 'WiredAppBar',
            children: [
              ComponentShowcase(
                title: 'App Bar',
                description: 'Hand-drawn bottom border.',
                child: SizedBox(
                  height: 60,
                  child: WiredAppBar(
                    title: const Text('Sample Title'),
                    actions: [
                      IconButton(
                        icon: const WiredIcon(icon: Icons.settings),
                        onPressed: () {},
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 1,
            title: 'WiredBottomNavigationBar',
            children: [
              ComponentShowcase(
                title: 'Bottom Nav',
                description: 'Hand-drawn selection indicator.',
                child: WiredBottomNavigationBar(
                  currentIndex: bottomNavIndex.value,
                  onTap: (i) => bottomNavIndex.value = i,
                  items: const [
                    WiredBottomNavItem(icon: Icons.home, label: 'Home'),
                    WiredBottomNavItem(icon: Icons.search, label: 'Search'),
                    WiredBottomNavItem(icon: Icons.person, label: 'Profile'),
                  ],
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 2,
            title: 'WiredTabBar',
            children: [
              ComponentShowcase(
                title: 'Tab Bar',
                description: 'Hand-drawn underline indicator.',
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    WiredTabBar(
                      tabs: const ['Tab 1', 'Tab 2', 'Tab 3'],
                      selectedIndex: tabIndex.value,
                      onTap: (i) => tabIndex.value = i,
                    ),
                    SizedBox(
                      height: 60,
                      child: Center(
                        child: Text('Tab ${tabIndex.value + 1} content'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 3,
            title: 'WiredNavigationBar',
            children: [
              ComponentShowcase(
                title: 'Navigation Bar',
                description:
                    'Destinations with a marker pill under the selected one.',
                child: WiredNavigationBar(
                  selectedIndex: navBarIndex.value,
                  onDestinationSelected: (i) => navBarIndex.value = i,
                  destinations: const [
                    WiredNavigationDestination(icon: Icons.home, label: 'Home'),
                    WiredNavigationDestination(
                      icon: Icons.explore,
                      label: 'Explore',
                    ),
                    WiredNavigationDestination(
                      icon: Icons.bookmark,
                      label: 'Saved',
                    ),
                  ],
                ),
              ),
              ComponentShowcase(
                title: 'Colour-coded, badges, primary action',
                description:
                    'Each tab takes its own accent wash, only the selected '
                    'label shows, and Create stays loud.',
                child: WiredNavigationBar(
                  selectedIndex: vividBarIndex.value,
                  onDestinationSelected: (i) => vividBarIndex.value = i,
                  colorCoded: true,
                  labelBehavior:
                      WiredNavigationDestinationLabelBehavior.onlyShowSelected,
                  destinations: const [
                    WiredNavigationDestination(
                      icon: Icons.home,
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
                      icon: Icons.auto_awesome,
                      label: 'Create',
                      isPrimaryAction: true,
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
                title: 'Navigation Rail',
                description: 'Vertical navigation.',
                child: SizedBox(
                  height: 240,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      WiredNavigationRail(
                        selectedIndex: railIndex.value,
                        onDestinationSelected: (i) => railIndex.value = i,
                        destinations: const [
                          WiredNavigationRailDestination(
                            icon: Icons.inbox,
                            label: 'Inbox',
                          ),
                          WiredNavigationRailDestination(
                            icon: Icons.send,
                            label: 'Sent',
                          ),
                          WiredNavigationRailDestination(
                            icon: Icons.drafts,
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
                title: 'Extended Navigation Rail',
                description:
                    'Labels beside the icons. The menu button springs it '
                    'open and closed.',
                child: SizedBox(
                  height: 320,
                  child: Row(
                    children: [
                      WiredNavigationRail(
                        extended: railExtended.value,
                        // Narrower on a phone, so the pane keeps room.
                        minExtendedWidth: MediaQuery.sizeOf(context).width < 600
                            ? 150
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
                            icon: Icons.inbox,
                            label: 'Inbox',
                            badge: '12',
                          ),
                          WiredNavigationRailDestination(
                            icon: Icons.send,
                            label: 'Sent',
                          ),
                          WiredNavigationRailDestination(
                            icon: Icons.drafts,
                            label: 'Drafts',
                          ),
                          WiredNavigationRailDestination(
                            icon: Icons.archive,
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
            ],
          ),
          ShowcaseSection(
            index: 5,
            title: 'WiredPopupMenuButton',
            children: [
              ComponentShowcase(
                title: 'Popup Menu',
                description: 'Anchored menu with hand-drawn container.',
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Selected: ${popupSelection.value}'),
                    WiredPopupMenuButton<String>(
                      icon: const WiredIcon(icon: Icons.more_vert),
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
                  ],
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 6,
            title: 'WiredCupertinoNavigationBar',
            children: [
              ComponentShowcase(
                title: 'Cupertino Navigation Bar',
                description: 'iOS-style nav bar with sketchy bottom border.',
                child: SizedBox(
                  height: 44,
                  child: WiredCupertinoNavigationBar(
                    leading: const WiredIcon(
                      icon: Icons.arrow_back_ios,
                      size: 18,
                    ),
                    middle: const Text('Settings'),
                    trailing: const Text('Done'),
                    automaticallyImplyLeading: false,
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
                title: 'Cupertino Tab Bar',
                description: 'iOS-style bottom tab bar: a sketchy top border, with the selected tab on a marker wash.',
                child: WiredCupertinoTabBar(
                  // Clear, so the bar sits on the section's tint like the
                  // other bars here; an app's bar keeps its paper.
                  backgroundColor: const Color(0x00000000),
                  currentIndex: cupertinoTabIndex.value,
                  onTap: (i) => cupertinoTabIndex.value = i,
                  items: const [
                    BottomNavigationBarItem(
                      icon: WiredIcon(icon: Icons.home),
                      label: 'Home',
                    ),
                    BottomNavigationBarItem(
                      icon: WiredIcon(icon: Icons.search),
                      label: 'Search',
                    ),
                    BottomNavigationBarItem(
                      icon: WiredIcon(icon: Icons.settings),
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
                title: 'Bottom App Bar',
                description: 'A bottom bar with a sketchy top border.',
                child: WiredBottomAppBar(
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
              ),
            ],
          ),
          ShowcaseSection(
            index: 9,
            title: 'WiredMenuBar',
            children: [
              ComponentShowcase(
                title: 'Menu Bar',
                description: 'Hand-drawn menu bar with submenus.',
                child: WiredMenuBar(
                  children: [
                    WiredSubmenuButton(
                      menuChildren: [
                        WiredMenuItemButton(
                          leadingIcon: const WiredIcon(
                            icon: Icons.note_add,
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
                            icon: Icons.save,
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
            title: 'WiredCheckboxMenuButton / WiredRadioMenuButton',
            children: [
              ComponentShowcase(
                title: 'Checkable menu items',
                description: 'Menu items with hand-drawn checkbox and radio leading icons.',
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
                title: 'Dropdown Menu',
                description: 'A dropdown menu with a hand-drawn border.',
                child: WiredDropdownMenu<String>(
                  width: 280,
                  hintText: 'Choose a color',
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
                title: 'Drawer Header',
                description: 'Hand-drawn header for drawers.',
                child: SizedBox(
                  height: 120,
                  child: WiredDrawerHeader(
                    child: const Text(
                      'Skribble App',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
              ComponentShowcase(
                title: 'User Accounts Header',
                child: WiredUserAccountsDrawerHeader(
                  currentAccountPicture: const WiredAvatar(
                    radius: 30,
                    child: Text('SK'),
                  ),
                  accountName: const Text('Skribble User'),
                  accountEmail: const Text('user@skribble.dev'),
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
                description: 'Hand-drawn border drawer.',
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
                                    leading: const WiredIcon(icon: Icons.home),
                                    title: const Text('Home'),
                                    onTap: () => Navigator.pop(ctx),
                                  ),
                                  WiredListTile(
                                    leading: const WiredIcon(
                                      icon: Icons.settings,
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
                  child: const Text('Open Drawer Preview'),
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 14,
            title: 'WiredNavigationDrawer',
            children: [
              ComponentShowcase(
                title: 'Navigation Drawer',
                description: 'A drawer with selectable destinations.',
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
                  child: const Text('Open Navigation Drawer'),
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
/// disappears when that is too narrow to read a line in.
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
  // Bubblegum, sky and grape: tints that stay clear on night paper.
  static const _tints = [0, 1, 4];
  static const _lines = [
    ['Lunch on Friday?', 'Sketch review notes', 'Your parcel is on its way'],
    ['Re: colour roles', 'Storybook screenshots'],
    ['Release notes (half written)'],
  ];

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final box = index.clamp(0, _boxes.length - 1);
    final wash = showcaseTint(theme, _tints[box]);

    final card = WiredCard(
      height: 0,
      color: wash,
      child: WiredThemeScope(
        data: theme.inkOn(wash),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _boxes[box],
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              for (final line in _lines[box])
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(
                    line,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(left: 12),
      child: isNightTheme(theme)
          ? WiredTheme(
              data: theme.copyWith(borderColor: theme.accentAt(_tints[box])),
              child: card,
            )
          : card,
    );
  }
}
