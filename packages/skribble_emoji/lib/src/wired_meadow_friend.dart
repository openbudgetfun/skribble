// The strings here are SVG path data, split only to fit the line.
// ignore_for_file: missing_whitespace_between_adjacent_strings

import 'package:flutter/widgets.dart';
import 'package:skribble/skribble.dart';

import 'package:skribble_emoji/src/emoji_art.dart';
import 'package:skribble_emoji/src/emoji_palette.dart';
import 'package:skribble_emoji/src/generated/emoji_art.g.dart';
import 'package:skribble_emoji/src/wired_emoji.dart';

/// Who stands in a [WiredMeadow], drawn by [WiredMeadowFriend].
enum MeadowFriend {
  /// A white rabbit, sitting up.
  rabbit(
    EmojiArt([
      EmojiShape(
        'M29.34 28.8C29.34 27.31 30.55 26.1 32.04 26.1C33.53 26.1 34.74 27.31'
        ' 34.74 28.8C34.74 30.29 33.53 31.5 32.04 31.5C30.55 31.5 29.34 30.29'
        ' 29.34 28.8Z',
        fill: EmojiPaint.white,
        stroke: EmojiPaint.ink,
        width: 0.68,
      ),
      EmojiShape(
        'M12.96 34.92C10.08 30.24 12.24 22.32 18 20.16C25.2 17.64 31.68 22.32'
        ' 31.68 29.52C31.68 32.76 30.24 34.92 27.36 34.92Z',
        fill: EmojiPaint.white,
        stroke: EmojiPaint.ink,
        width: 0.68,
      ),
      EmojiShape(
        'M21.24 34.56C18 30.24 21.6 25.2 25.92 26.64C28.8 27.72 29.88 30.6 29'
        '.16 33.12',
        stroke: EmojiPaint.ink,
        width: 0.68,
      ),
      EmojiShape(
        'M15.12 34.92C14.4 32.4 15.48 30.96 17.64 31.32C19.44 31.68 19.8 33.4'
        '8 19.44 34.92',
        fill: EmojiPaint.white,
        stroke: EmojiPaint.ink,
        width: 0.68,
      ),
      EmojiShape(
        'M15.12 11.52C14.4 5.76 16.2 1.08 18.72 1.44C21.6 2.16 20.16 8.64 17.'
        '64 12.6Z',
        fill: EmojiPaint.white,
        stroke: EmojiPaint.ink,
        width: 0.68,
      ),
      EmojiShape(
        'M16.56 10.08C16.56 6.48 17.64 3.96 18.72 4.32C19.44 5.04 18.36 8.28 '
        '17.28 10.8Z',
        fill: EmojiPaint.pink,
      ),
      EmojiShape(
        'M10.08 11.52C6.48 7.2 5.76 1.8 8.28 1.08C11.16 0.36 13.32 5.76 13.68'
        ' 11.16Z',
        fill: EmojiPaint.white,
        stroke: EmojiPaint.ink,
        width: 0.68,
      ),
      EmojiShape(
        'M11.16 10.08C9 7.2 7.92 3.96 9 3.6C10.44 3.24 11.88 6.84 12.24 10.08'
        'Z',
        fill: EmojiPaint.pink,
      ),
      EmojiShape(
        'M6.48 16.92C6.48 12.6 9.72 10.44 13.68 10.44C17.64 10.44 20.16 13.32'
        ' 19.8 16.92C19.44 20.88 16.56 22.68 12.96 22.68C9.36 22.68 6.48 20.5'
        '2 6.48 16.92Z',
        fill: EmojiPaint.white,
        stroke: EmojiPaint.ink,
        width: 0.68,
      ),
      EmojiShape(
        'M7.49 19.08C7.49 18.51 8.16 18.05 9 18.05C9.84 18.05 10.51 18.51 10.'
        '51 19.08C10.51 19.65 9.84 20.11 9 20.11C8.16 20.11 7.49 19.65 7.49 1'
        '9.08Z',
        fill: EmojiPaint.pink,
      ),
      EmojiShape(
        'M15.41 19.44C15.41 18.87 16.08 18.41 16.92 18.41C17.76 18.41 18.43 1'
        '8.87 18.43 19.44C18.43 20.01 17.76 20.47 16.92 20.47C16.08 20.47 15.'
        '41 20.01 15.41 19.44Z',
        fill: EmojiPaint.pink,
      ),
      EmojiShape(
        'M9.76 16.2C9.76 15.73 10.06 15.34 10.44 15.34C10.82 15.34 11.12 15.7'
        '3 11.12 16.2C11.12 16.67 10.82 17.05 10.44 17.05C10.06 17.05 9.76 16'
        '.67 9.76 16.2Z',
        fill: EmojiPaint.ink,
      ),
      EmojiShape(
        'M14.8 16.56C14.8 16.09 15.1 15.71 15.48 15.71C15.86 15.71 16.16 16.0'
        '9 16.16 16.56C16.16 17.03 15.86 17.41 15.48 17.41C15.1 17.41 14.8 17'
        '.03 14.8 16.56Z',
        fill: EmojiPaint.ink,
      ),
      EmojiShape(
        'M12.24 17.82C12.6 18.36 12.96 18.36 13.32 17.82',
        stroke: EmojiPaint.ink,
        width: 0.72,
      ),
      EmojiShape(
        'M12.6 18C12.6 19.08 11.52 19.8 10.8 19.44M12.6 18C12.6 19.08 13.68 1'
        '9.8 14.4 19.44',
        stroke: EmojiPaint.ink,
        width: 0.58,
      ),
    ]),
  ),

