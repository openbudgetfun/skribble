import 'package:args/args.dart';

/// Roughness levels for SkribbleMono Nerd Font builds.
enum NerdFontLevel {
  /// Subtle hand-drawn displacement (strength 12).
  gentle('Gentle'),

  /// Default skribble roughness (strength 20).
  playful('Playful'),

  /// Strongest hand-drawn displacement (strength 28).
  expressive('Expressive');

  const NerdFontLevel(this.title);

  /// Title-case identifier used in filenames and font family names.
  final String title;

  /// Plain SkribbleMono family name before Nerd Fonts patching.
  String get plainFamily => 'SkribbleMono$title';

  /// Parses a roughness level case-insensitively, or returns `null` if unknown.
  static NerdFontLevel? tryParse(String value) {
    final normalized = value.trim().toLowerCase();
    for (final level in values) {
      if (level.name == normalized) return level;
    }
    return null;
  }

  /// Parses a roughness level case-insensitively.
  static NerdFontLevel parse(String value) =>
      tryParse(value) ??
      (throw FormatException(
        'Unknown roughness level "$value". '
        'Expected one of: ${values.map((l) => l.name).join(', ')}.',
      ));
}

/// Patched Nerd Font icon-width variants.
enum NerdFontVariant {
  /// Default Nerd Font variant where icons may occupy 1–2 cells.
  standard(
    fileSuffix: 'NerdFont',
    familySuffix: 'Nerd Font',
    shortSuffix: 'NF',
    isMono: false,
  ),

  /// Strictly single-cell Nerd Font Mono variant (`--mono`).
  mono(
    fileSuffix: 'NerdFontMono',
    familySuffix: 'Nerd Font Mono',
    shortSuffix: 'NFM',
    isMono: true,
  );

  const NerdFontVariant({
    required this.fileSuffix,
    required this.familySuffix,
    required this.shortSuffix,
    required this.isMono,
  });

  /// Suffix appended in output TTF filenames.
  final String fileSuffix;

  /// Full suffix used in OpenType preferred family names (nameID 16).
  final String familySuffix;

  /// Short suffix used in legacy GDI family names (nameID 1) and PostScript names.
  final String shortSuffix;

  /// Whether `--mono` is passed to the Nerd Fonts patcher.
  final bool isMono;
}

/// Core four styles packaged in each SkribbleMono Nerd Font archive.
enum NerdFontStyle {
  /// Regular upright (400).
  regular(
    fileSuffix: 'Regular',
    subfamily: 'Regular',
    weight: 400,
    isItalic: false,
  ),

  /// Bold upright (700).
  bold(fileSuffix: 'Bold', subfamily: 'Bold', weight: 700, isItalic: false),

  /// Regular italic (400).
  italic(
    fileSuffix: 'Italic',
    subfamily: 'Italic',
    weight: 400,
    isItalic: true,
  ),

  /// Bold italic (700).
  boldItalic(
    fileSuffix: 'BoldItalic',
    subfamily: 'Bold Italic',
    weight: 700,
    isItalic: true,
  );

  const NerdFontStyle({
    required this.fileSuffix,
    required this.subfamily,
    required this.weight,
    required this.isItalic,
  });

  /// Filename stem suffix (e.g. `BoldItalic`).
  final String fileSuffix;

  /// OpenType subfamily name (nameID 2 / nameID 17).
  final String subfamily;

  /// Expected OS/2 `usWeightClass`.
  final int weight;

  /// Whether this style is italic.
  final bool isItalic;
}

/// One SkribbleMono face patched into a Nerd Font or Nerd Font Mono output.
final class NerdFontFace {
  /// Creates a face descriptor for [level], [variant], and [style].
  const NerdFontFace({
    required this.level,
    required this.variant,
    required this.style,
  });

  /// Roughness level.
  final NerdFontLevel level;

  /// Standard or Mono icon variant.
  final NerdFontVariant variant;

  /// Weight and italic style.
  final NerdFontStyle style;

  /// Input TTF filename in `skribble_font_recursive/lib/fonts`.
  String get sourceFileName => '${level.plainFamily}-${style.fileSuffix}.ttf';

  /// Patched TTF filename emitted by `font-patcher` with `--makegroups 4`.
  String get outputFileName =>
      '${level.plainFamily}${variant.fileSuffix}-${style.fileSuffix}.ttf';

