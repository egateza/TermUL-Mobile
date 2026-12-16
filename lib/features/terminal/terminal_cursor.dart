import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:xterm/xterm.dart';
// RenderTerminal tidak diekspor xterm 4.0.0; dibutuhkan untuk mengubah sel menjadi posisi layar (lampiran A8).
// ignore: implementation_imports
import 'package:xterm/src/ui/render.dart' show RenderTerminal;

import '../../core/models/app_settings.dart' show CursorShape;
import '../../shared/widgets/blink.dart';
import 'terminal_palette.dart';

/// Kursor terminal yang digambar sendiri, padanan opsi "Kursor terminal" TermUL desktop Java: bentuk (blok, garis
/// bawah, garis tegak) dan kedip. xterm 4.0.0 tidak bisa berkedip dan menaruh garis bawahnya di dasar sel (jauh di
/// bawah huruf bila tinggi baris 1,3-2), jadi kursor bawaannya dibuat transparan ([termulTerminalViewTheme]).

/// Setengah periode kedip kursor; sama dengan [blinkHalfPeriod] yang juga dipakai wordmark.
const cursorBlinkHalfPeriod = blinkHalfPeriod;

/// Tebal garis kursor (garis bawah dan tegak), dp. Sama dengan Java (1 px); semula 2 dp, ditipiskan atas permintaan
/// pemilik 2026-12-16.
const cursorLineThickness = 1.0;

/// Letak huruf di dalam satu sel terminal, dari atas sel (dp).
class CursorMetrics {
  const CursorMetrics({required this.baseline, required this.ascent, required this.descent});

  /// Mengukur font [style] dengan tinggi sel [cellHeight] (dari `RenderTerminal.cellSize`, jadi skala teks sistem
  /// sudah termasuk). Flutter membagi ruang tinggi baris sebanding ascent dan descent (`leadingDistribution`
  /// proporsional), jadi baseline = tinggi sel x ascent / (ascent + descent).
  factory CursorMetrics.of(TerminalStyle style, double cellHeight) {
    final painter = TextPainter(
      text: TextSpan(
        text: 'Hg',
        style: TextStyle(
          fontSize: style.fontSize,
          fontFamily: style.fontFamily,
          fontFamilyFallback: style.fontFamilyFallback,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final lines = painter.computeLineMetrics();
    painter.dispose();
    if (lines.isEmpty) return CursorMetrics(baseline: cellHeight * 0.78, ascent: cellHeight * 0.6, descent: 0);
    final natural = lines.first;
    final ascent = natural.ascent;
    final descent = natural.descent;
    final total = ascent + descent;
    if (total <= 0) return CursorMetrics(baseline: cellHeight * 0.78, ascent: cellHeight * 0.6, descent: 0);
    // Skala teks sistem: tinggi sel = fontSize x height x skala.
    final scale = cellHeight / (style.fontSize * style.height);
    return CursorMetrics(baseline: cellHeight * ascent / total, ascent: ascent * scale, descent: descent * scale);
  }

  final double baseline;
  final double ascent;
  final double descent;
}

/// Area kursor di dalam [cell]. Garis bawah tepat di bawah ekor huruf (`g`, `y`), garis tegak dari puncak huruf
/// sampai ekor, keduanya selalu di dalam sel (sama dengan `LineCursor` Java). Blok memenuhi sel.
Rect cursorRect(CursorShape shape, Rect cell, CursorMetrics m, {double thickness = cursorLineThickness}) {
  final t = math.min(thickness, cell.height);
  final bottom = (cell.top + m.baseline + m.descent).clamp(cell.top + t, cell.bottom);
  final top = (cell.top + m.baseline - m.ascent).clamp(cell.top, bottom - t);
  return switch (shape) {
    CursorShape.block => cell,
    CursorShape.underline => Rect.fromLTRB(cell.left, bottom - t, cell.right, bottom),
    CursorShape.bar => Rect.fromLTRB(cell.left, top, cell.left + math.min(t, cell.width), bottom),
  };
}

/// Menggambar kursor di atas [TerminalView] yang memakai [viewKey]. Harus menutupi persis area `TerminalView` (sama-sama
/// memenuhi `Stack`), seperti `SelectionHandles`. Tidak menerima sentuhan.
///
/// Berkedip hanya bila [blink], terminal fokus, layar terlihat (tidak tertutup layar lain, aplikasi tidak di latar
/// belakang), dan animasi tidak dikurangi; selain itu kursor tetap menyala. Kursor menyala lagi setiap kali berpindah
/// (mengetik), seperti di Java. Tidak fokus: kotak berongga, seperti xterm.
class TerminalCursorOverlay extends StatefulWidget {
  const TerminalCursorOverlay({
    super.key,
    required this.terminal,
    required this.viewKey,
    required this.scrollController,
    required this.focusNode,
    required this.textStyle,
    this.padding = EdgeInsets.zero,
    this.shape = CursorShape.underline,
    this.blink = true,
  });

  final Terminal terminal;
  final GlobalKey<TerminalViewState> viewKey;
  final ScrollController scrollController;
  final FocusNode focusNode;
  final TerminalStyle textStyle;

  /// `TerminalView.padding` yang sama. xterm memasangnya di luar `RenderTerminal`, jadi `getOffset` belum
  /// menghitungnya.
  final EdgeInsets padding;
  final CursorShape shape;
  final bool blink;

  @override
  State<TerminalCursorOverlay> createState() => TerminalCursorOverlayState();
}

class TerminalCursorOverlayState extends State<TerminalCursorOverlay> with BlinkStateMixin {
  (int, int)? _lastCell;
  CursorMetrics? _metrics;
  (TerminalStyle, double)? _metricsKey;

  /// Kursor sedang berkedip (untuk tes).
  bool get blinking => isBlinking;

  /// Fase kedip saat ini (untuk tes).
  bool get visiblePhase => blinkOn;

  /// Area kursor yang digambar pada build terakhir (koordinat `TerminalView`); null bila tidak tergambar (untuk tes).
  Rect? get paintedRect => _painted;
  Rect? _painted;

  @override
  void initState() {
    super.initState();
    _listen(widget);
  }

  @override
  bool get wantsBlink => widget.blink && widget.focusNode.hasFocus;

  @override
  void applyBlink(VoidCallback update) => _changed(update);

  @override
  void didUpdateWidget(TerminalCursorOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.terminal != widget.terminal ||
        oldWidget.scrollController != widget.scrollController ||
        oldWidget.focusNode != widget.focusNode) {
      _unlisten(oldWidget);
      _listen(widget);
    }
    syncBlink();
  }

  @override
  void dispose() {
    _unlisten(widget);
    super.dispose();
  }

  void _listen(TerminalCursorOverlay w) {
    w.terminal.addListener(_onTerminal);
    w.scrollController.addListener(_changed);
    w.focusNode.addListener(_onFocus);
  }

  void _unlisten(TerminalCursorOverlay w) {
    w.terminal.removeListener(_onTerminal);
    w.scrollController.removeListener(_changed);
    w.focusNode.removeListener(_onFocus);
  }

  void _onFocus() {
    syncBlink();
    _changed();
  }

  /// Kursor berpindah (mengetik, keluaran server): nyalakan lagi dan mulai hitungan kedip dari awal.
  void _onTerminal() {
    final buffer = widget.terminal.buffer;
    final cell = (buffer.cursorX, buffer.absoluteCursorY);
    if (cell != _lastCell) {
      _lastCell = cell;
      restartBlink();
    }
    _changed();
  }

  /// Pendengar bisa terpanggil saat layout (gulir); tunda ke akhir frame bila begitu.
  void _changed([VoidCallback? update]) {
    if (!mounted) return;
    if (SchedulerBinding.instance.schedulerPhase == SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(update ?? () {});
      });
    } else {
      setState(update ?? () {});
    }
  }

