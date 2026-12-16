import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:termul_mobile/features/terminal/terminal_palette.dart';
import 'package:termul_mobile/features/terminal/terminal_search.dart';
import 'package:termul_mobile/features/terminal/terminal_search_bar.dart';
import 'package:termul_mobile/core/storage/ui_state_repository.dart' show ButtonPosition;
import 'package:xterm/xterm.dart';

import 'terminal_screen_test.dart' show pumpTerminal, terminalView;

Terminal _term(String text, {int cols = 80, int rows = 24}) {
  final t = Terminal(maxLines: 1000);
  t.resize(cols, rows);
  t.write(text);
  return t;
}

void main() {
  group('findInBuffer', () {
    test('kata kunci kosong: tanpa hasil', () {
      final r = findInBuffer(_term('apa saja').buffer, '');
      expect(r.matches, isEmpty);
      expect(r.truncated, isFalse);
    });

    test('urut dari atas ke bawah, tanpa membedakan huruf besar dan kecil secara bawaan', () {
      final r = findInBuffer(_term('Error satu\r\nok\r\nerror dua ERROR').buffer, 'error');
      expect(r.matches, const [
        TerminalSearchMatch(0, 0, 5, 0),
        TerminalSearchMatch(0, 2, 5, 2),
        TerminalSearchMatch(10, 2, 15, 2),
      ]);
    });

    test('matchCase membedakan huruf besar dan kecil', () {
      final r = findInBuffer(_term('Error error ERROR').buffer, 'error', matchCase: true);
      expect(r.matches, const [TerminalSearchMatch(6, 0, 11, 0)]);
    });

    test('karakter khusus regex dicari apa adanya', () {
      final r = findInBuffer(_term('a.b axb [x] (y)').buffer, 'a.b');
      expect(r.matches, const [TerminalSearchMatch(0, 0, 3, 0)]);
      expect(findInBuffer(_term('[x] (y)').buffer, '(y)').matches, const [TerminalSearchMatch(4, 0, 7, 0)]);
    });

    test('teks yang terlipat di tepi layar tetap ditemukan, berakhir di baris berikutnya', () {
      final r = findInBuffer(_term('abcdefghijklm', cols: 10).buffer, 'ijk');
      expect(r.matches, const [TerminalSearchMatch(8, 0, 1, 1)]);
    });

    test('karakter lebar (CJK) memakai dua sel', () {
      final buffer = _term('漢字abc').buffer;
      expect(findInBuffer(buffer, 'a').matches, const [TerminalSearchMatch(4, 0, 5, 0)]);
      expect(findInBuffer(buffer, '字a').matches, const [TerminalSearchMatch(2, 0, 5, 0)]);
    });

    test('sel kosong di tengah baris dibaca sebagai spasi', () {
      // Kursor dipindah ke kolom 6 (ESC [ 7 G) tanpa menulis sel 3-5.
      final r = findInBuffer(_term('ab\x1b[7Gcd').buffer, 'b    c');
      expect(r.matches, const [TerminalSearchMatch(1, 0, 7, 0)]);
    });

    test('lebih dari batas: yang diambil hasil terbaru (paling bawah), ditandai terpotong', () {
      final text = List.generate(30, (i) => 'x$i').join('\r\n');
      final r = findInBuffer(_term(text, rows: 40).buffer, 'x', limit: 10);
      expect(r.matches, hasLength(10));
      expect(r.truncated, isTrue);
      expect(r.matches.first.startY, 20);
      expect(r.matches.last.startY, 29);
    });
  });

  group('TerminalSearch', () {
    late Terminal terminal;
    late TerminalController controller;
    late TerminalSearch search;

    void setUpWith(String text) {
      terminal = _term(text);
      controller = TerminalController();
      search = TerminalSearch(terminal: terminal, controller: controller, refreshDelay: Duration.zero);
      // Dijalankan terbalik: pencarian dibuang lebih dulu, seperti di layar terminal.
      addTearDown(controller.dispose);
      addTearDown(search.dispose);
    }

    test('dibuka: hasil pertama yang dipilih paling bawah, semua hasil ditandai', () {
      setUpWith('foo 1\r\nbar\r\nfoo 2\r\nfoo 3');
      search.open();
      search.query = 'foo';
      expect(search.matches, hasLength(3));
      expect(search.current, 2);
      expect(controller.highlights, hasLength(3));
      expect(controller.highlights.where((h) => h.color == terminalSearchCurrentOverlay), hasLength(1));
      expect(controller.highlights.where((h) => h.color == terminalSearchHitOverlay), hasLength(2));
      expect(controller.highlights.firstWhere((h) => h.color == terminalSearchCurrentOverlay).range!.begin.y, 3);
    });

    test('Sebelumnya naik, Berikutnya turun, dan keduanya berputar', () {
      setUpWith('foo\r\nfoo\r\nfoo');
      search
        ..open()
        ..query = 'foo';
      final jumps = search.jumps;
      search.previous();
      expect(search.current, 1);
      search.previous();
      search.previous();
      expect(search.current, 2);
      search.next();
      expect(search.current, 0);
      expect(search.jumps, jumps + 4);
    });

    test('kata kunci ditambah: hasil yang masih cocok tidak berpindah, yang tidak cocok naik ke atasnya', () {
      setUpWith('foo bar\r\nfoo\r\nfoo baz\r\nfoo');
      search
        ..open()
        ..query = 'f'
        ..previous()
        ..previous();
      expect(search.currentMatch!.startY, 1);
      search.query = 'fo';
      expect(search.currentMatch!.startY, 1);
      search.query = 'foo b';
      // Baris 1 tidak cocok lagi: pindah ke hasil di atasnya, bukan ke paling bawah.
      expect(search.currentMatch!.startY, 0);
    });

    test('Aa: hasil dihitung ulang tanpa pindah bila masih cocok', () {
      setUpWith('Foo\r\nfoo\r\nFOO');
      search
        ..open()
        ..query = 'foo'
        ..previous();
      expect(search.currentMatch!.startY, 1);
      search.matchCase = true;
      expect(search.matches, hasLength(1));
      expect(search.currentMatch!.startY, 1);
    });

    test('tidak ditemukan: tanpa pilihan dan tanpa penanda', () {
      setUpWith('foo');
      search
        ..open()
        ..query = 'zzz';
      expect(search.current, -1);
      expect(search.currentMatch, isNull);
      expect(controller.highlights, isEmpty);
      search.previous();
      expect(search.current, -1);
    });

    test('ditutup: kata kunci dan Aa kembali kosong', () {
      setUpWith('foo');
      search
        ..open()
        ..query = 'foo'
        ..matchCase = true;
      search.close();
      expect(search.query, '');
      expect(search.matchCase, isFalse);
      search.open();
      expect(search.matches, isEmpty);
    });

    test('ditutup: penanda dihapus, dibuka lagi mulai dari bawah', () {
      setUpWith('foo\r\nfoo');
      search
        ..open()
        ..query = 'foo'
        ..previous();
      search.close();
      expect(controller.highlights, isEmpty);
      expect(search.active, isFalse);
      search
        ..open()
        ..query = 'foo';
      expect(search.current, 1);
    });

    test('keluaran baru: dicari ulang tanpa memindah pilihan dan tanpa menambah jumps', () async {
      setUpWith('foo\r\nfoo\r\n');
      search
        ..open()
        ..query = 'foo'
        ..previous();
      final jumps = search.jumps;
      terminal.write('foo\r\n');
      await Future<void>.delayed(const Duration(milliseconds: 5));
      expect(search.matches, hasLength(3));
      expect(search.currentMatch!.startY, 0);
      expect(search.jumps, jumps);
    });

    test('penanda dibuang saat ditutup (anchor dilepas dari baris)', () {
      setUpWith('foo');
      search
        ..open()
        ..query = 'foo';
      final h = controller.highlights.single;
      expect(h.p1.attached, isTrue);
      search.close();
      expect(h.p1.attached, isFalse);
      expect(h.p2.attached, isFalse);
    });
  });

  group('layar terminal', () {
    Finder fab() => find.byType(TerminalSearchButton);

    testWidgets('tombol cari tembus pandang, jelas saat ditekan; tekan tahan menampilkan tooltip', (tester) async {
      await pumpTerminal(tester);
      expect(fab(), findsOneWidget);
      final state = tester.state<TerminalSearchButtonState>(fab());
      expect(state.opacity, TerminalSearchButton.idleOpacity);
      final opacity = find.descendant(of: fab(), matching: find.byType(Opacity));
      expect(tester.widget<Opacity>(opacity.first).opacity, TerminalSearchButton.idleOpacity);

      final gesture = await tester.startGesture(tester.getCenter(fab()));
      await tester.pump();
      expect(state.opacity, 1);
      expect(tester.widget<Opacity>(opacity.first).opacity, 1);
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Cari di terminal'), findsOneWidget);
      await gesture.up();
      await tester.pump();
      expect(state.opacity, TerminalSearchButton.idleOpacity);
      // Tekan tahan tidak membuka kotak cari.
      expect(find.byType(TerminalSearchBar), findsNothing);
      await tester.pumpAndSettle(const Duration(seconds: 3));
    });

    testWidgets('mengetik menampilkan jumlah hasil; Sebelumnya dan Berikutnya; Tidak ada', (tester) async {
      final rig = await pumpTerminal(tester);
      rig.session.terminal.write('ls\r\nfoo\r\nbar\r\nfoo\r\n');
      await tester.pump();
      await tester.tap(fab());
      await tester.pumpAndSettle();
      expect(find.byType(TerminalSearchBar), findsOneWidget);
      expect(fab(), findsNothing);

      await tester.enterText(find.byType(TextField), 'foo');
      await tester.pump();
      expect(find.text('2 dari 2'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Sebelumnya'));
      await tester.pump();
      expect(find.text('1 dari 2'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Berikutnya'));
      await tester.pump();
      expect(find.text('2 dari 2'), findsOneWidget);

      // Enter keyboard = Sebelumnya, keyboard tetap terbuka.
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pump();
      expect(find.text('1 dari 2'), findsOneWidget);
      expect(tester.testTextInput.isVisible, isTrue);

      await tester.enterText(find.byType(TextField), 'zzz');
      await tester.pump();
      expect(find.text('Tidak ada'), findsOneWidget);
    });

    testWidgets('Aa membedakan huruf besar dan kecil', (tester) async {
      final rig = await pumpTerminal(tester);
      rig.session.terminal.write('Foo foo FOO\r\n');
      await tester.pump();
      await tester.tap(fab());
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'foo');
      await tester.pump();
      expect(find.text('3 dari 3'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Bedakan huruf besar dan kecil'));
      await tester.pump();
      expect(find.text('1 dari 1'), findsOneWidget);
    });

    testWidgets('hasil di riwayat digulir ke tengah layar', (tester) async {
      final rig = await pumpTerminal(tester);
      rig.session.terminal.write('jarum\r\n${List.generate(200, (i) => 'baris $i\r\n').join()}');
      await tester.pumpAndSettle();
      final scroll = terminalView(tester).scrollController!;
      expect(scroll.position.pixels, scroll.position.maxScrollExtent);
      await tester.tap(fab());
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'jarum');
      await tester.pump();
      expect(scroll.position.pixels, 0);
    });

    testWidgets('tombol kembali menutup kotak cari lebih dulu, tanpa dialog keluar', (tester) async {
      final rig = await pumpTerminal(tester);
      rig.session.terminal.write('foo\r\n');
      await tester.tap(fab());
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'foo');
      await tester.pump();
      expect(rig.session.terminal.buffer.lines.length, greaterThan(0));
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(TerminalSearchBar), findsNothing);
      expect(fab(), findsOneWidget);
      expect(find.text('daftar'), findsNothing);
      expect(find.text('Tetap terhubung di latar belakang'), findsNothing);
    });

    testWidgets('buka dan tutup beranimasi: kotak cari membentang dari kanan, tombol memudar', (tester) async {
      await pumpTerminal(tester);
      RenderBox barClip() => tester.renderObject<RenderBox>(
        find.ancestor(of: find.byType(TerminalSearchBar), matching: find.byType(ClipRect)).first,
      );
      TerminalSearchRevealState reveal() => tester.state(find.byType(TerminalSearchReveal));

      await tester.tap(fab());
      await tester.pump();
      await tester.pump(terminalSearchOpenDuration ~/ 2);
      expect(reveal().progress, inExclusiveRange(0, 1));
      expect(find.byType(TerminalSearchBar), findsOneWidget);
      expect(fab(), findsOneWidget);
      final full = tester.getSize(find.byType(TerminalSearchBar)).width;
      expect(barClip().size.width, lessThan(full));
      // Ujung kanan kotak cari menempel ke kanan sejak awal (membentang dari posisi tombol).
      expect(tester.getTopRight(find.byType(ClipRect).last).dx, greaterThan(full / 2));

      await tester.pumpAndSettle();
      expect(reveal().progress, 1);
      expect(fab(), findsNothing);
      expect(barClip().size.width, full);

      await tester.tap(find.bySemanticsLabel('Tutup pencarian'));
      await tester.pump();
      await tester.pump(terminalSearchCloseDuration ~/ 2);
      expect(reveal().progress, inExclusiveRange(0, 1));
      expect(find.byType(TerminalSearchBar), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.byType(TerminalSearchBar), findsNothing);
      expect(fab(), findsOneWidget);
    });

    testWidgets('animasi dikurangi di sistem: langsung berganti', (tester) async {
      await pumpTerminal(tester);
      tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
        disableAnimations: true,
      );
      addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
      await tester.pump();
      await tester.tap(fab());
      await tester.pump();
      expect(tester.state<TerminalSearchRevealState>(find.byType(TerminalSearchReveal)).progress, 1);
      await tester.pump();
      expect(fab(), findsNothing);
      await tester.tap(find.bySemanticsLabel('Tutup pencarian'));
      await tester.pump();
      await tester.pump();
      expect(find.byType(TerminalSearchBar), findsNothing);
    });

    testWidgets('dibuka lagi: kolom kosong', (tester) async {
      final rig = await pumpTerminal(tester);
      rig.session.terminal.write('foo\r\n');
      await tester.tap(fab());
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'foo');
      await tester.pump();
      await tester.tap(find.bySemanticsLabel('Tutup pencarian'));
      await tester.pumpAndSettle();
      await tester.tap(fab());
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, isEmpty);
      expect(find.text('1 dari 1'), findsNothing);
    });

    testWidgets('tekan tahan lalu seret: tombol mengikuti jari, lalu meluncur ke pojok terdekat', (tester) async {
      final moved = <ButtonPosition>[];
      await pumpTerminal(tester, onSearchButtonMoved: moved.add);
      final area = tester.getRect(find.byType(TerminalSearchReveal));
      final start = tester.getRect(fab());
      expect(start.right, closeTo(area.right - TerminalSearchReveal.inset, 0.5));
      expect(start.top, closeTo(area.top + TerminalSearchReveal.inset, 0.5));

      final g = await tester.startGesture(start.center);
      await tester.pump(const Duration(milliseconds: 600));
      await g.moveBy(const Offset(-20, 20));
      await tester.pump();
      // Ke tengah-bawah agak kiri: tombol boleh di tengah selama diseret.
      final to = Offset(area.width * 0.4 - start.center.dx + area.left, area.height * 0.7 - start.center.dy + area.top);
      await g.moveBy(to - const Offset(-20, 20));
      await tester.pump();
      expect(tester.getRect(fab()).center.dx, closeTo(start.center.dx + to.dx, 0.5));
      await g.up();
      await tester.pump();
      await tester.pump(terminalSearchSnapDuration ~/ 2);
      final mid = tester.getRect(fab());
      expect(mid.left, greaterThan(area.left + TerminalSearchReveal.inset + 1));
      await tester.pumpAndSettle(const Duration(seconds: 3));
      final end = tester.getRect(fab());
      expect(end.left, closeTo(area.left + TerminalSearchReveal.inset, 0.5));
      expect(end.bottom, closeTo(area.bottom - TerminalSearchReveal.inset, 0.5));
      expect(moved, [(x: 0.0, y: 1.0)]);
      // Digeser tidak membuka kotak cari.
      expect(find.byType(TerminalSearchBar), findsNothing);
    });

    testWidgets('tekan lalu seret langsung (tanpa tekan tahan) menggeser tombol', (tester) async {
      final moved = <ButtonPosition>[];
      await pumpTerminal(tester, onSearchButtonMoved: moved.add);
      final area = tester.getRect(find.byType(TerminalSearchReveal));
      final start = tester.getRect(fab());
      final g = await tester.startGesture(start.center);
      await tester.pump(const Duration(milliseconds: 50));
      await g.moveBy(const Offset(-30, 30));
      await tester.pump();
      await g.moveBy(const Offset(-70, 70));
      await tester.pump();
      expect(tester.getRect(fab()).center, start.center + const Offset(-100, 100));
      expect(find.text('Cari di terminal'), findsNothing);
      await g.moveBy(Offset(-area.width, area.height));
      await tester.pump();
      await g.up();
      await tester.pumpAndSettle(const Duration(seconds: 3));
      expect(moved, [(x: 0.0, y: 1.0)]);
      expect(find.byType(TerminalSearchBar), findsNothing);
    });

    testWidgets('ketuk tanpa bergeser tetap membuka kotak cari', (tester) async {
      await pumpTerminal(tester);
      final g = await tester.startGesture(tester.getCenter(fab()));
      await g.moveBy(const Offset(2, 2));
      await g.up();
      await tester.pumpAndSettle();
      expect(find.byType(TerminalSearchBar), findsOneWidget);
    });

    testWidgets('dilepas dekat pojok semula: kembali ke sana, posisi tidak dilaporkan', (tester) async {
      final moved = <ButtonPosition>[];
      await pumpTerminal(tester, onSearchButtonMoved: moved.add);
      final start = tester.getRect(fab());
      final g = await tester.startGesture(start.center);
      await tester.pump(const Duration(milliseconds: 600));
      await g.moveBy(const Offset(-60, 60));
      await tester.pump();
      await g.up();
      await tester.pumpAndSettle(const Duration(seconds: 3));
      expect(tester.getRect(fab()), start);
      expect(moved, isEmpty);
    });

    testWidgets('diseret keluar area: tetap di dalam', (tester) async {
      final moved = <ButtonPosition>[];
      await pumpTerminal(tester, onSearchButtonMoved: moved.add);
      final area = tester.getRect(find.byType(TerminalSearchReveal));
      final g = await tester.startGesture(tester.getCenter(fab()));
      await tester.pump(const Duration(milliseconds: 600));
      await g.moveBy(const Offset(-2000, 30));
      await tester.pump();
      await g.moveBy(const Offset(0, 3000));
      await tester.pump();
      final r = tester.getRect(fab());
      expect(r.left, closeTo(area.left + TerminalSearchReveal.inset, 0.5));
      expect(r.bottom, closeTo(area.bottom - TerminalSearchReveal.inset, 0.5));
      await g.up();
      await tester.pumpAndSettle(const Duration(seconds: 3));
      expect(moved.single, (x: 0.0, y: 1.0));
    });

    testWidgets('tekan tahan tanpa digeser: tooltip saja, posisi tidak dilaporkan', (tester) async {
      final moved = <ButtonPosition>[];
      await pumpTerminal(tester, onSearchButtonMoved: moved.add);
      final at = tester.getRect(fab());
      final g = await tester.startGesture(at.center);
      await tester.pump(const Duration(milliseconds: 600));
      await g.moveBy(const Offset(3, 3));
      await tester.pump();
      expect(find.text('Cari di terminal'), findsOneWidget);
      await g.up();
      await tester.pumpAndSettle(const Duration(seconds: 3));
      expect(moved, isEmpty);
      expect(tester.getRect(fab()), at);
    });

    testWidgets('pojok tersimpan dipakai; kotak cari di bawah, membentang dari kiri', (tester) async {
      await pumpTerminal(tester, searchButton: (x: 0.0, y: 1.0));
      final area = tester.getRect(find.byType(TerminalSearchReveal));
      final r = tester.getRect(fab());
      expect(r.left, closeTo(area.left + TerminalSearchReveal.inset, 0.5));
      expect(r.bottom, closeTo(area.bottom - TerminalSearchReveal.inset, 0.5));
      await tester.tap(fab());
      await tester.pump();
      await tester.pump(terminalSearchOpenDuration ~/ 2);
      final clip = find.ancestor(of: find.byType(TerminalSearchBar), matching: find.byType(ClipRect)).first;
      final rect = tester.getRect(clip);
      expect(rect.left, closeTo(area.left, 0.5));
      expect(rect.bottom, closeTo(area.bottom, 0.5));
      expect(rect.width, lessThan(area.width));
      await tester.pumpAndSettle();
      expect(tester.getRect(find.byType(TerminalSearchBar)).bottom, closeTo(area.bottom, 0.5));
    });

    testWidgets('pojok kanan atas: kotak cari di atas, membentang dari kanan', (tester) async {
      await pumpTerminal(tester);
      final area = tester.getRect(find.byType(TerminalSearchReveal));
      await tester.tap(fab());
      await tester.pump();
      await tester.pump(terminalSearchOpenDuration ~/ 2);
      final clip = find.ancestor(of: find.byType(TerminalSearchBar), matching: find.byType(ClipRect)).first;
      final rect = tester.getRect(clip);
      expect(rect.right, closeTo(area.right, 0.5));
      expect(rect.top, closeTo(area.top, 0.5));
      expect(rect.width, lessThan(area.width));
      await tester.pumpAndSettle();
    });

    testWidgets('pojok tersimpan di tengah (berkas lama) dibulatkan ke pojok terdekat', (tester) async {
      await pumpTerminal(tester, searchButton: (x: 0.3, y: 0.8));
      final area = tester.getRect(find.byType(TerminalSearchReveal));
      final r = tester.getRect(fab());
      expect(r.left, closeTo(area.left + TerminalSearchReveal.inset, 0.5));
      expect(r.bottom, closeTo(area.bottom - TerminalSearchReveal.inset, 0.5));
    });

    testWidgets('tombol cari di kanan bawah: "Ke bawah" bergeser ke kirinya', (tester) async {
      final rig = await pumpTerminal(tester, searchButton: (x: 1.0, y: 1.0));
      rig.session.terminal.write(List.generate(80, (i) => 'baris $i\r\n').join());
      await tester.pumpAndSettle();
      terminalView(tester).scrollController!.jumpTo(0);
      await tester.pump();
      final pill = tester.getRect(find.bySemanticsLabel('Ke bawah'));
      expect(pill.overlaps(tester.getRect(fab())), isFalse);
    });

    testWidgets('Tutup menghapus penanda dan mengembalikan tombol cari', (tester) async {
      final rig = await pumpTerminal(tester);
      rig.session.terminal.write('foo\r\n');
      await tester.tap(fab());
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'foo');
      await tester.pump();
      expect(terminalView(tester).controller!.highlights, hasLength(1));
      await tester.tap(find.bySemanticsLabel('Tutup pencarian'));
      await tester.pumpAndSettle();
      expect(terminalView(tester).controller!.highlights, isEmpty);
      expect(fab(), findsOneWidget);
    });
  });
}
