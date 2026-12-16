import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app_providers.dart';
import '../../core/models/app_settings.dart';
import '../../core/theme/termul_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/pressable.dart';
import '../../shared/widgets/termul_banner.dart';
import '../../shared/widgets/termul_icon.dart';
import '../../shared/widgets/termul_icon_button.dart';

/// Kerangka layar kategori Pengaturan (Terminal, SFTP, Koneksi, Keamanan, Umum, Tentang): header dengan tombol
/// kembali dan judul, banner "Pengaturan tidak tersimpan" bila [saveFailed], lalu isi yang bisa digulir.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, required this.title, required this.children, this.saveFailed = false});

  final String title;
  final List<Widget> children;
  final bool saveFailed;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                TermulSpacing.space3,
                TermulSpacing.space5,
                TermulSpacing.space8,
                TermulSpacing.space3,
              ),
              child: Row(
                spacing: TermulSpacing.space3,
                children: [
                  TermulIconButton(
                    icon: TermulIconName.chevronLeft,
                    label: l.actionBack,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(title, style: TermulText.h2.copyWith(color: TermulPalette.ink)),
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
                  if (saveFailed)
                    Padding(
                      padding: const EdgeInsets.only(bottom: TermulSpacing.space5),
                      child: TermulBanner(
                        tone: BannerTone.warn,
                        title: l.settingsSaveFailedTitle,
                        child: Text(l.settingsSaveFailedBody),
                      ),
                    ),
                  ...children,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Judul kelompok di dalam layar Pengaturan (huruf kapital kecil, warna redup).
class SettingsSectionHeader extends StatelessWidget {
  const SettingsSectionHeader(this.text, {super.key});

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

/// Baris yang membuka layar lain: ikon opsional, judul, ringkasan nilai sekarang, titik aksen opsional (mis. ada
/// pembaruan), dan panah. Dipakai di menu Pengaturan dan di baris Tombol cepat. [divider] menggambar tepi atas untuk
/// baris kedua dan seterusnya di dalam satu kartu.
class SettingsNavRow extends StatelessWidget {
  const SettingsNavRow({
    super.key,
    required this.label,
    required this.summary,
    required this.onPressed,
    this.icon,
    this.dot = false,
    this.summaryColor = TermulPalette.inkMuted,
    this.divider = true,
  });

  final String label;
  final String summary;
  final VoidCallback onPressed;
  final TermulIconName? icon;
  final bool dot;
  final Color summaryColor;
  final bool divider;

  @override
  Widget build(BuildContext context) => Pressable(
    onPressed: onPressed,
    semanticLabel: '$label, $summary',
    minHeight: TermulSize.rowComfy,
    builder: (context, down) => Container(
      constraints: const BoxConstraints(minHeight: TermulSize.rowComfy),
      padding: const EdgeInsets.symmetric(horizontal: TermulSpacing.space6, vertical: TermulSpacing.space3),
      decoration: BoxDecoration(
        color: down ? TermulPalette.surfaceRaised : null,
        border: divider ? const Border(top: BorderSide(color: TermulPalette.line)) : null,
      ),
      child: Row(
        spacing: TermulSpacing.space5,
        children: [
          if (icon != null) TermulIcon(icon!, size: 22, color: TermulPalette.inkSoft),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(label, style: TermulText.body.copyWith(color: TermulPalette.ink)),
                Text(summary, style: TermulText.caption.copyWith(color: summaryColor)),
              ],
            ),
          ),
          if (dot)
            Container(
              key: ValueKey('settings-dot-$label'),
              width: 8,
              height: 8,
              decoration: const BoxDecoration(color: TermulPalette.accent, shape: BoxShape.circle),
            ),
          const TermulIcon(TermulIconName.chevronRight, size: 18, color: TermulPalette.inkMuted),
        ],
      ),
    ),
  );
}

/// Menyimpan perubahan pengaturan dari layar Pengaturan. Perubahan langsung berlaku; bila berkas gagal ditulis,
/// [saveFailed] menyala (nilai tetap berlaku sampai aplikasi ditutup) dan padam lagi pada simpanan berikutnya yang
/// berhasil.
mixin SettingsSaver<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  bool saveFailed = false;

  /// Menerapkan [change] pada nilai terkini (dibaca saat dipanggil, bukan saat layar digambar, supaya ketukan beruntun
  /// tidak memakai nilai usang).
  Future<void> saveSettings(AppSettings Function(AppSettings current) change) async {
    try {
      await ref.read(appSettingsProvider.notifier).update(change(ref.read(appSettingsProvider)));
      if (mounted && saveFailed) setState(() => saveFailed = false);
    } on Object {
      if (mounted) setState(() => saveFailed = true);
    }
  }
}
