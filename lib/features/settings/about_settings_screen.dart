import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../update/update_section.dart';
import 'settings_page.dart';

/// Pengaturan > Tentang: pembaruan aplikasi, periksa otomatis, dan versi terpasang.
class AboutSettingsScreen extends StatelessWidget {
  const AboutSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SettingsPage(title: l.settingsAboutSection, children: const [UpdateSection()]);
  }
}
