import 'dart:io';
import 'dart:ui' show Color;

import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';

String _hex(Color color) =>
    '#${color.toARGB32().toRadixString(16).substring(2)}';

/// The pre-boot shell is plain HTML, so it needs its own guard: nothing else
/// in the docs suite would notice if the mark, the status line, or the
/// handover were dropped.
void main() {
  final shell = File('web/index.html').readAsStringSync();

  test('sketches the brand mark on paper', () {
    // Six inked outlines over a marker face and two cheeks.
    expect(RegExp('<path d="M ').allMatches(shell).length, 9);
    expect(shell, contains('<svg class="lawn"'));
    expect(shell, contains('<g class="ink"'));
    expect(shell, contains('<g class="wash">'));
    expect(
      shell,
      contains('<title>skribble — make something delightful</title>'),
    );
    expect(shell, contains('Getting the pens ready…'));
  });

  test('follows the device between day and night', () {
    final night = shell.substring(
      shell.indexOf('@media (prefers-color-scheme: dark)'),
    );
    for (final (name, day, dark) in [
      ('--paper', WiredPalette.paper, WiredPalette.night),
      ('--ink', WiredPalette.ink, WiredPalette.paper),
      ('--quiet-ink', WiredPalette.mutedInk, WiredPalette.mutedPaper),
      ('--mark-face', WiredPalette.sunshine, WiredPalette.nightFace),
    ]) {
      expect(shell, contains('$name: ${_hex(day)};'));
      expect(night, contains('$name: ${_hex(dark)};'));
    }
    expect(shell, contains('content="light dark"'));
    // The browser's own bar takes the page's colour.
    for (final (scheme, paper) in [
      ('light', WiredPalette.paper),
      ('dark', WiredPalette.night),
    ]) {
      expect(
        shell,
        contains(
          '<meta name="theme-color" content="${_hex(paper)}" '
          'media="(prefers-color-scheme: $scheme)">',
        ),
      );
    }
  });

  test('brings the sun up by day and the moon up at night', () {
    expect(shell, contains('class="air cloud by-day"'));
    expect(shell, contains('class="air star by-night"'));
    final dawn = shell.substring(shell.indexOf('<g class="dawn">'));
    expect(
      dawn.indexOf('<g class="by-day">'),
      lessThan(dawn.indexOf('<g class="by-night">')),
    );
    expect(shell, contains('@keyframes rise'));
    // Without motion it is already up.
    final still = shell.substring(
      shell.indexOf('@media (prefers-reduced-motion: reduce)'),
      shell.indexOf('</style>\n  <!-- /skribble loading screen'),
    );
    expect(still, contains('#loading .dawn'));
    expect(still, contains('#loading .air'));
  });

  test('letters its first frame without waiting for a font file', () {
    final head = shell.substring(0, shell.indexOf('<body'));
    expect(head, contains('new FontFace("SkribbleNoto"'));
    expect(head, contains('font-family:"SkribbleNoto Fallback"'));
    expect(shell, contains('"SkribbleNoto", "SkribbleNoto Fallback"'));
    expect(shell, isNot(contains('SkribbleNoto-Regular.ttf')));
  });

  test('fades out on the first Flutter frame', () {
    expect(shell, contains("addEventListener('flutter-first-frame'"));
    expect(shell, contains('is-done'));
  });

  test('keeps a reduced-motion pose and a late-wait hint', () {
    expect(shell, contains('prefers-reduced-motion'));
    expect(shell, contains('Still fetching the ink…'));
  });

  test('hands browser Find to the canvas documentation', () {
    expect(shell, contains("document.addEventListener('keydown'"));
    expect(shell, contains('event.metaKey || event.ctrlKey'));
    expect(shell, contains('event.preventDefault()'));
  });
}
