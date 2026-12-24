import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';

import '../helpers/skribble_test_support.dart';

/// The smallest side a finger should have to find, as in Apple's guidelines.
/// Material asks for 48, which most controls here have.
const double _finger = 44;

void _go([Object? _]) {}

bool _take(Object? _) => true;

/// Every kind of control, with what a screen reader should call each part of
/// it that can be pressed.
final Map<String, (Widget, List<String>)> _controls = {
  'WiredButton': (
    WiredButton(onPressed: _go, child: const Text('Plant')),
    ['Plant'],
  ),
  'WiredFilledButton': (
    WiredFilledButton(onPressed: _go, child: const Text('Plant')),
    ['Plant'],
  ),
  'WiredOutlinedButton': (
    WiredOutlinedButton(onPressed: _go, child: const Text('Plant')),
    ['Plant'],
  ),
  'WiredElevatedButton': (
    WiredElevatedButton(onPressed: _go, child: const Text('Plant')),
    ['Plant'],
  ),
  'WiredTextButton': (
    WiredTextButton(onPressed: _go, child: const Text('Plant')),
    ['Plant'],
  ),
  'WiredCupertinoButton': (
    WiredCupertinoButton(onPressed: _go, child: const Text('Plant')),
    ['Plant'],
  ),
  'WiredIconButton': (
    WiredIconButton(icon: Icons.add, onPressed: _go, semanticLabel: 'Plant'),
    ['Plant'],
  ),
  'WiredFloatingActionButton': (
    WiredFloatingActionButton(
      icon: Icons.add,
      onPressed: _go,
      semanticLabel: 'Plant',
    ),
    ['Plant'],
  ),
  'WiredFloatingActionButton.small': (
    WiredFloatingActionButton.small(
      icon: Icons.add,
      onPressed: _go,
      semanticLabel: 'Plant',
    ),
    ['Plant'],
  ),
  'WiredCheckbox': (
    const WiredCheckbox(value: true, onChanged: _go, semanticLabel: 'Water'),
    ['Water'],
  ),
  'WiredRadio': (
    const WiredRadio(
      value: 1,
      groupValue: 1,
      onChanged: _go,
      semanticLabel: 'Tulips',
    ),
    ['Tulips'],
  ),
  'WiredSwitch': (
    const WiredSwitch(value: true, onChanged: _go, semanticLabel: 'Sprinkler'),
    ['Sprinkler'],
  ),
  'WiredToggle': (
    const WiredToggle(value: true, onChanged: _go, semanticLabel: 'Sprinkler'),
    ['Sprinkler'],
  ),
  'WiredCupertinoSwitch': (
    const WiredCupertinoSwitch(
      value: true,
      onChanged: _go,
      semanticLabel: 'Sprinkler',
    ),
    ['Sprinkler'],
  ),
  'WiredChoiceChip': (
    const WiredChoiceChip(
      label: Text('Roses'),
      selected: true,
      onSelected: _go,
    ),
    ['Roses'],
  ),
  'WiredFilterChip': (
    const WiredFilterChip(
      label: Text('Roses'),
      selected: true,
      onSelected: _go,
    ),
    ['Roses'],
  ),
  'WiredInputChip': (
    WiredInputChip(label: const Text('Roses'), onSelected: _go),
    ['Roses'],
  ),
  'WiredActionChip': (
    WiredActionChip(label: const Text('Roses'), onPressed: _go),
    ['Roses'],
  ),
  'WiredSegmentedButton': (
    WiredSegmentedButton<int>(
      segments: const [
        WiredButtonSegment(value: 0, label: Text('Day')),
        WiredButtonSegment(value: 1, label: Text('Week')),
      ],
      selected: const {0},
      onSelectionChanged: _go,
    ),
    ['Day', 'Week'],
  ),
  'WiredCupertinoSegmentedControl': (
    const WiredCupertinoSegmentedControl<int>(
      children: {0: Text('Day'), 1: Text('Week')},
      groupValue: 0,
      onValueChanged: _go,
    ),
    ['Day', 'Week'],
  ),
  'WiredSlidingSegmentedControl': (
    const WiredSlidingSegmentedControl<int>(
      children: {0: Text('Day'), 1: Text('Week')},
      groupValue: 0,
      onValueChanged: _go,
    ),
    ['Day', 'Week'],
  ),
  'WiredToggleButtons': (
    WiredToggleButtons(
      isSelected: const [true, false],
      onPressed: _go,
      children: const [Text('Bold'), Text('Italic')],
    ),
    ['Bold', 'Italic'],
  ),
  'WiredTabBar': (
    const WiredTabBar(tabs: ['Seeds', 'Blooms'], selectedIndex: 0, onTap: _go),
    ['Seeds, tab 1 of 2', 'Blooms, tab 2 of 2'],
  ),
  'WiredListTile': (
    const WiredListTile(
      leading: Icon(Icons.inbox),
      title: Text('Inbox'),
      subtitle: Text('2 new'),
      onTap: _go,
    ),
    ['Inbox\n2 new'],
  ),
  'WiredCupertinoListTile': (
    const WiredCupertinoListTile(
      title: Text('Roadmap'),
      subtitle: Text('Yesterday'),
      onTap: _go,
    ),
    ['Roadmap\nYesterday'],
  ),
  'WiredCheckboxListTile': (
    const WiredCheckboxListTile(
      value: true,
      title: Text('Water'),
      onChanged: _go,
    ),
    ['Water'],
  ),
  'WiredRadioListTile': (
    const WiredRadioListTile(
      value: 1,
      groupValue: 1,
      title: Text('Tulips'),
      onChanged: _take,
    ),
    ['Tulips'],
  ),
  'WiredSwitchListTile': (
    const WiredSwitchListTile(
      value: true,
      title: Text('Sprinkler'),
      onChanged: _go,
    ),
    ['Sprinkler'],
  ),
  'WiredAboutListTile': (
    const WiredAboutListTile(applicationName: 'Garden'),
    ['About Garden'],
  ),
  'WiredExpansionTile': (
    const WiredExpansionTile(
      title: Text('Bulbs'),
      initiallyExpanded: true,
      children: [Text('Snowdrops')],
    ),
    ['Bulbs'],
  ),
  'WiredGridTile': (
    const SizedBox.square(
      dimension: 160,
      child: WiredGridTile(
        onTap: _go,
        footer: WiredGridTileBar(title: Text('Cherry hill')),
        child: SizedBox(),
      ),
    ),
    ['Cherry hill'],
  ),
  'WiredCombo': (
    WiredCombo<int>(
      value: 0,
      items: const [DropdownMenuItem(value: 0, child: Text('Tulips'))],
      onChanged: _take,
    ),
    ['Tulips'],
  ),
  'WiredPopupMenuButton': (
    const WiredPopupMenuButton<int>(
      items: [WiredPopupMenuItem(value: 0, child: Text('Profile'))],
      onSelected: _go,
    ),
    ['Show menu'],
  ),
  'WiredMenuBar': (
    const WiredMenuBar(
      children: [
        WiredSubmenuButton(
          menuChildren: [
            WiredMenuItemButton(onPressed: _go, child: Text('New')),
          ],
          child: Text('File'),
        ),
        WiredSubmenuButton(
          menuChildren: [
            WiredMenuItemButton(onPressed: _go, child: Text('Undo')),
          ],
          child: Text('Edit'),
        ),
      ],
    ),
    ['File', 'Edit'],
  ),
  'WiredUserAccountsDrawerHeader': (
    const WiredUserAccountsDrawerHeader(
      accountName: Text('Rose Marsh'),
      accountEmail: Text('rose@example.com'),
      onDetailsPressed: _go,
    ),
    ['Rose Marsh\nrose@example.com'],
  ),
  'WiredDataTable': (
    WiredDataTable(
      columns: const [WiredDataColumn(label: Text('Flower'))],
      rows: const [
        WiredDataRow(cells: [Text('Tulip')], onTap: _go),
      ],
    ),
    ['Tulip'],
  ),
  'WiredCarouselView': (
    const WiredCarouselView(
      height: 120,
      itemExtent: 120,
      onTap: _go,
      children: [
        Center(child: Text('Moss')),
        Center(child: Text('Fern')),
      ],
    ),
    ['Moss', 'Fern'],
  ),
  'WiredColorPicker': (
    const WiredColorPicker(
      selectedColor: Color(0xffff0000),
      colors: [Color(0xffff0000), Color(0xff00ff00)],
      onColorChanged: _go,
    ),
    ['Color #FF0000', 'Color #00FF00'],
  ),
};