  /// Typographic/preferred family name (nameID 16, en-US), used by modern
  /// terminals, fontconfig, macOS, and Windows DirectWrite.
  String get preferredFamily => '${level.plainFamily} ${variant.familySuffix}';

  /// Legacy Windows GDI family name (nameID 1, <= 31 characters).
  String get legacyFamily => '${level.plainFamily} ${variant.shortSuffix}';

  /// OpenType subfamily name (nameID 2).
  String get subfamily => style.subfamily;

  /// PostScript name (nameID 6).
  String get postScriptName => style == NerdFontStyle.regular
      ? '${level.plainFamily}${variant.shortSuffix}'
      : '${level.plainFamily}${variant.shortSuffix}-${style.fileSuffix}';

  /// Builds the `fontforge` CLI argument list for patching this face.
  List<String> patcherArguments({
    required String patcherScript,
    required String outputDir,
    required String inputPath,
  }) => [
    '-quiet',
    '--script',
    patcherScript,
    '--complete',
    '--makegroups',
    '4',
    '--quiet',
    '--no-progressbars',
    if (variant.isMono) '--mono',
    '--outputdir',
    outputDir,
    inputPath,
  ];
}

/// Representative Nerd Font codepoint verified on every generated face.
final class NerdFontCodepoint {
  /// Creates a required codepoint descriptor.
  const NerdFontCodepoint({
    required this.codePoint,
    required this.setName,
    required this.label,
  });

  /// Unicode scalar value.
  final int codePoint;

  /// Glyph set name (e.g. Powerline, Font Awesome).
  final String setName;

  /// Short human-readable glyph label.
  final String label;

  /// Formatted codepoint notation (`U+E0B0`, `U+F0001`).
  String get hex =>
      'U+${codePoint.toRadixString(16).toUpperCase().padLeft(4, '0')}';
}

/// Representative codepoints spanning every major Nerd Fonts icon set.
const List<NerdFontCodepoint> kRequiredNerdFontCodepoints = [
  NerdFontCodepoint(
    codePoint: 0xE0B0,
    setName: 'Powerline',
    label: 'right-arrow',
  ),
  NerdFontCodepoint(codePoint: 0xE0A0, setName: 'Powerline', label: 'branch'),
  NerdFontCodepoint(codePoint: 0xF015, setName: 'Font Awesome', label: 'home'),
  NerdFontCodepoint(codePoint: 0xE7A8, setName: 'Devicons', label: 'rust'),
  NerdFontCodepoint(
    codePoint: 0xF408,
    setName: 'Octicons',
    label: 'mark-github',
  ),
  NerdFontCodepoint(codePoint: 0xEA60, setName: 'Codicons', label: 'account'),
  NerdFontCodepoint(
    codePoint: 0xF0001,
    setName: 'Material Design',
    label: 'vector-square',
  ),
  NerdFontCodepoint(codePoint: 0xE30D, setName: 'Weather', label: 'day-sunny'),
  NerdFontCodepoint(codePoint: 0xE5FA, setName: 'Seti-UI', label: 'custom'),
];

/// Pinned Nerd Fonts FontPatcher metadata parsed from `tool/asset_sources.txt`.
final class NerdFontsSource {
  /// Creates a pinned Nerd Fonts source record.
  const NerdFontsSource({
    required this.version,
    required this.license,
    required this.homepage,
    required this.url,
    required this.sha256,
  });