  /// A snail under a grape shell.
  snail(
    EmojiArt([
      EmojiShape(
        'M6.48 19.44C5.4 16.92 4.32 15.48 3.24 14.04M9.72 19.08C10.08 16.56 1'
        '0.8 15.12 12.24 13.68',
        stroke: EmojiPaint.black,
        width: 0.68,
      ),
      EmojiShape(
        'M2.3 13.68C2.3 13.04 2.72 12.53 3.24 12.53C3.76 12.53 4.18 13.04 4.1'
        '8 13.68C4.18 14.32 3.76 14.83 3.24 14.83C2.72 14.83 2.3 14.32 2.3 13'
        '.68Z',
        fill: EmojiPaint.black,
      ),
      EmojiShape(
        'M11.48 13.32C11.48 12.68 11.9 12.17 12.42 12.17C12.94 12.17 13.36 12'
        '.68 13.36 13.32C13.36 13.96 12.94 14.47 12.42 14.47C11.9 14.47 11.48'
        ' 13.96 11.48 13.32Z',
        fill: EmojiPaint.black,
      ),
      EmojiShape(
        'M2.88 34.92C1.44 30.24 2.52 21.6 5.4 19.44C7.92 17.64 11.16 19.08 11'
        '.52 22.32C11.88 25.92 11.52 28.44 15.12 29.52L29.52 30.24C33.12 30.6'
        ' 34.92 32.76 35.28 34.92Z',
        fill: EmojiPaint.orange,
        stroke: EmojiPaint.ink,
        width: 0.68,
      ),
      EmojiShape(
        'M11.16 20.88C11.16 14.76 15.84 10.44 21.6 10.44C28.08 10.44 32.04 15'
        '.12 31.68 20.88C31.32 27 27 30.96 21.24 30.96C15.48 30.96 11.16 27 1'
        '1.16 20.88Z',
        fill: EmojiPaint.purple,
        stroke: EmojiPaint.ink,
        width: 0.68,
      ),
      EmojiShape(
        'M22.32 28.44C17.28 28.8 14.4 25.2 14.76 20.88C15.12 16.92 18.36 14.4'
        ' 21.96 14.76C25.56 15.12 27.72 18 27.36 21.24C27 24.12 24.48 25.92 2'
        '1.96 25.56C19.44 25.2 18 23.04 18.36 20.88C18.72 19.08 20.52 18 21.9'
        '6 18.72C23.4 19.44 23.76 20.88 22.68 21.96',
        stroke: EmojiPaint.ink,
        width: 0.68,
      ),
      EmojiShape(
        'M7.27 25.56C7.27 25.05 7.88 24.63 8.64 24.63C9.4 24.63 10.01 25.05 1'
        '0.01 25.56C10.01 26.07 9.4 26.49 8.64 26.49C7.88 26.49 7.27 26.07 7.'
        '27 25.56Z',
        fill: EmojiPaint.pink,
      ),
      EmojiShape(
        'M4.32 24.48C5.04 25.56 6.48 25.56 7.2 24.48',
        stroke: EmojiPaint.ink,
        width: 0.61,
      ),
      EmojiShape(
        'M4.07 22.32C4.07 21.9 4.34 21.55 4.68 21.55C5.02 21.55 5.29 21.9 5.2'
        '9 22.32C5.29 22.74 5.02 23.09 4.68 23.09C4.34 23.09 4.07 22.74 4.07 '
        '22.32Z',
        fill: EmojiPaint.ink,
      ),
      EmojiShape(
        'M7.31 21.96C7.31 21.54 7.58 21.2 7.92 21.2C8.26 21.2 8.53 21.54 8.53'
        ' 21.96C8.53 22.38 8.26 22.72 7.92 22.72C7.58 22.72 7.31 22.38 7.31 2'
        '1.96Z',
        fill: EmojiPaint.ink,
      ),
    ]),
  ),

  /// A hedgehog out for a walk.
  hedgehog(
    EmojiArt([
      EmojiShape(
        'M12.24 33.84C10.8 35.28 13.68 35.64 15.12 34.2M23.76 34.2C23.04 35.6'
        '4 26.28 35.64 27.36 33.84',
        stroke: EmojiPaint.ink,
        width: 0.68,
      ),
      EmojiShape(
        'M10.8 31.68L8.28 28.8L10.44 27.36L7.92 23.76L11.16 23.04L9.36 19.08L'
        '12.96 19.08L12.24 15.12L15.84 16.2L16.56 12.24L19.44 14.76L21.6 11.5'
        '2L23.4 15.12L26.64 13.32L27 17.28L30.6 16.92L29.52 20.52L33.12 21.6L'
        '30.96 24.48L34.2 26.64L31.32 28.8L33.48 31.68L30.24 33.12C25.2 34.92'
        ' 15.84 34.92 10.8 31.68Z',
        fill: EmojiPaint.purple,
        stroke: EmojiPaint.ink,
        width: 0.68,
      ),
      EmojiShape(
        'M18 20.16L19.44 22.32M23.04 19.44L23.76 21.96M27.36 22.32L27.36 24.8'
        '4M20.88 25.92L22.32 28.08M25.92 28.08L26.64 30.24M30.24 26.64L29.88 '
        '28.8',
        stroke: EmojiPaint.ink,
        width: 0.61,
      ),
      EmojiShape(
        'M2.16 28.8C3.6 27 5.76 25.92 7.2 23.76C9.36 20.52 14.4 19.8 16.56 22'
        '.68C19.44 26.64 18 33.12 12.96 33.84C8.64 34.56 4.32 32.4 2.16 30.24'
        'C1.44 29.88 1.44 29.16 2.16 28.8Z',
        fill: EmojiPaint.cream,
        stroke: EmojiPaint.ink,
        width: 0.68,
      ),
      EmojiShape(
        'M12.96 21.6C12.96 19.08 16.2 18.36 17.28 20.52C18.36 22.68 16.2 24.4'
        '8 14.76 23.76',
        fill: EmojiPaint.cream,
        stroke: EmojiPaint.ink,
        width: 0.68,
      ),
      EmojiShape(
        'M0.94 29.16C0.94 28.56 1.48 28.08 2.16 28.08C2.84 28.08 3.38 28.56 3'
        '.38 29.16C3.38 29.76 2.84 30.24 2.16 30.24C1.48 30.24 0.94 29.76 0.9'
        '4 29.16Z',
        fill: EmojiPaint.ink,
      ),
      EmojiShape(
        'M7.16 26.28C7.16 25.76 7.5 25.33 7.92 25.33C8.34 25.33 8.68 25.76 8.'
        '68 26.28C8.68 26.8 8.34 27.22 7.92 27.22C7.5 27.22 7.16 26.8 7.16 26'
        '.28Z',
        fill: EmojiPaint.ink,
      ),
      EmojiShape(
        'M9.58 29.52C9.58 28.93 10.29 28.44 11.16 28.44C12.03 28.44 12.74 28.'
        '93 12.74 29.52C12.74 30.11 12.03 30.6 11.16 30.6C10.29 30.6 9.58 30.'
        '11 9.58 29.52Z',
        fill: EmojiPaint.pink,
      ),
      EmojiShape(
        'M5.4 31.32C6.84 32.04 8.28 31.68 9 30.6',
        stroke: EmojiPaint.ink,
        width: 0.61,
      ),
    ]),
  ),

