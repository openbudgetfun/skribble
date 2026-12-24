---
"@skribble.dev/rough": minor
"@skribble.dev/react": minor
"@skribble.dev/react-native": minor
"@skribble.dev/vue": minor
"@skribble.dev/svelte": minor
---

# Draw in skribble's own colours

`skribbleTheme()` gives JavaScript the colours and pens that skribble's Flutter widgets draw with: five colourways, on white paper or an indigo night. Spread its pens over any sketch to make a card, a field, or a button:

```jsx
const theme = skribbleTheme({ colorway: "ocean", appearance: "dark" });

<Sketch width={160} height={100} shape={card} {...theme.surface(theme.accentAt(0))} />;
```

- `accentAt(i)` tells cards, chips, and series apart, `tintAt(i)` washes a whole section, and `onColor(colour)` picks the text colour that reads on it.
- `skribblePalette` has the named swatches, and `mixColors` mixes two colours as CSS `color-mix(in oklab, …)` does.
- Import them from the React, React Native, Vue, or Svelte package, or from `@skribble.dev/rough/theme`. A bundle that doesn't use them doesn't grow.
- `example/garden.mjs` in `@skribble.dev/rough` draws a spring garden with them.
