import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Reaksi saat server mengirim bell (BEL), padanan bell TermUL desktop tanpa bunyi: HP bergetar dan layar terminal
/// bergoyang. Keduanya bisa dimatikan di Pengaturan > Terminal.

/// Membatasi reaksi bell. Bell berasal dari keluaran server yang tidak tepercaya: `yes $'\a'` bisa mengirim ribuan per
/// detik, dan getar tanpa henti menguras baterai. Jeda sama dengan desktop (`BellLimit`).
class BellLimiter {
  BellLimiter({this.gap = const Duration(milliseconds: 150)});

  final Duration gap;
  Duration? _last;

  /// `true` bila bell sebelumnya sudah lewat [gap] (atau belum pernah ada), lalu [now] dicatat sebagai bell terakhir.
  /// [now] dihitung dari jam yang terus naik (mis. `Stopwatch.elapsed`).
  bool allow(Duration now) {
    final last = _last;
    if (last != null && now - last < gap) return false;
    _last = now;
    return true;
  }
}

/// Lama satu goyangan: 26 langkah x 16 ms, sama dengan desktop.
const bellShakeDuration = Duration(milliseconds: 416);

/// Simpangan terbesar dalam dp. Desktop memakai 14 px untuk satu window; layar HP lebih sempit, jadi lebih kecil.
const bellShakeAmplitude = 8.0;

/// Satu siklus kiri-kanan = 6 dari 26 langkah (~100 ms); lebih cepat dari itu terlihat sebagai kedip, bukan getar.
const _cyclesPerShake = 26 / 6;

/// Geseran horizontal (dp) pada [t] (0 sampai 1): sinus yang meredam, 0 di awal dan di akhir. Rumus sama dengan
/// `shakeOffset` desktop, dibuat kontinu.
double bellShakeOffset(double t, {double amplitude = bellShakeAmplitude}) {
  if (t <= 0 || t >= 1) return 0;
  return math.sin(2 * math.pi * _cyclesPerShake * t) * amplitude * (1 - t);
}

/// Menggeser [child] ke kiri dan kanan saat [BellShakeState.shake] dipanggil. Bell yang datang selagi masih
/// bergoyang memulai goyangan dari awal, jadi setiap bell terlihat.
class BellShake extends StatefulWidget {
  const BellShake({super.key, required this.child});

  final Widget child;

  @override
  State<BellShake> createState() => BellShakeState();
}

class BellShakeState extends State<BellShake> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(vsync: this, duration: bellShakeDuration);

  /// Sedang bergoyang (untuk tes).
  bool get shaking => _controller.isAnimating;

  void shake() => _controller.forward(from: 0);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    builder: (context, child) =>
        Transform.translate(offset: Offset(bellShakeOffset(_controller.value), 0), child: child),
    child: widget.child,
  );
}
