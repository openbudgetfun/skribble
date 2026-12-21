import 'dart:convert';
import 'dart:io';

import 'package:args/args.dart';
import 'package:path/path.dart' as p;
import 'package:skribble_font_roughen/src/nerd_fonts.dart';

// CLI entry point: stdout/stderr messages are the user interface.
// ignore_for_file: avoid_print

/// Builds, verifies, and packages the SkribbleMono Nerd Font release archives.
///
/// Downloads and SHA-256-verifies the official Nerd Fonts FontPatcher pinned in
/// `tool/asset_sources.txt`, patches the 12 `SkribbleMono` faces into both the
/// standard Nerd Font and `--mono` Nerd Font Mono variants (24 faces total),
/// ensures `post.isFixedPitch` is preserved, verifies glyph sets and advance
/// widths with `fonttools`, and writes three release zip archives:
///
/// - `SkribbleMonoGentleNerdFont-<tag>.zip`
/// - `SkribbleMonoPlayfulNerdFont-<tag>.zip`
/// - `SkribbleMonoExpressiveNerdFont-<tag>.zip`
Future<void> main(List<String> arguments) async {
  final defaultJobs = Platform.numberOfProcessors.clamp(1, 4);
  final parser = buildNerdFontsArgParser(defaultJobs: defaultJobs);
  late final NerdFontsOptions options;

  try {
    options = NerdFontsOptions.parse(arguments, defaultJobs: defaultJobs);
  } on FormatException catch (error) {
    stderr.writeln('Error: ${error.message}');
    _printUsage(parser);
    exitCode = 2;
    return;
  }

  if (options.showHelp) {
    _printUsage(parser);
    return;
  }

  try {
    await _run(options);
  } on Object catch (error) {
    stderr.writeln('Error: $error');
    exitCode = 1;
  }
}

void _printUsage(ArgParser parser) {
  print('SkribbleMono Nerd Font Builder');
  print('==============================');
  print('');
  print(
    'Usage: dart run packages/skribble_font_roughen/bin/nerd_fonts.dart [options]',
  );
  print('');
  print(parser.usage);
}

