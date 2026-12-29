// GENERATED CODE - DO NOT MODIFY BY HAND.
part of 'catalog.dart';

/// Executable examples, indexed by their stable Markdown IDs.
final Map<String, ExampleDefinition> examples = {
  'button': ExampleDefinition(
    builder: _button,
    source: "WiredButton(\n  borderRadius: BorderRadius.circular(settings.radius),\n  onPressed: () {},\n  inkInteraction: settings.interaction,\n  child: Text(settings.label),\n)",
    edits: [
      ExampleEdit(51, 66, ExampleParameter.radius),
      ExampleEdit(107, 127, ExampleParameter.interaction),
      ExampleEdit(143, 157, ExampleParameter.label),
    ],
  ),
  'elevated-button': ExampleDefinition(
    builder: _elevated,
    source: "WiredElevatedButton(\n  borderRadius: BorderRadius.circular(settings.radius),\n  onPressed: settings.enabled ? () {} : null,\n  inkInteraction: settings.interaction,\n  child: Text(settings.label),\n)",
    edits: [
      ExampleEdit(59, 74, ExampleParameter.radius),
      ExampleEdit(90, 106, ExampleParameter.enabled),
      ExampleEdit(141, 161, ExampleParameter.interaction),
      ExampleEdit(177, 191, ExampleParameter.label),
    ],
  ),
  'filled-button': ExampleDefinition(
    builder: _filled,
    source: "WiredFilledButton(\n  borderRadius: BorderRadius.circular(settings.radius),\n  onPressed: settings.enabled ? () {} : null,\n  fillColor: settings.color,\n  inkInteraction: settings.interaction,\n  child: Text(settings.label),\n)",
    edits: [
      ExampleEdit(57, 72, ExampleParameter.radius),
      ExampleEdit(88, 104, ExampleParameter.enabled),
      ExampleEdit(134, 148, ExampleParameter.color),
      ExampleEdit(168, 188, ExampleParameter.interaction),
      ExampleEdit(204, 218, ExampleParameter.label),
    ],
  ),
  'outlined-button': ExampleDefinition(
    builder: _outlined,
    source: "WiredOutlinedButton(\n  borderRadius: BorderRadius.circular(settings.radius),\n  onPressed: settings.enabled ? () {} : null,\n  inkInteraction: settings.interaction,\n  child: Text(settings.label),\n)",
    edits: [
      ExampleEdit(59, 74, ExampleParameter.radius),
      ExampleEdit(90, 106, ExampleParameter.enabled),
      ExampleEdit(141, 161, ExampleParameter.interaction),
      ExampleEdit(177, 191, ExampleParameter.label),
    ],
  ),
  'text-button': ExampleDefinition(
    builder: _text,
    source: "WiredTextButton(\n  onPressed: settings.enabled ? () {} : null,\n  inkInteraction: settings.interaction,\n  child: Text(settings.label),\n)",
    edits: [
      ExampleEdit(30, 46, ExampleParameter.enabled),
      ExampleEdit(81, 101, ExampleParameter.interaction),
      ExampleEdit(117, 131, ExampleParameter.label),
    ],
  ),
  'floating-button': ExampleDefinition(
    builder: _floating,
    source: "WiredFloatingActionButton(\n  icon: const IconData(0xe047, fontFamily: 'MaterialIcons'),\n  semanticLabel: 'Add an idea',\n  onPressed: settings.enabled ? () {} : null,\n)",
    edits: [ExampleEdit(133, 149, ExampleParameter.enabled)],
  ),
  'icon-button': ExampleDefinition(
    builder: _icon,
    source: "WiredIconButton(\n  icon: const IconData(0xe25b, fontFamily: 'MaterialIcons'),\n  semanticLabel: 'Favourite',\n  onPressed: settings.enabled ? () {} : null,\n)",
    edits: [ExampleEdit(121, 137, ExampleParameter.enabled)],
  ),
  'floating-button-sizes': ExampleDefinition(
    builder: _floatingSizes,
    source: "Wrap(\n  spacing: 16,\n  runSpacing: 16,\n  crossAxisAlignment: WrapCrossAlignment.center,\n  children: [\n    WiredFloatingActionButton.small(\n      icon: const IconData(0xe047, fontFamily: 'MaterialIcons'),\n      tooltip: 'Add',\n      onPressed: settings.enabled ? () {} : null,\n    ),\n    WiredFloatingActionButton(\n      icon: const IconData(0xe047, fontFamily: 'MaterialIcons'),\n      tooltip: 'Add',\n      onPressed: settings.enabled ? () {} : null,\n    ),\n    WiredFloatingActionButton.large(\n      icon: const IconData(0xe047, fontFamily: 'MaterialIcons'),\n      tooltip: 'Add',\n      onPressed: settings.enabled ? () {} : null,\n    ),\n  ],\n)",
    edits: [
      ExampleEdit(243, 259, ExampleParameter.enabled),
      ExampleEdit(418, 434, ExampleParameter.enabled),
      ExampleEdit(599, 615, ExampleParameter.enabled),
    ],
  ),
  'floating-button-extended': ExampleDefinition(
    builder: _floatingExtended,
    source: "HookBuilder(\n  builder: (context) {\n    final extended = useState(true);\n    return WiredFloatingActionButton.extended(\n      icon: const IconData(0xe21a, fontFamily: 'MaterialIcons'),\n      label: Text(settings.label),\n      isExtended: extended.value,\n      onPressed: settings.enabled\n          ? () => extended.value = !extended.value\n          : null,\n    );\n  },\n)",
    edits: [
      ExampleEdit(203, 217, ExampleParameter.label),
      ExampleEdit(271, 287, ExampleParameter.enabled),
    ],
  ),
  'icon-button-variants': ExampleDefinition(
    builder: _iconVariants,
    source: "Wrap(\n  spacing: 12,\n  runSpacing: 12,\n  children: [\n    WiredIconButton(\n      icon: const IconData(0xe25b, fontFamily: 'MaterialIcons'),\n      tooltip: 'Favourite',\n      onPressed: settings.enabled ? () {} : null,\n    ),\n    WiredIconButton.filled(\n      icon: const IconData(0xe571, fontFamily: 'MaterialIcons'),\n      tooltip: 'Send',\n      onPressed: settings.enabled ? () {} : null,\n    ),\n    WiredIconButton.filledTonal(\n      icon: const IconData(0xe593, fontFamily: 'MaterialIcons'),\n      tooltip: 'Share',\n      onPressed: settings.enabled ? () {} : null,\n    ),\n    WiredIconButton.outlined(\n      icon: const IconData(0xe21a, fontFamily: 'MaterialIcons'),\n      tooltip: 'Edit',\n      onPressed: settings.enabled ? () {} : null,\n    ),\n  ],\n)",
    edits: [
      ExampleEdit(184, 200, ExampleParameter.enabled),
      ExampleEdit(357, 373, ExampleParameter.enabled),
      ExampleEdit(536, 552, ExampleParameter.enabled),
      ExampleEdit(711, 727, ExampleParameter.enabled),
    ],
  ),
  'icon-button-toggle': ExampleDefinition(
    builder: _iconToggle,
    source: "HookBuilder(\n  builder: (context) {\n    final saved = useState(false);\n    return WiredIconButton(\n      icon: const IconData(0xe0f4, fontFamily: 'MaterialIcons'),\n      selectedIcon: const IconData(0xe0f1, fontFamily: 'MaterialIcons'),\n      isSelected: saved.value,\n      tooltip: saved.value ? 'Remove bookmark' : 'Bookmark',\n      onPressed: settings.enabled ? () => saved.value = !saved.value : null,\n    );\n  },\n)",
    edits: [ExampleEdit(346, 362, ExampleParameter.enabled)],
  ),
  'cupertino-button': ExampleDefinition(
    builder: _cupertino,
    source: "WiredCupertinoButton(\n  onPressed: settings.enabled ? () {} : null,\n  color: WiredPalette.tangerine,\n  borderRadius: BorderRadius.circular(settings.radius),\n  child: Text(settings.label),\n)",
    edits: [
      ExampleEdit(35, 51, ExampleParameter.enabled),
      ExampleEdit(139, 154, ExampleParameter.radius),
      ExampleEdit(171, 185, ExampleParameter.label),
    ],
  ),
  'toggle-buttons': ExampleDefinition(
    builder: _toggles,
    source: "HookBuilder(\n  builder: (context) {\n    final selected = useState([true, false, false]);\n    return WiredToggleButtons(\n      isSelected: selected.value,\n      onPressed: settings.enabled\n          ? (index) {\n              final next = List<bool>.of(selected.value);\n              next[index] = !next[index];\n              selected.value = next;\n            }\n          : null,\n      children: const [Text('B'), Text('I'), Text('U')],\n    );\n  },\n)",
    edits: [ExampleEdit(171, 187, ExampleParameter.enabled)],
  ),
  'segmented-button': ExampleDefinition(
    builder: _segmented,
    source: "HookBuilder(\n  builder: (context) {\n    final selected = useState({'week'});\n    return WiredSegmentedButton<String>(\n      segments: const [\n        WiredButtonSegment(value: 'day', label: Text('Day')),\n        WiredButtonSegment(value: 'week', label: Text('Week')),\n        WiredButtonSegment(value: 'month', label: Text('Month')),\n      ],\n      selected: selected.value,\n      onSelectionChanged: settings.enabled\n          ? (value) => selected.value = value\n          : null,\n    );\n  },\n)",
    edits: [ExampleEdit(401, 417, ExampleParameter.enabled)],
  ),
  'chart-interactive': ExampleDefinition(
    builder: _chartInteractive,
    source: "HookBuilder(\n  builder: (context) {\n    final controller = useMemoized(() {\n      const closes = [\n        14220,\n        14268,\n        14240,\n        14304,\n        14380,\n        14355,\n        14295,\n        14210,\n        14178,\n        14230,\n        14295,\n        14368,\n        14420,\n        14380,\n        14405,\n        14475,\n        14520,\n        14490,\n        14430,\n        14485,\n        14540,\n        14512,\n        14580,\n        14605,\n      ];\n      final start = DateTime.utc(2026, 9, 10, 12);\n      WiredChartDecimal price(int cents) =>\n          WiredChartDecimal(BigInt.from(cents), 2);\n\n      return WiredChartController(\n        instrument: WiredChartInstrument(id: 'SOL / USDC', volumeDecimals: 0),\n        visibleCount: 24,\n        candles: List.generate(closes.length, (index) {\n          final open = index == 0 ? 14190 : closes[index - 1];\n          final close = closes[index];\n\n          return WiredChartCandle(\n            time: start.add(Duration(minutes: index)),\n            open: price(open),\n            high: price((open > close ? open : close) + 25),\n            low: price((open < close ? open : close) - 18),\n            close: price(close),\n            volume: WiredChartDecimal.fromInt(100 + (close - open).abs() * 8),\n          );\n        }),\n      );\n    });\n    final annotations = useMemoized(WiredChartAnnotations.new);\n    final lines = useState(false);\n    final ink = useState(true);\n    final indicators = useState(true);\n    final tool = useState(WiredChartDrawingTool.none);\n    useEffect(() {\n      return () {\n        controller.dispose();\n        annotations.dispose();\n      };\n    }, [controller, annotations]);\n\n    return Column(\n      crossAxisAlignment: CrossAxisAlignment.stretch,\n      children: [\n        const Text('SOL / USDC · illustrative candles · UTC'),\n        const SizedBox(height: 8),\n        SizedBox(\n          height: 420,\n          child: WiredFinancialChart(\n            key: const ValueKey('docs-financial-chart'),\n            controller: controller,\n            annotations: annotations,\n            series: lines.value\n                ? WiredPriceSeries.line\n                : WiredPriceSeries.candlesticks,\n            overlays: indicators.value ? const [WiredSma(period: 5)] : const [],\n            panes: const [WiredVolumePane()],\n            style: WiredChartStyle.fromTheme(\n              WiredTheme.of(context),\n              handDrawn: ink.value,\n              roughness: settings.amount / 2,\n            ),\n            tool: tool.value,\n            annotationLabel: 'My level',\n            onAnnotationCreated: (_) => tool.value = WiredChartDrawingTool.none,\n            semanticLabel: 'Illustrative SOL price chart',\n          ),\n        ),\n        Wrap(\n          spacing: 8,\n          runSpacing: 8,\n          children: [\n            WiredButton(\n              onPressed: () => lines.value = !lines.value,\n              child: Text(lines.value ? 'Show candles' : 'Show line'),\n            ),\n            WiredButton(\n              onPressed: () => ink.value = !ink.value,\n              child: Text(ink.value ? 'Crisp strokes' : 'Hand-drawn strokes'),\n            ),\n            WiredButton(\n              onPressed: () => indicators.value = !indicators.value,\n              child: Text(indicators.value ? 'Hide average' : 'Show average'),\n            ),\n            WiredButton(\n              onPressed: () => controller.zoom(1.3),\n              child: const Text('Zoom in'),\n            ),\n            WiredButton(\n              onPressed: controller.scrollToLatest,\n              child: const Text('Latest'),\n            ),\n            WiredButton(\n              onPressed: () =>\n                  tool.value = WiredChartDrawingTool.horizontalLine,\n              child: const Text('Mark a price'),\n            ),\n            WiredButton(\n              onPressed: annotations.undo,\n              child: const Text('Undo drawing'),\n            ),\n          ],\n        ),\n      ],\n    );\n  },\n)",
    edits: [ExampleEdit(2471, 2486, ExampleParameter.amount)],
  ),
  'cupertino-list-tile': ExampleDefinition(
    builder: _cupertinoListTile,
    source: "WiredCupertinoListTile(\n  title: Text(settings.label),\n  subtitle: const Text('Saved for a rainy day'),\n  onTap: () {},\n)",
    edits: [ExampleEdit(38, 52, ExampleParameter.label)],
  ),
  'cupertino-list-section': ExampleDefinition(
    builder: _cupertinoListSection,
    source: "WiredCupertinoListSection(\n      header: Text(settings.label),\n      children: const [\n        WiredCupertinoListTile(title: Text('Sketches')),\n        WiredCupertinoListTile(title: Text('Little notes')),\n      ],\n    )",
    edits: [ExampleEdit(46, 60, ExampleParameter.label)],
  ),
  'cupertino-activity-indicator': ExampleDefinition(
    builder: _cupertinoActivity,
    source: "HookBuilder(\n  builder: (context) {\n    final running = useState(false);\n    return Column(\n      mainAxisSize: MainAxisSize.min,\n      children: [\n        WiredCupertinoActivityIndicator(animating: running.value, radius: 18),\n        const SizedBox(height: 12),\n        WiredTextButton(\n          onPressed: () => running.value = !running.value,\n          child: Text(running.value ? 'Pause' : 'Animate'),\n        ),\n      ],\n    );\n  },\n)",
    edits: [],
  ),
  'cupertino-search-text-field': ExampleDefinition(
    builder: _cupertinoSearch,
    source: "WiredCupertinoSearchTextField(\n      placeholder: settings.label,\n      enabled: settings.enabled,\n      borderRadius: BorderRadius.circular(settings.radius),\n    )",
    edits: [
      ExampleEdit(50, 64, ExampleParameter.label),
      ExampleEdit(81, 97, ExampleParameter.enabled),
      ExampleEdit(141, 156, ExampleParameter.radius),
    ],
  ),
  'cupertino-timer-picker': ExampleDefinition(
    builder: _timerPicker,
    source: "WiredCupertinoTimerPicker(\n  initialTimerDuration: const Duration(hours: 1, minutes: 15),\n  onTimerDurationChanged: (duration) {},\n)",
    edits: [],
  ),
  'cupertino-form-section': ExampleDefinition(
    builder: _cupertinoForm,
    source: "WiredCupertinoFormSection(\n  header: Text(settings.label),\n  children: const [\n    WiredCupertinoTextField(placeholder: 'Your name'),\n    WiredCupertinoTextField(placeholder: 'Your next idea'),\n  ],\n)",
    edits: [ExampleEdit(42, 56, ExampleParameter.label)],
  ),
  'emoji': ExampleDefinition(
    builder: _emoji,
    source: "Wrap(\n  spacing: 20,\n  runSpacing: 20,\n  children: [\n    for (final emoji in ['😀', '🎉', '👩🏽‍💻', '🐱', '🍕', '🚀', '🇯🇵'])\n      WiredEmoji(emoji, size: 56, weight: settings.weight),\n  ],\n)",
    edits: [ExampleEdit(170, 185, ExampleParameter.weight)],
  ),
  'emoji-tones': ExampleDefinition(
    builder: _emojiTones,
    source: "Wrap(\n  spacing: 16,\n  runSpacing: 16,\n  children: [\n    for (final tone in EmojiSkinTone.values)\n      WiredEmoji(\n        SkribbleEmoji.withTone(SkribbleEmoji.lookup('👋')!, tone)!.emoji,\n        size: 48,\n      ),\n  ],\n)",
    edits: [],
  ),
  'emoji-text': ExampleDefinition(
    builder: _emojiText,
    source: "const WiredEmojiText(\n  'Shipped it 🚀 and the whole team ❤️ it 🎉',\n  style: TextStyle(fontSize: 24),\n)",
    edits: [],
  ),
  'emoji-animated': ExampleDefinition(
    builder: _emojiAnimated,
    source: "Wrap(\n  spacing: 20,\n  runSpacing: 20,\n  children: [\n    for (final emoji in ['❤️', '😂', '👋', '🔥', '🎉', '🚀'])\n      WiredAnimatedEmoji(emoji, size: 56),\n  ],\n)",
    edits: [],
  ),
  'meadow-friends': ExampleDefinition(
    builder: _meadowFriends,
    source: "Wrap(\n  spacing: 12,\n  runSpacing: 12,\n  alignment: WrapAlignment.center,\n  children: [\n    for (final friend in MeadowFriend.values)\n      WiredMeadowFriend(friend, semanticLabel: friend.name),\n  ],\n)",
    edits: [],
  ),
  'meadow-friend': ExampleDefinition(
    builder: _meadowFriend,
    source: "const WiredMeadow(\n  guest: WiredMeadowFriend(MeadowFriend.owl),\n  guestPosition: .75,\n  child: Text('A quiet evening', style: TextStyle(fontSize: 22)),\n)",
    edits: [],
  ),
  'circular-progress': ExampleDefinition(
    builder: _progress,
    source: "WiredCircularProgress(value: settings.amount)",
    edits: [ExampleEdit(29, 44, ExampleParameter.amount)],
  ),
  'badge': ExampleDefinition(
    builder: _badge,
    source: "WiredBadge(\n  label: '3',\n  isVisible: settings.enabled,\n  child: const Padding(padding: EdgeInsets.all(16), child: Text('New ideas')),\n)",
    edits: [ExampleEdit(39, 55, ExampleParameter.enabled)],
  ),
  'tooltip': ExampleDefinition(
    builder: _tooltip,
    source: "WiredTooltip(\n  message: settings.label,\n  child: const Padding(\n    padding: EdgeInsets.all(16),\n    child: Text('Hover or long press here'),\n  ),\n)",
    edits: [ExampleEdit(25, 39, ExampleParameter.label)],
  ),
  'snack-bar-content': ExampleDefinition(
    builder: _snackBar,
    source: "WiredSnackBarContent(\n  leading: const WiredDoodle(\n    kind: WiredDoodleKind.sun,\n    size: 28,\n    strokeWidth: 1.5,\n    fillColor: WiredPalette.sunshine,\n  ),\n  action: WiredTextButton(onPressed: () {}, child: const Text('Undo')),\n  child: Text(settings.label),\n)",
    edits: [ExampleEdit(248, 262, ExampleParameter.label)],
  ),
  'bottom-sheet': ExampleDefinition(
    builder: _bottomSheet,
    source: "Builder(\n  builder: (context) => WiredButton(\n    onPressed: () => showWiredBottomSheet<void>(\n      context: context,\n      builder: (context) => Column(\n        mainAxisSize: MainAxisSize.min,\n        children: [\n          Padding(\n            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),\n            child: Row(\n              children: [\n                Expanded(child: Text(settings.label)),\n                const SizedBox(width: 12),\n                WiredFilledButton(\n                  onPressed: () => Navigator.of(context).pop(),\n                  child: const Text('Done'),\n                ),\n              ],\n            ),\n          ),\n          // The sheet ends in grass, clear of its ink at both sides.\n          const Padding(\n            padding: EdgeInsets.symmetric(horizontal: 4),\n            child: WiredMeadow(\n              sky: false,\n              hills: false,\n              height: 56,\n              groundHeight: 48,\n            ),\n          ),\n        ],\n      ),\n    ),\n    child: const Text('Open the sheet'),\n  ),\n)",
    edits: [ExampleEdit(384, 398, ExampleParameter.label)],
  ),
  'about-dialog': ExampleDefinition(
    builder: _aboutDialog,
    source: "Builder(\n  builder: (context) => WiredButton(\n    onPressed: () => showWiredAboutDialog(\n      context: context,\n      applicationName: settings.label,\n      applicationVersion: '1.0',\n    ),\n    child: const Text('About this sketchbook'),\n  ),\n)",
    edits: [ExampleEdit(136, 150, ExampleParameter.label)],
  ),
  'license-page': ExampleDefinition(
    builder: _licensePage,
    source: "Builder(\n  builder: (context) => WiredButton(\n    onPressed: () =>\n        showWiredLicensePage(context: context, applicationName: settings.label),\n    child: const Text('Read the licenses'),\n  ),\n)",
    edits: [ExampleEdit(131, 145, ExampleParameter.label)],
  ),
  'context-menu': ExampleDefinition(
    builder: _contextMenu,
    source: "WiredContextMenu(\n  actions: [\n    WiredContextMenuAction(label: 'Save', onPressed: () {}),\n    WiredContextMenuAction(label: 'Share', onPressed: () {}),\n  ],\n  child: Padding(\n    padding: const EdgeInsets.all(24),\n    child: Text(settings.label),\n  ),\n)",
    edits: [ExampleEdit(232, 246, ExampleParameter.label)],
  ),
  'material-banner': ExampleDefinition(
    builder: _materialBanner,
    source: "HookBuilder(\n  builder: (context) {\n    final visible = useState(true);\n    return visible.value\n        ? WiredMaterialBanner(\n            content: Text(settings.label),\n            backgroundColor: WiredTheme.of(context).accentAt(3),\n            actions: [\n              WiredTextButton(\n                onPressed: () => visible.value = false,\n                child: const Text('Got it'),\n              ),\n            ],\n          )\n        : WiredTextButton(\n            onPressed: () => visible.value = true,\n            child: const Text('Show banner'),\n          );\n  },\n)",
    edits: [ExampleEdit(154, 168, ExampleParameter.label)],
  ),
  'dialog': ExampleDefinition(
    builder: _dialog,
    source: "Builder(\n  builder: (context) => WiredButton(\n    child: const Text('Open a little dialog'),\n    onPressed: () => showWiredDialog<void>(\n      context: context,\n      builder: (context) => WiredDialog(\n        art: const WiredMeadow(height: 116, groundHeight: 60, seed: 31),\n        title: const Text('The daisies are out'),\n        actions: [\n          WiredFilledButton(\n            onPressed: () => Navigator.of(context).pop(),\n            child: const Text('Lovely'),\n          ),\n        ],\n        child: Text(settings.label),\n      ),\n    ),\n  ),\n)",
    edits: [ExampleEdit(516, 530, ExampleParameter.label)],
  ),
  'cupertino-alert-dialog': ExampleDefinition(
    builder: _cupertinoAlertDialog,
    source: "Builder(\n  builder: (context) => WiredButton(\n    child: const Text('Show an alert'),\n    onPressed: () => showGeneralDialog<void>(\n      context: context,\n      barrierDismissible: true,\n      barrierLabel: 'Close alert',\n      pageBuilder: (context, animation, secondaryAnimation) =>\n          WiredCupertinoAlertDialog(\n            title: Text(settings.label),\n            content: const Text('Your sketch is ready to keep.'),\n            actions: [\n              WiredCupertinoDialogAction(\n                onPressed: () => Navigator.of(context).pop(),\n                child: const Text('Keep it'),\n              ),\n            ],\n          ),\n    ),\n  ),\n)",
    edits: [ExampleEdit(347, 361, ExampleParameter.label)],
  ),
  'cupertino-action-sheet': ExampleDefinition(
    builder: _cupertinoActionSheet,
    source: "Builder(\n  builder: (context) => WiredButton(\n    child: const Text('Choose what happens next'),\n    onPressed: () => showGeneralDialog<void>(\n      context: context,\n      barrierDismissible: true,\n      barrierLabel: 'Close actions',\n      pageBuilder: (context, animation, secondaryAnimation) => Align(\n        alignment: Alignment.bottomCenter,\n        child: WiredCupertinoActionSheet(\n          title: Text(settings.label),\n          actions: [\n            WiredCupertinoActionSheetAction(\n              onPressed: () => Navigator.of(context).pop(),\n              child: const Text('Save the sketch'),\n            ),\n          ],\n          cancelButton: WiredCupertinoActionSheetAction(\n            onPressed: () => Navigator.of(context).pop(),\n            child: const Text('Cancel'),\n          ),\n        ),\n      ),\n    ),\n  ),\n)",
    edits: [ExampleEdit(413, 427, ExampleParameter.label)],
  ),
  'progress': ExampleDefinition(
    builder: _linearProgress,
    source: "WiredProgress(value: settings.amount, semanticLabel: 'Uploading')",
    edits: [ExampleEdit(21, 36, ExampleParameter.amount)],
  ),
  'animated-icon': ExampleDefinition(
    builder: _animatedIcon,
    source: "HookBuilder(\n  builder: (context) {\n    final controller = useAnimationController(\n      duration: const Duration(milliseconds: 350),\n    );\n    final open = useState(false);\n    return WiredButton(\n      onPressed: () {\n        open.value = !open.value;\n        if (MediaQuery.disableAnimationsOf(context)) {\n          controller.value = open.value ? 1 : 0;\n        } else if (open.value) {\n          controller.forward();\n        } else {\n          controller.reverse();\n        }\n      },\n      child: WiredAnimatedIcon.menuClose(\n        progress: controller,\n        semanticLabel: open.value ? 'Close' : 'Open menu',\n      ),\n    );\n  },\n)",
    edits: [],
  ),
  'glass': ExampleDefinition(
    builder: _glass,
    source: "SizedBox(\n  height: 140,\n  child: Stack(\n    alignment: Alignment.center,\n    children: [\n      Positioned.fill(\n        child: Row(\n          crossAxisAlignment: CrossAxisAlignment.stretch,\n          children: [\n            for (final wash in WiredColorway.sunny.accents)\n              Expanded(child: ColoredBox(color: wash)),\n          ],\n        ),\n      ),\n      WiredGlassGroup(\n        child: Row(\n          mainAxisSize: MainAxisSize.min,\n          children: [\n            Flexible(\n              child: WiredGlass(\n                padding: kWiredButtonPadding,\n                child: Text(settings.label),\n              ),\n            ),\n            const SizedBox(width: 12),\n            WiredGlass(\n              variant: WiredGlassVariant.prominent,\n              tint: settings.color,\n              padding: kWiredButtonPadding,\n              child: const Text('Go'),\n            ),\n          ],\n        ),\n      ),\n    ],\n  ),\n)",
    edits: [
      ExampleEdit(598, 612, ExampleParameter.label),
      ExampleEdit(782, 796, ExampleParameter.color),
    ],
  ),
  'icon': ExampleDefinition(
    builder: _wiredIcon,
    source: "const Wrap(\n  spacing: 24,\n  children: [\n    WiredIcon(\n      icon: IconData(0xe318, fontFamily: 'MaterialIcons'),\n      semanticLabel: 'Home',\n      size: 48,\n    ),\n    WiredIcon(\n      icon: IconData(0xe25b, fontFamily: 'MaterialIcons'),\n      semanticLabel: 'Favourite',\n      size: 48,\n    ),\n    WiredIcon(\n      icon: IconData(0xe047, fontFamily: 'MaterialIcons'),\n      semanticLabel: 'Add',\n      size: 48,\n    ),\n  ],\n)",
    edits: [],
  ),
  'svg-icon': ExampleDefinition(
    builder: _svgIcon,
    source: "WiredSvgIcon(\n  data: exampleIcon('favorite'),\n  size: 64,\n  color: settings.color,\n  fillStyle: settings.iconFill,\n  semanticLabel: 'Favourite',\n)",
    edits: [
      ExampleEdit(68, 82, ExampleParameter.color),
      ExampleEdit(97, 114, ExampleParameter.iconFill),
    ],
  ),
  'svg-icon-data': ExampleDefinition(
    builder: _svgIconData,
    source: "const WiredSvgIcon(\n  data: WiredSvgIconData(\n    width: 24,\n    height: 24,\n    primitives: [\n      WiredSvgPrimitive.path('M12 2L2 22h20L12 2z'),\n      WiredSvgPrimitive.circle(cx: 12, cy: 16, radius: 2),\n    ],\n  ),\n  size: 64,\n  semanticLabel: 'Triangle with a circular detail',\n)",
    edits: [],
  ),
  'glyphs': ExampleDefinition(
    builder: _glyphs,
    source: "Wrap(\n  spacing: 20,\n  runSpacing: 20,\n  children: [\n    for (final glyph in const [\n      SkribbleGlyphs.home,\n      SkribbleGlyphs.search,\n      SkribbleGlyphs.heart,\n      SkribbleGlyphs.settings,\n      SkribbleGlyphs.mail,\n      SkribbleGlyphs.sparkle,\n    ])\n      SkribbleIcon(data: glyph, size: 48, weight: settings.weight),\n  ],\n)",
    edits: [ExampleEdit(314, 329, ExampleParameter.weight)],
  ),
  'brand-icons': ExampleDefinition(
    builder: _brandIcons,
    source: "Wrap(\n  spacing: 24,\n  runSpacing: 20,\n  children: [\n    for (final brand in WiredBrandIcon.values)\n      WiredSvgIcon(\n        data: brand.data,\n        size: 48,\n        color: settings.color,\n        fillStyle: settings.iconFill,\n        semanticLabel: brand.name,\n      ),\n  ],\n)",
    edits: [
      ExampleEdit(179, 193, ExampleParameter.color),
      ExampleEdit(214, 231, ExampleParameter.iconFill),
    ],
  ),
  'checkbox': ExampleDefinition(
    builder: _checkbox,
    source: "HookBuilder(\n  builder: (context) {\n    final checked = useState(false);\n    return Row(\n      mainAxisSize: MainAxisSize.min,\n      children: [\n        WiredCheckbox(\n          value: checked.value,\n          onChanged: (value) => checked.value = value ?? false,\n          semanticLabel: 'Keep this idea',\n        ),\n        const SizedBox(width: 12),\n        Flexible(child: Text(settings.label)),\n      ],\n    );\n  },\n)",
    edits: [ExampleEdit(382, 396, ExampleParameter.label)],
  ),
  'checkbox-edges': ExampleDefinition(
    builder: _checkboxEdges,
    source: "HookBuilder(\n  builder: (context) {\n    final checked = useState({...WiredChoiceEdge.values});\n    return Wrap(\n      children: [\n        for (final edge in WiredChoiceEdge.values)\n          WiredCheckbox(\n            value: checked.value.contains(edge),\n            edge: edge,\n            activeColor: WiredTheme.of(context).accentAt(edge.index),\n            semanticLabel: edge.name,\n            onChanged: (on) => checked.value = on ?? false\n                ? {...checked.value, edge}\n                : checked.value.difference({edge}),\n          ),\n      ],\n    );\n  },\n)",
    edits: [],
  ),
  'switch': ExampleDefinition(
    builder: _switch,
    source: "HookBuilder(\n  builder: (context) {\n    final enabled = useState(true);\n    return WiredSwitch(\n      value: enabled.value,\n      semanticLabel: 'Notifications',\n      onChanged: (value) {\n        enabled.value = value;\n      },\n    );\n  },\n)",
    edits: [],
  ),
  'slider': ExampleDefinition(
    builder: _slider,
    source: "WiredSlider(\n  value: settings.amount,\n  divisions: 10,\n  semanticLabel: 'Amount',\n  onChanged: settings.enabled ? (value) => true : null,\n)",
    edits: [
      ExampleEdit(22, 37, ExampleParameter.amount),
      ExampleEdit(96, 112, ExampleParameter.enabled),
    ],
  ),
  'input': ExampleDefinition(
    builder: _input,
    source: "WiredInput(\n  labelText: settings.label,\n  hintText: 'A tiny spark of an idea…',\n)",
    edits: [ExampleEdit(25, 39, ExampleParameter.label)],
  ),
  'text-area': ExampleDefinition(
    builder: _textArea,
    source: "WiredTextArea(\n  hintText: settings.label,\n)",
    edits: [ExampleEdit(27, 41, ExampleParameter.label)],
  ),
  'search-bar': ExampleDefinition(
    builder: _searchBar,
    source: "WiredSearchBar(hintText: settings.label)",
    edits: [ExampleEdit(25, 39, ExampleParameter.label)],
  ),
  'checkbox-list-tile': ExampleDefinition(
    builder: _checkboxListTile,
    source: "HookBuilder(\n  builder: (context) {\n    final checked = useState(true);\n    return WiredCheckboxListTile(\n      value: checked.value,\n      onChanged: (value) => checked.value = value ?? false,\n      title: Text(settings.label),\n      showDivider: false,\n    );\n  },\n)",
    edits: [ExampleEdit(212, 226, ExampleParameter.label)],
  ),
  'radio': ExampleDefinition(
    builder: _radio,
    source: "HookBuilder(\n  builder: (context) {\n    final selected = useState('paper');\n    return Wrap(\n      children: [\n        for (final value in ['paper', 'ink'])\n          WiredRadio<String>(\n            value: value,\n            groupValue: selected.value,\n            semanticLabel: value,\n            onChanged: settings.enabled\n                ? (value) => selected.value = value!\n                : null,\n          ),\n      ],\n    );\n  },\n)",
    edits: [ExampleEdit(310, 326, ExampleParameter.enabled)],
  ),
  'radio-list-tile': ExampleDefinition(
    builder: _radioListTile,
    source: "HookBuilder(\n  builder: (context) {\n    final selected = useState('paper');\n    return Column(\n      children: [\n        for (final value in ['paper', 'ink'])\n          WiredRadioListTile<String>(\n            title: Text(value),\n            value: value,\n            groupValue: selected.value,\n            showDivider: false,\n            onChanged: settings.enabled\n                ? (value) {\n                    selected.value = value!;\n                    return true;\n                  }\n                : null,\n          ),\n      ],\n    );\n  },\n)",
    edits: [ExampleEdit(350, 366, ExampleParameter.enabled)],
  ),
  'switch-list-tile': ExampleDefinition(
    builder: _switchListTile,
    source: "HookBuilder(\n  builder: (context) {\n    final enabled = useState(true);\n    return WiredSwitchListTile(\n      value: enabled.value,\n      onChanged: (value) => enabled.value = value,\n      title: Text(settings.label),\n      showDivider: false,\n    );\n  },\n)",
    edits: [ExampleEdit(201, 215, ExampleParameter.label)],
  ),
  'toggle': ExampleDefinition(
    builder: _toggle,
    source: "HookBuilder(\n  builder: (context) {\n    final enabled = useState(false);\n    return WiredToggle(\n      value: enabled.value,\n      semanticLabel: 'Ink enabled',\n      onChanged: (v) => enabled.value = v,\n    );\n  },\n)",
    edits: [],
  ),
  'autocomplete': ExampleDefinition(
    builder: _autocomplete,
    source: "WiredAutocomplete<String>(\n  options: const ['Apple', 'Apricot', 'Banana', 'Cherry'],\n  displayStringForOption: (value) => value,\n  hintText: settings.label,\n  optionsWidth: 260,\n)",
    edits: [ExampleEdit(142, 156, ExampleParameter.label)],
  ),
  'cupertino-text-field': ExampleDefinition(
    builder: _cupertinoTextField,
    source: "WiredCupertinoTextField(\n  placeholder: settings.label,\n  enabled: settings.enabled,\n  borderRadius: BorderRadius.circular(settings.radius),\n)",
    edits: [
      ExampleEdit(40, 54, ExampleParameter.label),
      ExampleEdit(67, 83, ExampleParameter.enabled),
      ExampleEdit(123, 138, ExampleParameter.radius),
    ],
  ),
  'cupertino-slider': ExampleDefinition(
    builder: _cupertinoSlider,
    source: "HookBuilder(\n  builder: (context) {\n    final value = useState(.6);\n    return WiredCupertinoSlider(\n      value: value.value,\n      semanticLabel: 'Brightness',\n      onChanged: settings.enabled ? (next) => value.value = next : null,\n    );\n  },\n)",
    edits: [ExampleEdit(179, 195, ExampleParameter.enabled)],
  ),
  'cupertino-switch': ExampleDefinition(
    builder: _cupertinoSwitch,
    source: "HookBuilder(\n  builder: (context) {\n    final value = useState(true);\n    return WiredCupertinoSwitch(\n      value: value.value,\n      semanticLabel: 'Aeroplane mode',\n      onChanged: settings.enabled ? (next) => value.value = next : null,\n    );\n  },\n)",
    edits: [ExampleEdit(185, 201, ExampleParameter.enabled)],
  ),
  'form': ExampleDefinition(
    builder: _form,
    source: "WiredForm(\n  borderRadius: BorderRadius.circular(settings.radius),\n  child: WiredInput(labelText: settings.label, hintText: 'Your next idea'),\n)",
    edits: [
      ExampleEdit(49, 64, ExampleParameter.radius),
      ExampleEdit(98, 112, ExampleParameter.label),
    ],
  ),
  'range-slider': ExampleDefinition(
    builder: _rangeSlider,
    source: "HookBuilder(\n  builder: (context) {\n    final range = useState((start: .2, end: .8));\n    return WiredRangeSlider.between(\n      start: range.value.start,\n      end: range.value.end,\n      divisions: 10,\n      onChanged: settings.enabled\n          ? (start, end) {\n              range.value = (start: start, end: end);\n              return true;\n            }\n          : null,\n    );\n  },\n)",
    edits: [ExampleEdit(221, 237, ExampleParameter.enabled)],
  ),
  'search-anchor': ExampleDefinition(
    builder: _searchAnchor,
    source: "WiredSearchAnchor(\n  builder: (context, controller) => WiredSearchBar(\n    controller: controller,\n    hintText: settings.label,\n    onTap: controller.openView,\n  ),\n  suggestionsBuilder: (context, controller) => [\n    for (final option in ['Paper', 'Ink', 'Possibility'].where(\n      (option) => option.toLowerCase().contains(controller.text.toLowerCase()),\n    ))\n      WiredListTile(\n        title: Text(option),\n        showDivider: false,\n        onTap: () => controller.closeView(option),\n      ),\n  ],\n)",
    edits: [ExampleEdit(113, 127, ExampleParameter.label)],
  ),
  'card': ExampleDefinition(
    builder: _card,
    source: "WiredCard(\n  color: settings.color,\n  child: Center(child: Text(settings.label)),\n)",
    edits: [
      ExampleEdit(20, 34, ExampleParameter.color),
      ExampleEdit(64, 78, ExampleParameter.label),
    ],
  ),
  'list-tile': ExampleDefinition(
    builder: _listTile,
    source: "WiredListTile(\n  title: Text(settings.label),\n  subtitle: const Text('A little note for later'),\n  showDivider: false,\n  onTap: settings.enabled ? () {} : null,\n)",
    edits: [
      ExampleEdit(29, 43, ExampleParameter.label),
      ExampleEdit(128, 144, ExampleParameter.enabled),
    ],
  ),
  'expansion-tile': ExampleDefinition(
    builder: _expansionTile,
    source: "WiredExpansionTile(\n  title: Text(settings.label),\n  children: const [\n    Padding(\n      padding: EdgeInsets.all(20),\n      child: Text('A small surprise tucked inside.'),\n    ),\n  ],\n)",
    edits: [ExampleEdit(34, 48, ExampleParameter.label)],
  ),
  'divider': ExampleDefinition(
    builder: _divider,
    source: "const WiredDivider()",
    edits: [],
  ),
  'avatar': ExampleDefinition(
    builder: _avatar,
    source: "const WiredAvatar(\n  radius: 32,\n  backgroundColor: WiredPalette.bubblegum,\n  child: Text('SK'),\n)",
    edits: [],
  ),
  'grid-tile': ExampleDefinition(
    builder: _gridTile,
    source: "SizedBox(\n  height: 180,\n  child: WiredGridTile(\n    footer: WiredGridTileBar(title: Text(settings.label)),\n    onTap: () {},\n    child: const WiredMeadow(semanticLabel: 'A spring meadow'),\n  ),\n)",
    edits: [ExampleEdit(90, 104, ExampleParameter.label)],
  ),
  'selectable-text': ExampleDefinition(
    builder: _selectableText,
    source: "WiredSelectableText(settings.label)",
    edits: [ExampleEdit(20, 34, ExampleParameter.label)],
  ),
  'fit-text': ExampleDefinition(
    builder: _fitText,
    source: "SizedBox(\n  width: 150,\n  child: WiredFilledButton(\n    onPressed: settings.enabled ? () {} : null,\n    child: WiredFitText(settings.label),\n  ),\n)",
    edits: [
      ExampleEdit(67, 83, ExampleParameter.enabled),
      ExampleEdit(124, 138, ExampleParameter.label),
    ],
  ),
  'carousel-view': ExampleDefinition(
    builder: _carousel,
    source: "WiredCarouselView(\n  borderRadius: BorderRadius.circular(settings.radius),\n  children: [\n    for (final label in ['Little plans', 'Bright ideas', 'Happy accidents'])\n      Center(child: Text(label)),\n  ],\n)",
    edits: [ExampleEdit(57, 72, ExampleParameter.radius)],
  ),
  'data-table': ExampleDefinition(
    builder: _dataTable,
    source: "const WiredDataTable(\n  columns: [\n    WiredDataColumn(label: Text('Sketch')),\n    WiredDataColumn(label: Text('Status')),\n  ],\n  rows: [\n    WiredDataRow(cells: [Text('Paper boats'), Text('Ready')]),\n    WiredDataRow(cells: [Text('Tiny gardens'), Text('Growing')]),\n  ],\n)",
    edits: [],
  ),
  'stepper': ExampleDefinition(
    builder: _stepper,
    source: "HookBuilder(\n  builder: (context) {\n    final current = useState(0);\n    return WiredStepper(\n      currentStep: current.value,\n      onStepTapped: (index) => current.value = index,\n      steps: const [\n        WiredStep(\n          title: Text('Imagine'),\n          content: Text('Start with a small idea.'),\n        ),\n        WiredStep(title: Text('Make'), content: Text('Give it a little ink.')),\n        WiredStep(title: Text('Share'), content: Text('Let someone try it.')),\n      ],\n    );\n  },\n)",
    edits: [],
  ),
  'calendar': ExampleDefinition(
    builder: _calendar,
    source: "HookBuilder(\n  builder: (context) {\n    final selected = useState('2026-09-09');\n    return SizedBox(\n      height: 360,\n      child: WiredCalendar(\n        selected: selected.value,\n        onSelected: (date) => selected.value = date,\n      ),\n    );\n  },\n)",
    edits: [],
  ),
  'scrollbar': ExampleDefinition(
    builder: _scrollbar,
    source: "HookBuilder(\n  builder: (context) {\n    final controller = useScrollController();\n    return SizedBox(\n      height: 180,\n      child: WiredScrollbar(\n        controller: controller,\n        thumbVisibility: true,\n        child: ListView(\n          controller: controller,\n          children: [\n            for (var index = 0; index < 15; index++)\n              Padding(\n                padding: const EdgeInsets.all(16),\n                child: Text('Little idea \${index + 1}'),\n              ),\n          ],\n        ),\n      ),\n    );\n  },\n)",
    edits: [],
  ),
  'scaffold': ExampleDefinition(
    builder: _scaffold,
    source: "SizedBox(\n  height: 240,\n  child: WiredScaffold(\n    appBar: const WiredAppBar(title: Text('A little sketchbook')),\n    body: Center(child: Text(settings.label)),\n  ),\n)",
    edits: [ExampleEdit(145, 159, ExampleParameter.label)],
  ),
  'reorderable-list-view': ExampleDefinition(
    builder: _reorderable,
    source: "HookBuilder(\n  builder: (context) {\n    final items = useState(['Paper', 'Ink', 'Possibility']);\n    return SizedBox(\n      height: 220,\n      child: WiredReorderableListView(\n        onReorder: (from, to) {\n          final next = List<String>.of(items.value);\n          next.insert(to > from ? to - 1 : to, next.removeAt(from));\n          items.value = next;\n        },\n        children: [\n          for (final item in items.value) Text(item, key: ValueKey(item)),\n        ],\n      ),\n    );\n  },\n)",
    edits: [],
  ),
  'dismissible': ExampleDefinition(
    builder: _dismissible,
    source: "HookBuilder(\n  builder: (context) {\n    final visible = useState(true);\n    return visible.value\n        ? WiredDismissible(\n            dismissKey: const ValueKey('sketch'),\n            onDismissed: (direction) => visible.value = false,\n            child: WiredListTile(\n              title: Text(settings.label),\n              subtitle: const Text('Swipe to put this away'),\n              showDivider: false,\n            ),\n          )\n        : WiredTextButton(\n            onPressed: () => visible.value = true,\n            child: const Text('Bring it back'),\n          );\n  },\n)",
    edits: [ExampleEdit(298, 312, ExampleParameter.label)],
  ),
  'drawer-header': ExampleDefinition(
    builder: _drawerHeader,
    source: "SizedBox(\n  height: 180,\n  child: WiredDrawerHeader(child: Text(settings.label)),\n)",
    edits: [ExampleEdit(64, 78, ExampleParameter.label)],
  ),
  'user-accounts-drawer-header': ExampleDefinition(
    builder: _userAccounts,
    source: "WiredUserAccountsDrawerHeader(\n  accountName: Text(settings.label),\n  accountEmail: const Text('hello@example.com'),\n  currentAccountPicture: const WiredAvatar(child: Text('SK')),\n)",
    edits: [ExampleEdit(51, 65, ExampleParameter.label)],
  ),
  'grid-tile-bar': ExampleDefinition(
    builder: _gridTileBar,
    source: "WiredGridTileBar(\n  title: Text(settings.label),\n  subtitle: const Text('A small caption'),\n)",
    edits: [ExampleEdit(32, 46, ExampleParameter.label)],
  ),
  'mergeable-material': ExampleDefinition(
    builder: _mergeable,
    source: "HookBuilder(\n  builder: (context) {\n    final open = useState(false);\n    return Column(\n      mainAxisSize: MainAxisSize.min,\n      children: [\n        WiredButton(\n          onPressed: () => open.value = !open.value,\n          child: const Text('Separate the notes'),\n        ),\n        const SizedBox(height: 12),\n        WiredMergeableMaterial(\n          children: [\n            const WiredMaterialSlice(\n              key: ValueKey('first'),\n              child: Padding(\n                padding: EdgeInsets.all(16),\n                child: Text('A bright idea'),\n              ),\n            ),\n            if (open.value) const WiredMaterialGap(key: ValueKey('gap')),\n            const WiredMaterialSlice(\n              key: ValueKey('second'),\n              child: Padding(\n                padding: EdgeInsets.all(16),\n                child: Text('A happy accident'),\n              ),\n            ),\n          ],\n        ),\n      ],\n    );\n  },\n)",
    edits: [],
  ),
  'page-scaffold': ExampleDefinition(
    builder: _pageScaffold,
    source: "SizedBox(\n  height: 240,\n  child: WiredPageScaffold(\n    navigationBar: const WiredCupertinoNavigationBar(\n      middle: Text('Little notes'),\n    ),\n    child: Center(child: Text(settings.label)),\n  ),\n)",
    edits: [ExampleEdit(180, 194, ExampleParameter.label)],
  ),
  'tab-scaffold': ExampleDefinition(
    builder: _tabScaffold,
    source: "SizedBox(\n  height: 240,\n  child: WiredTabScaffold(\n    tabs: const [\n      WiredTabItem(\n        icon: IconData(0xe318, fontFamily: 'MaterialIcons'),\n        label: 'Home',\n      ),\n      WiredTabItem(\n        icon: IconData(0xe25b, fontFamily: 'MaterialIcons'),\n        label: 'Saved',\n      ),\n    ],\n    tabBuilder: (context, index) => Center(\n      child: Text(index == 0 ? 'A fresh page' : 'Your favourite sketches'),\n    ),\n  ),\n)",
    edits: [],
  ),
  'map-online': ExampleDefinition(
    builder: _mapOnline,
    source: "HookBuilder(\n  builder: (context) {\n    final online = useState(false);\n    return Column(\n      mainAxisSize: MainAxisSize.min,\n      children: [\n        WiredButton(\n          key: const ValueKey('docs-map-online-toggle'),\n          onPressed: () => online.value = !online.value,\n          child: Text(online.value ? 'Close the map' : 'Load OpenFreeMap'),\n        ),\n        if (online.value) ...[\n          const SizedBox(height: 16),\n          const SizedBox(\n            height: 300,\n            child: WiredMap(\n              key: ValueKey('docs-online-map'),\n              initialCenter: LatLng(51.5074, -0.1278),\n              initialZoom: 13,\n              gestureRecognizers: {\n                Factory<OneSequenceGestureRecognizer>(\n                  EagerGestureRecognizer.new,\n                ),\n              },\n            ),\n          ),\n        ],\n      ],\n    );\n  },\n)",
    edits: [],
  ),
  'map-features': ExampleDefinition(
    builder: _mapFeatures,
    source: "HookBuilder(\n  builder: (context) {\n    final online = useState(false);\n    final selected = useState('Choose a pin, then explore the walking route.');\n    return Column(\n      mainAxisSize: MainAxisSize.min,\n      children: [\n        Wrap(\n          spacing: 24,\n          runSpacing: 12,\n          children: [\n            for (final (icon, name) in const [\n              (WiredMapPinIcon.coffee, 'Favourite café'),\n              (WiredMapPinIcon.market, 'Weekend market'),\n              (WiredMapPinIcon.gallery, 'Local gallery'),\n              (WiredMapPinIcon.favorite, 'Saved picnic spot'),\n              (WiredMapPinIcon.person, 'Meeting point'),\n              (WiredMapPinIcon.checkIn, 'Last check-in'),\n              (WiredMapPinIcon.place, 'Somewhere new'),\n            ])\n              WiredMapPin(\n                key: ValueKey('docs-map-pin-\${icon.name}'),\n                icon: icon,\n                semanticLabel: name,\n                onTap: () => selected.value = 'Selected: \$name',\n                onLongPress: () => selected.value = 'Selected: \$name',\n              ),\n          ],\n        ),\n        const SizedBox(height: 12),\n        Semantics(\n          liveRegion: true,\n          child: Text(\n            selected.value,\n            key: const ValueKey('docs-map-selection'),\n          ),\n        ),\n        const SizedBox(height: 16),\n        WiredButton(\n          onPressed: () => online.value = !online.value,\n          child: Text(\n            online.value ? 'Close the route' : 'Show the route on a map',\n          ),\n        ),\n        if (online.value) ...[\n          const SizedBox(height: 16),\n          SizedBox(\n            height: 300,\n            child: WiredMap(\n              initialCenter: const LatLng(51.5242, -0.0778),\n              initialZoom: 14,\n              gestureRecognizers: const {\n                Factory<OneSequenceGestureRecognizer>(\n                  EagerGestureRecognizer.new,\n                ),\n              },\n              semanticLabel: 'Shoreditch walking route',\n              children: [\n                const WiredMapFeatureLayer(\n                  semanticLabel: 'Walking route',\n                  features: [\n                    WiredMapPolygon(\n                      points: [\n                        LatLng(51.5256, -0.0798),\n                        LatLng(51.5258, -0.0769),\n                        LatLng(51.5245, -0.0765),\n                        LatLng(51.5242, -0.0792),\n                      ],\n                    ),\n                    WiredMapPolyline(\n                      points: [\n                        LatLng(51.5228, -0.0810),\n                        LatLng(51.5242, -0.0778),\n                        LatLng(51.5260, -0.0740),\n                      ],\n                      strokeWidth: 4,\n                    ),\n                  ],\n                ),\n                WiredMapMarkerLayer(\n                  markers: [\n                    WiredMapMarker(\n                      point: const LatLng(51.5242, -0.0778),\n                      semanticLabel: 'Favourite café',\n                      onTap: () => selected.value = 'Selected: Favourite café',\n                      onLongPress: () =>\n                          selected.value = 'Selected: Favourite café',\n                      child: const WiredMapPin(icon: WiredMapPinIcon.coffee),\n                    ),\n                  ],\n                ),\n              ],\n            ),\n          ),\n        ],\n      ],\n    );\n  },\n)",
    edits: [],
  ),
  'map-location': ExampleDefinition(
    builder: _mapLocation,
    source: "HookBuilder(\n  builder: (context) {\n    final heading = useState<double?>(35);\n\n    return Column(\n      mainAxisSize: MainAxisSize.min,\n      children: [\n        const Text('Simulated location · compare direction ink'),\n        const SizedBox(height: 12),\n        Wrap(\n          spacing: 12,\n          runSpacing: 12,\n          children: [\n            for (final style in WiredMapHeadingStyle.values)\n              Column(\n                mainAxisSize: MainAxisSize.min,\n                children: [\n                  SizedBox(\n                    width: 180,\n                    child: Text(\n                      switch (style) {\n                        WiredMapHeadingStyle.wash => 'Blue wash',\n                        WiredMapHeadingStyle.hatching => 'Pencil hatching',\n                        WiredMapHeadingStyle.washAndHatching => 'Wash + pencil',\n                      },\n                      textAlign: TextAlign.center,\n                    ),\n                  ),\n                  const SizedBox(height: 8),\n                  for (final dark in [false, true])\n                    SizedBox(\n                      width: 180,\n                      height: 150,\n                      child: ColoredBox(\n                        color: dark ? WiredPalette.night : WiredPalette.paper,\n                        child: Stack(\n                          alignment: Alignment.center,\n                          children: [\n                            Positioned.fill(\n                              child: Column(\n                                mainAxisAlignment:\n                                    MainAxisAlignment.spaceEvenly,\n                                children: [\n                                  for (var i = 0; i < 4; i++)\n                                    Container(\n                                      height: 5,\n                                      color: dark\n                                          ? WiredPalette.dusk\n                                          : WiredPalette.lilac,\n                                    ),\n                                ],\n                              ),\n                            ),\n                            Positioned(\n                              top: 35,\n                              right: 12,\n                              child: Text(\n                                'Park lane',\n                                style: TextStyle(\n                                  fontSize: 12,\n                                  color: dark\n                                      ? WiredPalette.mutedPaper\n                                      : WiredPalette.mutedInk,\n                                ),\n                              ),\n                            ),\n                            WiredMapLocation(\n                              heading: heading.value,\n                              headingStyle: style,\n                            ),\n                          ],\n                        ),\n                      ),\n                    ),\n                ],\n              ),\n          ],\n        ),\n        const SizedBox(height: 12),\n        Wrap(\n          spacing: 12,\n          runSpacing: 8,\n          children: [\n            WiredButton(\n              onPressed: () =>\n                  heading.value = ((heading.value ?? 0) + 45) % 360,\n              child: const Text('Turn 45°'),\n            ),\n            WiredButton(\n              onPressed: () =>\n                  heading.value = heading.value == null ? 35 : null,\n              child: Text(\n                heading.value == null ? 'Restore heading' : 'Hide heading',\n              ),\n            ),\n          ],\n        ),\n      ],\n    );\n  },\n)",
    edits: [],
  ),
  'ink-reveal': ExampleDefinition(
    builder: _inkReveal,
    source: "HookBuilder(\n  builder: (context) {\n    final replay = useState(0);\n    return Column(\n      children: [\n        WiredDraw(\n          key: ValueKey(replay.value),\n          child: WiredCard(\n            height: 88,\n            color: WiredTheme.of(context).accentAt(replay.value),\n            child: Center(child: Text(settings.label)),\n          ),\n        ),\n        const SizedBox(height: 16),\n        WiredOutlinedButton(\n          onPressed: () => replay.value++,\n          child: const Text('Draw again'),\n        ),\n      ],\n    );\n  },\n)",
    edits: [ExampleEdit(319, 333, ExampleParameter.label)],
  ),
  'ink-progress': ExampleDefinition(
    builder: _inkProgress,
    source: "WiredDrawTransition(\n  progress: AlwaysStoppedAnimation(settings.amount),\n  child: WiredCard(\n    child: Padding(\n      padding: const EdgeInsets.all(16),\n      child: Text(settings.label),\n    ),\n  ),\n)",
    edits: [
      ExampleEdit(56, 71, ExampleParameter.amount),
      ExampleEdit(173, 187, ExampleParameter.label),
    ],
  ),
  'ink-basic': ExampleDefinition(
    builder: _inkBasic,
    source: "WiredDraw(\n  child: WiredCard(\n    child: Padding(\n      padding: const EdgeInsets.all(16),\n      child: Text(settings.label),\n    ),\n  ),\n)",
    edits: [ExampleEdit(110, 124, ExampleParameter.label)],
  ),
  'redraw-button': ExampleDefinition(
    builder: _redrawButton,
    source: "WiredFilledButton(\n  inkInteraction: WiredInkInteraction.redraw,\n  fillColor: settings.color,\n  borderRadius: BorderRadius.circular(settings.radius),\n  onPressed: () {},\n  child: Text(settings.label),\n)",
    edits: [
      ExampleEdit(78, 92, ExampleParameter.color),
      ExampleEdit(132, 147, ExampleParameter.radius),
      ExampleEdit(184, 198, ExampleParameter.label),
    ],
  ),
  'entrance-cascade': ExampleDefinition(
    builder: _entranceCascade,
    source: "HookBuilder(\n  builder: (context) {\n    final replay = useState(0);\n    final theme = WiredTheme.of(context);\n    return Column(\n      crossAxisAlignment: CrossAxisAlignment.stretch,\n      children: [\n        WiredCascade(\n          key: ValueKey(replay.value),\n          spacing: 12,\n          children: [\n            for (final (i, plant) in const ['Fern', 'Cactus', 'Basil'].indexed)\n              WiredCard(\n                height: null,\n                color: theme.accentAt(i),\n                child: Text(plant),\n              ),\n          ],\n        ),\n        const SizedBox(height: 16),\n        Align(\n          alignment: AlignmentDirectional.centerStart,\n          child: WiredOutlinedButton(\n            onPressed: () => replay.value++,\n            child: const Text('Again!'),\n          ),\n        ),\n      ],\n    );\n  },\n)",
    edits: [],
  ),
  'boil-doodle': ExampleDefinition(
    builder: _boilDoodle,
    source: "const WiredBoil(\n  child: Row(\n    mainAxisSize: MainAxisSize.min,\n    spacing: 16,\n    children: [\n      WiredDoodle(\n        kind: WiredDoodleKind.sun,\n        size: 72,\n        fillColor: WiredPalette.sunshine,\n      ),\n      WiredDoodle(\n        kind: WiredDoodleKind.heart,\n        size: 72,\n        fillColor: WiredPalette.bubblegum,\n      ),\n      WiredDoodle(\n        kind: WiredDoodleKind.sparkle,\n        size: 72,\n        fillColor: WiredPalette.sky,\n      ),\n    ],\n  ),\n)",
    edits: [],
  ),
  'highlight-marker': ExampleDefinition(
    builder: _highlightMarker,
    source: "Builder(\n  builder: (context) {\n    final theme = WiredTheme.of(context);\n    // The style comes from outside, so it reaches the marked words too.\n    return DefaultTextStyle.merge(\n      style: const TextStyle(fontSize: 24),\n      child: Text.rich(\n        TextSpan(\n          children: [\n            const TextSpan(text: 'Ink that '),\n            const WidgetSpan(\n              alignment: PlaceholderAlignment.middle,\n              child: WiredHighlight(child: Text('pops')),\n            ),\n            const TextSpan(text: ' off the '),\n            WidgetSpan(\n              alignment: PlaceholderAlignment.middle,\n              child: WiredHighlight(\n                style: WiredHighlightStyle.underline,\n                color: theme.accentAt(1),\n                delay: const Duration(milliseconds: 400),\n                child: const Text('page'),\n              ),\n            ),\n          ],\n        ),\n      ),\n    );\n  },\n)",
    edits: [],
  ),
  'meadow': ExampleDefinition(
    builder: _meadow,
    source: "WiredMeadow(\n  trees: 2,\n  child: Text(settings.label, style: const TextStyle(fontSize: 22)),\n)",
    edits: [ExampleEdit(39, 53, ExampleParameter.label)],
  ),
  'meadow-landmark': ExampleDefinition(
    builder: _meadowLandmark,
    source: "const WiredMeadow(\n  landmark: WiredMeadowLandmark.windmill,\n  landmarkPosition: .4,\n  child: Text('Room to grow', style: TextStyle(fontSize: 22)),\n)",
    edits: [],
  ),
  'meadow-strip': ExampleDefinition(
    builder: _meadowStrip,
    source: "WiredCard(\n  height: null,\n  padding: const EdgeInsets.all(3),\n  child: ClipRRect(\n    borderRadius: BorderRadius.circular(13),\n    child: WiredMeadow(\n      sky: false,\n      hills: false,\n      visitors: false,\n      height: 72,\n      groundHeight: 46,\n      borderRadius: BorderRadius.zero,\n      guestPosition: .8,\n      guest: WiredEmoji.named('hedgehog', size: 48),\n      child: Text(settings.label),\n    ),\n  ),\n)",
    edits: [ExampleEdit(390, 404, ExampleParameter.label)],
  ),
  'app-bar': ExampleDefinition(
    builder: _appBar,
    source: "WiredAppBar(title: Text(settings.label))",
    edits: [ExampleEdit(24, 38, ExampleParameter.label)],
  ),
  'navigation-bar': ExampleDefinition(
    builder: _navigationBar,
    source: "HookBuilder(\n  builder: (context) {\n    final selected = useState(0);\n    return WiredNavigationBar(\n      selectedIndex: selected.value,\n      onDestinationSelected: (index) => selected.value = index,\n      destinations: const [\n        WiredNavigationDestination(\n          icon: IconData(0xe318, fontFamily: 'MaterialIcons'),\n          label: 'Home',\n        ),\n        WiredNavigationDestination(\n          icon: IconData(0xe25b, fontFamily: 'MaterialIcons'),\n          label: 'Saved',\n        ),\n      ],\n    );\n  },\n)",
    edits: [],
  ),
  'navigation-rail': ExampleDefinition(
    builder: _navigationRail,
    source: "HookBuilder(\n  builder: (context) {\n    final selected = useState(0);\n    return SizedBox(\n      height: 240,\n      child: WiredNavigationRail(\n        selectedIndex: selected.value,\n        onDestinationSelected: (index) => selected.value = index,\n        destinations: const [\n          WiredNavigationRailDestination(\n            icon: IconData(0xe318, fontFamily: 'MaterialIcons'),\n            label: 'Home',\n          ),\n          WiredNavigationRailDestination(\n            icon: IconData(0xe25b, fontFamily: 'MaterialIcons'),\n            label: 'Saved',\n          ),\n        ],\n      ),\n    );\n  },\n)",
    edits: [],
  ),
  'navigation-drawer': ExampleDefinition(
    builder: _navigationDrawer,
    source: "HookBuilder(\n  builder: (context) {\n    final selected = useState(0);\n    return SizedBox(\n      height: 220,\n      child: WiredNavigationDrawer(\n        selectedIndex: selected.value,\n        onDestinationSelected: (index) => selected.value = index,\n        destinations: const [\n          WiredNavigationDrawerDestination(\n            icon: IconData(0xe318, fontFamily: 'MaterialIcons'),\n            label: 'Home',\n          ),\n          WiredNavigationDrawerDestination(\n            icon: IconData(0xe25b, fontFamily: 'MaterialIcons'),\n            label: 'Saved',\n          ),\n        ],\n      ),\n    );\n  },\n)",
    edits: [],
  ),
  'tab-bar': ExampleDefinition(
    builder: _tabBar,
    source: "HookBuilder(\n  builder: (context) {\n    final selected = useState(0);\n    return WiredTabBar(\n      tabs: const ['Ideas', 'Sketches', 'Notes'],\n      selectedIndex: selected.value,\n      onTap: (index) => selected.value = index,\n    );\n  },\n)",
    edits: [],
  ),
  'drawer': ExampleDefinition(
    builder: _drawer,
    source: "SizedBox(\n  height: 180,\n  child: WiredDrawer(\n    child: Padding(\n      padding: const EdgeInsets.all(20),\n      child: Text(settings.label),\n    ),\n  ),\n)",
    edits: [ExampleEdit(126, 140, ExampleParameter.label)],
  ),
  'popup-menu-button': ExampleDefinition(
    builder: _popupMenu,
    source: "HookBuilder(\n  builder: (context) {\n    final selected = useState('Choose an action');\n    return Column(\n      mainAxisSize: MainAxisSize.min,\n      children: [\n        WiredPopupMenuButton<String>(\n          items: const [\n            WiredPopupMenuItem(value: 'Saved', child: Text('Save')),\n            WiredPopupMenuItem(value: 'Shared', child: Text('Share')),\n            WiredPopupMenuItem(\n              value: 'Binned',\n              isDestructive: true,\n              child: Text('Throw away'),\n            ),\n          ],\n          onSelected: (value) => selected.value = value,\n        ),\n        Text(selected.value),\n      ],\n    );\n  },\n)",
    edits: [],
  ),
  'menu-bar': ExampleDefinition(
    builder: _menuBar,
    source: "WiredMenuBar(\n  children: [\n    WiredSubmenuButton(\n      menuChildren: [\n        WiredMenuItemButton(onPressed: () {}, child: const Text('New sketch')),\n        WiredMenuItemButton(onPressed: () {}, child: const Text('Save sketch')),\n      ],\n      child: Text(settings.label),\n    ),\n  ],\n)",
    edits: [ExampleEdit(262, 276, ExampleParameter.label)],
  ),
  'bottom-app-bar': ExampleDefinition(
    builder: _bottomAppBar,
    source: "WiredBottomAppBar(child: Text(settings.label))",
    edits: [ExampleEdit(30, 44, ExampleParameter.label)],
  ),
  'sliver-app-bar': ExampleDefinition(
    builder: _sliverAppBar,
    source: "SizedBox(\n  height: 240,\n  child: CustomScrollView(\n    slivers: [\n      WiredSliverAppBar(\n        title: Text(settings.label),\n        expandedHeight: 120,\n        pinned: true,\n      ),\n      SliverList.list(\n        children: [\n          for (var index = 0; index < 8; index++)\n            Padding(\n              padding: const EdgeInsets.all(16),\n              child: Text('Sketch \${index + 1}'),\n            ),\n        ],\n      ),\n    ],\n  ),\n)",
    edits: [ExampleEdit(112, 126, ExampleParameter.label)],
  ),
  'navigation-bar-vivid': ExampleDefinition(
    builder: _navigationBarVivid,
    source: "HookBuilder(\n  builder: (context) {\n    final selected = useState(0);\n    return WiredNavigationBar(\n      selectedIndex: selected.value,\n      onDestinationSelected: (index) => selected.value = index,\n      colorCoded: true,\n      labelBehavior: WiredNavigationDestinationLabelBehavior.onlyShowSelected,\n      destinations: const [\n        WiredNavigationDestination(\n          icon: IconData(0xe248, fontFamily: 'MaterialIcons'),\n          label: 'Discover',\n        ),\n        WiredNavigationDestination(\n          icon: IconData(0xe3c3, fontFamily: 'MaterialIcons'),\n          label: 'Inbox',\n          badge: '3',\n        ),\n        WiredNavigationDestination(\n          icon: IconData(0xe44f, fontFamily: 'MaterialIcons'),\n          label: 'Alerts',\n          badge: '',\n        ),\n        WiredNavigationDestination(\n          icon: IconData(0xe0b7, fontFamily: 'MaterialIcons'),\n          label: 'Create',\n          isPrimaryAction: true,\n        ),\n      ],\n    );\n  },\n)",
    edits: [],
  ),
  'navigation-rail-extended': ExampleDefinition(
    builder: _navigationRailExtended,
    source: "HookBuilder(\n  builder: (context) {\n    final selected = useState(0);\n    final extended = useState(true);\n    return SizedBox(\n      height: 300,\n      child: WiredNavigationRail(\n        extended: extended.value,\n        colorCoded: true,\n        selectedIndex: selected.value,\n        onDestinationSelected: (index) => selected.value = index,\n        leading: WiredIconButton(\n          icon: const IconData(0xe3dc, fontFamily: 'MaterialIcons'),\n          tooltip: extended.value ? 'Collapse' : 'Expand',\n          onPressed: () => extended.value = !extended.value,\n        ),\n        destinations: const [\n          WiredNavigationRailDestination(\n            icon: IconData(0xe33a, fontFamily: 'MaterialIcons'),\n            label: 'Inbox',\n            badge: '12',\n          ),\n          WiredNavigationRailDestination(\n            icon: IconData(0xe571, fontFamily: 'MaterialIcons'),\n            label: 'Sent',\n          ),\n          WiredNavigationRailDestination(\n            icon: IconData(0xe205, fontFamily: 'MaterialIcons'),\n            label: 'Drafts',\n          ),\n        ],\n      ),\n    );\n  },\n)",
    edits: [],
  ),
  'cupertino-navigation-bar': ExampleDefinition(
    builder: _cupertinoNavigationBar,
    source: "WiredCupertinoNavigationBar(middle: Text(settings.label))",
    edits: [ExampleEdit(41, 55, ExampleParameter.label)],
  ),
  'checkbox-menu-button': ExampleDefinition(
    builder: _checkboxMenuButton,
    source: "HookBuilder(\n  builder: (context) {\n    final checked = useState(true);\n    return WiredMenuBar(\n      children: [\n        WiredSubmenuButton(\n          menuChildren: [\n            WiredCheckboxMenuButton(\n              value: checked.value,\n              onChanged: (value) => checked.value = value ?? false,\n              child: Text(settings.label),\n            ),\n          ],\n          child: const Text('Options'),\n        ),\n      ],\n    );\n  },\n)",
    edits: [ExampleEdit(336, 350, ExampleParameter.label)],
  ),
  'radio-menu-button': ExampleDefinition(
    builder: _radioMenuButton,
    source: "HookBuilder(\n  builder: (context) {\n    final selected = useState('paper');\n    return Column(\n      mainAxisSize: MainAxisSize.min,\n      children: [\n        for (final value in ['paper', 'ink'])\n          WiredRadioMenuButton<String>(\n            value: value,\n            groupValue: selected.value,\n            onChanged: (value) => selected.value = value!,\n            child: Text(value),\n          ),\n      ],\n    );\n  },\n)",
    edits: [],
  ),
  'about-list-tile': ExampleDefinition(
    builder: _aboutListTile,
    source: "WiredAboutListTile(\n  applicationName: 'A little sketchbook',\n  applicationVersion: '1.0',\n  child: Text(settings.label),\n)",
    edits: [ExampleEdit(105, 119, ExampleParameter.label)],
  ),
  'bottom-navigation-bar': ExampleDefinition(
    builder: _bottomNavigationBar,
    source: "HookBuilder(\n  builder: (context) {\n    final selected = useState(0);\n    return WiredBottomNavigationBar(\n      currentIndex: selected.value,\n      onTap: (index) => selected.value = index,\n      items: const [\n        WiredBottomNavItem(\n          icon: IconData(0xe318, fontFamily: 'MaterialIcons'),\n          label: 'Home',\n        ),\n        WiredBottomNavItem(\n          icon: IconData(0xe25b, fontFamily: 'MaterialIcons'),\n          label: 'Saved',\n        ),\n      ],\n    );\n  },\n)",
    edits: [],
  ),
  'cupertino-tab-bar': ExampleDefinition(
    builder: _cupertinoTabBar,
    source: "HookBuilder(\n  builder: (context) {\n    final selected = useState(0);\n    return WiredCupertinoTabBar.destinations(\n      currentIndex: selected.value,\n      onTap: (index) => selected.value = index,\n      items: const [\n        WiredBottomNavItem(\n          icon: IconData(0xe318, fontFamily: 'MaterialIcons'),\n          label: 'Home',\n        ),\n        WiredBottomNavItem(\n          icon: IconData(0xe25b, fontFamily: 'MaterialIcons'),\n          label: 'Saved',\n        ),\n      ],\n    );\n  },\n)",
    edits: [],
  ),
  'app-pattern': ExampleDefinition(
    builder: _appPattern,
    source: "HookBuilder(\n  builder: (context) {\n    final tab = useState(0);\n    return SizedBox(\n      height: 360,\n      child: WiredScaffold(\n        appBar: const WiredAppBar(title: Text('My sketchbook')),\n        body: Padding(\n          padding: const EdgeInsets.all(16),\n          child: WiredMeadow(\n            trees: 1,\n            child: Align(\n              alignment: AlignmentDirectional.topStart,\n              child: WiredHighlight(\n                child: Text(\n                  tab.value == 0 ? 'A fresh page' : 'Your saved ideas',\n                  style: const TextStyle(fontSize: 20),\n                ),\n              ),\n            ),\n          ),\n        ),\n        bottomNavigationBar: WiredBottomNavigationBar(\n          currentIndex: tab.value,\n          onTap: (value) => tab.value = value,\n          items: const [\n            WiredBottomNavItem(\n              icon: IconData(0xe318, fontFamily: 'MaterialIcons'),\n              label: 'Home',\n            ),\n            WiredBottomNavItem(\n              icon: IconData(0xe25b, fontFamily: 'MaterialIcons'),\n              label: 'Saved',\n            ),\n          ],\n        ),\n      ),\n    );\n  },\n)",
    edits: [],
  ),
  'validated-form': ExampleDefinition(
    builder: _validatedForm,
    source: "HookBuilder(\n  builder: (context) {\n    final key = useMemoized(GlobalKey<FormState>.new);\n    final accepted = useState(false);\n    return WiredForm(\n      formKey: key,\n      child: Column(\n        crossAxisAlignment: CrossAxisAlignment.stretch,\n        children: [\n          FormField<String>(\n            validator: (value) => value != null && value.contains('@')\n                ? null\n                : 'Enter an email address.',\n            builder: (field) => WiredInput(\n              labelText: 'Email',\n              errorText: field.errorText,\n              onChanged: field.didChange,\n            ),\n          ),\n          const SizedBox(height: 16),\n          WiredFilledButton(\n            onPressed: () => accepted.value = key.currentState!.validate(),\n            child: const Text('Check the form'),\n          ),\n          if (accepted.value) ...[\n            const SizedBox(height: 16),\n            Semantics(\n              liveRegion: true,\n              child: const Text('The sample form is valid. Nothing was sent.'),\n            ),\n          ],\n        ],\n      ),\n    );\n  },\n)",
    edits: [],
  ),
  'task-list-pattern': ExampleDefinition(
    builder: _taskListPattern,
    source: "HookBuilder(\n  builder: (context) {\n    const initial = [\n      (title: 'Buy paper', done: false),\n      (title: 'Walk the dog', done: true),\n      (title: 'Sketch an idea', done: false),\n    ];\n    final tasks = useState(initial);\n    final theme = WiredTheme.of(context);\n    return Column(\n      spacing: 12,\n      children: [\n        for (final task in tasks.value)\n          WiredDismissible(\n            dismissKey: ValueKey(task.title),\n            onDismissed: (_) => tasks.value = tasks.value\n                .where((item) => item.title != task.title)\n                .toList(),\n            child: WiredCard(\n              height: null,\n              // Each task keeps its colour when another one leaves.\n              color: theme.accentAt(\n                initial.indexWhere(\n                  (item) => item.title == task.title,\n                ),\n              ),\n              child: WiredCheckboxListTile(\n                title: Text(task.title),\n                value: task.done,\n                showDivider: false,\n                onChanged: (value) => tasks.value = [\n                  for (final item in tasks.value)\n                    if (item.title == task.title)\n                      (title: item.title, done: value ?? false)\n                    else\n                      item,\n                ],\n              ),\n            ),\n          ),\n        WiredOutlinedButton(\n          onPressed: () => tasks.value = initial,\n          child: const Text('Reset the sample list'),\n        ),\n      ],\n    );\n  },\n)",
    edits: [],
  ),
  'settings-pattern': ExampleDefinition(
    builder: _settingsPattern,
    source: "HookBuilder(\n  builder: (context) {\n    final notifications = useState(true);\n    final language = useState('English');\n    final theme = WiredTheme.of(context);\n    return Column(\n      crossAxisAlignment: CrossAxisAlignment.stretch,\n      spacing: 16,\n      children: [\n        WiredCard(\n          height: null,\n          color: theme.tintAt(1),\n          child: WiredSwitchListTile(\n            title: const Text('Notifications'),\n            value: notifications.value,\n            onChanged: (value) => notifications.value = value,\n            showDivider: false,\n          ),\n        ),\n        WiredCard(\n          height: null,\n          color: theme.tintAt(3),\n          child: Column(\n            crossAxisAlignment: CrossAxisAlignment.stretch,\n            children: [\n              const Padding(\n                padding: EdgeInsets.fromLTRB(16, 8, 16, 0),\n                child: Text(\n                  'Language',\n                  style: TextStyle(fontWeight: FontWeight.bold),\n                ),\n              ),\n              for (final option in ['English', 'Spanish', 'French'])\n                WiredRadioListTile<String>(\n                  title: Text(option),\n                  value: option,\n                  groupValue: language.value,\n                  onChanged: (value) {\n                    language.value = value!;\n                    return true;\n                  },\n                  showDivider: false,\n                ),\n            ],\n          ),\n        ),\n        Text(\n          'Sample preferences: \${language.value}, notifications \${notifications.value ? 'on' : 'off'}.',\n        ),\n      ],\n    );\n  },\n)",
    edits: [],
  ),
  'loading-pattern': ExampleDefinition(
    builder: _loadingPattern,
    source: "HookBuilder(\n  builder: (context) {\n    final request = useState<Future<List<String>>?>(null);\n    final result = useFuture(request.value);\n    final theme = WiredTheme.of(context);\n    return Column(\n      spacing: 12,\n      children: [\n        WiredFilledButton(\n          onPressed: result.connectionState == ConnectionState.waiting\n              ? null\n              : () {\n                  request.value = Future.delayed(\n                    const Duration(milliseconds: 350),\n                    () => ['Paper', 'Ink', 'Possibility'],\n                  );\n                },\n          child: const Text('Load sample notes'),\n        ),\n        if (result.connectionState == ConnectionState.waiting)\n          const WiredCircularProgress()\n        else if (result.hasError)\n          const Text('The sample could not load. Try again.')\n        else if (result.data case final List<String> notes)\n          WiredCascade(\n            spacing: 12,\n            children: [\n              for (final (i, note) in notes.indexed)\n                WiredCard(\n                  height: null,\n                  color: theme.accentAt(i),\n                  child: WiredListTile(title: Text(note), showDivider: false),\n                ),\n            ],\n          ),\n      ],\n    );\n  },\n)",
    edits: [],
  ),
  'search-pattern': ExampleDefinition(
    builder: _searchPattern,
    source: "HookBuilder(\n  builder: (context) {\n    final query = useState('');\n    final category = useState('All');\n    const items = [\n      (title: 'Write a proposal', category: 'Work'),\n      (title: 'Buy sketchbooks', category: 'Shopping'),\n      (title: 'Draw with friends', category: 'Personal'),\n    ];\n    final filtered = items\n        .where(\n          (item) =>\n              item.title.toLowerCase().contains(query.value.toLowerCase()) &&\n              (category.value == 'All' || item.category == category.value),\n        )\n        .toList();\n    final theme = WiredTheme.of(context);\n    return Column(\n      crossAxisAlignment: CrossAxisAlignment.stretch,\n      children: [\n        WiredInput(\n          labelText: 'Search sample tasks',\n          onChanged: (value) => query.value = value,\n        ),\n        const SizedBox(height: 16),\n        Wrap(\n          spacing: 8,\n          runSpacing: 8,\n          children: [\n            for (final option in ['All', 'Work', 'Shopping', 'Personal'])\n              WiredChoiceChip(\n                label: Text(option),\n                selected: category.value == option,\n                onSelected: (selected) {\n                  if (selected) category.value = option;\n                },\n              ),\n          ],\n        ),\n        const SizedBox(height: 16),\n        if (filtered.isEmpty) const Text('No matching sample tasks.'),\n        for (final item in filtered)\n          Padding(\n            padding: const EdgeInsets.only(bottom: 12),\n            child: WiredCard(\n              height: null,\n              // The colour belongs to the task, so searching never changes it.\n              color: theme.accentAt(items.indexOf(item)),\n              child: WiredListTile(\n                title: Text(item.title),\n                subtitle: Text(item.category),\n                showDivider: false,\n              ),\n            ),\n          ),\n      ],\n    );\n  },\n)",
    edits: [],
  ),
  'responsive-pattern': ExampleDefinition(
    builder: _responsivePattern,
    source: "LayoutBuilder(\n  builder: (context, constraints) {\n    final theme = WiredTheme.of(context);\n    final cards = [\n      for (final (i, title) in ['Ideas', 'In progress', 'Finished'].indexed)\n        WiredCard(\n          height: 88,\n          color: theme.accentAt(i),\n          padding: const EdgeInsets.all(24),\n          child: Align(\n            alignment: AlignmentDirectional.topStart,\n            child: Text(title),\n          ),\n        ),\n    ];\n    return constraints.maxWidth < 600\n        ? Column(spacing: 12, children: cards)\n        : Row(\n            spacing: 12,\n            children: [for (final card in cards) Expanded(child: card)],\n          );\n  },\n)",
    edits: [],
  ),
  'snackbar-pattern': ExampleDefinition(
    builder: _snackbarPattern,
    source: "Builder(\n  builder: (context) => WiredOutlinedButton(\n    onPressed: () => showWiredSnackBar(\n      context,\n      content: const WiredSnackBarContent(\n        child: Text('The sample could not save. Please try again.'),\n      ),\n      duration: const Duration(seconds: 3),\n    ),\n    child: const Text('Show a sample error'),\n  ),\n)",
    edits: [],
  ),
  'signup-pattern': ExampleDefinition(
    builder: _signupPattern,
    source: "HookBuilder(\n  builder: (context) {\n    final name = useTextEditingController();\n    final email = useTextEditingController();\n    final agreed = useState(false);\n    final status = useState<String?>(null);\n    return WiredCard(\n      height: null,\n      color: WiredTheme.of(context).tintAt(1),\n      child: Padding(\n        padding: const EdgeInsets.all(16),\n        child: Column(\n          crossAxisAlignment: CrossAxisAlignment.stretch,\n          children: [\n            WiredInput(controller: name, labelText: 'Name'),\n            const SizedBox(height: 16),\n            WiredInput(controller: email, labelText: 'Email'),\n            const SizedBox(height: 16),\n            WiredCheckboxListTile(\n              value: agreed.value,\n              onChanged: (value) => agreed.value = value ?? false,\n              title: const Text('I agree to the sample terms'),\n              showDivider: false,\n            ),\n            const SizedBox(height: 16),\n            WiredFilledButton(\n              onPressed: () {\n                status.value =\n                    name.text.trim().isEmpty || !email.text.contains('@')\n                    ? 'Enter your name and email.'\n                    : !agreed.value\n                    ? 'Please agree to the sample terms.'\n                    : 'Your sample is ready. Nothing was sent.';\n              },\n              child: const Text('Check the details'),\n            ),\n            if (status.value case final String message) ...[\n              const SizedBox(height: 16),\n              Semantics(liveRegion: true, child: Text(message)),\n            ],\n          ],\n        ),\n      ),\n    );\n  },\n)",
    edits: [],
  ),
  'selection-pattern': ExampleDefinition(
    builder: _selectionPattern,
    source: "const WiredSelectionArea(\n  child: Column(\n    crossAxisAlignment: CrossAxisAlignment.start,\n    children: [\n      Text('A small beginning.\\n'),\n      Text.rich(\n        TextSpan(\n          children: [\n            TextSpan(text: 'Make something '),\n            TextSpan(\n              text: 'delightful.',\n              style: TextStyle(fontWeight: FontWeight.bold),\n            ),\n          ],\n        ),\n      ),\n    ],\n  ),\n)",
    edits: [],
  ),
  'lettering-pattern': ExampleDefinition(
    builder: _letteringPattern,
    source: "Text(\n  settings.label,\n  style: const TextStyle(\n    fontFamily: skribbleFontFamily,\n    package: 'skribble_font_noto',\n    fontSize: 24,\n  ),\n)",
    edits: [ExampleEdit(8, 22, ExampleParameter.label)],
  ),
  'accessible-inputs': ExampleDefinition(
    builder: _accessibleInputs,
    source: "HookBuilder(\n  builder: (context) {\n    final checked = useState(false);\n    return Column(\n      children: [\n        WiredCheckbox(\n          value: checked.value,\n          onChanged: (value) => checked.value = value ?? false,\n          semanticLabel: 'Accept terms and conditions',\n        ),\n        WiredSlider(\n          value: settings.amount,\n          onChanged: (value) => true,\n          semanticLabel: 'Volume control',\n        ),\n      ],\n    );\n  },\n)",
    edits: [ExampleEdit(334, 349, ExampleParameter.amount)],
  ),
  'expanding-decoration': ExampleDefinition(
    builder: _expandingDecoration,
    source: "HookBuilder(\n  builder: (context) {\n    final expanded = useState(false);\n    return Column(\n      children: [\n        WiredButton(\n          onPressed: () => expanded.value = !expanded.value,\n          child: Text(expanded.value ? 'Make it smaller' : 'Make room'),\n        ),\n        const SizedBox(height: 16),\n        AnimatedContainer(\n          duration:\n              MediaQuery.disableAnimationsOf(context) ||\n                  !WiredTheme.of(context).motionEnabled\n              ? Duration.zero\n              : const Duration(milliseconds: 300),\n          width: expanded.value ? 260 : 150,\n          height: expanded.value ? 180 : 100,\n          alignment: Alignment.center,\n          decoration: RoughBoxDecoration(\n            shape: RoughBoxShape.roundedRectangle,\n            drawConfig: WiredTheme.of(context).drawConfig,\n            borderStyle: RoughDrawingStyle(\n              width: 2.4,\n              color: WiredTheme.of(context).borderColor,\n            ),\n            borderRadius: BorderRadius.circular(settings.radius),\n          ),\n          child: const Text('Room for ideas'),\n        ),\n      ],\n    );\n  },\n)",
    edits: [ExampleEdit(1026, 1041, ExampleParameter.radius)],
  ),
  'chip': ExampleDefinition(
    builder: _chip,
    source: "WiredChip(label: Text(settings.label))",
    edits: [ExampleEdit(22, 36, ExampleParameter.label)],
  ),
  'choice-chip': ExampleDefinition(
    builder: _choiceChip,
    source: "HookBuilder(\n  builder: (context) {\n    final selected = useState(false);\n    return WiredChoiceChip(\n      label: Text(settings.label),\n      selected: selected.value,\n      onSelected: (value) => selected.value = value,\n    );\n  },\n)",
    edits: [ExampleEdit(120, 134, ExampleParameter.label)],
  ),
  'filter-chip': ExampleDefinition(
    builder: _filterChip,
    source: "HookBuilder(\n  builder: (context) {\n    final selected = useState(true);\n    return WiredFilterChip(\n      label: Text(settings.label),\n      selected: selected.value,\n      onSelected: (value) => selected.value = value,\n    );\n  },\n)",
    edits: [ExampleEdit(119, 133, ExampleParameter.label)],
  ),
  'input-chip': ExampleDefinition(
    builder: _inputChip,
    source: "HookBuilder(\n  builder: (context) {\n    final visible = useState(true);\n    return visible.value\n        ? WiredInputChip(\n            label: Text(settings.label),\n            onDeleted: () => visible.value = false,\n          )\n        : WiredTextButton(\n            onPressed: () => visible.value = true,\n            child: const Text('Restore tag'),\n          );\n  },\n)",
    edits: [ExampleEdit(147, 161, ExampleParameter.label)],
  ),
  'action-chip': ExampleDefinition(
    builder: _actionChip,
    source: "HookBuilder(\n  builder: (context) {\n    final count = useState(0);\n    return Column(\n      mainAxisSize: MainAxisSize.min,\n      children: [\n        WiredActionChip(\n          label: Text(settings.label),\n          onPressed: () => count.value++,\n        ),\n        Text('Pressed \${count.value} times'),\n      ],\n    );\n  },\n)",
    edits: [ExampleEdit(189, 203, ExampleParameter.label)],
  ),
  'date-picker': ExampleDefinition(
    builder: _datePicker,
    source: "HookBuilder(\n  builder: (context) {\n    final selected = useState<DateTime?>(null);\n    return Column(\n      mainAxisSize: MainAxisSize.min,\n      children: [\n        WiredButton(\n          onPressed: () async {\n            selected.value = await showWiredDatePicker(\n              context: context,\n              initialDate: DateTime(2026, 9, 9),\n            );\n          },\n          child: Text(settings.label),\n        ),\n        if (selected.value case final DateTime date)\n          Text('\${date.day}/\${date.month}/\${date.year}'),\n      ],\n    );\n  },\n)",
    edits: [ExampleEdit(399, 413, ExampleParameter.label)],
  ),
  'date-range-picker': ExampleDefinition(
    builder: _dateRangePicker,
    source: "Builder(\n  builder: (context) => WiredButton(\n    onPressed: () => showWiredDateRangePicker(\n      context: context,\n      firstDate: DateTime(2026),\n      lastDate: DateTime(2027),\n    ),\n    child: Text(settings.label),\n  ),\n)",
    edits: [ExampleEdit(205, 219, ExampleParameter.label)],
  ),
  'time-picker': ExampleDefinition(
    builder: _timePicker,
    source: "Builder(\n  builder: (context) => WiredButton(\n    onPressed: () => showWiredTimePicker(context: context),\n    child: Text(settings.label),\n  ),\n)",
    edits: [ExampleEdit(122, 136, ExampleParameter.label)],
  ),
  'calendar-date-picker': ExampleDefinition(
    builder: _calendarDatePicker,
    source: "WiredCalendarDatePicker(\n  initialDate: DateTime(2026, 9, 9),\n  firstDate: DateTime(2026),\n  lastDate: DateTime(2027),\n  onDateChanged: (date) {},\n)",
    edits: [],
  ),
  'color-picker': ExampleDefinition(
    builder: _colorPicker,
    source: "HookBuilder(\n  builder: (context) {\n    final selected = useState(WiredPalette.tangerine);\n    return WiredColorPicker(\n      selectedColor: selected.value,\n      onColorChanged: (color) => selected.value = color,\n    );\n  },\n)",
    edits: [],
  ),
  'cupertino-picker': ExampleDefinition(
    builder: _cupertinoPicker,
    source: "SizedBox(\n  height: 160,\n  child: WiredCupertinoPicker(\n    onSelectedItemChanged: (index) {},\n    children: const [Text('Paper'), Text('Ink'), Text('Possibility')],\n  ),\n)",
    edits: [],
  ),
  'cupertino-date-picker': ExampleDefinition(
    builder: _cupertinoDatePicker,
    source: "SizedBox(\n  height: 180,\n  child: WiredCupertinoDatePicker(\n    initialDateTime: DateTime(2026, 9, 9, 12),\n    onDateTimeChanged: (date) {},\n  ),\n)",
    edits: [],
  ),
  'cupertino-segmented-control': ExampleDefinition(
    builder: _cupertinoSegmentedControl,
    source: "HookBuilder(\n  builder: (context) {\n    final selected = useState('paper');\n    return WiredCupertinoSegmentedControl<String>(\n      children: const {'paper': Text('Paper'), 'ink': Text('Ink')},\n      groupValue: selected.value,\n      onValueChanged: (value) => selected.value = value,\n    );\n  },\n)",
    edits: [],
  ),
  'combo': ExampleDefinition(
    builder: _combo,
    source: "SizedBox(\n  width: 320,\n  child: WiredCombo<String>.options(\n    options: const {\n      'paper': Text('Paper'),\n      'ink': Text('Ink'),\n      'ideas': Text('Ideas'),\n    },\n    value: 'paper',\n  ),\n)",
    edits: [],
  ),
  'cupertino-filled-button': ExampleDefinition(
    builder: _cupertinoFilled,
    source: "WiredCupertinoButton.filled(\n      onPressed: settings.enabled ? () {} : null,\n      borderRadius: BorderRadius.circular(settings.radius),\n      child: Text(settings.label),\n    )",
    edits: [
      ExampleEdit(46, 62, ExampleParameter.enabled),
      ExampleEdit(121, 136, ExampleParameter.radius),
      ExampleEdit(157, 171, ExampleParameter.label),
    ],
  ),
  'rounded-canvas': ExampleDefinition(
    builder: _roundedCanvas,
    source: "Builder(\n  builder: (context) {\n    final theme = WiredTheme.of(context);\n    return SizedBox(\n      width: 260,\n      height: 140,\n      child: WiredCanvas(\n        painter: WiredRoundedRectangleBase(\n          borderRadius: BorderRadius.circular(settings.radius),\n          borderColor: theme.borderColor,\n          fillColor: theme.accentAt(5),\n          strokeWidth: theme.strokeWidth,\n        ),\n        fillerType: settings.fill,\n      ),\n    );\n  },\n)",
    edits: [
      ExampleEdit(248, 263, ExampleParameter.radius),
      ExampleEdit(421, 434, ExampleParameter.fill),
    ],
  ),
  'circle-canvas': ExampleDefinition(
    builder: _circleCanvas,
    source: "Builder(\n  builder: (context) {\n    final theme = WiredTheme.of(context);\n    return SizedBox(\n      width: 160,\n      height: 160,\n      child: WiredCanvas(\n        painter: WiredCircleBase(\n          borderColor: theme.borderColor,\n          fillColor: settings.color,\n          strokeWidth: theme.strokeWidth,\n        ),\n        fillerType: settings.fill,\n      ),\n    );\n  },\n)",
    edits: [
      ExampleEdit(255, 269, ExampleParameter.color),
      ExampleEdit(344, 357, ExampleParameter.fill),
    ],
  ),
  'painter-usage-1': ExampleDefinition(
    builder: _painterUsage1,
    source: "Builder(\n  builder: (context) {\n    final theme = WiredTheme.of(context);\n    return SizedBox(\n      width: 240,\n      height: 140,\n      child: WiredCanvas(\n        painter: WiredRectangleBase(\n          fillColor: theme.accentAt(0),\n          borderColor: theme.borderColor,\n          leftIndent: 10,\n          rightIndent: 10,\n        ),\n        fillerType: RoughFilter.hachureFiller,\n      ),\n    );\n  },\n)",
    edits: [],
  ),
  'painter-usage-2': ExampleDefinition(
    builder: _painterUsage2,
    source: "Builder(\n  builder: (context) {\n    final theme = WiredTheme.of(context);\n    return SizedBox(\n      width: 80,\n      height: 80,\n      child: WiredCanvas(\n        painter: WiredCircleBase(\n          diameterRatio: 0.9,\n          fillColor: theme.accentAt(2),\n          borderColor: theme.borderColor,\n        ),\n        fillerType: RoughFilter.solidFiller,\n      ),\n    );\n  },\n)",
    edits: [],
  ),
  'painter-usage-3': ExampleDefinition(
    builder: _painterUsage3,
    source: "Builder(\n  builder: (context) {\n    final theme = WiredTheme.of(context);\n    return SizedBox(\n      width: 200,\n      height: theme.inkExtent,\n      child: WiredCanvas(\n        painter: WiredLineBase(\n          x1: 0,\n          y1: theme.inkExtent / 2,\n          x2: 200,\n          y2: theme.inkExtent / 2,\n          borderColor: theme.borderColor,\n        ),\n        fillerType: RoughFilter.noFiller,\n      ),\n    );\n  },\n)",
    edits: [],
  ),
  'painter-usage-4': ExampleDefinition(
    builder: _painterUsage4,
    source: "Builder(\n  builder: (context) {\n    final theme = WiredTheme.of(context);\n    return SizedBox(\n      width: 240,\n      height: 140,\n      child: WiredCanvas(\n        painter: WiredRoundedRectangleBase(\n          borderRadius: const BorderRadius.only(\n            topLeft: Radius.circular(20),\n            bottomRight: Radius.circular(20),\n          ),\n          fillColor: theme.accentAt(4),\n          borderColor: theme.borderColor,\n        ),\n        fillerType: RoughFilter.solidFiller,\n      ),\n    );\n  },\n)",
    edits: [],
  ),
  'painter-usage-5': ExampleDefinition(
    builder: _painterUsage5,
    source: "Builder(\n  builder: (context) {\n    final theme = WiredTheme.of(context);\n    return SizedBox(\n      width: 48,\n      height: 30,\n      child: WiredCanvas(\n        painter: WiredInvertedTriangleBase(\n          borderColor: theme.borderColor,\n        ),\n        fillerType: RoughFilter.solidFiller,\n      ),\n    );\n  },\n)",
    edits: [],
  ),
  'painter-usage-6': ExampleDefinition(
    builder: _painterUsage6,
    source: "Builder(\n  builder: (context) {\n    final theme = WiredTheme.of(context);\n    return SizedBox(\n      width: 200,\n      height: 100,\n      child: WiredCanvas(\n        painter: WiredRectangleBase(\n          fillColor: theme.accentAt(3),\n          borderColor: theme.borderColor,\n        ),\n        fillerType: RoughFilter.hachureFiller,\n      ),\n    );\n  },\n)",
    edits: [],
  ),
  'painter-usage-7': ExampleDefinition(
    builder: _painterUsage7,
    source: "Builder(\n  builder: (context) {\n    final theme = WiredTheme.of(context);\n    return SizedBox(\n      width: 240,\n      height: 140,\n      child: WiredCanvas(\n        painter: WiredCircleBase(\n          fillColor: theme.accentAt(1),\n          borderColor: theme.borderColor,\n        ),\n        fillerType: RoughFilter.zigZagFiller,\n        drawConfig: DrawConfig.build(roughness: 2, seed: 42),\n        fillerConfig: FillerConfig.build(\n          hachureGap: 8,\n          hachureAngle: 60,\n        ),\n        size: const Size(100, 100),\n      ),\n    );\n  },\n)",
    edits: [],
  ),
  'decoration-usage-1': ExampleDefinition(
    builder: _decorationUsage1,
    source: "Builder(\n  builder: (context) {\n    final theme = WiredTheme.of(context);\n    return Container(\n      padding: kWiredInkPadding,\n      decoration: BoxDecoration(\n        border: Border.all(color: theme.borderColor, width: 2),\n        borderRadius: BorderRadius.circular(8),\n      ),\n      child: const Text('Standard'),\n    );\n  },\n)",
    edits: [],
  ),
  'decoration-usage-2': ExampleDefinition(
    builder: _decorationUsage2,
    source: "Builder(\n  builder: (context) {\n    final theme = WiredTheme.of(context);\n    return Container(\n      padding: kWiredInkPadding,\n      decoration: RoughBoxDecoration(\n        drawConfig: theme.drawConfig,\n        shape: RoughBoxShape.roundedRectangle,\n        borderStyle: RoughDrawingStyle(width: 2, color: theme.borderColor),\n        borderRadius: BorderRadius.circular(8),\n      ),\n      child: const Text('Sketchy'),\n    );\n  },\n)",
    edits: [],
  ),
  'decoration-usage-3': ExampleDefinition(
    builder: _decorationUsage3,
    source: "Builder(\n  builder: (context) {\n    final theme = WiredTheme.of(context);\n    return Container(\n      width: 100,\n      height: 100,\n      decoration: RoughBoxDecoration(\n        drawConfig: theme.drawConfig,\n        shape: RoughBoxShape.circle,\n        borderStyle: RoughDrawingStyle(width: 2, color: theme.accentAt(3)),\n      ),\n    );\n  },\n)",
    edits: [],
  ),
  'decoration-usage-4': ExampleDefinition(
    builder: _decorationUsage4,
    source: "Builder(\n  builder: (context) {\n    final theme = WiredTheme.of(context);\n    return Container(\n      width: 160,\n      height: 80,\n      decoration: RoughBoxDecoration(\n        drawConfig: theme.drawConfig,\n        shape: RoughBoxShape.ellipse,\n        borderStyle: RoughDrawingStyle(width: 2, color: theme.accentAt(5)),\n      ),\n    );\n  },\n)",
    edits: [],
  ),
  'decoration-usage-5': ExampleDefinition(
    builder: _decorationUsage5,
    source: "Builder(\n  builder: (context) {\n    final theme = WiredTheme.of(context);\n    return Container(\n      width: 200,\n      height: 100,\n      padding: const EdgeInsets.all(16),\n      decoration: RoughBoxDecoration(\n        drawConfig: theme.drawConfig,\n        borderStyle: RoughDrawingStyle(width: 2, color: theme.borderColor),\n      ),\n      child: const Text('Hello, Skribble!'),\n    );\n  },\n)",
    edits: [],
  ),
  'decoration-usage-6': ExampleDefinition(
    builder: _decorationUsage6,
    source: "Builder(\n  builder: (context) {\n    final theme = WiredTheme.of(context);\n    return Container(\n      padding: const EdgeInsets.all(16),\n      decoration: RoughBoxDecoration(\n        drawConfig: theme.drawConfig,\n        shape: RoughBoxShape.roundedRectangle,\n        borderStyle: RoughDrawingStyle(width: 1.5, color: theme.borderColor),\n        borderRadius: BorderRadius.circular(12),\n      ),\n      child: const Column(\n        crossAxisAlignment: CrossAxisAlignment.start,\n        children: [\n          Text('Card Title', style: TextStyle(fontWeight: FontWeight.bold)),\n          SizedBox(height: 8),\n          Text('Card body text goes here.'),\n        ],\n      ),\n    );\n  },\n)",
    edits: [],
  ),
  'decoration-usage-7': ExampleDefinition(
    builder: _decorationUsage7,
    source: "Builder(\n  builder: (context) {\n    final theme = WiredTheme.of(context);\n    return Container(\n      padding: const EdgeInsets.all(16),\n      decoration: RoughBoxDecoration(\n        borderStyle: RoughDrawingStyle(width: 2, color: theme.borderColor),\n        fillStyle: RoughDrawingStyle(width: 1, color: theme.accentAt(5)),\n        filler: HachureFiller(FillerConfig.build(hachureGap: 20)),\n        drawConfig: DrawConfig.build(roughness: 1.5, seed: 7),\n      ),\n      child: Row(\n        children: [\n          WiredIcon(\n            icon: const IconData(0xe33d, fontFamily: 'MaterialIcons'),\n            color: theme.borderColor,\n          ),\n          const SizedBox(width: 12),\n          const Expanded(child: Text('This is an important note.')),\n        ],\n      ),\n    );\n  },\n)",
    edits: [],
  ),
  'decoration-usage-8': ExampleDefinition(
    builder: _decorationUsage8,
    source: "Builder(\n  builder: (context) {\n    final theme = WiredTheme.of(context);\n    return Container(\n      padding: kWiredInkPadding,\n      decoration: RoughBoxDecoration(\n        drawConfig: theme.drawConfig,\n        shape: RoughBoxShape.roundedRectangle,\n        borderStyle: RoughDrawingStyle(width: 1, color: theme.borderColor),\n        fillStyle: RoughDrawingStyle(width: 0.5, color: theme.accentAt(3)),\n        filler: SolidFiller(FillerConfig.defaultConfig),\n        borderRadius: BorderRadius.circular(20),\n      ),\n      child: Text(\n        'flutter',\n        style: TextStyle(color: theme.onColor(theme.accentAt(3)), fontSize: 14),\n      ),\n    );\n  },\n)",
    edits: [],
  ),
  'decoration-usage-9': ExampleDefinition(
    builder: _decorationUsage9,
    source: "Builder(\n  builder: (context) {\n    final theme = WiredTheme.of(context);\n    return Container(\n      width: 200,\n      height: 100,\n      decoration: RoughBoxDecoration(\n        borderStyle: RoughDrawingStyle(width: 2, color: theme.borderColor),\n        fillStyle: RoughDrawingStyle(width: 1, color: theme.accentAt(0)),\n        drawConfig: DrawConfig.build(roughness: 1.5),\n        filler: HachureFiller(),\n      ),\n      child: const Center(child: Text('Sketchy box')),\n    );\n  },\n)",
    edits: [],
  ),
  'theme-drawing-1': ExampleDefinition(
    builder: _themeDrawing1,
    source: "Builder(\n  builder: (context) {\n    final theme = WiredTheme.of(context);\n    return SizedBox(\n      width: 240,\n      height: 140,\n      child: WiredCanvas(\n        painter: WiredRectangleBase(\n          fillColor: theme.accentAt(4),\n          borderColor: theme.borderColor,\n        ),\n        fillerType: RoughFilter.hachureFiller,\n        drawConfig: DrawConfig.build(roughness: 4, bowing: 3, seed: 42),\n      ),\n    );\n  },\n)",
    edits: [],
  ),
  'theme-drawing-2': ExampleDefinition(
    builder: _themeDrawing2,
    source: "Builder(\n  builder: (context) {\n    final theme = WiredTheme.of(context);\n    return Container(\n      padding: kWiredInkPadding,\n      decoration: RoughBoxDecoration(\n        borderStyle: RoughDrawingStyle(width: 2, color: theme.borderColor),\n        drawConfig: DrawConfig.build(roughness: 0.3), // very smooth\n      ),\n      child: const Text('Barely rough'),\n    );\n  },\n)",
    edits: [],
  ),
  'pen-presets': ExampleDefinition(
    builder: _penPresets,
    source: "Builder(\n  builder: (context) => WiredTheme(\n    data: WiredTheme.of(context).copyWith(pen: settings.pen),\n    child: SizedBox(\n      width: 300,\n      child: WiredCard(\n        height: null,\n        child: Padding(\n          padding: const EdgeInsets.all(16),\n          child: Column(\n            crossAxisAlignment: CrossAxisAlignment.start,\n            mainAxisSize: MainAxisSize.min,\n            children: [\n              Text(settings.label, style: const TextStyle(fontSize: 18)),\n              const SizedBox(height: 12),\n              const WiredDivider(),\n              const SizedBox(height: 12),\n              WiredButton(onPressed: () {}, child: const Text('Ink it')),\n            ],\n          ),\n        ),\n      ),\n    ),\n  ),\n)",
    edits: [
      ExampleEdit(92, 104, ExampleParameter.pen),
      ExampleEdit(431, 445, ExampleParameter.label),
    ],
  ),
};
