import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app_providers.dart';
import '../../core/models/app_settings.dart';
import '../../core/theme/termul_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/termul_icon.dart';
import '../../shared/widgets/termul_icon_button.dart';
import '../update/update_controller.dart';
import 'about_settings_screen.dart';
import 'connection_settings_screen.dart';
import 'general_settings_screen.dart';
import 'security_settings_screen.dart';
import 'settings_page.dart';
import 'sftp_settings_screen.dart';
import 'terminal_settings_screen.dart';

/// Kategori Pengaturan, mengikuti pengelompokan TermUL desktop Rust (`SettingsDialog.tsx`) yang ada di HP.
enum SettingsCategory { terminal, sftp, connection, security, general, about }

/// Membuka layar [category] di atas layar sekarang.
Future<void> openSettingsCategory(BuildContext context, SettingsCategory category) => Navigator.of(context).push<void>(
  MaterialPageRoute(
    settings: RouteSettings(name: 'settings-${category.name}'),
    builder: (_) => switch (category) {
      SettingsCategory.terminal => const TerminalSettingsScreen(),
      SettingsCategory.sftp => const SftpSettingsScreen(),
      SettingsCategory.connection => const ConnectionSettingsScreen(),
      SettingsCategory.security => const SecuritySettingsScreen(),
      SettingsCategory.general => const GeneralSettingsScreen(),
      SettingsCategory.about => const AboutSettingsScreen(),
    },
  ),
);

/// Layar Pengaturan: daftar kategori (Terminal, SFTP, Koneksi, Keamanan, Umum, Tentang), masing-masing dengan
/// ringkasan nilai sekarang. Mengetuk kategori membuka layarnya. Titik aksen di Tentang menandai pembaruan tersedia,
/// sama dengan titik di tab Pengaturan.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key, this.showBack = true});

  /// Tombol kembali: true bila dibuka sebagai layar tersendiri, false sebagai tab di `NavBar`.
  final bool showBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final settings = ref.watch(appSettingsProvider);
    final hasUpdate = ref.watch(updateControllerProvider.select((s) => s.hasUpdate));
    final version = ref.watch(installedVersionProvider).value;
    final landscape = MediaQuery.orientationOf(context) == Orientation.landscape;

    final t = settings.terminal;
    final cursor = switch (t.cursorShape) {
      CursorShape.block => l.settingsCursorBlock,
      CursorShape.underline => l.settingsCursorUnderline,
      CursorShape.bar => l.settingsCursorBar,
    };
    final language = switch (settings.language) {
      AppLanguage.system => l.settingsLanguageSystem,
      AppLanguage.id => l.languageNameId,
      AppLanguage.en => l.languageNameEn,
    };
    final vaultOpen = settings.security.vaultAlwaysOpen;

    final rows = [
      (
        SettingsCategory.terminal,
        TermulIconName.terminal,
        l.settingsTerminalSection,
        l.settingsTerminalSummary(t.fontSize.round(), cursor),
      ),
      (
        SettingsCategory.sftp,
        TermulIconName.sftp,
        l.settingsSftpSection,
        settings.sftpEditor.enabled
            ? l.settingsSftpSummaryOn(settings.sftpEditor.extensions.length)
            : l.settingsSftpSummaryOff,
      ),
      (
        SettingsCategory.connection,
        TermulIconName.network,
        l.settingsConnectionSection,
        settings.connection.keepAlive
            ? l.settingsConnectionSummaryKeepAlive
            : settings.connection.autoReconnect
            ? l.settingsConnectionSummaryAuto
            : l.settingsConnectionSummaryManual,
      ),
      (
        SettingsCategory.security,
        TermulIconName.lock,
        l.settingsSecuritySection,
        vaultOpen ? l.settingsSecuritySummaryOpen : l.settingsSecuritySummaryLocked,
      ),
      (SettingsCategory.general, TermulIconName.settings, l.settingsGeneralSection, l.settingsGeneralSummary(language)),
      (
        SettingsCategory.about,
        TermulIconName.info,
        l.settingsAboutSection,
        hasUpdate
            ? l.settingsAboutUpdateAvailable
            : version == null
            ? 'TermUL Mobile'
            : l.settingsAboutVersion(version.name),
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                showBack ? TermulSpacing.space3 : TermulSpacing.space8,
                // Landscape: header lebih rendah supaya isi mendapat tinggi layar.
                landscape ? TermulSpacing.space1 : TermulSpacing.space5,
                TermulSpacing.space8,
                TermulSpacing.space3,
              ),
              child: Row(
                children: [
                  if (showBack) ...[
                    TermulIconButton(
                      icon: TermulIconName.chevronLeft,
                      label: l.actionBack,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    const SizedBox(width: TermulSpacing.space3),
                  ],
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        l.settingsTitle,
                        style: (landscape ? TermulText.h2 : TermulText.h1).copyWith(color: TermulPalette.ink),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  TermulSpacing.space5,
                  TermulSpacing.space3,
                  TermulSpacing.space5,
                  TermulSpacing.space8,
                ),
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: TermulPalette.surface,
                      borderRadius: BorderRadius.circular(TermulRadius.radiusXl),
                      border: Border.all(color: TermulPalette.line),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(TermulRadius.radiusXl - 1),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final (i, (category, icon, label, summary)) in rows.indexed)
                            SettingsNavRow(
                              key: ValueKey('settings-category-${category.name}'),
                              icon: icon,
                              label: label,
                              summary: summary,
                              divider: i > 0,
                              dot: category == SettingsCategory.about && hasUpdate,
                              summaryColor: category == SettingsCategory.security && vaultOpen
                                  ? TermulPalette.bad
                                  : category == SettingsCategory.about && hasUpdate
                                  ? TermulPalette.accent
                                  : TermulPalette.inkMuted,
                              onPressed: () => openSettingsCategory(context, category),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
