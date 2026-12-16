import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_providers.dart';
import 'core/models/app_settings.dart';
import 'core/models/host_profile.dart';
import 'core/theme/termul_theme.dart';
import 'debug/widget_gallery.dart';
import 'features/connect/connect_screen.dart';
import 'features/connect/keepalive_sync.dart';
import 'features/shell/main_shell.dart';
import 'l10n/app_locale.dart';
import 'l10n/app_localizations.dart';

/// Konfigurasi MaterialApp bersama (tema, bahasa), dipakai aplikasi utama dan layar galat saat mulai. [language]
/// dari Pengaturan; layar sebelum pengaturan dimuat memakai bahasa HP.
MaterialApp termulMaterialApp({
  Widget? home,
  GlobalKey<NavigatorState>? navigatorKey,
  AppLanguage language = AppLanguage.system,
}) => MaterialApp(
  navigatorKey: navigatorKey,
  onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
  localizationsDelegates: const [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  supportedLocales: AppLocalizations.supportedLocales,
  // Ikut sistem: locale null supaya MaterialApp ikut berganti saat bahasa HP diganti.
  locale: language == AppLanguage.system ? null : resolveAppLocale(language),
  localeListResolutionCallback: (system, _) => resolveAppLocale(AppLanguage.system, system ?? const []),
  theme: termulTheme(),
  home: home,
);

/// Akar aplikasi. Provider penyimpanan harus sudah disuntikkan lewat `ProviderScope` (lihat `bootstrap()`).
class TermulApp extends ConsumerWidget {
  const TermulApp({super.key, this.onConnect});

  /// Dipanggil saat host ditekan. Bawaan: membuka alur sambung ([ConnectScreen]).
  final void Function(BuildContext context, HostProfile profile)? onConnect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(keepAliveSyncProvider);
    return termulMaterialApp(
      language: ref.watch(appSettingsProvider.select((s) => s.language)),
      home: WidgetGallery.enabled
          ? const WidgetGallery()
          : MainShell(
              onConnect:
                  onConnect ??
                  (context, profile) =>
                      Navigator.of(context)
                          .push(MaterialPageRoute<void>(builder: (_) => ConnectScreen(profile: profile))),
            ),
    );
  }
}