  /// A chick, half out of its painted egg.
  chick(
    EmojiArt([
      EmojiShape(
        'M18 6.48C17.28 3.96 18.36 2.52 19.8 2.52M19.44 6.48C19.8 4.68 21.6 3'
        '.96 22.32 4.68',
        stroke: EmojiPaint.black,
        width: 0.68,
      ),
      EmojiShape(
        'M7.92 23.76C7.2 13.68 12.24 6.12 18.72 6.12C25.2 6.12 30.24 13.68 28'
        '.8 23.76Z',
        fill: EmojiPaint.yellow,
        stroke: EmojiPaint.ink,
        width: 0.68,
      ),
      EmojiShape(
        'M7.2 18C3.6 17.28 2.88 14.4 4.32 12.96C6.48 12.96 9 15.12 9 18Z',
        fill: EmojiPaint.yellow,
        stroke: EmojiPaint.ink,
        width: 0.68,
      ),
      EmojiShape(
        'M29.16 18C32.76 17.28 33.84 14.4 32.4 12.96C30.24 12.96 27.72 15.12 '
        '27.72 18Z',
        fill: EmojiPaint.yellow,
        stroke: EmojiPaint.ink,
        width: 0.68,
      ),
      EmojiShape(
        'M13.93 14.4C13.93 13.83 14.3 13.37 14.76 13.37C15.22 13.37 15.59 13.'
        '83 15.59 14.4C15.59 14.97 15.22 15.43 14.76 15.43C14.3 15.43 13.93 1'
        '4.97 13.93 14.4Z',
        fill: EmojiPaint.ink,
      ),
      EmojiShape(
        'M21.13 14.4C21.13 13.83 21.5 13.37 21.96 13.37C22.42 13.37 22.79 13.'
        '83 22.79 14.4C22.79 14.97 22.42 15.43 21.96 15.43C21.5 15.43 21.13 1'
        '4.97 21.13 14.4Z',
        fill: EmojiPaint.ink,
      ),
      EmojiShape(
        'M10.22 17.28C10.22 16.66 10.97 16.15 11.88 16.15C12.79 16.15 13.54 1'
        '6.66 13.54 17.28C13.54 17.9 12.79 18.41 11.88 18.41C10.97 18.41 10.2'
        '2 17.9 10.22 17.28Z',
        fill: EmojiPaint.orange,
      ),
      EmojiShape(
        'M23.18 17.28C23.18 16.66 23.93 16.15 24.84 16.15C25.75 16.15 26.5 16'
        '.66 26.5 17.28C26.5 17.9 25.75 18.41 24.84 18.41C23.93 18.41 23.18 1'
        '7.9 23.18 17.28Z',
        fill: EmojiPaint.orange,
      ),
      EmojiShape(
        'M16.2 16.56C17.28 15.48 19.44 15.48 20.52 16.56C19.8 18.36 19.08 19.'
        '44 18.36 19.44C17.64 19.44 16.56 18 16.2 16.56Z',
        fill: EmojiPaint.coral,
        stroke: EmojiPaint.ink,
        width: 0.68,
      ),
      EmojiShape(
        'M5.04 22.32L9 19.8L11.88 23.4L15.48 20.16L18.72 23.76L22.32 20.16L25'
        '.2 23.4L28.44 19.8L31.68 22.32C32.04 29.52 27.36 35.28 18.36 35.28C9'
        '.36 35.28 4.68 29.52 5.04 22.32Z',
        fill: EmojiPaint.white,
        stroke: EmojiPaint.ink,
        width: 0.68,
      ),
      EmojiShape(
        'M9.72 28.8C9.72 28 10.36 27.36 11.16 27.36C11.96 27.36 12.6 28 12.6 '
        '28.8C12.6 29.6 11.96 30.24 11.16 30.24C10.36 30.24 9.72 29.6 9.72 28'
        '.8Z',
        fill: EmojiPaint.sky,
      ),
      EmojiShape(
        'M17.5 31.68C17.5 31 18.04 30.46 18.72 30.46C19.4 30.46 19.94 31 19.9'
        '4 31.68C19.94 32.36 19.4 32.9 18.72 32.9C18.04 32.9 17.5 32.36 17.5 '
        '31.68Z',
        fill: EmojiPaint.pink,
      ),
      EmojiShape(
        'M23.98 28.44C23.98 27.57 24.69 26.86 25.56 26.86C26.43 26.86 27.14 2'
        '7.57 27.14 28.44C27.14 29.31 26.43 30.02 25.56 30.02C24.69 30.02 23.'
        '98 29.31 23.98 28.44Z',
        fill: EmojiPaint.green,
      ),
      EmojiShape(
        'M17.42 26.64C17.42 26.12 17.84 25.7 18.36 25.7C18.88 25.7 19.3 26.12'
        ' 19.3 26.64C19.3 27.16 18.88 27.58 18.36 27.58C17.84 27.58 17.42 27.'
        '16 17.42 26.64Z',
        fill: EmojiPaint.yellow,
      ),
    ]),
  ),

