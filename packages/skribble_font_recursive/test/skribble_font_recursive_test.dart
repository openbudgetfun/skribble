import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:skribble_font_recursive/skribble_font_recursive.dart';

import '../bin/pubspec_fonts.dart';

void main() {
  group('skribbleRecursiveFaces', () {
    test('describes every font file in lib/fonts and nothing else', () {
      final files = {
        for (final entity in Directory('lib/fonts').listSync())
          if (entity.path.endsWith('.ttf')) entity.uri.pathSegments.last,
      };

      expect(skribbleRecursiveFaces, hasLength(129));
      expect({for (final face in skribbleRecursiveFaces) face.file}, files);
    });

    test('ships the licence beside the faces', () {
      expect(File('lib/fonts/OFL.txt').existsSync(), isTrue);
    });

    test('names families the way core WiredFont does', () {
      expect(
        RecursiveFont.casual.familyFor(RecursiveLevel.gentle),
        'SkribbleGentle',
      );
      expect(
        RecursiveFont.casual.familyFor(RecursiveLevel.playful),
        'SkribblePlayful',
      );
      expect(
        RecursiveFont.casual.familyFor(RecursiveLevel.expressive),
        'Skribble',
      );
      expect(
        RecursiveFont.linear.familyFor(RecursiveLevel.expressive),
        'SkribbleLinearExpressive',
      );
      expect(
        RecursiveFont.mono.familyFor(RecursiveLevel.gentle),
        'SkribbleMonoGentle',
      );
      expect(RecursiveLevel.playful.variableFamily, 'SkribbleVariablePlayful');
    });

    test('points each face at its packaged asset path', () {
      const face = RecursiveFace(
        family: 'SkribblePlayful',
        file: 'SkribblePlayful-Bold.ttf',
        weight: 700,
      );

      expect(
        face.asset,
        'packages/skribble_font_recursive/fonts/SkribblePlayful-Bold.ttf',
      );
      expect(
        skribbleRecursiveFaces.map((face) => face.file),
        contains(face.file),
      );
      expect(face.variable, isFalse);
    });
  });

  group('selectRecursiveFaces', () {
    test('defaults to the upright casual playful widget weights', () {
      final faces = selectRecursiveFaces();

      expect(faces.map((face) => face.file), [
        'SkribblePlayful-Regular.ttf',
        'SkribblePlayful-Medium.ttf',
        'SkribblePlayful-SemiBold.ttf',
        'SkribblePlayful-Bold.ttf',
      ]);
    });

    test('adds italics and variable fonts on request', () {
      final faces = selectRecursiveFaces(
        fonts: const [RecursiveFont.mono],
        levels: const [RecursiveLevel.gentle, RecursiveLevel.expressive],
        weights: const [400],
        italic: true,
        variable: true,
      );

      expect(faces.map((face) => face.file), [
        'SkribbleMonoGentle-Regular.ttf',
        'SkribbleMonoGentle-Italic.ttf',
        'SkribbleMonoExpressive-Regular.ttf',
        'SkribbleMonoExpressive-Italic.ttf',
        'SkribbleVariableGentle-Regular.ttf',
        'SkribbleVariableExpressive-Regular.ttf',
      ]);
    });

    test('rejects weights the package does not ship', () {
      expect(
        () => selectRecursiveFaces(weights: const [450]),
        throwsArgumentError,
      );
    });
  });

  group('recursivePubspecFonts', () {
    test('groups faces by family under a fonts key', () {
      final yaml = recursivePubspecFonts(
        selectRecursiveFaces(
          weights: const [400, 700],
          italic: true,
          variable: true,
        ),
      );

      expect(yaml, '''
  fonts:
    - family: SkribblePlayful
      fonts:
        - asset: packages/skribble_font_recursive/fonts/SkribblePlayful-Regular.ttf
          weight: 400
        - asset: packages/skribble_font_recursive/fonts/SkribblePlayful-Bold.ttf
          weight: 700
        - asset: packages/skribble_font_recursive/fonts/SkribblePlayful-Italic.ttf
          weight: 400
          style: italic
        - asset: packages/skribble_font_recursive/fonts/SkribblePlayful-BoldItalic.ttf
          weight: 700
          style: italic
    - family: SkribbleVariablePlayful
      fonts:
        - asset: packages/skribble_font_recursive/fonts/SkribbleVariablePlayful-Regular.ttf
''');
    });
  });

  group('pubspec_fonts', () {
    test('prints the default selection with no options', () {
      expect(
        pubspecFontsFor(const []),
        recursivePubspecFonts(selectRecursiveFaces()),
      );
    });

    test('combines repeated options', () {
      expect(
        pubspecFontsFor(const [
          '--font', 'casual', '--font', 'linear', //
          '--level', 'gentle', '--weight', '700', '--italic',
        ]),
        recursivePubspecFonts(
          selectRecursiveFaces(
            fonts: const [RecursiveFont.casual, RecursiveFont.linear],
            levels: const [RecursiveLevel.gentle],
            weights: const [700],
            italic: true,
          ),
        ),
      );
    });

    test('lists every face with --all', () {
      expect(
        pubspecFontsFor(const ['--all']),
        recursivePubspecFonts(skribbleRecursiveFaces),
      );
    });

    test('explains bad input', () {
      expect(
        () => pubspecFontsFor(const ['--font', 'serif']),
        throwsFormatException,
      );
      expect(
        () => pubspecFontsFor(const ['--weight', '450']),
        throwsFormatException,
      );
      expect(() => pubspecFontsFor(const ['--level']), throwsFormatException);
      expect(() => pubspecFontsFor(const ['--bold']), throwsFormatException);
      expect(pubspecFontsFor(const ['--help']), contains('Usage:'));
    });
  });
}
