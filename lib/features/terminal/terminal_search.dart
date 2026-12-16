import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart' show Color;
import 'package:xterm/xterm.dart';

import 'terminal_palette.dart';

/// Satu hasil cari di buffer terminal, dalam koordinat sel: dari ([startX], [startY]) sampai ([endX], [endY]) dengan
/// [endX] eksklusif. Hasil yang melewati baris terlipat (wrap) bisa berakhir di baris berikutnya.
@immutable
class TerminalSearchMatch {
  const TerminalSearchMatch(this.startX, this.startY, this.endX, this.endY);

  final int startX;
  final int startY;
  final int endX;
  final int endY;

  @override
  bool operator ==(Object other) =>
      other is TerminalSearchMatch &&
      other.startX == startX &&
      other.startY == startY &&
      other.endX == endX &&
      other.endY == endY;

  @override
  int get hashCode => Object.hash(startX, startY, endX, endY);

  @override
  String toString() => 'TerminalSearchMatch($startX,$startY → $endX,$endY)';
}

/// Batas jumlah hasil yang ditandai, sama dengan batas sorotan xterm.js di desktop. Lebih dari itu, jumlahnya ditampilkan
/// "Lebih dari 1000" dan hanya hasil terbaru (paling bawah) yang ditandai.
const terminalSearchLimit = 1000;

/// Hasil [findInBuffer]: [matches] urut dari atas ke bawah; [truncated] bila masih ada hasil lain di atasnya.
typedef BufferSearchResult = ({List<TerminalSearchMatch> matches, bool truncated});

/// Mencari [query] di seluruh [buffer] (riwayat gulir dan layar). Baris yang terlipat karena terlalu panjang digabung
/// lebih dulu, jadi teks yang terpotong di tepi layar tetap ditemukan. Tanpa [matchCase] huruf besar dan kecil dianggap
/// sama. Dipindai dari bawah, jadi bila hasilnya lebih dari [limit] yang diambil adalah yang terbaru.
BufferSearchResult findInBuffer(
  Buffer buffer,
  String query, {
  bool matchCase = false,
  int limit = terminalSearchLimit,
}) {
  if (query.isEmpty) return (matches: const <TerminalSearchMatch>[], truncated: false);
  final pattern = RegExp(RegExp.escape(query), caseSensitive: matchCase);
  final lines = buffer.lines;
  // Dikumpulkan dari bawah ke atas, lalu dibalik.
  final found = <TerminalSearchMatch>[];
  final text = StringBuffer();
  // Untuk tiap unit UTF-16 di [text]: sel asalnya (x, y) dan lebar selnya.
  final cellX = <int>[];
  final cellY = <int>[];
  final cellW = <int>[];
  var end = lines.length - 1;
  while (end >= 0) {
    // Satu baris logis: baris [start] sampai [end], baris sesudah [start] adalah lanjutan lipatannya.
    var start = end;
    while (start > 0 && lines[start].isWrapped) {
      start--;
    }
    text.clear();
    cellX.clear();
    cellY.clear();
    cellW.clear();
    for (var row = start; row <= end; row++) {
      final line = lines[row];
      // Baris yang berlanjut ke baris berikutnya dibaca penuh; baris terakhir sampai sel berisi terakhir.
      var last = line.length - 1;
      if (row == end) {
        while (last >= 0 && line.getCodePoint(last) == 0) {
          last--;
        }
      }
      for (var x = 0; x <= last; x++) {
        final cp = line.getCodePoint(x);
        if (cp == 0) {
          // Sel kedua karakter lebar tidak punya isi sendiri; sel kosong lain dibaca sebagai spasi.
          if (x > 0 && line.getWidth(x - 1) == 2) continue;
          text.writeCharCode(0x20);
          cellX.add(x);
          cellY.add(row);
          cellW.add(1);
          continue;
        }
        final w = line.getWidth(x);
        final s = String.fromCharCode(cp);
        text.write(s);
        for (var i = 0; i < s.length; i++) {
          cellX.add(x);
          cellY.add(row);
          cellW.add(w < 1 ? 1 : w);
        }
      }
    }
    if (text.isNotEmpty) {
      final hits = pattern.allMatches(text.toString()).where((m) => m.end > m.start).toList();
      for (final m in hits.reversed) {
        if (found.length >= limit) {
          return (matches: found.reversed.toList(), truncated: true);
        }
        final last = m.end - 1;
        found.add(TerminalSearchMatch(cellX[m.start], cellY[m.start], cellX[last] + cellW[last], cellY[last]));
      }
    }
    end = start - 1;
  }
  return (matches: found.reversed.toList(), truncated: false);
}

/// Keadaan pencarian satu layar terminal: kata kunci, hasil, hasil yang dipilih, dan penandanya di xterm
/// (`TerminalController.highlight`). Hasil dicari ulang saat isi terminal berubah selama pencarian aktif (ditunda
/// [refreshDelay] supaya keluaran deras tidak memindai ulang tiap potongan); hasil yang dipilih tetap di tempatnya.
/// Perilakunya mengikuti kotak cari TermUL desktop: mengetik mencari ke atas dari posisi sekarang (pertama kali dari
/// bawah, hasil paling baru), dan hasil yang masih cocok tidak berpindah saat kata kunci ditambah atau "Aa" diubah.
class TerminalSearch extends ChangeNotifier {
  TerminalSearch({
    required this.terminal,
    required this.controller,
    this.limit = terminalSearchLimit,
    this.refreshDelay = const Duration(milliseconds: 200),
  });