  /// A letterbox with its flag up.
  mailbox(
    EmojiArt([
      EmojiShape(
        'M16.2 24.48L15.84 35.64L20.16 35.64L19.8 24.48Z',
        fill: EmojiPaint.orange,
        stroke: EmojiPaint.ink,
        width: 0.68,
      ),
      EmojiShape(
        'M6.48 13.68C6.48 9.36 9.36 7.2 12.6 7.2L26.64 7.56C30.24 7.56 32.76 '
        '10.08 32.4 14.04L32.4 24.84L6.48 24.48Z',
        fill: EmojiPaint.sky,
        stroke: EmojiPaint.ink,
        width: 0.68,
      ),
      EmojiShape(
        'M6.48 24.48L6.48 13.68C6.48 9.36 9 7.2 12.24 7.2C15.48 7.2 18.36 9.7'
        '2 18.36 13.68L18.36 24.84Z',
        fill: EmojiPaint.white,
        stroke: EmojiPaint.ink,
        width: 0.68,
      ),
      EmojiShape(
        'M8.64 15.12L16.2 14.76L16.56 20.88L8.64 21.24Z',
        fill: EmojiPaint.white,
        stroke: EmojiPaint.ink,
        width: 0.68,
      ),
      EmojiShape(
        'M8.64 15.12L12.6 18.72L16.2 14.76',
        stroke: EmojiPaint.ink,
        width: 0.61,
      ),
      EmojiShape(
        'M11.45 18.9C11.45 18.26 11.96 17.75 12.6 17.75C13.24 17.75 13.75 18.'
        '26 13.75 18.9C13.75 19.54 13.24 20.05 12.6 20.05C11.96 20.05 11.45 1'
        '9.54 11.45 18.9Z',
        fill: EmojiPaint.coral,
      ),
      EmojiShape(
        'M25.2 16.92L25.2 7.92',
        stroke: EmojiPaint.ink,
        width: 0.68,
      ),
      EmojiShape(
        'M25.2 7.92L25.2 3.6',
        stroke: EmojiPaint.black,
        width: 0.68,
      ),
      EmojiShape(
        'M25.2 3.6L31.32 3.96L30.96 7.56L25.2 7.56Z',
        fill: EmojiPaint.coral,
        stroke: EmojiPaint.ink,
        width: 0.68,
      ),
      EmojiShape(
        'M3.24 12.24C0.72 10.8 0.72 7.92 2.52 7.92C3.6 7.92 3.96 9 3.96 9.72C'
        '4.32 8.64 5.4 7.92 6.12 8.64C7.2 9.72 5.76 11.88 3.24 12.24Z',
        fill: EmojiPaint.pink,
        stroke: EmojiPaint.ink,
        width: 0.58,
      ),
    ]),
  ),