  /// Parses the `# [nerd-fonts]` section from `tool/asset_sources.txt`.
  factory NerdFontsSource.parse(String content) {
    var inSection = false;
    Map<String, String>? meta;
    Map<String, String>? archive;

    for (final rawLine in content.split('\n')) {
      final line = rawLine.trim();
      if (line.isEmpty) continue;
      if (line.startsWith('# [')) {
        inSection = line == '# [nerd-fonts]';
        continue;
      }
      if (!inSection || line.startsWith('#')) continue;

      final tokens = line.split(RegExp(r'\s+'));
      final key = tokens.first;
      final fields = <String, String>{};
      for (final token in tokens.skip(1)) {
        final eq = token.indexOf('=');
        if (eq <= 0 || eq == token.length - 1) {
          throw FormatException('Malformed field "$token" in # [nerd-fonts].');
        }
        fields[token.substring(0, eq)] = token.substring(eq + 1);
      }

      if (key == 'nerd-fonts') {
        meta = fields;
      } else if (key == 'FontPatcher.zip') {
        archive = fields;
      }
    }

    if (meta == null || archive == null) {
      throw const FormatException(
        'Missing # [nerd-fonts] entries (nerd-fonts and FontPatcher.zip) in asset_sources.txt.',
      );
    }

    final version = meta['version'] ?? '';
    final license = meta['license'] ?? '';
    final homepage = meta['homepage'] ?? '';
    final url = archive['url'] ?? '';
    final sha256 = (archive['sha256'] ?? '').toLowerCase();

    if (version.isEmpty || license.isEmpty || homepage.isEmpty) {
      throw const FormatException(
        'Incomplete nerd-fonts metadata in # [nerd-fonts].',
      );
    }
    if (!url.startsWith('https://')) {
      throw FormatException('FontPatcher.zip url must use https: "$url".');
    }
    if (!isValidSha256(sha256)) {
      throw FormatException(
        'FontPatcher.zip sha256 must be 64 hex characters: "$sha256".',
      );
    }

    return NerdFontsSource(
      version: version,
      license: license,
      homepage: homepage,
      url: url,
      sha256: sha256,
    );
  }

  /// Pinned Nerd Fonts release version without leading `v` (e.g. `3.5.1`).
  final String version;

  /// SPDX license identifier (e.g. `MIT`).
  final String license;

  /// Project homepage URL.
  final String homepage;

  /// Download URL for `FontPatcher.zip`.
  final String url;

  /// Expected lowercase SHA-256 hex digest of `FontPatcher.zip`.
  final String sha256;
}

/// Returns whether [value] is a 64-character hexadecimal SHA-256 digest.
bool isValidSha256(String value) =>
    RegExp(r'^[0-9a-fA-F]{64}$').hasMatch(value);

/// Compares [actualHex] against [expectedHex] after validating both digests.
bool checksumMatches(String expectedHex, String actualHex) {
  if (!isValidSha256(expectedHex) || !isValidSha256(actualHex)) {
    return false;
  }
  return expectedHex.toLowerCase() == actualHex.toLowerCase();
}

/// Metrics and naming metadata extracted from a patched TTF via fonttools.
final class NerdFontInspection {
  /// Creates an inspection record for one TTF file.
  const NerdFontInspection({
    required this.fileName,
    required this.familyName,
    required this.subfamily,
    required this.fullName,
    required this.postScriptName,
    required this.preferredFamily,
    required this.isFixedPitch,
    required this.panoseFamilyType,
    required this.panoseProportion,
    required this.weightClass,
    required this.isItalic,
    required this.cellWidth,
    required this.glyphCount,
    required this.latinAdvances,
    required this.nonZeroGlyphWidths,
    required this.mappedCodepointWidths,
    required this.presentCodepoints,
  });

  /// Parses the JSON object emitted by the fonttools inspection script.
  factory NerdFontInspection.fromJson(Map<String, Object?> json) {
    final latinRaw = json['latinAdvances']! as Map<String, Object?>;
    final presentRaw = json['presentCodepoints']! as Map<String, Object?>;
    return NerdFontInspection(
      fileName: json['fileName']! as String,
      familyName: json['familyName']! as String,
      subfamily: json['subfamily']! as String,
      fullName: json['fullName']! as String,
      postScriptName: json['postScriptName']! as String,
      preferredFamily: json['preferredFamily']! as String,
      isFixedPitch: json['isFixedPitch']! as int,
      panoseFamilyType: json['panoseFamilyType']! as int,
      panoseProportion: json['panoseProportion']! as int,
      weightClass: json['weightClass']! as int,
      isItalic: json['isItalic']! as bool,
      cellWidth: json['cellWidth']! as int,
      glyphCount: json['glyphCount']! as int,
      latinAdvances: {
        for (final entry in latinRaw.entries)
          int.parse(entry.key): entry.value! as int,
      },
      nonZeroGlyphWidths: {
        for (final width in json['nonZeroGlyphWidths']! as List<Object?>)
          width! as int,
      },
      mappedCodepointWidths: {
        for (final width in json['mappedCodepointWidths']! as List<Object?>)
          width! as int,
      },
      presentCodepoints: {
        for (final entry in presentRaw.entries)
          int.parse(entry.key): entry.value! as String,
      },
    );
  }

