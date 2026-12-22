import 'package:flutter/widgets.dart';

/// The hand that draws a control labelled [label], or null when the label is
/// not a plain [Text].
///
/// Internal to the library. Neighbouring controls carry different words, so
/// each gets its own wobble and its own place where the pen closes the
/// outline, without the app choosing seeds. Digits don't count, so a label
/// such as "3 left" keeps its ink still as it counts down.
int? wiredLabelSeed(Widget? label) {
  if (label is! Text) return null;
  return wiredTextSeed(label.data ?? label.textSpan?.toPlainText());
}

/// The hand that draws a control named [words], as [wiredLabelSeed] picks it,
/// or null without any.
///
/// Internal to the library.
int? wiredTextSeed(String? words) {
  if (words == null) return null;
  var hash = 7;
  for (final unit in words.codeUnits) {
    if (unit >= 0x30 && unit <= 0x39) continue;
    hash = (hash * 31 + unit) % 9973;
  }
  return 1 + hash;
}
