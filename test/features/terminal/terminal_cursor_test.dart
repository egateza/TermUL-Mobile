import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:termul_mobile/core/models/app_settings.dart';
import 'package:termul_mobile/features/terminal/terminal_cursor.dart';
import 'package:termul_mobile/features/terminal/terminal_palette.dart';
import 'package:xterm/xterm.dart';

import 'terminal_screen_test.dart' show pumpTerminal, terminalView;

TerminalCursorOverlayState _cursor(WidgetTester tester) =>
    tester.state<TerminalCursorOverlayState>(find.byType(TerminalCursorOverlay));

/// Memberi fokus ke terminal (kedip hanya saat fokus).
Future<void> _focus(WidgetTester tester) async {
  _cursor(tester).widget.focusNode.requestFocus();
  await tester.pump();
}

void main() {
  group('cursorRect', () {
    const cell = Rect.fromLTWH(10, 20, 8, 20);
    const m = CursorMetrics(baseline: 15, ascent: 11, descent: 3);

    test('blok memenuhi sel', () {
      expect(cursorRect(CursorShape.block, cell, m), cell);
    });

    test('garis bawah tepat di bawah ekor huruf, selebar sel, setebal 1', () {
      final r = cursorRect(CursorShape.underline, cell, m);
      expect(r, const Rect.fromLTRB(10, 37, 18, 38)); // 20 + 15 + 3 = 38
    });

    test('garis tegak dari puncak huruf sampai ekor, di kiri sel', () {
      final r = cursorRect(CursorShape.bar, cell, m);
      expect(r, const Rect.fromLTRB(10, 24, 11, 38)); // 20 + 15 - 11 = 24
    });

    test('ekor yang melewati sel dijepit ke dalam sel', () {
      const deep = CursorMetrics(baseline: 18, ascent: 20, descent: 6);
      final under = cursorRect(CursorShape.underline, cell, deep);
      expect(under.bottom, cell.bottom);
      final bar = cursorRect(CursorShape.bar, cell, deep);
      expect(bar.top, cell.top);
      expect(bar.bottom, cell.bottom);
    });
  });

  test('CursorMetrics: baseline di dalam sel, makin ke bawah bila baris makin renggang', () {
    const tight = TerminalStyle(fontSize: 13, height: 1.0);
    const loose = TerminalStyle(fontSize: 13, height: 2.0);
    final a = CursorMetrics.of(tight, 13);
    final b = CursorMetrics.of(loose, 26);
    expect(a.baseline, inExclusiveRange(0, 13));
    expect(b.baseline, greaterThan(a.baseline));
    expect(a.ascent, greaterThan(0));
    expect(a.descent, greaterThan(0));
  });

  group('layar terminal', () {
    testWidgets('kursor bawaan xterm transparan; kursor sendiri garis bawah di sel kursor', (tester) async {
      final rig = await pumpTerminal(tester);
      expect(terminalView(tester).theme.cursor.a, 0);
      expect(termulTerminalTheme.cursor.a, 1);
      await _focus(tester);
      rig.session.terminal.write('abc');
      await tester.pump();
      final rect = _cursor(tester).paintedRect!;
      expect(rect.height, cursorLineThickness);
      expect(rect.width, greaterThan(cursorLineThickness));
      final view = terminalView(tester);
      final cellWidth = rect.width;
      expect(rect.left, closeTo(view.padding!.left + 3 * cellWidth, 0.01));
    });

    testWidgets('berkedip tiap 530 ms dan menyala lagi saat kursor berpindah', (tester) async {
      final rig = await pumpTerminal(tester);
      await _focus(tester);
      expect(_cursor(tester).blinking, isTrue);
      expect(_cursor(tester).visiblePhase, isTrue);
      await tester.pump(cursorBlinkHalfPeriod);
      expect(_cursor(tester).visiblePhase, isFalse);
      expect(_cursor(tester).paintedRect, isNull);
      await tester.pump(cursorBlinkHalfPeriod);
      expect(_cursor(tester).visiblePhase, isTrue);
      await tester.pump(cursorBlinkHalfPeriod);
      expect(_cursor(tester).visiblePhase, isFalse);
      rig.session.terminal.write('x');
      await tester.pump();
      expect(_cursor(tester).visiblePhase, isTrue);
      expect(_cursor(tester).paintedRect, isNotNull);
    });

    testWidgets('kedip dimatikan: kursor tetap menyala', (tester) async {
      await pumpTerminal(tester, cursorBlink: false);
      await _focus(tester);
      expect(_cursor(tester).blinking, isFalse);
      await tester.pump(cursorBlinkHalfPeriod * 3);
      expect(_cursor(tester).paintedRect, isNotNull);
    });

    testWidgets('animasi dikurangi di sistem: tidak berkedip', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
        disableAnimations: true,
      );
      addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
      await pumpTerminal(tester);
      await _focus(tester);
      expect(_cursor(tester).blinking, isFalse);
    });

    testWidgets('tidak fokus: kotak berongga selebar sel, tanpa kedip', (tester) async {
      await pumpTerminal(tester);
      _cursor(tester).widget.focusNode.unfocus();
      await tester.pump();
      await tester.pump(); // perubahan fokus tergambar di frame berikutnya
      expect(_cursor(tester).blinking, isFalse);
      final rect = _cursor(tester).paintedRect!;
      expect(rect.height, greaterThan(cursorLineThickness));
    });

    testWidgets('blok dan garis tegak', (tester) async {
      await pumpTerminal(tester, cursorShape: CursorShape.block, cursorBlink: false);
      await _focus(tester);
      final block = _cursor(tester).paintedRect!;
      expect(block.height, greaterThan(cursorLineThickness));
      expect(block.width, greaterThan(cursorLineThickness));
    });

    testWidgets('program menyembunyikan kursor (ESC [?25l): tidak digambar', (tester) async {
      final rig = await pumpTerminal(tester, cursorBlink: false);
      await _focus(tester);
      rig.session.terminal.write('\x1b[?25l');
      await tester.pump();
      expect(_cursor(tester).paintedRect, isNull);
      rig.session.terminal.write('\x1b[?25h');
      await tester.pump();
      expect(_cursor(tester).paintedRect, isNotNull);
    });
  });
}
