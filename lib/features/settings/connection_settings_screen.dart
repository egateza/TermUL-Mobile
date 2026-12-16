import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app_providers.dart';
import '../../core/theme/termul_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/switch_row.dart';
import '../../shared/widgets/termul_banner.dart';
import '../../shared/widgets/termul_button.dart';
import '../../shared/widgets/termul_card.dart';
import 'settings_page.dart';

/// Pengaturan > Koneksi: sambung ulang otomatis dan pertahankan koneksi di latar belakang (foreground service), beserta
/// izin notifikasi dan pembatasan baterai yang dibutuhkannya. Juga dibuka langsung dari peringatan saat keluar dari
/// terminal bila koneksi latar belakang mati.
class ConnectionSettingsScreen extends ConsumerStatefulWidget {
  const ConnectionSettingsScreen({super.key});

  @override
  ConsumerState<ConnectionSettingsScreen> createState() => _ConnectionSettingsScreenState();
}

class _ConnectionSettingsScreenState extends ConsumerState<ConnectionSettingsScreen>
    with SettingsSaver, WidgetsBindingObserver {
  /// Izin notifikasi (untuk foreground service); null selagi belum diketahui.
  bool? _notifAllowed;

  /// Saklar "Pertahankan koneksi" baru saja ditolak karena izin notifikasi tidak diberikan.
  bool _needsPermission = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refreshNotif();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Pengguna mungkin baru mengubah izin di pengaturan Android.
    if (state == AppLifecycleState.resumed) _refreshNotif();
  }

  Future<void> _refreshNotif() async {
    try {
      final allowed = await ref.read(keepAlivePlatformProvider).notificationsEnabled();
      if (mounted) setState(() => _notifAllowed = allowed);
    } on Object {
      // Platform tak tersedia: biarkan status tidak diketahui.
    }
  }

  /// Menyalakan meminta izin notifikasi lebih dulu; bila ditolak, saklar tetap mati dan pesan tampil.
  Future<void> _setKeepAlive(bool on) async {
    if (on) {
      bool allowed;
      try {
        allowed = await ref.read(keepAlivePlatformProvider).requestNotifications();
      } on Object {
        allowed = false;
      }
      if (!mounted) return;
      setState(() {
        _notifAllowed = allowed;
        _needsPermission = !allowed;
      });
      if (!allowed) return;
    } else if (_needsPermission) {
      setState(() => _needsPermission = false);
    }
    await saveSettings((s) => s.copyWith(connection: s.connection.copyWith(keepAlive: on)));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final connection = ref.watch(appSettingsProvider).connection;
    return SettingsPage(
      title: l.settingsConnectionSection,
      saveFailed: saveFailed,
      children: [
        if (_needsPermission)
          Padding(
            padding: const EdgeInsets.only(bottom: TermulSpacing.space3),
            child: TermulBanner(tone: BannerTone.warn, child: Text(l.settingsKeepAliveNeedsPermission)),
          ),
        SwitchRow(
          label: l.settingsAutoReconnectLabel,
          description: l.settingsAutoReconnectDesc,
          value: connection.autoReconnect,
          onChanged: (on) => saveSettings((s) => s.copyWith(connection: s.connection.copyWith(autoReconnect: on))),
        ),
        const SizedBox(height: TermulSpacing.space3),
        SwitchRow(
          label: l.settingsKeepAliveLabel,
          description: l.settingsKeepAliveDesc,
          value: connection.keepAlive,
          onChanged: _setKeepAlive,
        ),
        if (connection.keepAlive) ...[
          const SizedBox(height: TermulSpacing.space3),
          TermulCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: TermulSpacing.space5,
              children: [
                Text(l.settingsKeepAliveNote, style: TermulText.caption.copyWith(color: TermulPalette.inkMuted)),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l.settingsNotifPermissionLabel,
                            style: TermulText.body.copyWith(color: TermulPalette.ink),
                          ),
                          Text(
                            _notifAllowed == false ? l.settingsNotifDenied : l.settingsNotifAllowed,
                            style: TermulText.caption.copyWith(
                              color: _notifAllowed == false ? TermulPalette.accent : TermulPalette.ok,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_notifAllowed == false)
                      TermulButton(
                        label: l.settingsNotifAllow,
                        size: TermulButtonSize.sm,
                        expand: false,
                        onPressed: () async {
                          try {
                            await ref.read(keepAlivePlatformProvider).requestNotifications();
                          } on Object {
                            // Tetap tampilkan status terbaru di bawah.
                          }
                          await _refreshNotif();
                        },
                      ),
                  ],
                ),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l.settingsBatteryLabel, style: TermulText.body.copyWith(color: TermulPalette.ink)),
                          Text(
                            l.settingsBatteryDesc,
                            style: TermulText.caption.copyWith(color: TermulPalette.inkMuted),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: TermulSpacing.space5),
                    TermulButton(
                      label: l.settingsBatteryOpen,
                      size: TermulButtonSize.sm,
                      expand: false,
                      onPressed: () => ref.read(keepAlivePlatformProvider).openAppSettings(),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
