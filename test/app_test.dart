import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:termul_mobile/app.dart';
import 'package:termul_mobile/app_providers.dart';
import 'package:termul_mobile/core/models/app_settings.dart';
import 'package:termul_mobile/l10n/app_localizations.dart';
import 'package:termul_mobile/shared/widgets/termul_nav_bar.dart';

import 'features/hosts_ui_harness.dart';

void main() {
  testWidgets('aplikasi menyala dengan bahasa Indonesia, judul dari ARB, dan layar daftar host', (tester) async {
    final h = Harness();
    // Potret (bar bawah); ukuran bawaan flutter test 800 x 600 adalah landscape (rel di kiri).
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(overrides: h.deps.overrides, child: const TermulApp()));
    await tester.pumpAndSettle();

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.supportedLocales.map((l) => l.languageCode), unorderedEquals(['id', 'en']));
    final context = tester.element(find.byType(Scaffold).first);
    expect(AppLocalizations.of(context).appTitle, 'TermUL');
    expect(find.byType(TermulNavBar), findsOneWidget);
    for (final tab in ['Host', 'Sesi', 'Snippet', 'Pengaturan']) {
      expect(
        find.descendant(of: find.byType(TermulNavBar), matching: find.text(tab)),
        findsOneWidget,
        reason: tab,
      );
    }
    expect(find.text('Host'), findsNWidgets(2)); // judul layar dan tab
  });

  Future<void> pumpApp(WidgetTester tester, Harness h) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(overrides: h.deps.overrides, child: const TermulApp()));
    await tester.pumpAndSettle();
  }

  Finder tab(String text) => find.descendant(of: find.byType(TermulNavBar), matching: find.text(text));

  testWidgets('ikut sistem: HP berbahasa Inggris menampilkan English', (tester) async {
    tester.platformDispatcher.localesTestValue = const [Locale('en', 'US')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await pumpApp(tester, Harness());
    expect(tab('Settings'), findsOneWidget);
    expect(tab('Pengaturan'), findsNothing);
  });

  testWidgets('pilihan bahasa mengalahkan bahasa HP dan berlaku langsung tanpa memulai ulang', (tester) async {
    final h = Harness(settings: const AppSettings(language: AppLanguage.en));
    await pumpApp(tester, h); // HP berbahasa Indonesia (flutter_test_config.dart)
    expect(tab('Settings'), findsOneWidget);

    final container = ProviderScope.containerOf(tester.element(find.byType(TermulNavBar)));
    final current = container.read(appSettingsProvider);
    await container.read(appSettingsProvider.notifier).update(current.copyWith(language: AppLanguage.id));
    await tester.pumpAndSettle();
    expect(tab('Pengaturan'), findsOneWidget);
  });
}
