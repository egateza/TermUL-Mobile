import 'package:flutter/painting.dart';
import 'package:xterm/xterm.dart';

import '../../core/models/app_settings.dart';
import '../../core/theme/termul_theme.dart';

/// Warna seleksi di terminal. xterm 4.0.0 menggambar seleksi di atas teks, bukan di bawahnya, jadi warna latar
/// `terminal-selection` yang pekat (#2C4F6B) menutupi huruf. Dipakai biru yang lebih terang dengan alpha 55%
/// supaya teks di bawahnya tetap terbaca (keputusan baru, perlu masuk ke desain; `terminal-selection-ink` tidak
/// bisa dipakai karena teks tidak digambar ulang).
const terminalSelectionOverlay = Color(0x8C3E7CA8);

/// Penanda hasil cari terminal. Sama seperti seleksi, xterm 4.0.0 menggambarnya di atas teks, jadi dipakai `accent`
/// tembus pandang: hasil lain 30%, hasil yang dipilih 60% (keputusan baru, perlu masuk ke desain).
const terminalSearchHitOverlay = Color(0x4DF0B34A);
const terminalSearchCurrentOverlay = Color(0x99F0B34A);

/// Warna terminal untuk `xterm`. Latar, teks, kursor, seleksi, hijau (prompt), biru (path), merah, kuning, dan
/// abu-abu berasal dari token `terminal-*`, `ok`, `info`, `bad`, `accent`. Magenta dan sian tidak ada di
/// `tokens.json`; nilainya dipilih di sini supaya `htop`, `vim`, dan `ls --color` terbaca di latar gelap
/// (keputusan baru, perlu dimasukkan ke desain).
const termulTerminalTheme = TerminalTheme(
  cursor: TermulPalette.terminalCursor,
  selection: terminalSelectionOverlay,
  foreground: _foreground,
  background: _background,
  black: _black,
  red: _red,
  green: _green,
  yellow: _yellow,
  blue: _blue,
  magenta: _magenta,
  cyan: _cyan,
  white: _white,
  brightBlack: _brightBlack,
  brightRed: _brightRed,
  brightGreen: _brightGreen,
  brightYellow: _brightYellow,
  brightBlue: _brightBlue,
  brightMagenta: _brightMagenta,
  brightCyan: _brightCyan,
  brightWhite: _brightWhite,
  searchHitBackground: _searchHitBackground,
  searchHitBackgroundCurrent: _searchHitBackgroundCurrent,
  searchHitForeground: _searchHitForeground,
);

/// Tema untuk `TerminalView`: sama dengan [termulTerminalTheme] tetapi kursor bawaan xterm transparan, karena kursor
/// digambar sendiri oleh `TerminalCursorOverlay` (bentuk, letak garis, dan kedip yang tidak didukung xterm 4.0.0).
const termulTerminalViewTheme = TerminalTheme(
  cursor: Color(0x00000000),
  selection: terminalSelectionOverlay,
  foreground: _foreground,
  background: _background,
  black: _black,
  red: _red,
  green: _green,
  yellow: _yellow,
  blue: _blue,
  magenta: _magenta,
  cyan: _cyan,
  white: _white,
  brightBlack: _brightBlack,
  brightRed: _brightRed,
  brightGreen: _brightGreen,
  brightYellow: _brightYellow,
  brightBlue: _brightBlue,
  brightMagenta: _brightMagenta,
  brightCyan: _brightCyan,
  brightWhite: _brightWhite,
  searchHitBackground: _searchHitBackground,
  searchHitBackgroundCurrent: _searchHitBackgroundCurrent,
  searchHitForeground: _searchHitForeground,
);

// Warna bersama kedua tema (TerminalTheme xterm 4.0.0 tidak punya copyWith).
const _foreground = TermulPalette.terminalInk;
const _background = TermulPalette.groundDeep;
const _black = Color(0xFF1B2328);
const _red = TermulPalette.bad;
const _green = TermulPalette.ok;
const _yellow = TermulPalette.accent;
const _blue = TermulPalette.info;
const _magenta = Color(0xFFD59BF6);
const _cyan = Color(0xFF7FD6E0);
const _white = TermulPalette.terminalInk;
const _brightBlack = TermulPalette.lineStrong;
const _brightRed = TermulPalette.badInk;
const _brightGreen = Color(0xFF8BE8C4);
const _brightYellow = Color(0xFFF7CE85);
const _brightBlue = Color(0xFF9CCBFF);
const _brightMagenta = Color(0xFFE6BDFB);
const _brightCyan = Color(0xFFA9E8EF);
const _brightWhite = TermulPalette.terminalSelectionInk;
const _searchHitBackground = TermulPalette.accentLine;
const _searchHitBackgroundCurrent = TermulPalette.accent;
const _searchHitForeground = TermulPalette.ink;

/// Gaya huruf terminal dari token `terminal` (JetBrains Mono), dengan ukuran huruf dan tinggi baris dari
/// pengaturan ([TerminalSettings]). Bawaan tinggi baris 1,3, bukan 1,5 dari token `terminal`: di HP fisik 1,5 hanya
/// memuat sekitar 12 baris di landscape sehingga `htop` tak menampilkan daftar proses (keputusan baru, perlu masuk
/// ke desain: baris terminal lebih rapat daripada teks antarmuka).
TerminalStyle terminalStyleFor(TerminalSettings settings) => TerminalStyle(
  fontSize: settings.fontSize,
  height: settings.lineHeight,
  fontFamily: TermulFonts.mono,
  fontFamilyFallback: const ['monospace'],
);

/// Gaya bawaan (pengaturan bawaan).
final termulTerminalStyle = terminalStyleFor(const TerminalSettings());
