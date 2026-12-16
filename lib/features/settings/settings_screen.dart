import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app_providers.dart';
import '../../core/models/app_settings.dart';
import '../../core/theme/termul_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/switch_row.dart';
import '../../shared/widgets/termul_banner.dart';
import '../../shared/widgets/termul_button.dart';
import '../../shared/widgets/termul_card.dart';
import '../../shared/widgets/pressable.dart';
import '../../shared/widgets/termul_icon.dart';
import '../../shared/widgets/termul_icon_button.dart';
import '../../shared/widgets/termul_segmented.dart';
import '../../shared/widgets/termul_sheet.dart';
import '../../shared/widgets/termul_stepper.dart';
import '../../shared/widgets/termul_toast.dart';
import '../terminal/selection_overlay.dart' show SelectionHandleShape;
import '../terminal/terminal_cursor.dart' show CursorShapeSample;
import '../terminal/terminal_palette.dart';
import '../update/update_section.dart';
import 'quick_keys_screen.dart';
import 'sftp_editor_settings_section.dart';

/// Layar Pengaturan: Terminal (ukuran huruf, tinggi baris, gagang seleksi, dengan pratinjau), Koneksi, Keamanan, dan
/// Pembaruan beserta keterangan versi di paling bawah. Perubahan langsung berlaku di sesi terminal yang sedang terbuka
/// dan disimpan ke `settings.json`.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key, this.showBack = true});

  /// Tombol kembali: true bila dibuka sebagai layar tersendiri (dari terminal), false sebagai tab di `NavBar`.
  final bool showBack;

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> with WidgetsBindingObserver {
  bool _saveFailed = false;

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
    final platform = ref.read(keepAlivePlatformProvider);
    if (on) {
      bool allowed;
      try {
        allowed = await platform.requestNotifications();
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
    try {
      final current = ref.read(appSettingsProvider);
      await ref
          .read(appSettingsProvider.notifier)
          .update(current.copyWith(connection: current.connection.copyWith(keepAlive: on)));
      if (mounted && _saveFailed) setState(() => _saveFailed = false);
    } on Object {
      if (mounted) setState(() => _saveFailed = true);
    }
  }

  Future<void> _setAutoReconnect(bool on) async {
    try {
      final current = ref.read(appSettingsProvider);
      await ref
          .read(appSettingsProvider.notifier)
          .update(current.copyWith(connection: current.connection.copyWith(autoReconnect: on)));
      if (mounted && _saveFailed) setState(() => _saveFailed = false);
    } on Object {
      if (mounted) setState(() => _saveFailed = true);
    }
  }

  /// Menyalakan meminta konfirmasi (peringatan) lalu satu kali autentikasi perangkat; mematikan langsung berlaku.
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
    final reason = l.vaultAlwaysOpenReason;
    final ok = await ref.read(authGateProvider).run(() => lock.authenticate(reason));
    if (!ok) {
      showTermulToastOn(messenger, l.vaultAlwaysOpenAuthFailed, icon: TermulIconName.lock);
      return;
    }
    await _saveVaultAlwaysOpen(true);
  }

  Future<void> _saveVaultAlwaysOpen(bool on) async {
    // Status vault berubah lebih dulu; bila berkas gagal disimpan, nilai tetap berlaku sampai aplikasi ditutup.
    ref.read(vaultLockProvider).alwaysOpen = on;
    try {
      final current = ref.read(appSettingsProvider);
      await ref
          .read(appSettingsProvider.notifier)
          .update(current.copyWith(security: current.security.copyWith(vaultAlwaysOpen: on)));
      if (mounted && _saveFailed) setState(() => _saveFailed = false);
    } on Object {
      if (mounted) setState(() => _saveFailed = true);
    }
  }

  /// Bahasa berlaku langsung di seluruh aplikasi (MaterialApp memakai pengaturan ini).
  Future<void> _setLanguage(AppLanguage language) async {
    try {
      final current = ref.read(appSettingsProvider);
      await ref.read(appSettingsProvider.notifier).update(current.copyWith(language: language));
      if (mounted && _saveFailed) setState(() => _saveFailed = false);
    } on Object {
      if (mounted) setState(() => _saveFailed = true);
    }
  }

  /// Langkah ukuran huruf (px) dan tinggi baris (kelipatan).
  static const _fontStep = 1.0;
  static const _lineStep = 0.1;

  /// Menerapkan [change] pada nilai terkini (dibaca saat diketuk, bukan saat layar digambar, supaya ketukan
  /// beruntun tidak memakai nilai usang).
  Future<void> _apply(TerminalSettings Function(TerminalSettings current) change) async {
    try {
      final next = change(ref.read(appSettingsProvider).terminal);
      await ref.read(appSettingsProvider.notifier).update(ref.read(appSettingsProvider).copyWith(terminal: next));
      if (mounted && _saveFailed) setState(() => _saveFailed = false);
    } on Object {
      if (mounted) setState(() => _saveFailed = true);
    }
  }

  /// Membulatkan ke satu desimal supaya penjumlahan 0,1 tidak menyisakan 1,3000000000000003.
  static double _round1(double v) => (v * 10).round() / 10;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = ref.watch(appSettingsProvider).terminal;
    final quickKeys = ref.watch(appSettingsProvider).quickKeys;
    final isDefault = t == const TerminalSettings();
    final keepAlive = ref.watch(appSettingsProvider).connection.keepAlive;
    final autoReconnect = ref.watch(appSettingsProvider).connection.autoReconnect;
    final vaultAlwaysOpen = ref.watch(appSettingsProvider).security.vaultAlwaysOpen;
    final language = ref.watch(appSettingsProvider).language;

    TerminalSettings Function(TerminalSettings) fontBy(double d) =>
        (c) => c.copyWith(fontSize: (c.fontSize + d).clamp(TerminalSettings.minFontSize, TerminalSettings.maxFontSize));
    TerminalSettings Function(TerminalSettings) lineBy(double d) =>
        (c) => c.copyWith(
          lineHeight: _round1(c.lineHeight + d).clamp(TerminalSettings.minLineHeight, TerminalSettings.maxLineHeight),
        );

    final showBack = widget.showBack;
    final landscape = MediaQuery.orientationOf(context) == Orientation.landscape;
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
                  if (_saveFailed)
                    Padding(
                      padding: const EdgeInsets.only(bottom: TermulSpacing.space5),
                      child: TermulBanner(
                        tone: BannerTone.warn,
                        title: l.settingsSaveFailedTitle,
                        child: Text(l.settingsSaveFailedBody),
                      ),
                    ),
                  _SectionHeader(l.settingsTerminalSection),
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
                          Padding(
                            padding: const EdgeInsets.all(TermulSpacing.space6),
                            child: _Preview(settings: t),
                          ),
                          TermulStepper(
                            label: l.settingsFontSize,
                            valueText: l.settingsFontSizeValue(t.fontSize.round()),
                            decrementLabel: l.settingsFontSmaller,
                            incrementLabel: l.settingsFontLarger,
                            onDecrement: t.fontSize <= TerminalSettings.minFontSize
                                ? null
                                : () => _apply(fontBy(-_fontStep)),
                            onIncrement: t.fontSize >= TerminalSettings.maxFontSize
                                ? null
                                : () => _apply(fontBy(_fontStep)),
                          ),
                          TermulStepper(
                            label: l.settingsLineHeight,
                            valueText: l.settingsLineHeightValue(t.lineHeight.toStringAsFixed(1).replaceAll('.', ',')),
                            decrementLabel: l.settingsLineTighter,
                            incrementLabel: l.settingsLineLooser,
                            onDecrement: t.lineHeight <= TerminalSettings.minLineHeight
                                ? null
                                : () => _apply(lineBy(-_lineStep)),
                            onIncrement: t.lineHeight >= TerminalSettings.maxLineHeight
                                ? null
                                : () => _apply(lineBy(_lineStep)),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(TermulSpacing.space6),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              spacing: TermulSpacing.space4,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        l.settingsHandleStyle,
                                        style: TermulText.body.copyWith(color: TermulPalette.ink),
                                      ),
                                    ),
                                    SelectionHandleShape(style: t.handleStyle),
                                  ],
                                ),
                                TermulSegmented<SelectionHandleStyle>(
                                  label: l.settingsHandleStyle,
                                  value: t.handleStyle,
                                  onChanged: (v) => _apply((c) => c.copyWith(handleStyle: v)),
                                  options: [
                                    SegmentOption(value: SelectionHandleStyle.drop, label: l.settingsHandleDrop),
                                    SegmentOption(
                                      value: SelectionHandleStyle.triangle,
                                      label: l.settingsHandleTriangle,
                                    ),
                                    SegmentOption(value: SelectionHandleStyle.dot, label: l.settingsHandleDot),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          DecoratedBox(
                            decoration: const BoxDecoration(
                              border: Border(top: BorderSide(color: TermulPalette.line)),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(TermulSpacing.space6),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                spacing: TermulSpacing.space4,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          l.settingsCursorShape,
                                          style: TermulText.body.copyWith(color: TermulPalette.ink),
                                        ),
                                      ),
                                      CursorShapeSample(
                                        shape: t.cursorShape,
                                        textStyle: terminalStyleFor(t).toTextStyle(color: TermulPalette.terminalInk),
                                      ),
                                    ],
                                  ),
                                  TermulSegmented<CursorShape>(
                                    label: l.settingsCursorShape,
                                    value: t.cursorShape,
                                    onChanged: (v) => _apply((c) => c.copyWith(cursorShape: v)),
                                    options: [
                                      SegmentOption(value: CursorShape.block, label: l.settingsCursorBlock),
                                      SegmentOption(value: CursorShape.underline, label: l.settingsCursorUnderline),
                                      SegmentOption(value: CursorShape.bar, label: l.settingsCursorBar),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                          _QuickKeysRow(count: quickKeys.row1.length + quickKeys.row2.length),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: TermulSpacing.space3),
                  SwitchRow(
                    label: l.settingsCursorBlinkLabel,
                    description: l.settingsCursorBlinkDesc,
                    value: t.cursorBlink,
                    onChanged: (on) => _apply((c) => c.copyWith(cursorBlink: on)),
                  ),
                  const SizedBox(height: TermulSpacing.space3),
                  SwitchRow(
                    label: l.settingsConfirmPasteLabel,
                    description: l.settingsConfirmPasteDesc,
                    value: t.confirmSingleLinePaste,
                    onChanged: (on) => _apply((c) => c.copyWith(confirmSingleLinePaste: on)),
                  ),
                  const SizedBox(height: TermulSpacing.space3),
                  SwitchRow(
                    label: l.settingsBellVibrateLabel,
                    description: l.settingsBellVibrateDesc,
                    value: t.bellVibrate,
                    onChanged: (on) => _apply((c) => c.copyWith(bellVibrate: on)),
                  ),
                  const SizedBox(height: TermulSpacing.space3),
                  SwitchRow(
                    label: l.settingsBellShakeLabel,
                    description: l.settingsBellShakeDesc,
                    value: t.bellShake,
                    onChanged: (on) => _apply((c) => c.copyWith(bellShake: on)),
                  ),
                  const SizedBox(height: TermulSpacing.space5),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: TermulSpacing.space3),
                    child: Text(
                      l.settingsTerminalHint,
                      style: TermulText.caption.copyWith(color: TermulPalette.inkMuted),
                    ),
                  ),
                  const SizedBox(height: TermulSpacing.space5),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: TermulSpacing.space3),
                    child: TermulButton(
                      label: l.settingsResetDefaults,
                      onPressed: isDefault ? null : () => _apply((_) => const TerminalSettings()),
                    ),
                  ),
                  const SizedBox(height: TermulSpacing.space8),
                  _SectionHeader(l.settingsSftpEditorSection),
                  const SftpEditorSettingsSection(),
                  const SizedBox(height: TermulSpacing.space8),
                  _SectionHeader(l.settingsConnectionSection),
                  if (_needsPermission)
                    Padding(
                      padding: const EdgeInsets.only(bottom: TermulSpacing.space3),
                      child: TermulBanner(tone: BannerTone.warn, child: Text(l.settingsKeepAliveNeedsPermission)),
                    ),
                  SwitchRow(
                    label: l.settingsAutoReconnectLabel,
                    description: l.settingsAutoReconnectDesc,
                    value: autoReconnect,
                    onChanged: _setAutoReconnect,
                  ),
                  const SizedBox(height: TermulSpacing.space3),
                  SwitchRow(
                    label: l.settingsKeepAliveLabel,
                    description: l.settingsKeepAliveDesc,
                    value: keepAlive,
                    onChanged: _setKeepAlive,
                  ),
                  if (keepAlive) ...[
                    const SizedBox(height: TermulSpacing.space3),
                    TermulCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: TermulSpacing.space5,
                        children: [
                          Text(
                            l.settingsKeepAliveNote,
                            style: TermulText.caption.copyWith(color: TermulPalette.inkMuted),
                          ),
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
                                    Text(
                                      l.settingsBatteryLabel,
                                      style: TermulText.body.copyWith(color: TermulPalette.ink),
                                    ),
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
                  const SizedBox(height: TermulSpacing.space8),
                  _SectionHeader(l.settingsSecuritySection),
                  SwitchRow(
                    label: l.settingsVaultAlwaysOpenLabel,
                    description: l.settingsVaultAlwaysOpenDesc,
                    value: vaultAlwaysOpen,
                    dangerTag: l.settingsDangerTag,
                    onChanged: _setVaultAlwaysOpen,
                  ),
                  const SizedBox(height: TermulSpacing.space8),
                  _SectionHeader(l.settingsLanguageSection),
                  TermulCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: TermulSpacing.space4,
                      children: [
                        TermulSegmented<AppLanguage>(
                          label: l.settingsLanguageSection,
                          value: language,
                          onChanged: _setLanguage,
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
                  const SizedBox(height: TermulSpacing.space8),
                  const UpdateSection(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Judul bagian Pengaturan (huruf kapital kecil, warna redup).
class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(TermulSpacing.space3, 0, TermulSpacing.space3, TermulSpacing.space3),
    child: Semantics(
      header: true,
      child: Text(text.toUpperCase(), style: TermulText.overline.copyWith(color: TermulPalette.inkMuted)),
    ),
  );
}

/// Pratinjau dua baris dengan gaya terminal yang sama dengan sesi sungguhan.
class _Preview extends StatelessWidget {
  const _Preview({required this.settings});

  final TerminalSettings settings;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final base = terminalStyleFor(settings).toTextStyle(color: TermulPalette.terminalInk);
    return Semantics(
      label: l.settingsPreviewLabel,
      excludeSemantics: true,
      child: Container(
        key: const ValueKey('settings-preview'),
        width: double.infinity,
        padding: const EdgeInsets.all(TermulSpacing.space5),
        decoration: BoxDecoration(
          color: TermulPalette.groundDeep,
          borderRadius: BorderRadius.circular(TermulRadius.radiusMd),
        ),
        child: Text.rich(
          TextSpan(
            style: base,
            children: const [
              TextSpan(
                text: 'deploy@app-01',
                style: TextStyle(color: TermulPalette.terminalPrompt),
              ),
              TextSpan(text: ':~\$ ls -la\ndrwxr-xr-x 4 deploy deploy'),
            ],
          ),
          maxLines: 2,
          softWrap: false,
          overflow: TextOverflow.clip,
        ),
      ),
    );
  }
}

/// Baris di kartu Terminal yang membuka "Tombol cepat" (prototipe `Settings` dan 6f).
class _QuickKeysRow extends StatelessWidget {
  const _QuickKeysRow({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Pressable(
      onPressed: () => openQuickKeysSettings(context),
      semanticLabel: l.settingsQuickKeysLabel,
      minHeight: TermulSize.rowComfy,
      builder: (context, down) => Container(
        constraints: const BoxConstraints(minHeight: TermulSize.rowComfy),
        padding: const EdgeInsets.symmetric(horizontal: TermulSpacing.space6, vertical: TermulSpacing.space3),
        decoration: BoxDecoration(
          color: down ? TermulPalette.surfaceRaised : null,
          border: const Border(top: BorderSide(color: TermulPalette.line)),
        ),
        child: Row(
          spacing: TermulSpacing.space5,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(l.settingsQuickKeysLabel, style: TermulText.body.copyWith(color: TermulPalette.ink)),
                  Text(
                    l.settingsQuickKeysSummary(count),
                    style: TermulText.caption.copyWith(color: TermulPalette.inkMuted),
                  ),
                ],
              ),
            ),
            const TermulIcon(TermulIconName.chevronRight, size: 18, color: TermulPalette.inkMuted),
          ],
        ),
      ),
    );
  }
}
