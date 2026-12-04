---
skribble: minor
---

# Give small controls a 48 pixel tap target

`WiredSwitch`, `WiredCheckbox`, `WiredToggle`, and `WiredCupertinoSwitch` drew small and took taps only on their ink: the checkbox on 27x27 logical pixels, the switch on 60x24. That is under the 48 dp minimum touch target in Material's accessibility guidance and Apple's 44 pt. Each now takes taps across at least 48x48, with the drawing unchanged and centred, and a tap in the padding counts as a tap on the control. The checkbox therefore lays out 48x48, the switch 60x48, and the Cupertino switch 52x48.

Pass `tapTargetSize: WiredTapTargetSize.shrinkWrap` to claim only the drawing, for example where a list tile already takes the tap. `WiredTapTarget` gives a small control of your own the same padded target, and `kWiredMinTapTarget` is the 48 pixel minimum.