Future<void> _run(NerdFontsOptions options) async {
  final sourcesFile = File(options.sourcesPath);
  if (!sourcesFile.existsSync()) {
    throw StateError(
      'Asset sources registry not found: ${options.sourcesPath}',
    );
  }
  final source = NerdFontsSource.parse(await sourcesFile.readAsString());

  final fontsDir = Directory(options.fontsDir);
  if (!fontsDir.existsSync()) {
    throw StateError('Fonts directory not found: ${options.fontsDir}');
  }
  final oflFile = File(p.join(fontsDir.path, 'OFL.txt'));
  if (!oflFile.existsSync()) {
    throw StateError('Expected ${oflFile.path} next to SkribbleMono fonts.');
  }

  final faces = allNerdFontFaces(levels: options.levels);
  for (final face in faces) {
    final input = File(p.join(fontsDir.path, face.sourceFileName));
    if (!input.existsSync()) {
      throw StateError('Missing input font: ${input.path}');
    }
  }

  final scratch = await Directory.systemTemp.createTemp('skribble-nerd-fonts-');
  try {
    final patcherZip = File(p.join(scratch.path, 'FontPatcher.zip'));
    if (options.patcherZipPath != null) {
      final supplied = File(options.patcherZipPath!);
      if (!supplied.existsSync()) {
        throw StateError('Supplied --patcher-zip not found: ${supplied.path}');
      }
      print('Using local FontPatcher archive: ${supplied.path}');
      await supplied.copy(patcherZip.path);
    } else {
      print(
        'Downloading Nerd Fonts FontPatcher v${source.version} from ${source.url}...',
      );
      await _downloadFile(Uri.parse(source.url), patcherZip);
    }

    final actualSha = await _sha256File(patcherZip.path);
    if (!checksumMatches(source.sha256, actualSha)) {
      throw StateError(
        'FontPatcher.zip SHA-256 mismatch!\n'
        '  expected: ${source.sha256}\n'
        '  actual:   $actualSha\n'
        'Update tool/asset_sources.txt if you intended to bump Nerd Fonts.',
      );
    }
    print('Verified FontPatcher.zip SHA-256: $actualSha');

    final patcherDir = Directory(p.join(scratch.path, 'patcher'));
    await patcherDir.create(recursive: true);
    await _extractZip(patcherZip.path, patcherDir.path);
    final patcherScript = p.join(patcherDir.path, 'font-patcher');
    if (!File(patcherScript).existsSync()) {
      throw StateError('font-patcher script missing after extraction.');
    }

    // Read Latin advance widths from the 12 source faces once.
    final sourceLatinByFile = <String, Map<int, int>>{};
    final uniqueSourceNames = {for (final face in faces) face.sourceFileName};
    for (final name in uniqueSourceNames) {
      sourceLatinByFile[name] = await _readLatinAdvances(
        p.join(fontsDir.path, name),
      );
    }

    final patchedRoot = Directory(p.join(scratch.path, 'patched'));
    await patchedRoot.create(recursive: true);

    print(
      'Patching ${faces.length} faces across ${options.levels.length} '
      'level(s) with ${options.jobs} worker(s)...',
    );
    final patchedPaths = <NerdFontFace, String>{};
    await _runPool<NerdFontFace>(
      items: faces,
      concurrency: options.jobs,
      worker: (face) async {
        final faceDir = Directory(
          p.join(
            patchedRoot.path,
            '${face.level.name}-${face.variant.name}-${face.style.name}',
          ),
        );
        await faceDir.create(recursive: true);

        final inputPath = p.join(fontsDir.path, face.sourceFileName);
        final args = face.patcherArguments(
          patcherScript: patcherScript,
          outputDir: faceDir.path,
          inputPath: inputPath,
        );
        final result = await Process.run('fontforge', args);
        if (result.exitCode != 0) {
          throw ProcessException(
            'fontforge',
            args,
            '${result.stdout}\n${result.stderr}',
            result.exitCode,
          );
        }

        final generated = faceDir
            .listSync()
            .whereType<File>()
            .where((f) => f.path.endsWith('.ttf'))
            .toList();
        if (generated.length != 1) {
          throw StateError(
            'Expected 1 TTF from font-patcher for ${face.outputFileName}, '
            'found ${generated.length}: ${generated.map((f) => f.path).toList()}',
          );
        }

        final outputPath = p.join(faceDir.path, face.outputFileName);
        if (p.basename(generated.single.path) != face.outputFileName) {
          throw StateError(
            'Unexpected output filename from font-patcher: '
            'expected ${face.outputFileName}, got ${p.basename(generated.single.path)}',
          );
        }

        await _ensureFixedPitch(outputPath);
        patchedPaths[face] = outputPath;
        print('  patched ${face.outputFileName}');
      },
    );

    print('');
    print('Verifying ${faces.length} patched faces with fonttools...');
    final failures = <String>[];
    for (final face in faces) {
      final path = patchedPaths[face]!;
      final inspection = await _inspectPatchedFont(path);
      final faceErrors = verifyNerdFontFace(
        face: face,
        actual: inspection,
        sourceLatinAdvances: sourceLatinByFile[face.sourceFileName]!,
      );
      if (faceErrors.isNotEmpty) {
        for (final err in faceErrors) {
          failures.add('${face.outputFileName}: $err');
        }
        stderr.writeln(
          '  FAIL ${face.outputFileName}: ${faceErrors.join('; ')}',
        );
      } else {
        final codepointsSummary = kRequiredNerdFontCodepoints
            .map(
              (cp) => '${cp.hex}=${inspection.presentCodepoints[cp.codePoint]}',
            )
            .join(', ');
        print(
          '  OK   ${face.outputFileName} | '
          'family="${inspection.preferredFamily}" '
          '(GDI="${inspection.familyName}") | '
          'fixedPitch=${inspection.isFixedPitch} | '
          'cell=${inspection.cellWidth} | '
          'glyphs=${inspection.glyphCount} | '
          'codepoints: [$codepointsSummary]',
        );
      }
    }

    if (failures.isNotEmpty) {
      throw StateError(
        'Verification failed with ${failures.length} error(s):\n'
        '${failures.map((f) => '  - $f').join('\n')}',
      );
    }

    final outputDir = Directory(options.outputDir);
    await outputDir.create(recursive: true);

    final licenseNoticeFile = File(
      p.join(scratch.path, 'LICENSE-NERD-FONTS.txt'),
    );
    await licenseNoticeFile.writeAsString(nerdFontsAttributionNote(source));

    if (options.keepFonts) {
      final keptDir = Directory(p.join(outputDir.path, 'fonts'));
      await keptDir.create(recursive: true);
      for (final face in faces) {
        await File(patchedPaths[face]!)
            .copy(p.join(keptDir.path, face.outputFileName));
      }
    }

    print('');
    print('Packaging release archives in ${outputDir.path}...');
    for (final level in options.levels) {
      final levelFaces = faces.where((f) => f.level == level).toList();
      final archiveName = nerdFontArchiveName(level, options.tag);
      final archivePath = p.join(outputDir.path, archiveName);
      final filesToZip = <String>[
        for (final face in levelFaces) patchedPaths[face]!,
        oflFile.path,
        licenseNoticeFile.path,
      ];
      await _writeZip(archivePath, filesToZip);
      final sizeBytes = await File(archivePath).length();
      final sizeMiB = (sizeBytes / (1024 * 1024)).toStringAsFixed(2);
      print(
        '  wrote $archiveName '
        '(${levelFaces.length} faces + 2 license files, $sizeMiB MiB)',
      );
    }
  } finally {
    await scratch.delete(recursive: true);
  }
}

