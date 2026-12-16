import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:termul_mobile/features/terminal/terminal_bell.dart';

import 'terminal_screen_test.dart' show pumpTerminal;

const _vibrate = MethodChannel('io.github.egateza.termul/vibrate');

/// Mencatat panggilan getar ke kanal native (bukan `HapticFeedback`, yang ikut mati bila getar sentuh sistem mati).
List<String> _recordHaptics(WidgetTester tester) {
  final calls = <String>[];
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(_vibrate, (call) async {
    calls.add(call.method);
    return null;
  });
  addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(_vibrate, null));
  return calls;
}

BellShakeState _shake(WidgetTester tester) => tester.state<BellShakeState>(find.byType(BellShake));

void main() {
  group('BellLimiter', () {
    test('bell beruntun hanya bereaksi sekali per jeda 150 ms, sama dengan desktop', () {
      final limit = BellLimiter();
      const ms = Duration(milliseconds: 1);
      expect(limit.allow(ms * 1000), isTrue);
      expect(limit.allow(ms * 1010), isFalse);
      expect(limit.allow(ms * 1149), isFalse);
      expect(limit.allow(ms * 1150), isTrue);
      expect(limit.allow(ms * 1200), isFalse);
    });
  });

  group('bellShakeOffset', () {
    test('diam di awal dan akhir, meredam, tidak melewati simpangan terbesar', () {
      expect(bellShakeOffset(0), 0);
      expect(bellShakeOffset(1), 0);
      var maxEarly = 0.0;
      var maxLate = 0.0;
      for (var i = 1; i < 100; i++) {
        final t = i / 100;
        final x = bellShakeOffset(t).abs();
        expect(x, lessThanOrEqualTo(bellShakeAmplitude));
        if (t < 0.3) maxEarly = x > maxEarly ? x : maxEarly;
        if (t > 0.7) maxLate = x > maxLate ? x : maxLate;
      }
      expect(maxEarly, greaterThan(bellShakeAmplitude / 2));
      expect(maxLate, lessThan(maxEarly));
    });
  });

  group('layar terminal', () {
    testWidgets('bell dari server: HP bergetar dan layar bergoyang lalu kembali diam', (tester) async {
      final haptics = _recordHaptics(tester);
      final rig = await pumpTerminal(tester);
      expect(_shake(tester).shaking, isFalse);
      final title = find.text('app-01');
      final rest = tester.getTopLeft(title);
      rig.shell.emit([0x07]);
      await tester.pump();
      expect(haptics, ['bell']);
      expect(_shake(tester).shaking, isTrue);
      await tester.pump(); // frame pertama animasi (waktu 0)
      await tester.pump(bellShakeDuration ~/ 3);
      final moved = tester.getTopLeft(title);
      expect(moved.dx, isNot(rest.dx));
      expect(moved.dy, rest.dy);
      await tester.pumpAndSettle();
      expect(_shake(tester).shaking, isFalse);
      expect(tester.getTopLeft(title), rest);
    });

    testWidgets('banjir bell dalam satu keluaran hanya bergetar sekali', (tester) async {
      final haptics = _recordHaptics(tester);
      final rig = await pumpTerminal(tester);
      rig.shell.emit(List.filled(500, 0x07));
      await tester.pump();
      expect(haptics, hasLength(1));
      await tester.pumpAndSettle();
    });

    testWidgets('getar dan goyang bisa dimatikan masing-masing', (tester) async {
      final haptics = _recordHaptics(tester);
      final rig = await pumpTerminal(tester, bellVibrate: false);
      rig.shell.emit([0x07]);
      await tester.pump();
      expect(haptics, isEmpty);
      expect(_shake(tester).shaking, isTrue);
      await tester.pumpAndSettle();
    });

    testWidgets('keduanya mati: bell diabaikan', (tester) async {
      final haptics = _recordHaptics(tester);
      final rig = await pumpTerminal(tester, bellVibrate: false, bellShake: false);
      rig.shell.emit([0x07]);
      await tester.pump();
      expect(haptics, isEmpty);
      expect(_shake(tester).shaking, isFalse);
    });

    testWidgets('animasi dikurangi di sistem: tetap bergetar, tidak bergoyang', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
        disableAnimations: true,
      );
      addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
      final haptics = _recordHaptics(tester);
      final rig = await pumpTerminal(tester);
      rig.shell.emit([0x07]);
      await tester.pump();
      expect(haptics, hasLength(1));
      expect(_shake(tester).shaking, isFalse);
    });

    testWidgets('shell keluar sendiri: bergetar sekali tanpa goyang', (tester) async {
      final haptics = _recordHaptics(tester);
      final rig = await pumpTerminal(tester);
      rig.shell.exitShell();
      await tester.pump();
      expect(haptics, ['bell']);
      expect(_shake(tester).shaking, isFalse);
    });

    testWidgets('keluar sesi mengikuti saklar Getar saat bell', (tester) async {
      final haptics = _recordHaptics(tester);
      final rig = await pumpTerminal(tester, bellVibrate: false);
      rig.shell.exitShell();
      await tester.pump();
      expect(haptics, isEmpty);
    });

    testWidgets('sambungan putus (tanpa exit-status) tidak bergetar', (tester) async {
      final haptics = _recordHaptics(tester);
      final rig = await pumpTerminal(tester);
      rig.shell.drop();
      await tester.pump();
      expect(haptics, isEmpty);
    });

    testWidgets('kembali saat sesi hidup: bergetar sekali saat dialog muncul; Batal dan Putuskan tidak menambah', (
      tester,
    ) async {
      final haptics = _recordHaptics(tester);
      await pumpTerminal(tester);
      await tester.tap(find.bySemanticsLabel('Kembali'));
      await tester.pumpAndSettle();
      expect(find.text('Putuskan sambungan?'), findsOneWidget);
      expect(haptics, ['bell']);
      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();
      expect(haptics, ['bell']);
      await tester.tap(find.bySemanticsLabel('Kembali'));
      await tester.pumpAndSettle();
      expect(haptics, ['bell', 'bell']);
      await tester.tap(find.text('Putuskan'));
      await tester.pumpAndSettle();
      expect(haptics, ['bell', 'bell']);
      expect(find.text('daftar'), findsOneWidget);
    });

    testWidgets('tombol kembali sistem juga bergetar saat sesi hidup', (tester) async {
      final haptics = _recordHaptics(tester);
      await pumpTerminal(tester);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Putuskan sambungan?'), findsOneWidget);
      expect(haptics, ['bell']);
    });

    testWidgets('kembali setelah sesi berakhir: langsung keluar tanpa getar', (tester) async {
      final haptics = _recordHaptics(tester);
      final rig = await pumpTerminal(tester);
      rig.shell.drop();
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Kembali'));
      await tester.pumpAndSettle();
      expect(find.text('daftar'), findsOneWidget);
      expect(haptics, isEmpty);
    });

    testWidgets('dialog pilihan keluar (ada Tetap terhubung) juga bergetar saat muncul', (tester) async {
      final haptics = _recordHaptics(tester);
      var kept = 0;
      await pumpTerminal(tester, onKeepInBackground: () => kept++);
      await tester.tap(find.bySemanticsLabel('Kembali'));
      await tester.pumpAndSettle();
      expect(haptics, ['bell']);
      await tester.tap(find.text('Tetap terhubung di latar belakang'));
      await tester.pumpAndSettle();
      expect(kept, 1);
      expect(haptics, ['bell']);
    });

    testWidgets('getar saat kembali mengikuti saklar Getar saat bell', (tester) async {
      final haptics = _recordHaptics(tester);
      await pumpTerminal(tester, bellVibrate: false);
      await tester.tap(find.bySemanticsLabel('Kembali'));
      await tester.pumpAndSettle();
      expect(find.text('Putuskan sambungan?'), findsOneWidget);
      expect(haptics, isEmpty);
    });

    testWidgets('aplikasi di latar belakang: bell diabaikan', (tester) async {
      final haptics = _recordHaptics(tester);
      final rig = await pumpTerminal(tester);
      for (final s in [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused]) {
        tester.binding.handleAppLifecycleStateChanged(s);
      }
      addTearDown(() {
        for (final s in [AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]) {
          tester.binding.handleAppLifecycleStateChanged(s);
        }
      });
      rig.shell.emit([0x07]);
      await tester.pump();
      expect(haptics, isEmpty);
      expect(_shake(tester).shaking, isFalse);
    });
  });
}
