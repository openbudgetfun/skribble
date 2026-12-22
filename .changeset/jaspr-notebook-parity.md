---
skribble_jaspr: patch
"@skribble.dev/react-native": patch
---

# Match Flutter Notebook roughness, radii, and night tints

Draw Jaspr shapes at Flutter's playful 1.1 roughness and round cards at radius 16. Night tints now follow `WiredPalette.nightTint`, mixing 24% of a wash into night paper, lifting chroma 1.8 times, and turning warm washes to dusky indigo and coral plum; washed cards soften their outlines into their own fill.

Button labels are 16px at weight 600 primary and 500 secondary with the 44px tap target, underline highlights default to the accent colour, and draw and highlight swipe timings match Flutter at 650ms and 560ms. Correct the React Native `Sketch` examples to Notebook ink and sunshine colours and the stale roughness and focus-ring docs.
