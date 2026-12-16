import 'package:flutter/material.dart';

import '../../core/theme/termul_theme.dart';
import 'blink.dart';

/// Wordmark `termul_`: garis bawah beraksen berkedip seperti kursor terminal ([blinkHalfPeriod]). Saat padam garis
/// bawah tetap memakan tempat (transparan) supaya lebar tidak berubah. Berhenti menyala bila animasi dikurangi di
/// sistem, layar tertutup layar lain, atau aplikasi di latar belakang.
class TermulWordmark extends StatefulWidget {
  const TermulWordmark({super.key});

  @override
  State<TermulWordmark> createState() => TermulWordmarkState();
}

class TermulWordmarkState extends State<TermulWordmark> with BlinkStateMixin {
  @override
  bool get wantsBlink => true;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'termul',
      excludeSemantics: true,
      child: Text.rich(
        TextSpan(
          style: TermulText.wordmark.copyWith(color: TermulPalette.ink),
          children: [
            const TextSpan(text: 'termul'),
            TextSpan(
              text: '_',
              style: TextStyle(color: blinkOn ? TermulPalette.accent : TermulPalette.accent.withAlpha(0)),
            ),
          ],
        ),
      ),
    );
  }
}