  /// A frog blowing bubbles.
  frog(
    EmojiArt([
      EmojiShape(
        'M2.8 30.4C2.8 27.97 4.86 26 7.4 26C9.94 26 12 27.97 12 30.4C12 32.'
        '83 9.94 34.8 7.4 34.8C4.86 34.8 2.8 32.83 2.8 30.4Z',
        fill: EmojiPaint.green,
        stroke: EmojiPaint.ink,
        width: 0.68,
      ),
      EmojiShape(
        'M20 30.4C20 27.97 22.06 26 24.6 26C27.14 26 29.2 27.97 29.2 30.4C2'
        '9.2 32.83 27.14 34.8 24.6 34.8C22.06 34.8 20 32.83 20 30.4Z',
        fill: EmojiPaint.green,
        stroke: EmojiPaint.ink,
        width: 0.68,
      ),
      EmojiShape(
        'M7.8 27.4C7.8 23.09 11.47 19.6 16 19.6C20.53 19.6 24.2 23.09 24.2 '
        '27.4C24.2 31.71 20.53 35.2 16 35.2C11.47 35.2 7.8 31.71 7.8 27.4Z',
        fill: EmojiPaint.green,
        stroke: EmojiPaint.ink,
        width: 0.68,
      ),
      EmojiShape(
        'M11 29.2C11 26.44 13.24 24.2 16 24.2C18.76 24.2 21 26.44 21 29.2C2'
        '1 31.96 18.76 34.2 16 34.2C13.24 34.2 11 31.96 11 29.2Z',
        fill: EmojiPaint.white,
      ),
      EmojiShape(
        'M2.6 35.2C2.6 33.4 4.6 32.7 6.2 33.3C7.4 32.5 9.6 32.8 10 34C10.2 '
        '34.8 9.8 35.2 9.2 35.2Z',
        fill: EmojiPaint.green,
        stroke: EmojiPaint.ink,
        width: 0.68,
      ),
      EmojiShape(
        'M29.4 35.2C29.4 33.4 27.4 32.7 25.8 33.3C24.6 32.5 22.4 32.8 22 34'
        'C21.8 34.8 22.2 35.2 22.8 35.2Z',
        fill: EmojiPaint.green,
        stroke: EmojiPaint.ink,
        width: 0.68,
      ),
      EmojiShape(
        'M25.4 26.4L28.4 19.6',
        stroke: EmojiPaint.black,
        width: 1.1,
      ),
      EmojiShape(
        'M27 16.6C27 14.94 28.21 13.6 29.7 13.6C31.19 13.6 32.4 14.94 32.4 '
        '16.6C32.4 18.26 31.19 19.6 29.7 19.6C28.21 19.6 27 18.26 27 16.6Z',
        stroke: EmojiPaint.black,
        width: 0.94,
      ),
      EmojiShape(
        'M20.6 24.4C22.4 23.2 24.2 24 25.6 25.2C27 26.4 26 28 24.6 27.6C23 '
        '27.2 21.6 27.4 20.4 27.8',
        fill: EmojiPaint.green,
        stroke: EmojiPaint.ink,
        width: 0.68,
      ),
      EmojiShape(
        'M6.5 11.6C6.5 9.56 8.16 7.9 10.2 7.9C12.24 7.9 13.9 9.56 13.9 11.6'
        'C13.9 13.64 12.24 15.3 10.2 15.3C8.16 15.3 6.5 13.64 6.5 11.6Z',
        fill: EmojiPaint.green,
        stroke: EmojiPaint.ink,
        width: 0.68,
      ),
      EmojiShape(
        'M18.1 11.6C18.1 9.56 19.76 7.9 21.8 7.9C23.84 7.9 25.5 9.56 25.5 1'
        '1.6C25.5 13.64 23.84 15.3 21.8 15.3C19.76 15.3 18.1 13.64 18.1 11.'
        '6Z',
        fill: EmojiPaint.green,
        stroke: EmojiPaint.ink,
        width: 0.68,
      ),
      EmojiShape(
        'M5.6 18.4C5.6 13.8 10 11.8 16 11.8C22 11.8 26.4 13.8 26.4 18.4C26.'
        '4 23 22 25.2 16 25.2C10 25.2 5.6 23 5.6 18.4Z',
        fill: EmojiPaint.green,
        stroke: EmojiPaint.ink,
        width: 0.68,
      ),
      EmojiShape(
        'M7.9 11.8C7.9 10.53 8.93 9.5 10.2 9.5C11.47 9.5 12.5 10.53 12.5 11'
        '.8C12.5 13.07 11.47 14.1 10.2 14.1C8.93 14.1 7.9 13.07 7.9 11.8Z',
        fill: EmojiPaint.white,
      ),
      EmojiShape(
        'M19.5 11.8C19.5 10.53 20.53 9.5 21.8 9.5C23.07 9.5 24.1 10.53 24.1'
        ' 11.8C24.1 13.07 23.07 14.1 21.8 14.1C20.53 14.1 19.5 13.07 19.5 1'
        '1.8Z',
        fill: EmojiPaint.white,
      ),
      EmojiShape(
        'M9.45 11.9C9.45 11.15 10.01 10.55 10.7 10.55C11.39 10.55 11.95 11.'
        '15 11.95 11.9C11.95 12.65 11.39 13.25 10.7 13.25C10.01 13.25 9.45 '
        '12.65 9.45 11.9Z',
        fill: EmojiPaint.ink,
      ),
      EmojiShape(
        'M21.05 11.9C21.05 11.15 21.61 10.55 22.3 10.55C22.99 10.55 23.55 1'
        '1.15 23.55 11.9C23.55 12.65 22.99 13.25 22.3 13.25C21.61 13.25 21.'
        '05 12.65 21.05 11.9Z',
        fill: EmojiPaint.ink,
      ),
      EmojiShape(
        'M10.68 11.4C10.68 11.17 10.87 10.98 11.1 10.98C11.33 10.98 11.52 1'
        '1.17 11.52 11.4C11.52 11.63 11.33 11.82 11.1 11.82C10.87 11.82 10.'
        '68 11.63 10.68 11.4Z',
        fill: EmojiPaint.white,
      ),
      EmojiShape(
        'M22.28 11.4C22.28 11.17 22.47 10.98 22.7 10.98C22.93 10.98 23.12 1'
        '1.17 23.12 11.4C23.12 11.63 22.93 11.82 22.7 11.82C22.47 11.82 22.'
        '28 11.63 22.28 11.4Z',
        fill: EmojiPaint.white,
      ),
      EmojiShape(
        'M7.3 19.6C7.3 19.05 7.97 18.6 8.8 18.6C9.63 18.6 10.3 19.05 10.3 1'
        '9.6C10.3 20.15 9.63 20.6 8.8 20.6C7.97 20.6 7.3 20.15 7.3 19.6Z',
        fill: EmojiPaint.pink,
      ),
      EmojiShape(
        'M21.7 19.6C21.7 19.05 22.37 18.6 23.2 18.6C24.03 18.6 24.7 19.05 2'
        '4.7 19.6C24.7 20.15 24.03 20.6 23.2 20.6C22.37 20.6 21.7 20.15 21.'
        '7 19.6Z',
        fill: EmojiPaint.pink,
      ),
      EmojiShape(
        'M11.6 19.4C13.4 21.8 18.6 21.8 20.4 19.4',
        stroke: EmojiPaint.ink,
        width: 0.86,
      ),
      EmojiShape(
        'M26.4 8C26.4 5.74 28.28 3.9 30.6 3.9C32.92 3.9 34.8 5.74 34.8 8C34'
        '.8 10.26 32.92 12.1 30.6 12.1C28.28 12.1 26.4 10.26 26.4 8Z',
        fill: EmojiPaint.sky,
        stroke: EmojiPaint.ink,
        width: 0.68,
      ),
      EmojiShape(
        'M28.2 6.8C28.6 5.6 29.6 4.9 30.6 4.8',
        stroke: EmojiPaint.white,
        width: 0.8,
      ),
      EmojiShape(
        'M21.4 3.8C21.4 2.58 22.38 1.6 23.6 1.6C24.82 1.6 25.8 2.58 25.8 3.'
        '8C25.8 5.02 24.82 6 23.6 6C22.38 6 21.4 5.02 21.4 3.8Z',
        fill: EmojiPaint.purple,
        stroke: EmojiPaint.ink,
        width: 0.68,
      ),
      EmojiShape(
        'M16 5.4C16 4.63 16.63 4 17.4 4C18.17 4 18.8 4.63 18.8 5.4C18.8 6.1'
        '7 18.17 6.8 17.4 6.8C16.63 6.8 16 6.17 16 5.4Z',
        fill: EmojiPaint.pink,
        stroke: EmojiPaint.ink,
        width: 0.68,
      ),
    ]),
  ),

