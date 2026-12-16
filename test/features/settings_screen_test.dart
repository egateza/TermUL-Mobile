import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:termul_mobile/app_providers.dart';
import 'package:termul_mobile/core/models/app_settings.dart';
import 'package:termul_mobile/core/theme/termul_theme.dart';
import 'package:termul_mobile/features/settings/settings_page.dart';
import 'package:termul_mobile/features/settings/settings_screen.dart';

import 'fake_keepalive.dart';
import 'hosts_ui_harness.dart';

/// Membuka Pengaturan dari daftar host lalu kategori [open.category] (bawaan Terminal), dengan penyimpanan palsu yang
/// mencatat setiap simpanan.
class _Setup {
  final saved = <AppSettings>[];
  Object? saveError;

  Future<void> save(AppSettings s) async {
    if (saveError != null) throw saveError!;
    saved.add(s);
  }

  final keepAlive = FakeKeepAlive();

  Future<Harness> open(
    WidgetTester tester, {
    AppSettings initial = const AppSettings(),
    SettingsCategory category = SettingsCategory.terminal,
  }) async {
    final h = Harness(settings: initial, saveSettings: save);
    await h.pump(tester, overrides: [keepAlivePlatformProvider.overrideWithValue(keepAlive)]);
    await tester.tap(find.bySemanticsLabel('Pengaturan'));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsScreen), findsOneWidget);
    await tester.tap(find.byKey(ValueKey('settings-category-${category.name}')));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsPage), findsOneWidget);
    return h;
  }

  /// Membuka menu Pengaturan saja, tanpa masuk kategori.
  Future<Harness> openMenu(WidgetTester tester, {AppSettings initial = const AppSettings()}) async {
    final h = Harness(settings: initial, saveSettings: save);
    await h.pump(tester, overrides: [keepAlivePlatformProvider.overrideWithValue(keepAlive)]);
    await tester.tap(find.bySemanticsLabel('Pengaturan'));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsScreen), findsOneWidget);
    return h;
  }
}

Finder _row(SettingsCategory category) => find.byKey(ValueKey('settings-category-${category.name}'));

/// Teks [text] ada di baris kategori [category] pada menu Pengaturan.
void _expectRowText(SettingsCategory category, String text) => expect(
  find.descendant(of: _row(category), matching: find.text(text)),
  findsOneWidget,
  reason: category.name,
);

AppSettings _current(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(SettingsPage))).read(appSettingsProvider);

double _previewFontSize(WidgetTester tester) {
  final text = tester.widget<Text>(
    find.descendant(of: find.byKey(const ValueKey('settings-preview')), matching: find.byType(Text)),
  );
  return text.textSpan!.style!.fontSize!;
}

/// Menggulir daftar Pengaturan sampai [finder] dibangun, lalu menaruhnya di tengah layar supaya tidak tertutup bilah
/// navigasi bawah (isi Pengaturan makin panjang).
Future<void> _scrollTo(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    200,
    scrollable: find
        .byWidgetPredicate((widget) => widget is Scrollable && widget.axisDirection == AxisDirection.down)
        .first,
  );
  await Scrollable.ensureVisible(tester.element(finder), alignment: 0.5);
  await tester.pumpAndSettle();
}

