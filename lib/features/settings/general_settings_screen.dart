import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app_providers.dart';
import '../../core/models/app_settings.dart';
import '../../core/theme/termul_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/termul_card.dart';
import '../../shared/widgets/termul_segmented.dart';
import 'settings_page.dart';

/// Pengaturan > Umum: bahasa antarmuka (Ikuti sistem, Indonesia, English). Berlaku langsung di seluruh aplikasi.
class GeneralSettingsScreen extends ConsumerStatefulWidget {
  const GeneralSettingsScreen({super.key});

  @override
  ConsumerState<GeneralSettingsScreen> createState() => _GeneralSettingsScreenState();
}

class _GeneralSettingsScreenState extends ConsumerState<GeneralSettingsScreen> with SettingsSaver {
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SettingsPage(
      title: l.settingsGeneralSection,
      saveFailed: saveFailed,
      children: [
        SettingsSectionHeader(l.settingsLanguageSection),
        TermulCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: TermulSpacing.space4,
            children: [
              TermulSegmented<AppLanguage>(
                label: l.settingsLanguageSection,
                value: ref.watch(appSettingsProvider).language,
                onChanged: (v) => saveSettings((s) => s.copyWith(language: v)),
                options: [
                  SegmentOption(value: AppLanguage.system, label: l.settingsLanguageSystem),
                  SegmentOption(value: AppLanguage.id, label: l.languageNameId),
                  SegmentOption(value: AppLanguage.en, label: l.languageNameEn),
                ],
              ),
              Text(l.settingsLanguageHint, style: TermulText.caption.copyWith(color: TermulPalette.inkMuted)),
            ],
          ),
        ),
      ],
    );
  }
}
