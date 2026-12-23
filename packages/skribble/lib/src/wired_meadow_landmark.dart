/// Something that gives a `WiredMeadow` a view of its own.
///
/// Each is drawn in the scene's own ink and washes, stands clear of its
/// flowers and trees, and springs up with them. Use a different one for each
/// scene an app shows, so no two look the same.
enum WiredMeadowLandmark {
  /// A cottage with a smoking chimney and a light in the window.
  cottage,

  /// A windmill with four sails.
  windmill,

  /// A pond on the front lawn, with lily pads and bulrushes.
  pond,

  /// A picket fence that follows the hill.
  fence,

  /// A path that winds up over the hills, past a signpost.
  path,

  /// A hot-air balloon, low in the sky. It needs open air, so a scene whose
  /// child fills the width goes without.
  balloon,

  /// A market stall under a striped awning.
  stall,

  /// Three pines on the hill.
  pines,
}