  /// Basename of the inspected TTF file.
  final String fileName;

  /// Windows legacy family name (nameID 1, en-US).
  final String familyName;

  /// Subfamily name (nameID 2, en-US).
  final String subfamily;

  /// Full font name (nameID 4, en-US).
  final String fullName;

  /// PostScript name (nameID 6, en-US).
  final String postScriptName;

  /// OpenType preferred/typographic family name (nameID 16, en-US).
  final String preferredFamily;

  /// `post.isFixedPitch` flag (1 for monospace).
  final int isFixedPitch;

  /// `OS/2.panose.bFamilyType` (2 for Latin Text).
  final int panoseFamilyType;

  /// `OS/2.panose.bProportion` (9 for Monospaced).
  final int panoseProportion;

  /// `OS/2.usWeightClass`.
  final int weightClass;

  /// Whether italic bit is set in `OS/2.fsSelection`.
  final bool isItalic;

  /// Expected single-cell advance width (from ASCII `space` / `A`).
  final int cellWidth;

  /// Total glyph count in `maxp`.
  final int glyphCount;

  /// Advance widths for printable ASCII (`0x20`–`0x7E`).
  final Map<int, int> latinAdvances;

  /// All distinct positive advance widths across `hmtx`.
  final Set<int> nonZeroGlyphWidths;

  /// All distinct advance widths among glyphs mapped in `cmap`.
  final Set<int> mappedCodepointWidths;

  /// Required Nerd Font codepoints found in `cmap` (`codePoint -> glyphName`).
  final Map<int, String> presentCodepoints;
}

/// Validates a patched [NerdFontInspection] against [face] and its source ASCII
/// advance widths. Returns an empty list when all checks pass.
List<String> verifyNerdFontFace({
  required NerdFontFace face,
  required NerdFontInspection actual,
  required Map<int, int> sourceLatinAdvances,
}) {
  final errors = <String>[];

  if (actual.fileName != face.outputFileName) {
    errors.add(
      'filename mismatch: expected ${face.outputFileName}, got ${actual.fileName}',
    );
  }

  if (actual.preferredFamily != face.preferredFamily) {
    errors.add(
      'preferred family (nameID 16) mismatch: '
      'expected "${face.preferredFamily}", got "${actual.preferredFamily}"',
    );
  }

  if (actual.familyName != face.legacyFamily) {
    errors.add(
      'legacy family (nameID 1) mismatch: '
      'expected "${face.legacyFamily}", got "${actual.familyName}"',
    );
  }

  if (actual.familyName.length > 31) {
    errors.add(
      'legacy family (nameID 1) exceeds Windows 31-char limit: '
      '"${actual.familyName}" (${actual.familyName.length})',
    );
  }

  if (actual.preferredFamily == face.level.plainFamily ||
      actual.familyName == face.level.plainFamily) {
    errors.add(
      'patched family collides with plain family "${face.level.plainFamily}"',
    );
  }

  if (actual.subfamily != face.subfamily) {
    errors.add(
      'subfamily (nameID 2) mismatch: '
      'expected "${face.subfamily}", got "${actual.subfamily}"',
    );
  }

  if (actual.postScriptName != face.postScriptName) {
    errors.add(
      'PostScript name (nameID 6) mismatch: '
      'expected "${face.postScriptName}", got "${actual.postScriptName}"',
    );
  }

  if (actual.weightClass != face.style.weight) {
    errors.add(
      'OS/2 usWeightClass mismatch: '
      'expected ${face.style.weight}, got ${actual.weightClass}',
    );
  }

  if (actual.isItalic != face.style.isItalic) {
    errors.add(
      'OS/2 italic flag mismatch: '
      'expected ${face.style.isItalic}, got ${actual.isItalic}',
    );
  }

  if (actual.isFixedPitch != 1) {
    errors.add('post.isFixedPitch must be 1, got ${actual.isFixedPitch}');
  }

  if (actual.panoseFamilyType != 2 || actual.panoseProportion != 9) {
    errors.add(
      'OS/2 PANOSE must indicate monospaced Latin (2, 9), '
      'got (${actual.panoseFamilyType}, ${actual.panoseProportion})',
    );
  }

  if (sourceLatinAdvances.isEmpty) {
    errors.add('source Latin advance table is empty');
  } else {
    for (final entry in sourceLatinAdvances.entries) {
      final actualWidth = actual.latinAdvances[entry.key];
      if (actualWidth != entry.value) {
        final hex = entry.key.toRadixString(16).toUpperCase().padLeft(4, '0');
        errors.add(
          'Latin advance width changed for U+$hex: '
          'expected ${entry.value}, got $actualWidth',
        );
      }
    }
  }

  if (face.variant.isMono) {
    final badGlyphWidths =
        actual.nonZeroGlyphWidths.where((w) => w != actual.cellWidth).toList()
          ..sort();
    if (badGlyphWidths.isNotEmpty) {
      errors.add(
        'Mono variant has non-cell glyph widths: $badGlyphWidths '
        '(expected only ${actual.cellWidth})',
      );
    }

    final badMappedWidths =
        actual.mappedCodepointWidths
            .where((w) => w != actual.cellWidth)
            .toList()
          ..sort();
    if (badMappedWidths.isNotEmpty) {
      errors.add(
        'Mono variant has mapped codepoints not equal to cell width '
        '${actual.cellWidth}: $badMappedWidths',
      );
    }
  }

  for (final required in kRequiredNerdFontCodepoints) {
    final glyph = actual.presentCodepoints[required.codePoint];
    if (glyph == null || glyph.isEmpty || glyph == '.notdef') {
      errors.add(
        'missing required ${required.setName} glyph '
        '${required.hex} (${required.label})',
      );
    }
  }

  return errors;
}

