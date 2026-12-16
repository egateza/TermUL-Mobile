import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app_providers.dart';
import '../../core/models/app_settings.dart';
import '../../core/theme/termul_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/switch_row.dart';
import '../../shared/widgets/termul_button.dart';
import '../../shared/widgets/termul_segmented.dart';
import '../../shared/widgets/termul_stepper.dart';
import '../terminal/selection_overlay.dart' show SelectionHandleShape;
import '../terminal/terminal_cursor.dart' show CursorShapeSample;
import '../terminal/terminal_palette.dart';
import 'quick_keys_screen.dart';
import 'settings_page.dart';

/// Pengaturan > Terminal: ukuran huruf, tinggi baris, gagang seleksi, kursor (dengan pratinjau), Tombol cepat,
/// tempel, dan bell. Perubahan langsung berlaku di sesi terminal yang sedang terbuka.
class TerminalSettingsScreen extends ConsumerStatefulWidget {
  const TerminalSettingsScreen({super.key});

  @override
  ConsumerState<TerminalSettingsScreen> createState() => _TerminalSettingsScreenState();
}

class _TerminalSettingsScreenState extends ConsumerState<TerminalSettingsScreen> with SettingsSaver {
  /// Langkah ukuran huruf (px) dan tinggi baris (kelipatan).
  static const _fontStep = 1.0;
  static const _lineStep = 0.1;

  Future<void> _apply(TerminalSettings Function(TerminalSettings current) change) =>
      saveSettings((s) => s.copyWith(terminal: change(s.terminal)));

  /// Membulatkan ke satu desimal supaya penjumlahan 0,1 tidak menyisakan 1,3000000000000003.
  static double _round1(double v) => (v * 10).round() / 10;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = ref.watch(appSettingsProvider).terminal;
    final quickKeys = ref.watch(appSettingsProvider).quickKeys;
    final isDefault = t == const TerminalSettings();

    TerminalSettings Function(TerminalSettings) fontBy(double d) =>
        (c) => c.copyWith(fontSize: (c.fontSize + d).clamp(TerminalSettings.minFontSize, TerminalSettings.maxFontSize));
    TerminalSettings Function(TerminalSettings) lineBy(double d) =>
        (c) => c.copyWith(
          lineHeight: _round1(c.lineHeight + d).clamp(TerminalSettings.minLineHeight, TerminalSettings.maxLineHeight),
        );

    return SettingsPage(
      title: l.settingsTerminalSection,
      saveFailed: saveFailed,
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
                Padding(
                  padding: const EdgeInsets.all(TermulSpacing.space6),
                  child: _Preview(settings: t),
                ),
                TermulStepper(
                  label: l.settingsFontSize,
                  valueText: l.settingsFontSizeValue(t.fontSize.round()),
                  decrementLabel: l.settingsFontSmaller,
                  incrementLabel: l.settingsFontLarger,
                  onDecrement: t.fontSize <= TerminalSettings.minFontSize ? null : () => _apply(fontBy(-_fontStep)),
                  onIncrement: t.fontSize >= TerminalSettings.maxFontSize ? null : () => _apply(fontBy(_fontStep)),
                ),
                TermulStepper(
                  label: l.settingsLineHeight,
                  valueText: l.settingsLineHeightValue(t.lineHeight.toStringAsFixed(1).replaceAll('.', ',')),
                  decrementLabel: l.settingsLineTighter,
                  incrementLabel: l.settingsLineLooser,
                  onDecrement: t.lineHeight <= TerminalSettings.minLineHeight ? null : () => _apply(lineBy(-_lineStep)),
                  onIncrement: t.lineHeight >= TerminalSettings.maxLineHeight ? null : () => _apply(lineBy(_lineStep)),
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
                          SegmentOption(value: SelectionHandleStyle.triangle, label: l.settingsHandleTriangle),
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
                SettingsNavRow(
                  label: l.settingsQuickKeysLabel,
                  summary: l.settingsQuickKeysSummary(quickKeys.row1.length + quickKeys.row2.length),
                  onPressed: () => openQuickKeysSettings(context),
                ),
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
          child: Text(l.settingsTerminalHint, style: TermulText.caption.copyWith(color: TermulPalette.inkMuted)),
        ),
        const SizedBox(height: TermulSpacing.space5),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: TermulSpacing.space3),
          child: TermulButton(
            label: l.settingsResetDefaults,
            onPressed: isDefault ? null : () => _apply((_) => const TerminalSettings()),
          ),
        ),
      ],
    );
  }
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
