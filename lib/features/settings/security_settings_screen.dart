import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app_providers.dart';
import '../../core/theme/termul_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/switch_row.dart';
import '../../shared/widgets/termul_icon.dart';
import '../../shared/widgets/termul_sheet.dart';
import '../../shared/widgets/termul_toast.dart';
import 'settings_page.dart';

/// Pengaturan > Keamanan: "Jangan kunci vault". Menyalakan meminta konfirmasi (peringatan) lalu satu kali
/// autentikasi perangkat; mematikan langsung berlaku.
class SecuritySettingsScreen extends ConsumerStatefulWidget {
  const SecuritySettingsScreen({super.key});

  @override
  ConsumerState<SecuritySettingsScreen> createState() => _SecuritySettingsScreenState();
}

class _SecuritySettingsScreenState extends ConsumerState<SecuritySettingsScreen> with SettingsSaver {
  Future<void> _setVaultAlwaysOpen(bool on) async {
    if (!on) {
      await _saveVaultAlwaysOpen(false);
      return;
    }
    final l = AppLocalizations.of(context);
    showTermulSheet<void>(
      context,
      title: l.vaultAlwaysOpenConfirmTitle,
      child: Text(l.vaultAlwaysOpenConfirmBody, style: TermulText.body.copyWith(color: TermulPalette.inkSoft)),
      cancelLabel: l.actionCancel,
      confirmLabel: l.vaultAlwaysOpenConfirmAction,
      confirmIsDanger: true,
      cancelIsPrimary: true,
      onConfirm: _confirmVaultAlwaysOpen,
    );
  }

  Future<void> _confirmVaultAlwaysOpen() async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final lock = ref.read(vaultLockProvider);
    final ok = await ref.read(authGateProvider).run(() => lock.authenticate(l.vaultAlwaysOpenReason));
    if (!ok) {
      showTermulToastOn(messenger, l.vaultAlwaysOpenAuthFailed, icon: TermulIconName.lock);
      return;
    }
    await _saveVaultAlwaysOpen(true);
  }

  Future<void> _saveVaultAlwaysOpen(bool on) async {
    // Status vault berubah lebih dulu; bila berkas gagal disimpan, nilai tetap berlaku sampai aplikasi ditutup.
    ref.read(vaultLockProvider).alwaysOpen = on;
    await saveSettings((s) => s.copyWith(security: s.security.copyWith(vaultAlwaysOpen: on)));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SettingsPage(
      title: l.settingsSecuritySection,
      saveFailed: saveFailed,
      children: [
        SwitchRow(
          label: l.settingsVaultAlwaysOpenLabel,
          description: l.settingsVaultAlwaysOpenDesc,
          value: ref.watch(appSettingsProvider).security.vaultAlwaysOpen,
          dangerTag: l.settingsDangerTag,
          onChanged: _setVaultAlwaysOpen,
        ),
      ],
    );
  }
}
