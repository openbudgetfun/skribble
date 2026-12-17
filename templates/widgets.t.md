<!-- Shared content for the widget catalog pages. -->
<!-- {@docsWidgetInkSection} -->

## Shared ink and typography

Notebook uses `WiredThemeData.surfaceStrokeWidth` for cards and rules, `controlStrokeWidth` for idle controls and `strokeWidth` for emphasis. At the default pen these are 1, 1.5 and 2 logical pixels. Rounded pen caps, bleed insets and room around labels keep the ink clear. See the [theme system](../core/theme-system#outline-colours) for custom widths and [the quality report](https://github.com/openbudgetfun/skribble/blob/main/docs/hand-drawn-quality.md) for rendering checks.

<!-- {/docsWidgetInkSection} -->

<!-- {@docsButtonBasicUsage} -->

```dart
// Live example: button
WiredButton(
  borderRadius: BorderRadius.circular(8),
  onPressed: () {},
  inkInteraction: WiredInkInteraction.pressure,
  child: Text('Make something lovely'),
)
```

<!-- {/docsButtonBasicUsage} -->
