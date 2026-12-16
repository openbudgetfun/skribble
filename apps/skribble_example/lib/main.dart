import 'package:flutter/widgets.dart';
import 'package:skribble_example/app.dart';

void main() {
  // Built-in `SkribbleGlyphs` draw common Material icons automatically, and
  // any extra icon (such as `MaterialRoughIcons.notes`) is named directly so
  // release builds drop the other 8,600+ catalog entries.
  runApp(const SketchNotesApp());
}
