/// The line round a `WiredCheckbox` or a `WiredRadio`.
///
/// Set it for a whole theme with `WiredThemeData.choiceEdge`, or for one
/// control with its own `edge`. Every edge follows the control's fill, so it
/// works with the theme's `activeColor` and with a colour of your own, by day
/// and by night.
enum WiredChoiceEdge {
  /// A deeper shade of the fill by day, and light ink by night.
  ///
  /// The fill stays as bright as it is given. An empty control keeps the
  /// softer outline of every idle control. The default.
  shaded,

  /// The same colour as the fill, so a chosen control is one solid shape.
  ///
  /// By day a bright fill deepens until it stands out from the paper, and its
  /// tick or dot turns light.
  solid,

  /// The theme's own ink, chosen or empty: dark by day and light by night.
  ink,
}

/// How big the tick in a `WiredCheckbox` is.
///
/// Set it for a whole theme with `WiredThemeData.tickSize`, or for one
/// checkbox with its own `tickSize`.
enum WiredTickSize {
  /// Clear of the edge all round. The default.
  small,

  /// Long enough to reach the edge.
  full,
}
