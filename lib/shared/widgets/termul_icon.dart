import 'package:flutter/material.dart';
import 'package:path_drawing/path_drawing.dart';

import '../../core/theme/termul_theme.dart';

part 'termul_icons.g.dart';

/// Satu bentuk dalam ikon paket Termul Line (viewBox 24).
class TermulIconShape {
  /// Garis dengan warna ikon; [accent] memberi warna kedua.
  const TermulIconShape.line(this.d, {this.accent = false}) : kind = TermulIconShapeKind.line, fixed = null, width = null;

  /// Titik terisi dengan warna ikon; [accent] memberi warna kedua.
  const TermulIconShape.dot(this.d, {this.accent = false}) : kind = TermulIconShapeKind.dot, fixed = null, width = null;

  /// Isian berwarna tetap (strike), tidak ikut warna ikon.
  const TermulIconShape.fixedFill(this.d, Color this.fixed) : kind = TermulIconShapeKind.dot, accent = false, width = null;

  /// Garis berwarna tetap dengan tebal tetap (strike).
  const TermulIconShape.fixedStroke(this.d, Color this.fixed, double this.width)
    : kind = TermulIconShapeKind.line,
      accent = false;

  final String d;
  final bool accent;
  final Color? fixed;
  final double? width;
  final TermulIconShapeKind kind;
}

/// Garis (stroke) atau isian.
enum TermulIconShapeKind { line, dot }

/// Warna ikon yang dianggap netral: di warna ini bagian aksen ikon memakai kuning `accent` TermUL.
/// Ikon yang diberi warna makna (accent, bad, ok, on-accent, api) tetap satu warna supaya tidak hilang di atas
/// isian kuning dan supaya warna makna tidak tercampur.
final _neutralInks = <Color>{TermulPalette.ink, TermulPalette.inkSoft, TermulPalette.inkMuted, TermulPalette.inkFaint};

final _pathCache = <String, Path>{};

Path _path(String d) => _pathCache[d] ??= parseSvgPathData(d);

/// Warna bagian aksen untuk ikon berwarna [color]: kuning `accent` bila [color] netral, selain itu [color] sendiri.
Color termulIconAccentFor(Color color) => _neutralInks.contains(color) ? TermulPalette.accent : color;

extension TermulIconPath on TermulIconName {
  /// Gabungan semua bentuk ikon di grid 24 (untuk tes dan ukuran).
  Path get path {
    final all = Path();
    for (final s in shapes) {
      all.addPath(_path(s.d), Offset.zero);
    }
    return all;
  }
}

/// Ikon dari paket Termul Line (prototipe termul-icon-pack): garis 1,25, ujung dan sambungan bulat, grid 24.
/// Bagian aksen ikon diwarnai kuning `accent` bila ikon berwarna netral (lihat [accentColor]).
/// Bentuk lama disimpan di `legacy/termul_icon_legacy.dart`.
class TermulIcon extends StatelessWidget {
  const TermulIcon(
    this.name, {
    super.key,
    this.size = 20,
    this.color,
    this.accentColor,
    this.label,
    this.filled = false,
  });

  final TermulIconName name;
  final double size;
  final Color? color;

  /// Warna bagian aksen. Bawaan: `accent` bila [color] netral, selain itu sama dengan [color].
  final Color? accentColor;

  /// Nama untuk pembaca layar. Tanpa label, ikon disembunyikan dari pembaca layar.
  final String? label;

  /// Mengisi bentuk (bintang favorit) dengan warna ikon.
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final c = color ?? IconTheme.of(context).color ?? TermulPalette.ink;
    final a = accentColor ?? termulIconAccentFor(c);
    final icon = SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _IconPainter(name, c, a, filled, size)),
    );
    return label == null ? ExcludeSemantics(child: icon) : Semantics(label: label, image: true, child: icon);
  }
}

class _IconPainter extends CustomPainter {
  const _IconPainter(this.name, this.color, this.accent, this.filled, this.size);

  final TermulIconName name;
  final Color color;
  final Color accent;
  final bool filled;
  final double size;

  @override
  void paint(Canvas canvas, Size box) {
    canvas.scale(box.width / 24, box.height / 24);
    // Seperti paket: di bawah 24 dp garis dipertebal di grid supaya tebalnya di layar tetap 1,25.
    final stroke = size < 24 ? termulIconStroke * 24 / size : termulIconStroke;
    final paint = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final s in name.shapes) {
      final path = _path(s.d);
      paint.color = s.fixed ?? (s.accent ? accent : color);
      final fill = s.kind == TermulIconShapeKind.dot || (filled && s.fixed == null);
      if (fill) {
        canvas.drawPath(path, paint..style = PaintingStyle.fill);
      }
      if (s.kind == TermulIconShapeKind.line) {
        canvas.drawPath(
          path,
          paint
            ..style = PaintingStyle.stroke
            ..strokeWidth = s.width ?? stroke,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_IconPainter old) =>
      old.name != name || old.color != color || old.accent != accent || old.filled != filled || old.size != size;
}
