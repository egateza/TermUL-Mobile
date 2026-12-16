import 'package:flutter/services.dart';

/// Getar singkat untuk bell terminal. Lewat `Vibrator` Android (`MainActivity`), bukan `HapticFeedback`: getar sentuh
/// Flutter mengikuti setelan "getar sentuh" sistem, yang di banyak HP mati, sehingga bell tidak terasa sama sekali
/// (ditemukan di HP uji 2026-12-16). Android saja.
abstract interface class BellVibrator {
  void vibrate();
}

class MethodChannelBellVibrator implements BellVibrator {
  const MethodChannelBellVibrator([this._channel = const MethodChannel('io.github.egateza.termul/vibrate')]);

  final MethodChannel _channel;

  @override
  void vibrate() {
    // Gagal (HP tanpa motor getar, kanal belum ada di tes): bell cukup tidak bergetar.
    _channel.invokeMethod<void>('bell').catchError((Object _) {});
  }
}
