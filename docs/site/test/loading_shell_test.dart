import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The pre-boot shell is plain HTML, so it needs its own guard: nothing else
/// in the docs suite would notice if the mark, the status line, or the
/// handover were dropped.
void main() {
  final shell = File('web/index.html').readAsStringSync();

  test('sketches the brand mark on paper', () {
    // Six inked outlines over a marker face and two cheeks.
    expect(RegExp('<path d="M ').allMatches(shell).length, 9);
    expect(shell, contains('<g class="ink"'));
    expect(shell, contains('<g class="wash">'));
    expect(
      shell,
      contains('<title>skribble — make something delightful</title>'),
    );
    expect(shell, contains('Getting the pens ready…'));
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