  /// A squirrel with an acorn.
  squirrel(
    EmojiArt([
      EmojiShape(
        'M21.6 34.56C28.08 33.12 28.08 26.64 25.2 22.32C21.6 16.92 21.6 8.64 '
        '28.08 7.56C34.56 6.48 36.72 14.4 33.84 20.88C31.68 25.92 32.4 31.68 '
        '26.64 34.92Z',
        fill: EmojiPaint.orange,
        stroke: EmojiPaint.ink,
        width: 0.68,
      ),
      EmojiShape(
        'M28.8 12.24C31.68 12.24 31.68 16.56 29.52 19.44C27.72 22.32 28.8 25.'
        '92 28.8 28.8',
        stroke: EmojiPaint.ink,
        width: 0.65,
      ),
      EmojiShape(
        'M12.24 34.92C9.36 29.52 11.52 21.6 17.28 20.88C23.04 20.88 26.64 26.'
        '64 24.48 34.92Z',
        fill: EmojiPaint.orange,
        stroke: EmojiPaint.ink,
        width: 0.68,
      ),
      EmojiShape(
        'M13.68 34.56C11.52 30.24 12.96 25.2 16.2 25.2C18.72 25.2 19.44 30.24'
        ' 18 34.56Z',
        fill: EmojiPaint.cream,
      ),
      EmojiShape(
        'M12.24 10.08C11.16 6.48 11.88 3.96 12.96 3.96C14.76 4.32 15.84 7.2 1'
        '5.84 9.72Z',
        fill: EmojiPaint.orange,
        stroke: EmojiPaint.ink,
        width: 0.68,
      ),
      EmojiShape(
        'M17.28 9.72C18 6.12 19.8 4.32 20.88 5.04C21.96 6.12 20.52 9.72 19.44'
        ' 11.88Z',
        fill: EmojiPaint.orange,
        stroke: EmojiPaint.ink,
        width: 0.68,
      ),
      EmojiShape(
        'M5.76 17.28C6.48 12.24 10.08 9.36 15.12 9.36C19.44 9.36 21.96 12.24 '
        '21.6 15.84C21.24 20.16 18 22.32 13.68 22.32C9.36 22.32 5.04 20.52 5.'
        '76 17.28Z',
        fill: EmojiPaint.orange,
        stroke: EmojiPaint.ink,
        width: 0.68,
      ),
      EmojiShape(
        'M5.76 17.28C6.48 15.48 9.72 15.48 11.52 16.92C12.96 18.36 12.24 20.8'
        '8 10.08 21.6C7.2 20.88 5.4 19.44 5.76 17.28Z',
        fill: EmojiPaint.cream,
      ),
      EmojiShape(
        'M11.77 15.12C11.77 14.55 12.14 14.08 12.6 14.08C13.06 14.08 13.43 14'
        '.55 13.43 15.12C13.43 15.69 13.06 16.16 12.6 16.16C12.14 16.16 11.77'
        ' 15.69 11.77 15.12Z',
        fill: EmojiPaint.ink,
      ),
      EmojiShape(
        'M14.33 18.36C14.33 17.79 15 17.33 15.84 17.33C16.68 17.33 17.35 17.7'
        '9 17.35 18.36C17.35 18.93 16.68 19.39 15.84 19.39C15 19.39 14.33 18.'
        '93 14.33 18.36Z',
        fill: EmojiPaint.pink,
      ),
      EmojiShape(
        'M5.18 16.92C5.18 16.48 5.6 16.13 6.12 16.13C6.64 16.13 7.06 16.48 7.'
        '06 16.92C7.06 17.36 6.64 17.71 6.12 17.71C5.6 17.71 5.18 17.36 5.18 '
        '16.92Z',
        fill: EmojiPaint.ink,
      ),
      EmojiShape(
        'M7.2 19.08C8.28 19.8 9.72 19.44 10.44 18.36',
        stroke: EmojiPaint.ink,
        width: 0.61,
      ),
      EmojiShape(
        'M7.2 26.64C7.2 24.48 12.96 24.48 12.96 26.64C12.96 29.52 11.16 31.32'
        ' 10.08 31.68C9 31.32 7.2 29.52 7.2 26.64Z',
        fill: EmojiPaint.yellow,
        stroke: EmojiPaint.ink,
        width: 0.68,
      ),
      EmojiShape(
        'M6.48 26.64C6.48 23.76 13.68 23.76 13.68 26.64C11.52 27.72 8.64 27.7'
        '2 6.48 26.64Z',
        fill: EmojiPaint.purple,
        stroke: EmojiPaint.ink,
        width: 0.68,
      ),
      EmojiShape(
        'M10.08 24.48L10.08 23.04',
        stroke: EmojiPaint.ink,
        width: 0.68,
      ),
      EmojiShape(
        'M16.56 26.64C15.12 25.56 12.96 26.28 12.24 27.72M15.12 30.24C13.68 2'
        '9.52 12.24 29.16 11.52 29.88',
        stroke: EmojiPaint.ink,
        width: 0.68,
      ),
      EmojiShape(
        'M18.72 34.92C17.28 31.68 20.16 28.8 22.68 30.24',
        stroke: EmojiPaint.ink,
        width: 0.68,
      ),
    ]),
  ),

