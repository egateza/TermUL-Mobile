import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import 'settings_page.dart';
import 'sftp_editor_settings_section.dart';

/// Pengaturan > SFTP: editor file dan ekstensi yang boleh disunting. Galat simpan ditangani bagiannya sendiri.
class SftpSettingsScreen extends StatelessWidget {
  const SftpSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SettingsPage(
      title: l.settingsSftpSection,
      children: [SettingsSectionHeader(l.settingsSftpEditorSection), const SftpEditorSettingsSection()],
    );
  }
}
