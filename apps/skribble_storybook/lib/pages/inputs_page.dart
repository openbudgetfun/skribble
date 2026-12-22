import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:skribble/skribble.dart';

import 'package:skribble_storybook/components/component_showcase.dart';
import 'package:skribble_storybook/widgets/storybook_back_button.dart';

String _displayOption(String option) => option;

/// Gallery of text fields, forms, checkboxes, switches, sliders and other input widgets.
class InputsPage extends HookWidget {
  /// Creates the page.
  const InputsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final secret = useTextEditingController(text: 'sunflower');
    final seeds = useTextEditingController();
    final seedCount = useValueListenable(seeds).text.trim();
    final radioValue = useState<String>('a');
    final chores = useState({'Water the plants', 'Feed the birds'});
    final toggleValue = useState(true);
    final searchQuery = useState('');
    final gardener = useTextEditingController(text: 'Robin Finch');
    final sliderValue = useState(0.5);
    final comboValue = useState<String?>(null);
    final autocompleteValue = useState<String>('None');
    final switchValue = useState(true);

    final cupertinoSwitchValue = useState(true);
    final cupertinoSliderValue = useState(0.5);
    final formKey = useMemoized(GlobalKey<FormState>.new);
    final formStatus = useState('Not sent yet');

    return WiredScaffold(
      appBar: WiredAppBar(
        contentWidth: kShowcaseBarWidth,
        leading: const StorybookBackButton(),
        title: const Text('Inputs'),
      ),
      body: ShowcaseList(
        sky: 5,
        seed: 3,
        guest: '📬',
        tagline: 'Type, tick, slide and switch, all in ink.',
        children: [
          ShowcaseSection(
            index: 0,
            title: 'WiredInput',
            lead: true,
            children: [
              ComponentShowcase(
                title: 'Text field',
                description: 'One line, for one thought.',
                child: WiredInput(
                  hintText: 'What’s in bloom today?',
                  onChanged: (v) {},
                ),
              ),
              ComponentShowcase(
                child: WiredInput(
                  labelText: 'Name',
                  controller: gardener,
                  hintText: 'Your name',
                  onChanged: (v) {},
                ),
              ),
              ComponentShowcase(
                title: 'Secret field',
                description: 'Dots, for a word of your own.',
                child: WiredInput(
                  controller: secret,
                  semanticLabel: 'Password',
                  obscureText: true,
                  onChanged: (v) {},
                ),
              ),
              ComponentShowcase(
                child: WiredInput(
                  controller: seeds,
                  labelText: 'Seed packets',
                  errorText: seedCount.isEmpty ? 'Tell us how many' : null,
                  hintText: 'A number',
                  onChanged: (v) {},
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 1,
            title: 'WiredTextArea',
            children: [
              ComponentShowcase(
                title: 'Multi-line',
                description: 'Room to think out loud.',
                child: WiredTextArea(
                  hintText: 'Dear diary, the cherry tree is out…',
                  onChanged: (v) {},
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 2,
            title: 'WiredForm',
            children: [
              ComponentShowcase(
                title: 'Validated form',
                description: 'Fields that check themselves before they go.',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      width: 320,
                      child: WiredForm(
                        formKey: formKey,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const _FieldLabel('Email'),
                            TextFormField(
                              decoration: const InputDecoration(
                                hintText: 'you@example.com',
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Email required';
                                }
                                if (!value.contains('@')) {
                                  return 'Enter a valid email';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 20),
                            const _FieldLabel('Name'),
                            TextFormField(
                              decoration: const InputDecoration(
                                hintText: 'What friends call you',
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Name required';
                                }
                                return null;
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    // The status moves below the button when large text
                    // leaves no room beside it, rather than squeezing.
                    Wrap(
                      spacing: 12,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        WiredFilledButton(
                          onPressed: () {
                            final isValid =
                                formKey.currentState?.validate() ?? false;
                            formStatus.value = isValid
                                ? 'Form valid'
                                : 'Form invalid';
                          },
                          child: const Text('Send it'),
                        ),
                        Text(formStatus.value),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 3,
            title: 'WiredCheckbox',
            children: [
              ComponentShowcase(
                title: 'Checkbox',
                description: 'A tick for everything that’s done.',
                child: HangingInk(
                  by: 10,
                  child: Column(
                    children: [
                      for (final chore in const [
                        'Water the plants',
                        'Sow the sweet peas',
                        'Feed the birds',
                      ])
                        Row(
                          children: [
                            WiredCheckbox(
                              value: chores.value.contains(chore),
                              semanticLabel: chore,
                              onChanged: (done) => chores.value = done ?? false
                                  ? {...chores.value, chore}
                                  : chores.value.difference({chore}),
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: ExcludeSemantics(child: Text(chore)),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 4,
            title: 'WiredRadio',
            children: [
              ComponentShowcase(
                title: 'Radio group',
                description: 'One forecast at a time.',
                child: HangingInk(
                  by: 7,
                  child: Column(
                    children: [
                      for (final (i, (option, label)) in const [
                        ('a', 'Sunny'),
                        ('b', 'Breezy'),
                        ('c', 'A little rain'),
                      ].indexed)
                        Row(
                          children: [
                            WiredRadio<String>(
                              value: option,
                              groupValue: radioValue.value,
                              seed: i + 3,
                              onChanged: (v) {
                                if (v != null) radioValue.value = v;
                              },
                            ),
                            const SizedBox(width: 4),
                            Text(label),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 5,
            title: 'WiredToggle',
            children: [
              ComponentShowcase(
                title: 'Toggle',
                description: 'A big thumb that slides across.',
                child: Row(
                  children: [
                    WiredToggle(
                      value: toggleValue.value,
                      onChanged: (v) => toggleValue.value = v,
                    ),
                    const SizedBox(width: 12),
                    Text(toggleValue.value ? 'Gate open' : 'Gate shut'),
                  ],
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 6,
            title: 'WiredSwitch',
            children: [
              ComponentShowcase(
                title: 'Switch',
                description: 'On, off, and a springy bit in between.',
                child: Row(
                  children: [
                    WiredSwitch(
                      value: switchValue.value,
                      onChanged: (v) => switchValue.value = v,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      switchValue.value ? 'Sprinklers on' : 'Sprinklers off',
                    ),
                  ],
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 7,
            title: 'WiredCupertinoSwitch',
            children: [
              ComponentShowcase(
                title: 'Cupertino switch',
                description: 'The iOS shape, filled with sky when it is on.',
                child: Row(
                  children: [
                    WiredCupertinoSwitch(
                      value: cupertinoSwitchValue.value,
                      onChanged: (v) => cupertinoSwitchValue.value = v,
                    ),
                    const SizedBox(width: 12),
                    const Text('Your theme’s sky'),
                  ],
                ),
              ),
              ComponentShowcase(
                title: 'Custom colours',
                child: Row(
                  children: [
                    WiredCupertinoSwitch(
                      value: true,
                      onChanged: (_) {},
                      activeTrackColor: WiredTheme.of(context).accentAt(0),
                      thumbColor: WiredTheme.of(context).fillColor,
                    ),
                    const SizedBox(width: 20),
                    WiredCupertinoSwitch(
                      value: true,
                      onChanged: (_) {},
                      activeTrackColor: WiredTheme.of(context).accentAt(3),
                      thumbColor: WiredTheme.of(context).fillColor,
                    ),
                    const SizedBox(width: 20),
                    WiredCupertinoSwitch(
                      value: true,
                      onChanged: (_) {},
                      activeTrackColor: WiredTheme.of(context).accentAt(5),
                      thumbColor: WiredTheme.of(context).fillColor,
                    ),
                  ],
                ),
              ),
              ComponentShowcase(
                title: 'Disabled',
                child: const WiredCupertinoSwitch(
                  value: false,
                  onChanged: null,
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 8,
            title: 'WiredSlider',
            children: [
              ComponentShowcase(
                title: 'Slider',
                description: 'Slide the thumb along the pen line.',
                child: Padding(
                  padding: const EdgeInsets.only(top: 6, bottom: 4),
                  child: WiredSlider(
                    value: sliderValue.value,
                    onChanged: (v) {
                      sliderValue.value = v;
                      return true;
                    },
                  ),
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 9,
            title: 'WiredCombo',
            children: [
              ComponentShowcase(
                title: 'Dropdown',
                description: 'Pick one from a list.',
                child: WiredCombo<String>(
                  value: comboValue.value,
                  hint: 'Choose one…',
                  items: const [
                    DropdownMenuItem(value: 'red', child: Text('Red')),
                    DropdownMenuItem(value: 'green', child: Text('Green')),
                    DropdownMenuItem(value: 'blue', child: Text('Blue')),
                  ],
                  onChanged: (v) {
                    comboValue.value = v;
                    return true;
                  },
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 10,
            title: 'WiredAutocomplete',
            children: [
              ComponentShowcase(
                title: 'Autocomplete',
                description: 'Start typing and it guesses the rest.',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    WiredAutocomplete<String>(
                      options: const [
                        'Apple',
                        'Apricot',
                        'Banana',
                        'Blueberry',
                        'Cherry',
                      ],
                      labelText: 'Fruit',
                      hintText: 'Type to search fruit',
                      displayStringForOption: _displayOption,
                      onSelected: (value) => autocompleteValue.value = value,
                    ),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsetsDirectional.only(start: 3),
                      child: Text('Selected: ${autocompleteValue.value}'),
                    ),
                  ],
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 11,
            title: 'WiredCupertinoTextField',
            children: [
              ComponentShowcase(
                title: 'Cupertino text field',
                description: 'The iOS shape, with room for a word.',
                child: WiredCupertinoTextField(
                  placeholder: 'Enter your name',
                  onChanged: (v) {},
                ),
              ),
              ComponentShowcase(
                title: 'With prefix and suffix',
                child: WiredCupertinoTextField(
                  placeholder: 'Search...',
                  prefix: const WiredIcon(icon: Icons.search, size: 18),
                  suffix: const WiredIcon(icon: Icons.clear, size: 18),
                  onChanged: (v) {},
                ),
              ),
              ComponentShowcase(
                title: 'Password field',
                child: WiredCupertinoTextField(
                  placeholder: 'Password',
                  obscureText: true,
                  prefix: const WiredIcon(icon: Icons.lock_outline, size: 18),
                  onChanged: (v) {},
                ),
              ),
              ComponentShowcase(
                title: 'Disabled',
                child: const WiredCupertinoTextField(
                  placeholder: 'Disabled',
                  enabled: false,
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 12,
            title: 'WiredCupertinoSlider',
            children: [
              ComponentShowcase(
                title: 'Cupertino slider',
                description: 'The iOS shape, on the same pen line.',
                child: WiredCupertinoSlider(
                  value: cupertinoSliderValue.value,
                  onChanged: (v) => cupertinoSliderValue.value = v,
                ),
              ),
              ComponentShowcase(
                title: 'With divisions',
                child: WiredCupertinoSlider(
                  value: 0.5,
                  onChanged: (_) {},
                  divisions: 5,
                  activeColor: Colors.orange,
                ),
              ),
              ComponentShowcase(
                title: 'Disabled',
                child: const WiredCupertinoSlider(value: 0.3, onChanged: null),
              ),
            ],
          ),
          ShowcaseSection(
            index: 13,
            title: 'WiredSearchBar',
            children: [
              ComponentShowcase(
                title: 'Search',
                description: 'Look for anything.',
                child: WiredSearchBar(hintText: 'Search...', onChanged: (v) {}),
              ),
            ],
          ),
          ShowcaseSection(
            index: 14,
            title: 'WiredSearchAnchor',
            children: [
              ComponentShowcase(
                title: 'Search with suggestions',
                description: 'Tap it, and suggestions open in place.',
                child: WiredSearchAnchor(
                  builder: (context, controller) => WiredSearchBar(
                    controller: controller,
                    hintText: 'Search fruits...',
                    onTap: controller.openView,
                  ),
                  suggestionsBuilder: (context, controller) {
                    final query = controller.text.toLowerCase();
                    return [
                      for (final fruit in [
                        'Apple',
                        'Banana',
                        'Cherry',
                        'Dragonfruit',
                      ])
                        if (fruit.toLowerCase().contains(query))
                          WiredListTile(
                            title: Text(fruit),
                            onTap: () => controller.closeView(fruit),
                          ),
                    ];
                  },
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 15,
            title: 'WiredCupertinoSearchTextField',
            children: [
              ComponentShowcase(
                title: 'Search field',
                description: 'A pill to search from, magnifier and all.',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    WiredCupertinoSearchTextField(
                      placeholder: 'Search widgets',
                      onChanged: (v) => searchQuery.value = v,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Query: ${searchQuery.value.isEmpty ? "—" : searchQuery.value}',
                    ),
                  ],
                ),
              ),
            ],
          ),

          ShowcaseSection(
            index: 16,
            title: 'WiredCupertinoFormSection',
            children: [
              ComponentShowcase(
                title: 'Form section',
                description: 'Rows that belong together, ruled apart.',
                child: WiredCupertinoFormSection(
                  header: const Text('Account'),
                  footer: const Text('Changes sync to all devices.'),
                  children: [
                    WiredInput(labelText: 'Name'),
                    WiredInput(labelText: 'Email'),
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

/// A field's name above it, as `WiredInput.labelText` writes it.
class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(start: 3, bottom: 6),
    child: Text(text, style: kWiredFieldLabelStyle),
  );
}
