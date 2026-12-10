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
    final checkboxValue = useState<bool?>(true);
    final radioValue = useState<String>('a');
    final toggleValue = useState(true);
    final searchQuery = useState('');
    final sliderValue = useState(0.5);
    final comboValue = useState<String?>(null);
    final autocompleteValue = useState<String>('None');
    final switchValue = useState(true);

    final cupertinoSwitchValue = useState(true);
    final cupertinoSliderValue = useState(0.5);
    final formKey = useMemoized(GlobalKey<FormState>.new);
    final formStatus = useState('Form not validated yet');

    return WiredScaffold(
      appBar: WiredAppBar(
        leading: const StorybookBackButton(),
        title: const Text('Inputs'),
      ),
      body: ShowcaseList(
        children: [
          ShowcaseSection(
            index: 0,
            title: 'WiredInput',
            children: [
              ComponentShowcase(
                title: 'Text Field',
                description: 'Single-line text input with hand-drawn border.',
                child: WiredInput(hintText: 'Enter text...', onChanged: (v) {}),
              ),
              ComponentShowcase(
                title: 'With Label',
                child: WiredInput(
                  labelText: 'Name',
                  hintText: 'John Doe',
                  onChanged: (v) {},
                ),
              ),
              ComponentShowcase(
                title: 'Password',
                child: WiredInput(
                  labelText: 'Password',
                  obscureText: true,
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
                description: 'Multi-line text input with hand-drawn border.',
                child: WiredTextArea(
                  hintText: 'Write something...',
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
                title: 'Validated Form',
                description: 'Hand-drawn form container with validation.',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      width: 320,
                      child: WiredForm(
                        formKey: formKey,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            TextFormField(
                              decoration: const InputDecoration(
                                labelText: 'Email',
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
                            const SizedBox(height: 12),
                            TextFormField(
                              decoration: const InputDecoration(
                                labelText: 'Name',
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
                    const SizedBox(height: 12),
                    // The status moves below the button when large text
                    // leaves no room beside it, rather than squeezing.
                    Wrap(
                      spacing: 12,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        WiredButton(
                          onPressed: () {
                            final isValid =
                                formKey.currentState?.validate() ?? false;
                            formStatus.value = isValid
                                ? 'Form valid'
                                : 'Form invalid';
                          },
                          child: const Text('Validate Form'),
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
                child: Row(
                  children: [
                    WiredCheckbox(
                      value: checkboxValue.value,
                      onChanged: (v) => checkboxValue.value = v,
                    ),
                    const SizedBox(width: 12),
                    const Text('Accept terms'),
                  ],
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 4,
            title: 'WiredRadio',
            children: [
              ComponentShowcase(
                title: 'Radio Group',
                child: Column(
                  children: [
                    for (final option in ['a', 'b', 'c'])
                      Row(
                        children: [
                          WiredRadio<String>(
                            value: option,
                            groupValue: radioValue.value,
                            onChanged: (v) {
                              if (v != null) radioValue.value = v;
                            },
                          ),
                          const SizedBox(width: 8),
                          Text('Option ${option.toUpperCase()}'),
                        ],
                      ),
                  ],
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
                description: 'Animated toggle switch.',
                child: WiredToggle(
                  value: toggleValue.value,
                  onChanged: (v) => toggleValue.value = v,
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
                description: 'Standalone switch control.',
                child: WiredSwitch(
                  value: switchValue.value,
                  onChanged: (v) => switchValue.value = v,
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 7,
            title: 'WiredCupertinoSwitch',
            children: [
              ComponentShowcase(
                title: 'Cupertino Switch',
                description:
                    'iOS-style hand-drawn switch; switched on, its track '
                    'fills with the sky active colour.',
                child: WiredCupertinoSwitch(
                  value: cupertinoSwitchValue.value,
                  onChanged: (v) => cupertinoSwitchValue.value = v,
                ),
              ),
              ComponentShowcase(
                title: 'Custom Colors',
                child: WiredCupertinoSwitch(
                  value: true,
                  onChanged: (_) {},
                  activeTrackColor: WiredTheme.of(context).accentAt(0),
                  thumbColor: WiredTheme.of(context).fillColor,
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
                description: 'Hand-drawn track with circle thumb.',
                child: WiredSlider(
                  value: sliderValue.value,
                  onChanged: (v) {
                    sliderValue.value = v;
                    return true;
                  },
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
                description: 'Hand-drawn dropdown selector.',
                child: WiredCombo<String>(
                  value: comboValue.value,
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
                description: 'Suggests matching options in a wired overlay.',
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
                    Text('Selected: ${autocompleteValue.value}'),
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
                title: 'Cupertino Text Field',
                description:
                    'iOS-style text field with hand-drawn rounded border.',
                child: WiredCupertinoTextField(
                  placeholder: 'Enter your name',
                  onChanged: (v) {},
                ),
              ),
              ComponentShowcase(
                title: 'With Prefix & Suffix',
                child: WiredCupertinoTextField(
                  placeholder: 'Search...',
                  prefix: const WiredIcon(icon: Icons.search, size: 18),
                  suffix: const WiredIcon(icon: Icons.clear, size: 18),
                  onChanged: (v) {},
                ),
              ),
              ComponentShowcase(
                title: 'Password Field',
                child: WiredCupertinoTextField(
                  placeholder: 'Password',
                  obscureText: true,
                  prefix: const WiredIcon(icon: Icons.lock, size: 18),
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
                title: 'Cupertino Slider',
                description:
                    'iOS-style slider with hand-drawn track and thumb.',
                child: WiredCupertinoSlider(
                  value: cupertinoSliderValue.value,
                  onChanged: (v) => cupertinoSliderValue.value = v,
                ),
              ),
              ComponentShowcase(
                title: 'With Divisions',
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
                description: 'Rounded rect input with search icon.',
                child: WiredSearchBar(hintText: 'Search...', onChanged: (v) {}),
              ),
            ],
          ),
          ShowcaseSection(
            index: 14,
            title: 'WiredSearchAnchor',
            children: [
              ComponentShowcase(
                title: 'Search with Suggestions',
                description:
                    'Tapping the bar opens an in-place suggestions view.',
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
                title: 'Search Field',
                description:
                    'Stadium-shaped iOS search input with a sketchy '
                    'magnifier glyph.',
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
                title: 'Form Section',
                description:
                    'Grouped form rows with hand-drawn dividers, header, '
                    'and footer.',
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