  /// A mild little bull.
  bull(
    EmojiArt([
      EmojiShape(
        'M32.76 19.44C35.28 21.6 34.56 25.2 34.92 27.36',
        stroke: EmojiPaint.black,
        width: 0.68,
      ),
      EmojiShape(
        'M34.2 26.64C35.64 27.36 36 29.88 34.56 30.24C33.48 29.52 33.48 27.72'
        ' 34.2 26.64Z',
        fill: EmojiPaint.coral,
        stroke: EmojiPaint.ink,
        width: 0.68,
      ),
      EmojiShape(
        'M16.56 28.8L16.56 35.28L19.8 35.28L20.16 29.52M27.36 29.52L27.72 35.'
        '28L30.96 35.28L31.32 28.08',
        fill: EmojiPaint.purple,
        stroke: EmojiPaint.ink,
        width: 0.68,
      ),
      EmojiShape(
        'M12.96 20.16C15.84 15.84 22.32 16.92 27.36 16.56C32.4 16.56 34.2 20.'
        '16 33.48 25.2C32.76 30.24 28.8 31.32 23.76 31.32C18 31.68 12.24 29.5'
        '2 12.96 20.16Z',
        fill: EmojiPaint.purple,
        stroke: EmojiPaint.ink,
        width: 0.68,
      ),
      EmojiShape(
        'M23.04 17.28C22.32 20.88 25.2 23.04 28.08 21.6C30.24 20.52 29.52 17.'
        '64 28.8 16.56Z',
        fill: EmojiPaint.white,
      ),
      EmojiShape(
        'M7.2 15.84C2.88 15.12 1.8 11.52 3.24 8.64C4.68 11.52 7.2 12.24 9.72 '
        '12.96Z',
        fill: EmojiPaint.white,
        stroke: EmojiPaint.ink,
        width: 0.68,
      ),
      EmojiShape(
        'M17.28 14.4C20.88 13.68 22.32 10.8 20.88 7.92C19.44 10.08 16.92 11.1'
        '6 15.12 12.24Z',
        fill: EmojiPaint.white,
        stroke: EmojiPaint.ink,
        width: 0.68,
      ),
      EmojiShape(
        'M5.76 18C3.6 16.56 2.16 17.64 2.16 19.44C3.6 20.88 5.4 20.52 6.84 19'
        '.44Z',
        fill: EmojiPaint.purple,
        stroke: EmojiPaint.ink,
        width: 0.68,
      ),
      EmojiShape(
        'M18.72 17.28C20.88 15.84 22.32 16.92 22.32 18.72C20.88 20.16 19.08 1'
        '9.8 17.64 19.08Z',
        fill: EmojiPaint.purple,
        stroke: EmojiPaint.ink,
        width: 0.68,
      ),
      EmojiShape(
        'M6.48 18C6.84 13.68 9.72 11.52 12.6 11.52C15.84 11.52 18.72 13.68 18'
        '.72 18C18.72 21.6 17.64 23.76 17.28 25.92L7.92 25.92C7.56 23.76 6.48'
        ' 21.6 6.48 18Z',
        fill: EmojiPaint.purple,
        stroke: EmojiPaint.ink,
        width: 0.68,
      ),
      EmojiShape(
        'M6.48 26.64C6.12 23.76 9 22.68 12.6 22.68C16.2 22.68 19.08 23.76 18.'
        '72 26.64C18.36 29.88 15.84 30.96 12.6 30.96C9.36 30.96 6.84 29.88 6.'
        '48 26.64Z',
        fill: EmojiPaint.pink,
        stroke: EmojiPaint.ink,
        width: 0.68,
      ),
      EmojiShape(
        'M9.29 19.08C9.29 18.53 9.64 18.09 10.08 18.09C10.52 18.09 10.87 18.5'
        '3 10.87 19.08C10.87 19.63 10.52 20.07 10.08 20.07C9.64 20.07 9.29 19'
        '.63 9.29 19.08Z',
        fill: EmojiPaint.ink,
      ),
      EmojiShape(
        'M14.69 19.08C14.69 18.53 15.04 18.09 15.48 18.09C15.92 18.09 16.27 1'
        '8.53 16.27 19.08C16.27 19.63 15.92 20.07 15.48 20.07C15.04 20.07 14.'
        '69 19.63 14.69 19.08Z',
        fill: EmojiPaint.ink,
      ),
      EmojiShape(
        'M10.22 25.92C10.22 25.6 10.48 25.34 10.8 25.34C11.12 25.34 11.38 25.'
        '6 11.38 25.92C11.38 26.24 11.12 26.5 10.8 26.5C10.48 26.5 10.22 26.2'
        '4 10.22 25.92Z',
        fill: EmojiPaint.ink,
      ),
      EmojiShape(
        'M14.18 25.92C14.18 25.6 14.44 25.34 14.76 25.34C15.08 25.34 15.34 25'
        '.6 15.34 25.92C15.34 26.24 15.08 26.5 14.76 26.5C14.44 26.5 14.18 26'
        '.24 14.18 25.92Z',
        fill: EmojiPaint.ink,
      ),
      EmojiShape(
        'M10.8 28.44C11.88 29.16 13.68 29.16 14.76 28.44',
        stroke: EmojiPaint.ink,
        width: 0.61,
      ),
    ]),
  ),

  /// A sheep before the shearing.
  sheep(
    EmojiArt([
      EmojiShape(
        'M15.12 28.8L15.12 35.28L17.64 35.28L18 29.52M25.2 29.52L25.56 35.28L'
        '28.08 35.28L28.44 28.8',
        fill: EmojiPaint.purple,
        stroke: EmojiPaint.ink,
        width: 0.68,
      ),
      EmojiShape(
        'M10.8 18.72C10.08 15.12 13.68 12.96 16.2 14.4C17.28 10.8 22.32 10.44'
        ' 23.76 13.32C26.64 10.8 31.32 12.96 30.96 16.56C34.56 18 34.92 22.68'
        ' 31.68 24.12C32.4 28.08 28.08 30.96 25.2 29.16C23.04 32.04 18 32.04 '
        '16.56 29.16C12.96 30.6 9.36 27.36 10.8 23.76C8.64 22.32 8.64 19.8 10'
        '.8 18.72Z',
        fill: EmojiPaint.white,
        stroke: EmojiPaint.ink,
        width: 0.68,
      ),
      EmojiShape(
        'M20.16 18.72C21.6 17.28 23.76 18.36 23.04 20.16M25.92 22.32C27.36 21'
        '.24 29.16 22.32 28.44 24.12M19.44 25.2C20.88 23.76 22.68 24.84 22.32'
        ' 26.64',
        stroke: EmojiPaint.ink,
        width: 0.61,
      ),
      EmojiShape(
        'M5.76 17.28C3.24 16.56 1.8 18 1.8 19.8C3.6 20.88 5.4 20.52 6.84 19.4'
        '4Z',
        fill: EmojiPaint.purple,
        stroke: EmojiPaint.ink,
        width: 0.68,
      ),
      EmojiShape(
        'M15.12 16.92C17.64 16.2 19.08 17.64 19.08 19.44C17.28 20.52 15.48 20'
        '.16 14.04 19.08Z',
        fill: EmojiPaint.purple,
        stroke: EmojiPaint.ink,
        width: 0.68,
      ),
      EmojiShape(
        'M5.76 18.72C5.76 15.12 7.92 13.68 10.44 13.68C13.32 13.68 15.12 15.1'
        '2 15.12 18.72C15.12 23.76 13.32 26.64 10.44 26.64C7.56 26.64 5.76 23'
        '.76 5.76 18.72Z',
        fill: EmojiPaint.purple,
        stroke: EmojiPaint.ink,
        width: 0.68,
      ),
      EmojiShape(
        'M5.76 16.2C4.68 13.32 7.2 11.52 9 12.6C9.72 10.8 12.6 10.8 13.32 12.'
        '6C15.48 11.88 16.56 14.4 15.12 16.2C13.32 17.64 7.56 17.64 5.76 16.2'
        'Z',
        fill: EmojiPaint.white,
        stroke: EmojiPaint.ink,
        width: 0.68,
      ),
      EmojiShape(
        'M7.49 19.8C7.49 19.25 7.84 18.81 8.28 18.81C8.72 18.81 9.07 19.25 9.'
        '07 19.8C9.07 20.35 8.72 20.79 8.28 20.79C7.84 20.79 7.49 20.35 7.49 '
        '19.8Z',
        fill: EmojiPaint.ink,
      ),
      EmojiShape(
        'M11.81 19.8C11.81 19.25 12.16 18.81 12.6 18.81C13.04 18.81 13.39 19.'
        '25 13.39 19.8C13.39 20.35 13.04 20.79 12.6 20.79C12.16 20.79 11.81 2'
        '0.35 11.81 19.8Z',
        fill: EmojiPaint.ink,
      ),
      EmojiShape(
        'M5.98 22.32C5.98 21.86 6.52 21.49 7.2 21.49C7.88 21.49 8.42 21.86 8.'
        '42 22.32C8.42 22.78 7.88 23.15 7.2 23.15C6.52 23.15 5.98 22.78 5.98 '
        '22.32Z',
        fill: EmojiPaint.pink,
      ),
      EmojiShape(
        'M12.46 22.32C12.46 21.86 13 21.49 13.68 21.49C14.36 21.49 14.9 21.86'
        ' 14.9 22.32C14.9 22.78 14.36 23.15 13.68 23.15C13 23.15 12.46 22.78 '
        '12.46 22.32Z',
        fill: EmojiPaint.pink,
      ),
      EmojiShape(
        'M9.72 23.04L11.16 23.04L10.44 23.76ZM10.44 23.76C10.44 24.48 9.72 24'
        '.84 9 24.48M10.44 23.76C10.44 24.48 11.16 24.84 11.88 24.48',
        stroke: EmojiPaint.ink,
        width: 0.58,
      ),
    ]),
  ),