Future<void> _downloadFile(Uri uri, File destination) async {
  final client = HttpClient();
  try {
    final request = await client.getUrl(uri);
    final response = await request.close();
    if (response.statusCode != HttpStatus.ok) {
      throw HttpException(
        'Download failed with HTTP ${response.statusCode}',
        uri: uri,
      );
    }
    final sink = destination.openWrite();
    await response.pipe(sink);
  } finally {
    client.close(force: true);
  }
}

Future<String> _sha256File(String filePath) async {
  const script =
      'import hashlib, sys; '
      'h = hashlib.sha256(); '
      'f = open(sys.argv[1], "rb"); '
      '[h.update(chunk) for chunk in iter(lambda: f.read(65536), b"")]; '
      'f.close(); '
      'print(h.hexdigest())';
  final result = await Process.run('python3', ['-c', script, filePath]);
  if (result.exitCode != 0) {
    throw ProcessException(
      'python3',
      ['-c', '<sha256>', filePath],
      result.stderr.toString(),
      result.exitCode,
    );
  }
  return result.stdout.toString().trim().toLowerCase();
}

Future<void> _extractZip(String zipPath, String destinationDir) async {
  final result = await Process.run('python3', [
    '-m',
    'zipfile',
    '-e',
    zipPath,
    destinationDir,
  ]);
  if (result.exitCode != 0) {
    throw ProcessException(
      'python3',
      ['-m', 'zipfile', '-e', zipPath, destinationDir],
      '${result.stdout}\n${result.stderr}',
      result.exitCode,
    );
  }
}

Future<void> _writeZip(String archivePath, List<String> filePaths) async {
  const script = '''
import os, sys, zipfile

archive_path = sys.argv[1]
inputs = sorted(sys.argv[2:], key=lambda path: os.path.basename(path))
if os.path.exists(archive_path):
    os.remove(archive_path)

with zipfile.ZipFile(archive_path, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=9) as zf:
    for path in inputs:
        info = zipfile.ZipInfo(os.path.basename(path), date_time=(2026, 1, 1, 0, 0, 0))
        info.compress_type = zipfile.ZIP_DEFLATED
        info.external_attr = 0o644 << 16
        with open(path, "rb") as fh:
            zf.writestr(info, fh.read())
''';
  final result = await Process.run('python3', [
    '-c',
    script,
    archivePath,
    ...filePaths,
  ]);
  if (result.exitCode != 0) {
    throw ProcessException(
      'python3',
      ['-c', '<write_zip>', archivePath],
      '${result.stdout}\n${result.stderr}',
      result.exitCode,
    );
  }
}

Future<void> _ensureFixedPitch(String ttfPath) async {
  const script = '''
import sys
from fontTools.ttLib import TTFont

path = sys.argv[1]
font = TTFont(path)
changed = False
if font["post"].isFixedPitch != 1:
    font["post"].isFixedPitch = 1
    changed = True
if font["OS/2"].panose.bFamilyType != 2:
    font["OS/2"].panose.bFamilyType = 2
    changed = True
if font["OS/2"].panose.bProportion != 9:
    font["OS/2"].panose.bProportion = 9
    changed = True
if changed:
    font.save(path)
''';
  final result = await Process.run('python3', ['-c', script, ttfPath]);
  if (result.exitCode != 0) {
    throw ProcessException(
      'python3',
      ['-c', '<ensure_fixed_pitch>', ttfPath],
      '${result.stdout}\n${result.stderr}',
      result.exitCode,
    );
  }
}