void main() {
  group('menu kategori', () {
    testWidgets('enam kategori berurutan dengan ringkasan nilai bawaan', (tester) async {
      await _Setup().openMenu(tester);
      final order = [for (final c in SettingsCategory.values) tester.getTopLeft(_row(c)).dy];
      expect(order, [...order]..sort());
      _expectRowText(SettingsCategory.terminal, 'Terminal');
      _expectRowText(SettingsCategory.terminal, '13 px · Kursor: Garis bawah');
      _expectRowText(SettingsCategory.sftp, 'Editor nyala · 5 ekstensi');
      _expectRowText(SettingsCategory.connection, 'Sambung ulang otomatis');
      _expectRowText(SettingsCategory.security, 'Vault dikunci');
      _expectRowText(SettingsCategory.general, 'Bahasa: Ikuti sistem');
      _expectRowText(SettingsCategory.about, 'Tentang');
      expect(find.byKey(const ValueKey('settings-dot-Tentang')), findsNothing);
      // Menu sebagai tab tidak punya tombol Kembali.
      expect(find.bySemanticsLabel('Kembali'), findsNothing);
    });

    testWidgets('ringkasan mengikuti pengaturan; vault tanpa kunci berwarna peringatan', (tester) async {
      await _Setup().openMenu(
        tester,
        initial: const AppSettings(
          terminal: TerminalSettings(fontSize: 16, cursorShape: CursorShape.bar),
          sftpEditor: SftpEditorSettings(enabled: false),
          connection: ConnectionSettings(keepAlive: true),
          security: SecuritySettings(vaultAlwaysOpen: true),
          language: AppLanguage.id,
        ),
      );
      _expectRowText(SettingsCategory.terminal, '16 px · Kursor: Garis tegak');
      _expectRowText(SettingsCategory.sftp, 'Editor mati');
      _expectRowText(SettingsCategory.connection, 'Tetap tersambung di latar belakang');
      _expectRowText(SettingsCategory.general, 'Bahasa: Indonesia');
      final open = tester.widget<Text>(
        find.descendant(of: _row(SettingsCategory.security), matching: find.text('Vault tidak pernah dikunci')),
      );
      expect(open.style?.color, TermulPalette.bad);
    });

    testWidgets('ringkasan diperbarui setelah mengubah isi kategori lalu kembali', (tester) async {
      final setup = _Setup();
      await setup.open(tester);
      await tester.tap(find.bySemanticsLabel('Besarkan font'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Kembali'));
      await tester.pumpAndSettle();
      _expectRowText(SettingsCategory.terminal, '14 px · Kursor: Garis bawah');

      await tester.tap(_row(SettingsCategory.sftp));
      await tester.pumpAndSettle();
      expect(find.text('SFTP'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Kembali'));
      await tester.pumpAndSettle();
      expect(find.byType(SettingsPage), findsNothing);
    });
  });

  testWidgets('menampilkan bagian Terminal dengan nilai bawaan dan pratinjau', (tester) async {
    await _Setup().open(tester);
    expect(find.text('Terminal'), findsOneWidget);
    expect(find.text('Ukuran font'), findsOneWidget);
    expect(find.text('13 px'), findsOneWidget);
    expect(find.text('Tinggi baris'), findsOneWidget);
    expect(find.text('1,3×'), findsOneWidget);
    expect(find.byKey(const ValueKey('settings-preview')), findsOneWidget);
    expect(_previewFontSize(tester), 13);
  });

  testWidgets('mematikan Editor file ikut menonaktifkan masukan ekstensi', (tester) async {
    await _Setup().open(tester, category: SettingsCategory.sftp);
    await _scrollTo(tester, find.text('Editor file'));
    await tester.tap(find.text('Editor file'));
    await tester.pumpAndSettle();
    expect(_current(tester).sftpEditor.enabled, isFalse);
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.enabled, isFalse);
  });

  testWidgets('kolom ekstensi dan tombol Tambah sebaris dengan tinggi sama', (tester) async {
    await _Setup().open(tester, category: SettingsCategory.sftp);
    final add = find.byKey(const ValueKey('sftp-extension-add'));
    await tester.scrollUntilVisible(
      add,
      200,
      scrollable: find
          .byWidgetPredicate((widget) => widget is Scrollable && widget.axisDirection == AxisDirection.down)
          .first,
    );
    await tester.pumpAndSettle();
    final input = find.ancestor(of: find.byType(TextField), matching: find.byType(Container)).first;
    final inputRect = tester.getRect(input);
    final addRect = tester.getRect(add);
    expect(addRect.top, moreOrLessEquals(inputRect.top));
    expect(addRect.height, moreOrLessEquals(inputRect.height));
    expect(find.text('Ekstensi baru'), findsNothing);
    expect(
      find.byWidgetPredicate((widget) => widget is Semantics && widget.properties.label == 'Ekstensi baru'),
      findsOneWidget,
    );
  });

  testWidgets('tombol font mengubah nilai, pratinjau, dan menyimpan', (tester) async {
    final setup = _Setup();
    await setup.open(tester);
    await tester.tap(find.bySemanticsLabel('Besarkan font'));
    await tester.pumpAndSettle();
    expect(find.text('14 px'), findsOneWidget);
    expect(_previewFontSize(tester), 14);
    expect(_current(tester).terminal.fontSize, 14);
    expect(setup.saved.last.terminal.fontSize, 14);

    await tester.tap(find.bySemanticsLabel('Kecilkan font'));
    await tester.tap(find.bySemanticsLabel('Kecilkan font'));
    await tester.pumpAndSettle();
    expect(find.text('12 px'), findsOneWidget);
    expect(setup.saved.last.terminal.fontSize, 12);
  });

  testWidgets('saklar konfirmasi tempel satu baris: bawaan nyala, mematikan tersimpan tanpa mengubah yang lain', (
    tester,
  ) async {
    final setup = _Setup();
    await setup.open(tester);
    expect(_current(tester).terminal.confirmSingleLinePaste, isTrue);
    await tester.ensureVisible(find.text('Konfirmasi tempel satu baris'));
    await tester.tap(find.text('Konfirmasi tempel satu baris'));
    await tester.pumpAndSettle();
    expect(setup.saved.last.terminal.confirmSingleLinePaste, isFalse);
    expect(setup.saved.last.terminal.fontSize, 13);
    expect(setup.saved.last.connection.autoReconnect, isTrue);
  });

  testWidgets('kursor: bawaan garis bawah berkedip; memilih Blok dan mematikan kedip tersimpan', (tester) async {
    final setup = _Setup();
    await setup.open(tester);
    expect(
      (_current(tester).terminal.cursorShape, _current(tester).terminal.cursorBlink),
      (CursorShape.underline, true),
    );
    await _scrollTo(tester, find.text('Bentuk kursor'));
    await tester.tap(find.text('Blok'));
    await tester.pumpAndSettle();
    expect(setup.saved.last.terminal.cursorShape, CursorShape.block);
    await _scrollTo(tester, find.text('Kursor berkedip'));
    await tester.tap(find.text('Kursor berkedip'));
    await tester.pumpAndSettle();
    expect((setup.saved.last.terminal.cursorShape, setup.saved.last.terminal.cursorBlink), (CursorShape.block, false));
  });

  testWidgets('bahasa: bawaan Ikuti sistem; memilih English tersimpan dan langsung mengganti teks', (tester) async {
    final setup = _Setup();
    await setup.open(tester, category: SettingsCategory.general);
    expect(_current(tester).language, AppLanguage.system);
    expect(find.text('BAHASA'), findsOneWidget);
    expect(find.text('Ikuti sistem'), findsOneWidget);
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(setup.saved.last.language, AppLanguage.en);
    expect(find.text('LANGUAGE'), findsOneWidget);
    expect(find.text('Follow system'), findsOneWidget);
    expect(find.text('General'), findsOneWidget);

    await tester.tap(find.text('Indonesia'));
    await tester.pumpAndSettle();
    expect(setup.saved.last.language, AppLanguage.id);
    expect(find.text('BAHASA'), findsOneWidget);
  });

  testWidgets('saklar bell: getar dan goyang bawaan nyala, masing-masing disimpan terpisah', (tester) async {
    final setup = _Setup();
    await setup.open(tester);
    await _scrollTo(tester, find.text('Getar saat bell'));
    await tester.tap(find.text('Getar saat bell'));
    await tester.pumpAndSettle();
    expect((setup.saved.last.terminal.bellVibrate, setup.saved.last.terminal.bellShake), (false, true));
    await _scrollTo(tester, find.text('Layar bergoyang saat bell'));
    await tester.tap(find.text('Layar bergoyang saat bell'));
    await tester.pumpAndSettle();
    expect((setup.saved.last.terminal.bellVibrate, setup.saved.last.terminal.bellShake), (false, false));
    expect(setup.saved.last.terminal.confirmSingleLinePaste, isTrue);
  });

  testWidgets(
    'bentuk gagang seleksi: bawaan tetesan; memilih Segitiga dan Bulatan menyimpan; ukuran huruf tidak mengubahnya',
    (tester) async {
      final setup = _Setup();
      await setup.open(tester);
      expect(find.text('Bentuk gagang seleksi'), findsOneWidget);
      expect(_current(tester).terminal.handleStyle, SelectionHandleStyle.drop);
      await tester.ensureVisible(find.text('Segitiga'));
      await tester.tap(find.text('Segitiga'));
      await tester.pumpAndSettle();
      expect(setup.saved.last.terminal.handleStyle, SelectionHandleStyle.triangle);
      await tester.scrollUntilVisible(
        find.bySemanticsLabel('Besarkan font'),
        -100,
        scrollable: find
            .byWidgetPredicate((widget) => widget is Scrollable && widget.axisDirection == AxisDirection.down)
            .first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Besarkan font'));
      await tester.pumpAndSettle();
      expect(setup.saved.last.terminal.handleStyle, SelectionHandleStyle.triangle);
      expect(setup.saved.last.terminal.fontSize, 14);
      await tester.ensureVisible(find.text('Bulatan'));
      await tester.tap(find.text('Bulatan'));
      await tester.pumpAndSettle();
      expect(setup.saved.last.terminal.handleStyle, SelectionHandleStyle.dot);
    },
  );

  testWidgets('tinggi baris bergerak 0,1 tanpa sisa desimal', (tester) async {
    final setup = _Setup();
    await setup.open(tester);
    await tester.tap(find.bySemanticsLabel('Renggangkan baris'));
    await tester.tap(find.bySemanticsLabel('Renggangkan baris'));
    await tester.tap(find.bySemanticsLabel('Renggangkan baris'));
    await tester.pumpAndSettle();
    expect(find.text('1,6×'), findsOneWidget);
    expect(setup.saved.last.terminal.lineHeight, 1.6);
    await tester.tap(find.bySemanticsLabel('Rapatkan baris'));
    await tester.pumpAndSettle();
    expect(setup.saved.last.terminal.lineHeight, 1.5);
  });

  testWidgets('di batas rentang tombol nonaktif', (tester) async {
    final setup = _Setup();
    await setup.open(tester, initial: const AppSettings(terminal: TerminalSettings(fontSize: 8, lineHeight: 2.0)));
    expect(find.text('8 px'), findsOneWidget);
    expect(find.text('2,0×'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Kecilkan font'));
    await tester.tap(find.bySemanticsLabel('Renggangkan baris'));
    await tester.pumpAndSettle();
    expect(setup.saved, isEmpty);
    expect(_current(tester).terminal.fontSize, 8);
  });

  testWidgets('Kembalikan bawaan menulis nilai bawaan dan nonaktif bila sudah bawaan', (tester) async {
    final setup = _Setup();
    await setup.open(tester, initial: const AppSettings(terminal: TerminalSettings(fontSize: 18, lineHeight: 1.8)));
    await tester.scrollUntilVisible(
      find.text('Kembalikan bawaan'),
      200,
      scrollable: find
          .byWidgetPredicate((widget) => widget is Scrollable && widget.axisDirection == AxisDirection.down)
          .first,
    );
    await tester.tap(find.text('Kembalikan bawaan'));
    await tester.pumpAndSettle();
    expect(setup.saved.single.terminal, const TerminalSettings());
    await tester.scrollUntilVisible(
      find.text('13 px'),
      -200,
      scrollable: find
          .byWidgetPredicate((widget) => widget is Scrollable && widget.axisDirection == AxisDirection.down)
          .first,
    );
    expect(find.text('13 px'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Kembalikan bawaan'),
      200,
      scrollable: find
          .byWidgetPredicate((widget) => widget is Scrollable && widget.axisDirection == AxisDirection.down)
          .first,
    );
    await tester.tap(find.text('Kembalikan bawaan'));
    await tester.pumpAndSettle();
    expect(setup.saved, hasLength(1));
  });

  testWidgets('gagal menyimpan: banner tampil, nilai tetap berlaku, hilang setelah berhasil', (tester) async {
    final setup = _Setup()..saveError = const FormatException('disk penuh');
    await setup.open(tester);
    await tester.tap(find.bySemanticsLabel('Besarkan font'));
    await tester.pumpAndSettle();
    expect(find.text('Pengaturan tidak tersimpan'), findsOneWidget);
    expect(_current(tester).terminal.fontSize, 14);
    setup.saveError = null;
    await tester.tap(find.bySemanticsLabel('Besarkan font'));
    await tester.pumpAndSettle();
    expect(find.text('Pengaturan tidak tersimpan'), findsNothing);
    expect(setup.saved.single.terminal.fontSize, 15);
  });

  testWidgets('target sentuh tombol langkah minimal 44 px; sebagai tab tanpa tombol Kembali', (tester) async {
    await _Setup().open(tester);
    for (final label in ['Kecilkan font', 'Besarkan font', 'Rapatkan baris', 'Renggangkan baris']) {
      final size = tester.getSize(find.bySemanticsLabel(label));
      expect(size.width, greaterThanOrEqualTo(TermulSize.tapMin), reason: label);
      expect(size.height, greaterThanOrEqualTo(TermulSize.tapMin), reason: label);
    }
    // Layar kategori punya tombol Kembali; menu Pengaturan sebagai tab tidak.
    await tester.tap(find.bySemanticsLabel('Kembali'));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(find.bySemanticsLabel('Kembali'), findsNothing);
  });

  group('bagian Koneksi', () {
    Future<void> scrollToKoneksi(WidgetTester tester) async {
      await tester.scrollUntilVisible(
        find.text('Pertahankan koneksi di latar belakang'),
        200,
        scrollable: find
            .byWidgetPredicate((widget) => widget is Scrollable && widget.axisDirection == AxisDirection.down)
            .first,
      );
      await tester.pumpAndSettle();
    }

    testWidgets('bawaan mati; menyalakan dengan izin tersimpan dan menampilkan catatan, izin, dan baterai', (
      tester,
    ) async {
      final setup = _Setup();
      await setup.open(tester, category: SettingsCategory.connection);
      expect(find.text('Koneksi'), findsOneWidget);
      await scrollToKoneksi(tester);
      expect(find.text('Pembatasan baterai HP'), findsNothing);

      await tester.tap(find.text('Pertahankan koneksi di latar belakang'));
      await tester.pumpAndSettle();
      expect(setup.saved.last.connection.keepAlive, isTrue);
      expect(_current(tester).connection.keepAlive, isTrue);
      await tester.scrollUntilVisible(
        find.text('Pembatasan baterai HP'),
        200,
        scrollable: find
            .byWidgetPredicate((widget) => widget is Scrollable && widget.axisDirection == AxisDirection.down)
            .first,
      );
      expect(find.text('Izin notifikasi'), findsOneWidget);
      expect(find.text('Diizinkan'), findsOneWidget);
      expect(find.textContaining('tidak menjaminnya'), findsOneWidget);
    });

    testWidgets('sambung ulang otomatis: bawaan nyala, mematikan tersimpan tanpa mengubah Tetap terhubung', (
      tester,
    ) async {
      final setup = _Setup();
      await setup.open(
        tester,
        initial: const AppSettings(connection: ConnectionSettings(keepAlive: true)),
        category: SettingsCategory.connection,
      );
      await scrollToKoneksi(tester);
      expect(_current(tester).connection.autoReconnect, isTrue);

      await tester.scrollUntilVisible(
        find.text('Sambung ulang otomatis'),
        -200,
        scrollable: find
            .byWidgetPredicate((widget) => widget is Scrollable && widget.axisDirection == AxisDirection.down)
            .first,
      );
      await tester.tap(find.text('Sambung ulang otomatis'));
      await tester.pumpAndSettle();
      expect(setup.saved.last.connection.autoReconnect, isFalse);
      expect(setup.saved.last.connection.keepAlive, isTrue);
    });

    testWidgets('izin ditolak: saklar tetap mati, pesan tampil, tidak menyimpan', (tester) async {
      final setup = _Setup();
      setup.keepAlive
        ..enabled = false
        ..grantOnRequest = false;
      await setup.open(tester, category: SettingsCategory.connection);
      await scrollToKoneksi(tester);
      await tester.tap(find.text('Pertahankan koneksi di latar belakang'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Izin notifikasi diperlukan untuk menjaga koneksi'),
        -100,
        scrollable: find
            .byWidgetPredicate((widget) => widget is Scrollable && widget.axisDirection == AxisDirection.down)
            .first,
      );
      expect(find.text('Izin notifikasi diperlukan untuk menjaga koneksi'), findsOneWidget);
      expect(_current(tester).connection.keepAlive, isFalse);
      expect(setup.saved, isEmpty);
    });

    testWidgets('izin dicabut setelah menyala: status Belum diizinkan dengan tombol Izinkan', (tester) async {
      final setup = _Setup();
      setup.keepAlive.enabled = false;
      await setup.open(
        tester,
        initial: const AppSettings(connection: ConnectionSettings(keepAlive: true)),
        category: SettingsCategory.connection,
      );
      await tester.scrollUntilVisible(
        find.text('Izin notifikasi'),
        200,
        scrollable: find
            .byWidgetPredicate((widget) => widget is Scrollable && widget.axisDirection == AxisDirection.down)
            .first,
      );
      expect(find.text('Belum diizinkan'), findsOneWidget);
      setup.keepAlive.grantOnRequest = true;
      await tester.ensureVisible(find.text('Izinkan'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Izinkan'));
      await tester.pumpAndSettle();
      expect(find.text('Diizinkan'), findsOneWidget);
      expect(find.text('Izinkan'), findsNothing);
    });

    testWidgets('Buka pengaturan memanggil platform; mematikan saklar menyimpan mati', (tester) async {
      final setup = _Setup();
      await setup.open(
        tester,
        initial: const AppSettings(connection: ConnectionSettings(keepAlive: true)),
        category: SettingsCategory.connection,
      );
      await tester.scrollUntilVisible(
        find.text('Buka pengaturan'),
        200,
        scrollable: find
            .byWidgetPredicate((widget) => widget is Scrollable && widget.axisDirection == AxisDirection.down)
            .first,
      );
      await tester.ensureVisible(find.text('Buka pengaturan'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Buka pengaturan'));
      expect(setup.keepAlive.settingsOpened, 1);
      await tester.scrollUntilVisible(
        find.text('Pertahankan koneksi di latar belakang'),
        -200,
        scrollable: find
            .byWidgetPredicate((widget) => widget is Scrollable && widget.axisDirection == AxisDirection.down)
            .first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pertahankan koneksi di latar belakang'));
      await tester.pumpAndSettle();
      expect(setup.saved.last.connection.keepAlive, isFalse);
      expect(find.text('Pembatasan baterai HP'), findsNothing);
    });

    testWidgets('mengubah ukuran font tidak mengubah pengaturan koneksi', (tester) async {
      final setup = _Setup();
      await setup.open(tester, initial: const AppSettings(connection: ConnectionSettings(keepAlive: true)));
      await tester.tap(find.bySemanticsLabel('Besarkan font'));
      await tester.pumpAndSettle();
      expect(setup.saved.last.terminal.fontSize, 14);
      expect(setup.saved.last.connection.keepAlive, isTrue);
    });
  });
}