  RenderTerminal? get _render => widget.viewKey.currentState?.renderTerminal;

  @override
  Widget build(BuildContext context) {
    final render = _render;
    if (render == null || !render.attached) {
      // TerminalView belum di-layout pada frame pertama.
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted && _render != null) setState(() {});
      });
      return const SizedBox.expand();
    }
    final terminal = widget.terminal;
    final focused = widget.focusNode.hasFocus;
    Rect? rect;
    if (terminal.cursorVisibleMode && (blinkOn || !focused)) {
      final buffer = terminal.buffer;
      final topLeft = render.getOffset(CellOffset(buffer.cursorX, buffer.absoluteCursorY)) + widget.padding.topLeft;
      final cell = topLeft & render.cellSize;
      final key = (widget.textStyle, render.cellSize.height);
      if (_metricsKey != key) {
        _metricsKey = key;
        _metrics = CursorMetrics.of(widget.textStyle, render.cellSize.height);
      }
      rect = focused ? cursorRect(widget.shape, cell, _metrics!) : cell;
    }
    _painted = rect;
    return IgnorePointer(
      child: CustomPaint(
        size: Size.infinite,
        painter: _CursorPainter(rect: rect, hollow: !focused),
      ),
    );
  }
}

class _CursorPainter extends CustomPainter {
  _CursorPainter({required this.rect, required this.hollow});

  final Rect? rect;
  final bool hollow;

  @override
  void paint(Canvas canvas, Size size) {
    final r = rect;
    if (r == null) return;
    final paint = Paint()..color = termulTerminalTheme.cursor;
    if (hollow) {
      paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1;
      canvas.drawRect(r.deflate(0.5), paint);
    } else {
      canvas.drawRect(r, paint);
    }
  }

  @override
  bool shouldRepaint(_CursorPainter old) => old.rect != rect || old.hollow != hollow;
}

/// Contoh bentuk kursor di Pengaturan (di sebelah label "Bentuk kursor"), satu sel berisi huruf `g`.
class CursorShapeSample extends StatelessWidget {
  const CursorShapeSample({super.key, required this.shape, required this.textStyle});

  final CursorShape shape;
  final TextStyle textStyle;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(size: const Size(16, 26), painter: _SamplePainter(shape, textStyle)),
  );
}

class _SamplePainter extends CustomPainter {
  _SamplePainter(this.shape, this.textStyle);

  final CursorShape shape;
  final TextStyle textStyle;

  @override
  void paint(Canvas canvas, Size size) {
    final style = TerminalStyle(
      fontSize: 16,
      height: 1.3,
      fontFamily: textStyle.fontFamily ?? 'monospace',
      fontFamilyFallback: textStyle.fontFamilyFallback ?? const ['monospace'],
    );
    final cellHeight = style.fontSize * style.height;
    final cell = Rect.fromLTWH(0, (size.height - cellHeight) / 2, size.width, cellHeight);
    final m = CursorMetrics.of(style, cellHeight);
    final text = TextPainter(
      text: TextSpan(
        text: 'g',
        style: style.toTextStyle(color: textStyle.color),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    if (shape != CursorShape.block) text.paint(canvas, Offset((size.width - text.width) / 2, cell.top));
    text.dispose();
    canvas.drawRect(cursorRect(shape, cell, m), Paint()..color = termulTerminalTheme.cursor);
  }

  @override
  bool shouldRepaint(_SamplePainter old) => old.shape != shape || old.textStyle != textStyle;
}