Future<Map<int, int>> _readLatinAdvances(String ttfPath) async {
  const script = '''
import json, sys
from fontTools.ttLib import TTFont

font = TTFont(sys.argv[1])
cmap = font.getBestCmap() or {}
hmtx = font["hmtx"].metrics
advances = {}
for cp in range(0x20, 0x7F):
    glyph = cmap.get(cp)
    if glyph is not None:
        advances[str(cp)] = hmtx[glyph][0]
print(json.dumps(advances))
''';
  final result = await Process.run('python3', ['-c', script, ttfPath]);
  if (result.exitCode != 0) {
    throw ProcessException(
      'python3',
      ['-c', '<read_latin_advances>', ttfPath],
      '${result.stdout}\n${result.stderr}',
      result.exitCode,
    );
  }
  final decoded = jsonDecode(result.stdout.toString()) as Map<String, Object?>;
  return {
    for (final entry in decoded.entries)
      int.parse(entry.key): entry.value! as int,
  };
}

Future<NerdFontInspection> _inspectPatchedFont(String ttfPath) async {
  final requiredCodes = kRequiredNerdFontCodepoints
      .map((c) => c.codePoint)
      .join(',');
  const script = '''
import json, os, sys
from fontTools.ttLib import TTFont

path = sys.argv[1]
required = [int(x) for x in sys.argv[2].split(",") if x]
font = TTFont(path)
cmap = font.getBestCmap() or {}
hmtx = font["hmtx"].metrics

def get_name(name_id):
    rec = font["name"].getName(name_id, 3, 1, 0x409)
    if rec is None:
        rec = font["name"].getName(name_id, 1, 0, 0)
    return rec.toUnicode() if rec is not None else ""

latin_advances = {}
for cp in range(0x20, 0x7F):
    glyph = cmap.get(cp)
    if glyph is not None:
        latin_advances[str(cp)] = hmtx[glyph][0]

present = {}
for cp in required:
    glyph = cmap.get(cp)
    if glyph is not None:
        present[str(cp)] = glyph

non_zero_widths = sorted({w for _, (w, _) in hmtx.items() if w > 0})
mapped_widths = sorted({hmtx[g][0] for g in cmap.values() if g in hmtx})
space_glyph = cmap.get(0x20)
cell_width = hmtx[space_glyph][0] if space_glyph in hmtx else 0

payload = {
    "fileName": os.path.basename(path),
    "familyName": get_name(1),
    "subfamily": get_name(2),
    "fullName": get_name(4),
    "postScriptName": get_name(6),
    "preferredFamily": get_name(16) or get_name(1),
    "isFixedPitch": int(font["post"].isFixedPitch),
    "panoseFamilyType": int(font["OS/2"].panose.bFamilyType),
    "panoseProportion": int(font["OS/2"].panose.bProportion),
    "weightClass": int(font["OS/2"].usWeightClass),
    "isItalic": bool(font["OS/2"].fsSelection & 1),
    "cellWidth": int(cell_width),
    "glyphCount": int(font["maxp"].numGlyphs),
    "latinAdvances": latin_advances,
    "nonZeroGlyphWidths": non_zero_widths,
    "mappedCodepointWidths": mapped_widths,
    "presentCodepoints": present,
}
print(json.dumps(payload))
''';
  final result = await Process.run('python3', [
    '-c',
    script,
    ttfPath,
    requiredCodes,
  ]);
  if (result.exitCode != 0) {
    throw ProcessException(
      'python3',
      ['-c', '<inspect_patched_font>', ttfPath],
      '${result.stdout}\n${result.stderr}',
      result.exitCode,
    );
  }
  final decoded = jsonDecode(result.stdout.toString()) as Map<String, Object?>;
  return NerdFontInspection.fromJson(decoded);
}

Future<void> _runPool<T>({
  required List<T> items,
  required int concurrency,
  required Future<void> Function(T item) worker,
}) async {
  var nextIndex = 0;
  final activeCount = concurrency < items.length ? concurrency : items.length;
  Future<void> runWorker() async {
    while (true) {
      final index = nextIndex;
      if (index >= items.length) return;
      nextIndex++;
      await worker(items[index]);
    }
  }

  await Future.wait([for (var i = 0; i < activeCount; i++) runWorker()]);
}
