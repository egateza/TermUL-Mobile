import 'dart:async';

import 'package:flutter/widgets.dart';

/// Setengah periode kedip: menyala lalu padam selama ini. Dipakai kursor terminal dan wordmark `termul_`; mirip
/// kedip kursor JediTerm di versi Java.
const blinkHalfPeriod = Duration(milliseconds: 530);

/// Kedip bersama untuk [State]: pewaktu [blinkHalfPeriod] yang hanya berjalan bila [wantsBlink], layar terlihat
/// (`TickerMode`), aplikasi tidak di latar belakang, dan animasi tidak dikurangi di sistem. Saat berhenti, [blinkOn]
/// tetap true (menyala). Panggil [syncBlink] bila syarat di [wantsBlink] berubah.
mixin BlinkStateMixin<T extends StatefulWidget> on State<T> {
  Timer? _blinkTimer;
  late final AppLifecycleListener _blinkLifecycle;
  bool _blinkResumed = true;
  bool _blinkTicking = true;
  bool _blinkReduceMotion = false;
  bool _blinkOn = true;

  /// Fase kedip: true = tergambar.
  bool get blinkOn => _blinkOn;

  /// Pewaktu kedip sedang berjalan.
  bool get isBlinking => _blinkTimer != null;

  /// Syarat kedip dari widget (saklar, fokus, dan sejenisnya), di luar keadaan layar dan sistem.
  bool get wantsBlink;

  /// Menerapkan perubahan fase; bawaan `setState`. Ganti bila perubahan bisa datang saat layout.
  void applyBlink(VoidCallback update) => setState(update);

  @override
  void initState() {
    super.initState();
    final life = WidgetsBinding.instance.lifecycleState;
    _blinkResumed = life == null || life == AppLifecycleState.resumed || life == AppLifecycleState.inactive;
    _blinkLifecycle = AppLifecycleListener(
      onStateChange: (s) {
        _blinkResumed = s == AppLifecycleState.resumed || s == AppLifecycleState.inactive;
        syncBlink();
      },
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _blinkTicking = TickerMode.valuesOf(context).enabled;
    _blinkReduceMotion = MediaQuery.disableAnimationsOf(context);
    syncBlink();
  }

  @override
  void dispose() {
    _blinkTimer?.cancel();
    _blinkLifecycle.dispose();
    super.dispose();
  }

  /// Menyalakan atau mematikan pewaktu sesuai keadaan; saat berhenti fase kembali menyala.
  void syncBlink() {
    if (wantsBlink && _blinkResumed && _blinkTicking && !_blinkReduceMotion) {
      if (_blinkTimer == null) _startBlink();
    } else {
      _blinkTimer?.cancel();
      _blinkTimer = null;
      if (!_blinkOn && mounted) applyBlink(() => _blinkOn = true);
    }
  }

  /// Menyala lagi dan mulai hitungan dari awal (mis. kursor berpindah). Tidak melakukan apa pun bila tidak berkedip.
  void restartBlink() {
    if (_blinkTimer != null) _startBlink();
  }

  void _startBlink() {
    if (!mounted) return;
    _blinkTimer?.cancel();
    _blinkOn = true;
    _blinkTimer = Timer.periodic(blinkHalfPeriod, (_) {
      if (mounted) applyBlink(() => _blinkOn = !_blinkOn);
    });
  }
}