/// Returns all faces to patch in deterministic level -> variant -> style order.
List<NerdFontFace> allNerdFontFaces({
  List<NerdFontLevel> levels = NerdFontLevel.values,
}) => [
  for (final level in levels)
    for (final variant in NerdFontVariant.values)
      for (final style in NerdFontStyle.values)
        NerdFontFace(level: level, variant: variant, style: style),
];

/// Archive filename for one roughness [level] and release [tag].
String nerdFontArchiveName(NerdFontLevel level, String tag) =>
    '${level.plainFamily}NerdFont-$tag.zip';

/// Sorted file list expected inside the zip archive for [level].
List<String> expectedArchiveEntries(NerdFontLevel level) => [
  'LICENSE-NERD-FONTS.txt',
  'OFL.txt',
  for (final variant in NerdFontVariant.values)
    for (final style in NerdFontStyle.values)
      NerdFontFace(level: level, variant: variant, style: style).outputFileName,
]..sort();

/// Builds the short license and provenance notice shipped alongside `OFL.txt`
/// in every SkribbleMono Nerd Font release archive.
String nerdFontsAttributionNote(NerdFontsSource source) =>
    '''
SkribbleMono Nerd Font — Patcher and Icon Licensing Notice
==========================================================

Base typeface
-------------
SkribbleMono (roughened from Recursive Mono Linear) is licensed under the
SIL Open Font License, Version 1.1. See OFL.txt in this archive.

Nerd Fonts patcher
------------------
These fonts were patched with the official Nerd Fonts FontPatcher
v${source.version} (${source.homepage}), distributed under the ${source.license} License.

Patcher archive: ${source.url}
Patcher SHA-256: ${source.sha256}

Permission is hereby granted under the MIT License for the Nerd Fonts patcher
and scripts (https://github.com/ryanoasis/nerd-fonts/blob/v${source.version}/LICENSE).

Patched glyph sets
------------------
The bundled terminal icon sets (Powerline, Font Awesome, Devicons, Octicons,
Codicons, Material Design Icons, Weather Icons, Seti-UI, Pomicons, Font Logos,
and IEC Power Symbols) are provided by Nerd Fonts under their respective open
licenses. See:
https://github.com/ryanoasis/nerd-fonts/blob/v${source.version}/src/glyphs/README.md
''';

/// Parsed CLI options for `bin/nerd_fonts.dart`.
final class NerdFontsOptions {
  /// Creates parsed CLI options.
  const NerdFontsOptions({
    required this.fontsDir,
    required this.outputDir,
    required this.sourcesPath,
    required this.tag,
    required this.levels,
    required this.jobs,
    required this.patcherZipPath,
    required this.keepFonts,
    required this.showHelp,
  });