  /// A tortoise with a mint shell.
  tortoise.emoji(SkribbleEmojiArt.turtle, drop: .13),

  /// A peacock with its tail spread.
  peacock.emoji(SkribbleEmojiArt.peacock, drop: .03),

  /// A tangerine cat.
  cat.emoji(SkribbleEmojiArt.cat, drop: .08),

  /// A grape owl.
  owl.emoji(SkribbleEmojiArt.owl, coat: 4, drop: .03),

  /// A rooster, up early.
  rooster.emoji(SkribbleEmojiArt.rooster, drop: .04),

  /// A tangerine horse at a gallop.
  horse.emoji(SkribbleEmojiArt.horse, drop: .12),

  /// A flamingo on one leg.
  flamingo.emoji(SkribbleEmojiArt.flamingo),

  /// A giraffe, as far down as the grass shows it.
  giraffe.emoji(SkribbleEmojiArt.giraffe),

  /// A cream dog with one tangerine spot.
  dog.emoji(SkribbleEmojiArt.dog, drop: .07);

  const MeadowFriend(this.art) : coat = null, drop = 0;

  const MeadowFriend.emoji(this.art, {int this.coat = 5, this.drop = 0});

  /// The drawing, before the theme colours it.
  final EmojiArt art;

  /// Which of the theme's washes the brown of an emoji becomes, or null for
  /// a drawing made for the meadow, which has no brown.
  final int? coat;

  /// How far to lower the drawing to stand it in the grass, as a share of its
  /// size.
  final double drop;
}

/// An animal or a mailbox for the `guest` of a [WiredMeadow].
///
/// ```dart
/// const WiredMeadow(
///   guest: WiredMeadowFriend(MeadowFriend.rabbit),
/// )
/// ```
///
/// It is drawn flat, in the ink and washes of the flowers around it, so it
/// lives in the field by day and by night, where a [WiredEmoji] with its own
/// colours and shading would look stuck on.
class WiredMeadowFriend extends StatelessWidget {
  /// Creates a drawing of [friend].
  const WiredMeadowFriend(
    this.friend, {
    super.key,
    this.size = 84,
    this.semanticLabel,
  });

  /// Who to draw.
  final MeadowFriend friend;

  /// The side of the square it fills, in logical pixels.
  final double size;

  /// A description for a friend that means something. Null keeps it silent,
  /// as the rest of the scenery is.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final MeadowFriend(:art, :coat, :drop) = friend;
    return Transform.translate(
      offset: Offset(0, size * drop),
      child: WiredEmoji.art(
        art,
        size: size,
        semanticLabel: semanticLabel ?? '',
        palette: _palette(WiredTheme.of(context), coat),
        // With a finer pen, as an emoji is drawn to be read when it is small.
        weight: coat == null ? null : 160,
      ),
    );
  }

  static EmojiPalette _palette(WiredThemeData theme, int? coat) {
    final night = theme.fillColor.computeLuminance() < .2;
    // Nature's own colours, as near as the theme has them: a chick is yellow
    // in every colourway that has a yellow.
    final sunny = WiredColorway.sunny.accents;
    Color wash(int index) => theme.accentLike(sunny[index % sunny.length]);
    return EmojiPalette.skribble.copyWith(
      colors: {
        EmojiToken.ink: night
            ? theme.onColor(theme.markerColor)
            : theme.borderColor,
        // Lines against the sky, which is dark at night.
        EmojiToken.black: theme.borderColor,
        EmojiToken.white: night
            ? WiredPalette.mix(theme.textColor, wash(4), .86)
            : theme.fillColor,
        EmojiToken.pink: wash(0),
        EmojiToken.sky: wash(1),
        EmojiToken.yellow: wash(2),
        EmojiToken.green: wash(3),
        EmojiToken.purple: wash(4),
        EmojiToken.orange: wash(5),
        EmojiToken.coral: theme.accentColor,
        EmojiToken.cream: WiredPalette.mix(
          wash(5),
          WiredPalette.paper,
          .34,
        ),
        if (coat != null) ...{
          // Flat, with no shaded side.
          EmojiToken.pinkShade: wash(0),
          EmojiToken.blue: wash(1),
          EmojiToken.blueShade: wash(1),
          EmojiToken.yellowShade: wash(2),
          EmojiToken.greenShade: wash(3),
          EmojiToken.leaf: wash(3),
          EmojiToken.teal: wash(3),
          EmojiToken.lime: wash(2),
          EmojiToken.orangeShade: wash(5),
          EmojiToken.brown: wash(coat),
          EmojiToken.brownShade: wash(coat),
          EmojiToken.red: theme.accentColor,
          EmojiToken.redShade: theme.accentColor,
          EmojiToken.cheek: wash(0),
        },
      },
    );
  }
}
