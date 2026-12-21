import 'dart:io';

import 'package:skribble_font_roughen/src/nerd_fonts.dart';
import 'package:test/test.dart';

void main() {
  group('NerdFontsSource.parse', () {
    test('parses pinned # [nerd-fonts] section from tool/asset_sources.txt', () {
      final registry = File('../../tool/asset_sources.txt').readAsStringSync();
      final source = NerdFontsSource.parse(registry);
      expect(source.version, matches(RegExp(r'^3\.\d+\.\d+$')));
      expect(source.license, 'MIT');
      expect(source.homepage, 'https://www.nerdfonts.com');
      expect(
        source.url,
        'https://github.com/ryanoasis/nerd-fonts/releases/download/v${source.version}/FontPatcher.zip',
      );
      expect(isValidSha256(source.sha256), isTrue);
    });

    test('rejects missing section or invalid checksum', () {
      expect(
        () => NerdFontsSource.parse('# [fonts]\nfoo version=1\n'),
        throwsFormatException,
      );
      expect(
        () => NerdFontsSource.parse('''
# [nerd-fonts]
nerd-fonts version=3.5.1 license=MIT homepage=https://www.nerdfonts.com
FontPatcher.zip url=https://example.com/FontPatcher.zip sha256=not-a-hash
'''),
        throwsFormatException,
      );
      expect(
        () => NerdFontsSource.parse('''
# [nerd-fonts]
nerd-fonts version=3.5.1 license=MIT homepage=https://www.nerdfonts.com
FontPatcher.zip url=http://insecure.example.com/FontPatcher.zip sha256=${'a' * 64}
'''),
        throwsFormatException,
      );
    });

    test(
      'checksumMatches compares case-insensitively and rejects bad hashes',
      () {
        const hash =
            '42bcb32145499a35732274c7fc48deb434ad0d2e0e118f98527c1479c6fa251a';
        expect(checksumMatches(hash, hash.toUpperCase()), isTrue);
        expect(checksumMatches(hash, '0' * 64), isFalse);
        expect(checksumMatches(hash, 'short'), isFalse);
      },
    );
  });

  group('NerdFontFace naming and arguments', () {
    test(
      'covers all 24 faces with unique, non-colliding, <=31-char GDI names',
      () {
        final faces = allNerdFontFaces();
        expect(faces, hasLength(24));

        final outputNames = <String>{};
        final postScriptNames = <String>{};
        for (final face in faces) {
          expect(outputNames.add(face.outputFileName), isTrue);
          expect(postScriptNames.add(face.postScriptName), isTrue);
          expect(face.legacyFamily.length, lessThanOrEqualTo(31));
          expect(face.preferredFamily, isNot(face.level.plainFamily));
          expect(face.legacyFamily, isNot(face.level.plainFamily));
        }
      },
    );

    test('formats expected family, filename, and patcher arguments', () {
      const standard = NerdFontFace(
        level: NerdFontLevel.gentle,
        variant: NerdFontVariant.standard,
        style: NerdFontStyle.regular,
      );
      expect(standard.sourceFileName, 'SkribbleMonoGentle-Regular.ttf');
      expect(standard.outputFileName, 'SkribbleMonoGentleNerdFont-Regular.ttf');
      expect(standard.preferredFamily, 'SkribbleMonoGentle Nerd Font');
      expect(standard.legacyFamily, 'SkribbleMonoGentle NF');
      expect(standard.postScriptName, 'SkribbleMonoGentleNF');
      expect(
        standard.patcherArguments(
          patcherScript: '/tmp/font-patcher',
          outputDir: '/tmp/out',
          inputPath: '/tmp/in.ttf',
        ),
        isNot(contains('--mono')),
      );

      const mono = NerdFontFace(
        level: NerdFontLevel.expressive,
        variant: NerdFontVariant.mono,
        style: NerdFontStyle.boldItalic,
      );
      expect(mono.sourceFileName, 'SkribbleMonoExpressive-BoldItalic.ttf');
      expect(
        mono.outputFileName,
        'SkribbleMonoExpressiveNerdFontMono-BoldItalic.ttf',
      );
      expect(mono.preferredFamily, 'SkribbleMonoExpressive Nerd Font Mono');
      expect(mono.legacyFamily, 'SkribbleMonoExpressive NFM');
      expect(mono.postScriptName, 'SkribbleMonoExpressiveNFM-BoldItalic');
      expect(
        mono.patcherArguments(
          patcherScript: '/tmp/font-patcher',
          outputDir: '/tmp/out',
          inputPath: '/tmp/in.ttf',
        ),
        containsAll(['--complete', '--makegroups', '4', '--mono']),
      );
    });

    test('formats release archive names and expected archive entries', () {
      expect(
        nerdFontArchiveName(NerdFontLevel.gentle, 'v0.5.2'),
        'SkribbleMonoGentleNerdFont-v0.5.2.zip',
      );
      expect(
        nerdFontArchiveName(NerdFontLevel.playful, 'v0.5.2'),
        'SkribbleMonoPlayfulNerdFont-v0.5.2.zip',
      );
      expect(
        nerdFontArchiveName(NerdFontLevel.expressive, 'v0.5.2'),
        'SkribbleMonoExpressiveNerdFont-v0.5.2.zip',
      );

      final entries = expectedArchiveEntries(NerdFontLevel.playful);
      expect(entries, hasLength(10));
      expect(entries, containsAll(['OFL.txt', 'LICENSE-NERD-FONTS.txt']));
      expect(
        entries.where((e) => e.endsWith('.ttf')),
        hasLength(8),
      );
    });
  });

  group('NerdFontsOptions.parse', () {
    test('uses sensible defaults', () {
      final options = NerdFontsOptions.parse(const []);
      expect(options.fontsDir, 'packages/skribble_font_recursive/lib/fonts');
      expect(options.outputDir, 'build/nerd-fonts');
      expect(options.sourcesPath, 'tool/asset_sources.txt');
      expect(options.tag, 'dev');
      expect(options.levels, NerdFontLevel.values);
      expect(options.jobs, 4);
      expect(options.patcherZipPath, isNull);
      expect(options.keepFonts, isFalse);
      expect(options.showHelp, isFalse);
    });

    test('parses custom flags and deduplicates levels', () {
      final options = NerdFontsOptions.parse([
        '--fonts-dir',
        '/tmp/fonts',
        '-o',
        '/tmp/out',
        '--tag',
        'v0.6.0',
        '--levels',
        'Gentle, playful, gentle',
        '-j',
        '2',
        '--patcher-zip',
        '/tmp/FontPatcher.zip',
        '--keep-fonts',
      ]);
      expect(options.fontsDir, '/tmp/fonts');
      expect(options.outputDir, '/tmp/out');
      expect(options.tag, 'v0.6.0');
      expect(options.levels, [NerdFontLevel.gentle, NerdFontLevel.playful]);
      expect(options.jobs, 2);
      expect(options.patcherZipPath, '/tmp/FontPatcher.zip');
      expect(options.keepFonts, isTrue);
    });

    test('rejects invalid levels, empty tag, and out-of-range jobs', () {
      expect(
        () => NerdFontsOptions.parse(['--levels', 'unknown']),
        throwsFormatException,
      );
      expect(
        () => NerdFontsOptions.parse(['--tag', '   ']),
        throwsFormatException,
      );
      expect(
        () => NerdFontsOptions.parse(['--jobs', '0']),
        throwsFormatException,
      );
      expect(
        () => NerdFontsOptions.parse(['--jobs', '99']),
        throwsFormatException,
      );
    });
  });

  group('verifyNerdFontFace', () {
    final sourceLatin = {for (var cp = 0x20; cp <= 0x7E; cp++) cp: 600};
    final allPresent = {
      for (final cp in kRequiredNerdFontCodepoints) cp.codePoint: cp.label,
    };

    NerdFontInspection validInspection(NerdFontFace face) => NerdFontInspection(
      fileName: face.outputFileName,
      familyName: face.legacyFamily,
      subfamily: face.subfamily,
      fullName: '${face.legacyFamily} ${face.subfamily}',
      postScriptName: face.postScriptName,
      preferredFamily: face.preferredFamily,
      isFixedPitch: 1,
      panoseFamilyType: 2,
      panoseProportion: 9,
      weightClass: face.style.weight,
      isItalic: face.style.isItalic,
      cellWidth: 600,
      glyphCount: 11000,
      latinAdvances: sourceLatin,
      nonZeroGlyphWidths: face.variant.isMono ? const {600} : const {600, 1200},
      mappedCodepointWidths: face.variant.isMono
          ? const {600}
          : const {600, 1200},
      presentCodepoints: allPresent,
    );

    test('passes for valid standard and Mono faces', () {
      const standardFace = NerdFontFace(
        level: NerdFontLevel.playful,
        variant: NerdFontVariant.standard,
        style: NerdFontStyle.bold,
      );
      expect(
        verifyNerdFontFace(
          face: standardFace,
          actual: validInspection(standardFace),
          sourceLatinAdvances: sourceLatin,
        ),
        isEmpty,
      );

      const monoFace = NerdFontFace(
        level: NerdFontLevel.playful,
        variant: NerdFontVariant.mono,
        style: NerdFontStyle.italic,
      );
      expect(
        verifyNerdFontFace(
          face: monoFace,
          actual: validInspection(monoFace),
          sourceLatinAdvances: sourceLatin,
        ),
        isEmpty,
      );
    });

    test('catches missing supplementary-plane codepoint, bad fixedPitch, '
        'changed Latin width, and non-cell Mono width', () {
      const monoFace = NerdFontFace(
        level: NerdFontLevel.gentle,
        variant: NerdFontVariant.mono,
        style: NerdFontStyle.regular,
      );
      final brokenPresent = Map<int, String>.of(allPresent)..remove(0xF0001);
      final brokenLatin = Map<int, int>.of(sourceLatin)..[0x41] = 610;

      final inspection = NerdFontInspection(
        fileName: monoFace.outputFileName,
        familyName: 'SkribbleMonoGentle',
        subfamily: monoFace.subfamily,
        fullName: 'SkribbleMonoGentle Regular',
        postScriptName: monoFace.postScriptName,
        preferredFamily: 'SkribbleMonoGentle',
        isFixedPitch: 0,
        panoseFamilyType: 2,
        panoseProportion: 0,
        weightClass: 400,
        isItalic: false,
        cellWidth: 600,
        glyphCount: 11000,
        latinAdvances: brokenLatin,
        nonZeroGlyphWidths: const {600, 1200},
        mappedCodepointWidths: const {600, 1200},
        presentCodepoints: brokenPresent,
      );

      final errors = verifyNerdFontFace(
        face: monoFace,
        actual: inspection,
        sourceLatinAdvances: sourceLatin,
      );
      expect(errors, contains(contains('U+F0001')));
      expect(errors, contains(contains('post.isFixedPitch')));
      expect(errors, contains(contains('PANOSE')));
      expect(errors, contains(contains('U+0041')));
      expect(errors, contains(contains('non-cell glyph widths')));
      expect(errors, contains(contains('collides with plain family')));
    });

    test('includes MIT attribution and pinned version in license note', () {
      const source = NerdFontsSource(
        version: '3.5.1',
        license: 'MIT',
        homepage: 'https://www.nerdfonts.com',
        url: 'https://github.com/ryanoasis/nerd-fonts/releases/download/v3.5.1/FontPatcher.zip',
        sha256:
            '42bcb32145499a35732274c7fc48deb434ad0d2e0e118f98527c1479c6fa251a',
      );
      final note = nerdFontsAttributionNote(source);
      expect(note, contains('v3.5.1'));
      expect(note, contains('MIT License'));
      expect(note, contains('OFL.txt'));
      expect(note, contains(source.sha256));
    });
  });
}