  /// Parses [arguments] using [buildNerdFontsArgParser].
  factory NerdFontsOptions.parse(
    List<String> arguments, {
    int defaultJobs = 4,
  }) {
    final parser = buildNerdFontsArgParser(defaultJobs: defaultJobs);
    final results = parser.parse(arguments);

    final showHelp = results['help'] as bool;
    final tag = (results['tag'] as String).trim();
    if (!showHelp && tag.isEmpty) {
      throw const FormatException('Release tag must not be empty.');
    }

    final levelsRaw = (results['levels'] as String).trim();
    final levels = <NerdFontLevel>[];
    if (levelsRaw.isEmpty) {
      levels.addAll(NerdFontLevel.values);
    } else {
      final seen = <NerdFontLevel>{};
      for (final raw in levelsRaw.split(',')) {
        final part = raw.trim();
        if (part.isEmpty) continue;
        final level = NerdFontLevel.parse(part);
        if (seen.add(level)) levels.add(level);
      }
    }
    if (levels.isEmpty) {
      throw const FormatException('Select at least one roughness level.');
    }

    final jobsRaw = results['jobs'] as String;
    final jobs = int.tryParse(jobsRaw);
    if (jobs == null || jobs < 1 || jobs > 32) {
      throw FormatException(
        'Jobs must be an integer between 1 and 32 (got "$jobsRaw").',
      );
    }

    final patcherZipRaw = (results['patcher-zip'] as String?)?.trim();
    return NerdFontsOptions(
      fontsDir: results['fonts-dir'] as String,
      outputDir: results['output'] as String,
      sourcesPath: results['sources'] as String,
      tag: tag,
      levels: levels,
      jobs: jobs,
      patcherZipPath: patcherZipRaw == null || patcherZipRaw.isEmpty
          ? null
          : patcherZipRaw,
      keepFonts: results['keep-fonts'] as bool,
      showHelp: showHelp,
    );
  }

  /// Directory containing `SkribbleMono{Level}-{Style}.ttf` and `OFL.txt`.
  final String fontsDir;

  /// Output directory for the generated zip archives.
  final String outputDir;

  /// Path to `tool/asset_sources.txt`.
  final String sourcesPath;

  /// Release tag used in output zip filenames (`<stem>-<tag>.zip`).
  final String tag;

  /// Roughness levels to build.
  final List<NerdFontLevel> levels;

  /// Maximum concurrent FontForge patcher processes.
  final int jobs;

  /// Optional path to a pre-downloaded `FontPatcher.zip` (still SHA-256 checked).
  final String? patcherZipPath;

  /// Whether to copy the verified patched TTFs beside the zip archives.
  final bool keepFonts;

  /// Whether `--help` was requested.
  final bool showHelp;
}

/// Builds the [ArgParser] for `bin/nerd_fonts.dart`.
ArgParser buildNerdFontsArgParser({int defaultJobs = 4}) => ArgParser()
  ..addOption(
    'fonts-dir',
    help: 'Directory with SkribbleMono TTFs and OFL.txt.',
    defaultsTo: 'packages/skribble_font_recursive/lib/fonts',
  )
  ..addOption(
    'output',
    abbr: 'o',
    help: 'Directory where Nerd Font zip archives are written.',
    defaultsTo: 'build/nerd-fonts',
  )
  ..addOption(
    'sources',
    help: 'Path to tool/asset_sources.txt containing # [nerd-fonts].',
    defaultsTo: 'tool/asset_sources.txt',
  )
  ..addOption(
    'tag',
    help: 'Release tag appended to zip filenames (e.g. v0.5.2).',
    defaultsTo: 'dev',
  )
  ..addOption(
    'levels',
    help: 'Comma-separated roughness levels (gentle,playful,expressive).',
    defaultsTo: 'gentle,playful,expressive',
  )
  ..addOption(
    'jobs',
    abbr: 'j',
    help: 'Maximum concurrent FontForge processes (1–32).',
    defaultsTo: defaultJobs.clamp(1, 4).toString(),
  )
  ..addOption(
    'patcher-zip',
    help: 'Optional local FontPatcher.zip path (still verified by SHA-256).',
  )
  ..addFlag(
    'keep-fonts',
    negatable: false,
    help: 'Also copy verified patched TTFs into <output>/fonts/.',
  )
  ..addFlag(
    'help',
    abbr: 'h',
    negatable: false,
    help: 'Show usage information.',
  );