  final Terminal terminal;
  final TerminalController controller;
  final int limit;
  final Duration refreshDelay;

  String _query = '';
  bool _matchCase = false;
  bool _active = false;
  bool _truncated = false;
  List<TerminalSearchMatch> _matches = const [];
  int _current = -1;
  final _highlights = <TerminalHighlight>[];
  final _anchors = <CellAnchor>[];
  CellAnchor? _currentAnchor;
  Timer? _refresh;

  String get query => _query;
  bool get matchCase => _matchCase;

  /// Kotak cari terbuka: hasil ditandai dan diperbarui saat terminal berubah.
  bool get active => _active;
  List<TerminalSearchMatch> get matches => _matches;

  /// Indeks hasil yang dipilih di [matches]; -1 bila tidak ada.
  int get current => _current;
  TerminalSearchMatch? get currentMatch => _current < 0 ? null : _matches[_current];

  /// Hasil dipotong di [limit].
  bool get truncated => _truncated;

  /// Bertambah setiap pilihan berpindah karena aksi pengguna (mengetik, "Aa", Sebelumnya, Berikutnya), bukan karena
  /// isi terminal berubah. Layar menggulir ke hasil hanya saat nilai ini berubah, supaya keluaran baru tidak
  /// menarik gulungan yang sedang dibaca.
  int get jumps => _jumps;
  int _jumps = 0;

  void open() {
    if (_active) return;
    _active = true;
    terminal.addListener(_onTerminal);
    _run();
  }

  void close() {
    if (!_active) return;
    _active = false;
    terminal.removeListener(_onTerminal);
    _refresh?.cancel();
    _refresh = null;
    _clearMarks();
    // Seperti desktop: kotak cari dibuka lagi dengan kolom kosong dan "Aa" mati.
    _query = '';
    _matchCase = false;
    _matches = const [];
    _current = -1;
    _truncated = false;
    notifyListeners();
  }

  set query(String value) {
    if (value == _query) return;
    _query = value;
    if (_active) _run();
  }

  set matchCase(bool value) {
    if (value == _matchCase) return;
    _matchCase = value;
    if (_active) _run();
  }

  /// Sebelumnya: pindah ke hasil di atasnya; dari hasil teratas kembali ke yang paling bawah.
  void previous() => _step(-1);

  /// Berikutnya: pindah ke hasil di bawahnya; dari hasil terbawah kembali ke yang paling atas.
  void next() => _step(1);

  void _step(int by) {
    if (_matches.isEmpty) return;
    _current = (_current + by) % _matches.length;
    _jumps++;
    _mark();
    notifyListeners();
  }

  void _onTerminal() {
    _refresh?.cancel();
    _refresh = Timer(refreshDelay, () {
      _refresh = null;
      if (_active) _run(jump: false);
    });
  }

  /// Mencari ulang dan memilih hasil terakhir yang mulai di posisi hasil yang dipilih sebelumnya atau di atasnya
  /// (posisinya dilacak lewat anchor, jadi tetap benar walau baris lama terbuang dari riwayat). Tanpa pilihan
  /// sebelumnya, atau bila tidak ada hasil di atasnya, yang dipilih hasil paling bawah.
  void _run({bool jump = true}) {
    final anchor = _currentAnchor;
    final was = anchor != null && anchor.attached ? anchor.offset : null;
    final result = findInBuffer(terminal.buffer, _query, matchCase: _matchCase, limit: limit);
    _matches = result.matches;
    _truncated = result.truncated;
    _current = _matches.isEmpty ? -1 : _atOrAbove(was);
    if (jump) _jumps++;
    _mark();
    notifyListeners();
  }

  int _atOrAbove(CellOffset? at) {
    if (at == null) return _matches.length - 1;
    for (var i = _matches.length - 1; i >= 0; i--) {
      final m = _matches[i];
      if (m.startY < at.y || (m.startY == at.y && m.startX <= at.x)) return i;
    }
    return _matches.length - 1;
  }

  void _clearMarks() {
    for (final h in _highlights) {
      h.dispose();
    }
    _highlights.clear();
    for (final a in _anchors) {
      a.dispose();
    }
    _anchors.clear();
    _currentAnchor = null;
  }

  void _mark() {
    _clearMarks();
    final buffer = terminal.buffer;
    final height = buffer.lines.length;
    for (var i = 0; i < _matches.length; i++) {
      final m = _matches[i];
      if (m.startY >= height || m.endY >= height) continue;
      final p1 = buffer.createAnchor(m.startX, m.startY);
      final p2 = buffer.createAnchor(m.endX, m.endY);
      _anchors
        ..add(p1)
        ..add(p2);
      final Color color = i == _current ? terminalSearchCurrentOverlay : terminalSearchHitOverlay;
      _highlights.add(controller.highlight(p1: p1, p2: p2, color: color));
      if (i == _current) _currentAnchor = p1;
    }
  }

  @override
  void dispose() {
    if (_active) terminal.removeListener(_onTerminal);
    _refresh?.cancel();
    _clearMarks();
    super.dispose();
  }
}