void main() {
  for (final MapEntry(key: name, value: (control, names))
      in _controls.entries) {
    group(name, () {
      Future<List<_Pressable>> pump(WidgetTester tester) async {
        await pumpWired(
          tester,
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Before'),
              control,
              const Text('After'),
            ],
          ),
          surfaceSize: const Size(360, 500),
        );
        await tester.pumpAndSettle();
        return _pressables(tester);
      }

      testWidgets('says its name, and only its own', (tester) async {
        final semantics = tester.ensureSemantics();
        final parts = await pump(tester);
        expect([for (final part in parts) part.name], names);
        semantics.dispose();
      });

      testWidgets('is big enough for a finger', (tester) async {
        final semantics = tester.ensureSemantics();
        for (final part in await pump(tester)) {
          expect(
            part.rect.shortestSide,
            greaterThanOrEqualTo(_finger),
            reason: '${part.name} is ${part.rect.size}',
          );
        }
        semantics.dispose();
      });

      testWidgets('is reached from the keyboard', (tester) async {
        final semantics = tester.ensureSemantics();
        await pump(tester);
        final reached = <String>{};
        for (var i = 0; i < names.length + 1; i++) {
          await tester.sendKeyEvent(
            // A menu bar is one stop, and the arrows move along it.
            i > 0 && name == 'WiredMenuBar'
                ? LogicalKeyboardKey.arrowRight
                : LogicalKeyboardKey.tab,
          );
          await tester.pump();
          reached.addAll([
            for (final part in _pressables(tester))
              if (part.focused) part.name,
          ]);
        }
        expect(reached, containsAll(names));
        semantics.dispose();
      });
    });
  }

  group('a text field', () {
    final fields = <String, Widget>{
      'WiredInput': const WiredInput(labelText: 'Garden'),
      'WiredTextArea': const WiredTextArea(labelText: 'Garden'),
      'WiredSearchBar': const WiredSearchBar(hintText: 'Garden'),
      'WiredCupertinoTextField': const WiredCupertinoTextField(
        placeholder: 'Garden',
      ),
      'WiredCupertinoSearchTextField': const WiredCupertinoSearchTextField(
        placeholder: 'Garden',
      ),
      'WiredAutocomplete': WiredAutocomplete<String>(
        options: const ['Moss'],
        labelText: 'Garden',
        hintText: '',
        displayStringForOption: (option) => option,
      ),
    };

    for (final MapEntry(key: name, value: field) in fields.entries) {
      testWidgets('$name is one node with its name', (tester) async {
        final semantics = tester.ensureSemantics();
        await pumpWired(tester, field, surfaceSize: const Size(360, 300));

        final nodes = <SemanticsData>[];
        bool visit(SemanticsNode node) {
          final data = node.getSemanticsData();
          if (data.flagsCollection.isTextField) nodes.add(data);
          node.visitChildren(visit);
          return true;
        }

        visit(tester.getSemantics(find.byWidget(field)));
        expect(nodes, hasLength(1));
        expect(nodes.single.label.trim(), 'Garden');
        expect(nodes.single.rect.height, greaterThanOrEqualTo(_finger));
        semantics.dispose();
      });

      testWidgets('$name answers a tap by its edge', (tester) async {
        await pumpWired(tester, field, surfaceSize: const Size(360, 300));
        expect(tester.testTextInput.isVisible, isFalse);

        final box = tester.getRect(find.byWidget(field));
        await tester.tapAt(box.bottomLeft + const Offset(20, -4));
        await tester.pump(const Duration(milliseconds: 400));
        expect(tester.testTextInput.isVisible, isTrue);
      });
    }
  });

  group('a row', () {
    Future<List<String>> names(WidgetTester tester, Widget row) async {
      await pumpWired(tester, row, surfaceSize: const Size(360, 300));
      return [for (final part in _pressables(tester)) part.name];
    }

    testWidgets('keeps a button in it apart', (tester) async {
      final semantics = tester.ensureSemantics();
      final found = await names(
        tester,
        WiredListTile(
          title: const Text('Tulips'),
          trailing: WiredIconButton(
            icon: Icons.delete,
            onPressed: _go,
            semanticLabel: 'Dig up',
          ),
          onTap: _go,
        ),
      );
      expect(found, unorderedEquals(['Tulips', 'Dig up']));
      semantics.dispose();
    });

    testWidgets('goes by its semantic label when it has one', (tester) async {
      final semantics = tester.ensureSemantics();
      for (final row in const [
        WiredListTile(
          title: Text('Tulips'),
          subtitle: Text('12'),
          semanticLabel: 'Twelve tulips',
          onTap: _go,
        ),
        WiredCupertinoListTile(
          title: Text('Tulips'),
          additionalTrailingText: '12',
          semanticLabel: 'Twelve tulips',
          onTap: _go,
        ),
        WiredExpansionTile(
          title: Text('Tulips'),
          subtitle: Text('12'),
          semanticLabel: 'Twelve tulips',
        ),
      ]) {
        expect(await names(tester, row), ['Twelve tulips']);
      }
      semantics.dispose();
    });

    testWidgets('says the state of the control it stands for', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpWired(
        tester,
        const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            WiredCheckboxListTile(
              value: true,
              title: Text('Water'),
              onChanged: _go,
            ),
            WiredSwitchListTile(
              value: false,
              title: Text('Sprinkler'),
              onChanged: _go,
            ),
          ],
        ),
      );
      expectSemantics(
        tester,
        find.text('Water'),
        label: 'Water',
        isChecked: true,
        isButton: false,
        isEnabled: true,
        hasTapAction: true,
      );
      expectSemantics(
        tester,
        find.text('Sprinkler'),
        label: 'Sprinkler',
        isToggled: false,
        isButton: false,
        isEnabled: true,
        hasTapAction: true,
      );
      semantics.dispose();
    });

    testWidgets('with nothing to press is only words', (tester) async {
      final semantics = tester.ensureSemantics();
      expect(
        await names(tester, const WiredListTile(title: Text('Tulips'))),
        isEmpty,
      );
      semantics.dispose();
    });
  });
}

typedef _Pressable = ({String name, Rect rect, bool focused});

/// Everything on the page that a screen reader offers to press.
List<_Pressable> _pressables(WidgetTester tester) {
  final found = <_Pressable>[];
  void visit(SemanticsNode node, Matrix4 parent) {
    final transform = parent.multiplied(node.transform ?? Matrix4.identity());
    final data = node.getSemanticsData();
    if (!node.isMergedIntoParent && data.hasAction(SemanticsAction.tap)) {
      found.add((
        name: data.label.isEmpty ? data.tooltip : data.label,
        rect: MatrixUtils.transformRect(transform, node.rect),
        focused: data.flagsCollection.isFocused == Tristate.isTrue,
      ));
    }
    if (!node.mergeAllDescendantsIntoThisNode) {
      node.visitChildren((child) {
        visit(child, transform);
        return true;
      });
    }
  }

  visit(
    tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!,
    Matrix4.identity(),
  );
  return found;
}
