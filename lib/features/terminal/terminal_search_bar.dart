import 'package:flutter/gestures.dart' show kTouchSlop;
import 'package:flutter/material.dart';

import '../../core/storage/ui_state_repository.dart' show ButtonPosition;

import '../../core/theme/termul_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/pressable.dart';
import '../../shared/widgets/termul_icon.dart';
import '../../shared/widgets/termul_icon_button.dart';
import '../../shared/widgets/termul_text_field.dart';
import 'terminal_search.dart';

/// Kotak cari terminal, mengikuti kotak cari TermUL desktop: kolom, jumlah hasil ("3 dari 12", "Lebih dari 1000",
/// "Tidak ada"), "Aa" (bedakan huruf besar dan kecil), Sebelumnya (ke atas; juga Enter keyboard), Berikutnya (ke
/// bawah), dan Tutup. Kolom kosong setiap kali dibuka.
class TerminalSearchBar extends StatefulWidget {
  const TerminalSearchBar({super.key, required this.search, required this.onClose});

  final TerminalSearch search;
  final VoidCallback onClose;

  /// Tinggi kira-kira yang menutupi bagian atas terminal; hasil cari di bawah garis ini dianggap terlihat.
  static const double overlap = TermulSize.inputH + 2 * TermulSpacing.space1 + 2 * TermulSpacing.space2;

  @override
  State<TerminalSearchBar> createState() => _TerminalSearchBarState();
}

class _TerminalSearchBarState extends State<TerminalSearchBar> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  String? _countText(AppLocalizations l) {
    final s = widget.search;
    if (s.query.isEmpty) return null;
    if (s.matches.isEmpty) return l.terminalSearchNone;
    if (s.truncated) return l.terminalSearchMany(s.matches.length);
    return l.terminalSearchCount(s.current + 1, s.matches.length);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      margin: const EdgeInsets.all(TermulSpacing.space2),
      padding: const EdgeInsets.all(TermulSpacing.space1),
      decoration: BoxDecoration(
        color: TermulPalette.surfaceRaised,
        borderRadius: BorderRadius.circular(TermulRadius.radiusLg),
        border: Border.all(color: TermulPalette.line),
      ),
      child: ListenableBuilder(
        listenable: widget.search,
        builder: (context, _) {
          final s = widget.search;
          final count = _countText(l);
          final none = s.query.isNotEmpty && s.matches.isEmpty;
          final canStep = s.matches.isNotEmpty;
          return Row(
            children: [
              Expanded(
                child: TermulTextField(
                  label: l.terminalSearchField,
                  hideLabel: true,
                  placeholder: l.terminalSearchPlaceholder,
                  controller: _text,
                  autofocus: true,
                  mono: true,
                  textInputAction: TextInputAction.search,
                  keepFocusOnSubmit: true,
                  onChanged: (v) => s.query = v,
                  onSubmitted: (_) => s.previous(),
                  suffix: count == null
                      ? null
                      : Padding(
                          padding: const EdgeInsetsDirectional.only(start: TermulSpacing.space3),
                          child: Semantics(
                            liveRegion: true,
                            child: Text(
                              count,
                              key: const ValueKey('search-count'),
                              style: TermulText.caption.copyWith(
                                color: none ? TermulPalette.badInk : TermulPalette.inkMuted,
                              ),
                            ),
                          ),
                        ),
                ),
              ),
              const SizedBox(width: TermulSpacing.space1),
              _MatchCaseButton(
                label: l.terminalSearchMatchCase,
                on: s.matchCase,
                onPressed: () => s.matchCase = !s.matchCase,
              ),
              TermulIconButton(
                icon: TermulIconName.chevronUp,
                label: l.terminalSearchPrevious,
                onPressed: canStep ? s.previous : null,
              ),
              TermulIconButton(
                icon: TermulIconName.chevronDown,
                label: l.terminalSearchNext,
                onPressed: canStep ? s.next : null,
              ),
              TermulIconButton(icon: TermulIconName.close, label: l.terminalSearchClose, onPressed: widget.onClose),
            ],
          );
        },
      ),
    );
  }
}

/// Tombol "Aa": menyala (isian `accent`) selama huruf besar dan kecil dibedakan.
class _MatchCaseButton extends StatelessWidget {
  const _MatchCaseButton({required this.label, required this.on, required this.onPressed});

  final String label;
  final bool on;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: Pressable(
        onPressed: onPressed,
        semanticLabel: label,
        toggled: on,
        minWidth: TermulSize.tapMin,
        builder: (context, down) {
          final lit = down || on;
          return Container(
            width: TermulSize.tapMin,
            height: TermulSize.tapMin,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: lit ? TermulPalette.accent : Colors.transparent,
              borderRadius: BorderRadius.circular(TermulRadius.radiusLg),
            ),
            child: Text(
              'Aa',
              style: TermulText.label.copyWith(
                color: lit ? TermulPalette.onAccent : TermulPalette.ink,
                fontWeight: FontWeight.w600,
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Tombol mengambang pembuka kotak cari: tembus pandang ([idleOpacity]) supaya teks terminal di bawahnya tetap
/// terbaca, jelas penuh selama ditekan. Tekan lalu seret langsung menggeser tombol; tekan tahan tanpa bergeser
/// menampilkan tooltip (dan setelahnya tetap bisa diseret; tooltip hilang begitu tombol bergerak). Posisinya diatur
/// [TerminalSearchReveal].
class TerminalSearchButton extends StatefulWidget {
  const TerminalSearchButton({super.key, required this.onPressed, this.onDragStart, this.onDrag, this.onDragEnd});

  final VoidCallback onPressed;

  /// Tombol mulai diseret, atau tekan tahan dimulai.
  final VoidCallback? onDragStart;

  /// Jari bergeser sejauh [Offset] dari titik awal tekanan.
  final ValueChanged<Offset>? onDrag;

  /// Jari dilepas; [bool] true bila tombol benar-benar digeser.
  final ValueChanged<bool>? onDragEnd;

  static const double idleOpacity = 0.4;

  /// Ukuran tombol (target sentuh 44 dp).
  static const double size = TermulSize.tapMin;

  @override
  State<TerminalSearchButton> createState() => TerminalSearchButtonState();
}

class TerminalSearchButtonState extends State<TerminalSearchButton> {
  final _tooltip = GlobalKey<TooltipState>();
  bool _down = false;
  bool _moved = false;

  /// Titik awal tekanan (global), untuk geser langsung tanpa tekan tahan.
  Offset? _panOrigin;

  /// Opasitas saat ini (untuk tes).
  double get opacity => _down ? 1 : TerminalSearchButton.idleOpacity;

  void _set(bool down) {
    if (down != _down) setState(() => _down = down);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Listener(
      onPointerDown: (_) => _set(true),
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: GestureDetector(
        // Geser langsung: menang begitu jari bergerak melewati batas sentuh, sebelum tekan tahan atau ketukan.
        onPanDown: (d) => _panOrigin = d.globalPosition,
        onPanStart: (_) {
          _moved = true;
          Tooltip.dismissAllToolTips();
          widget.onDragStart?.call();
        },
        onPanUpdate: (d) {
          final origin = _panOrigin;
          if (origin != null) widget.onDrag?.call(d.globalPosition - origin);
        },
        onPanEnd: (_) {
          _panOrigin = null;
          widget.onDragEnd?.call(true);
        },
        onPanCancel: () => _panOrigin = null,
        onLongPressStart: (_) {
          _moved = false;
          _tooltip.currentState?.ensureTooltipVisible();
          widget.onDragStart?.call();
        },
        onLongPressMoveUpdate: (d) {
          if (!_moved && d.offsetFromOrigin.distance <= kTouchSlop) return;
          if (!_moved) {
            _moved = true;
            Tooltip.dismissAllToolTips();
          }
          widget.onDrag?.call(d.offsetFromOrigin);
        },
        onLongPressEnd: (_) => widget.onDragEnd?.call(_moved),
        onLongPressCancel: () => widget.onDragEnd?.call(false),
        child: Opacity(
          opacity: opacity,
          child: TermulIconButton(
            icon: TermulIconName.search,
            label: l.terminalSearchOpen,
            tone: IconButtonTone.accentIcon,
            tooltipKey: _tooltip,
            tooltipOnLongPress: false,
            onPressed: widget.onPressed,
          ),
        ),
      ),
    );
  }
}

/// Durasi buka dan tutup kotak cari.
const terminalSearchOpenDuration = Duration(milliseconds: 220);
const terminalSearchCloseDuration = Duration(milliseconds: 180);

/// Durasi tombol cari meluncur ke pojok terdekat setelah dilepas.
const terminalSearchSnapDuration = Duration(milliseconds: 200);

/// Pojok tombol cari: [ButtonPosition] dengan x dan y 0 atau 1. Nilai lain dibulatkan ke pojok terdekat.
ButtonPosition nearestCorner(ButtonPosition p) => (x: p.x < 0.5 ? 0.0 : 1.0, y: p.y < 0.5 ? 0.0 : 1.0);

/// Tombol cari di salah satu pojok bawah area terminal.
bool searchCornerAtBottom(ButtonPosition? p) => p != null && nearestCorner(p).y == 1;

/// Tombol cari dan kotak cari di area terminal, dengan gerak buka-tutup. Tombol hanya tinggal di pojok: tekan tahan
/// lalu seret menggesernya mengikuti jari, dan saat dilepas ia meluncur ke pojok terdekat (seperti tombol Snippet
/// desktop). Kotak cari mengikuti pojok tombol: di atas atau di bawah area terminal, dan membentang dari sisi tombol
/// (kiri atau kanan) sambil muncul, sementara tombol memudar dan mengecil; menutup memutar baliknya. Saat animasi
/// dikurangi di sistem semuanya langsung berganti. Diletakkan di `Stack` yang memenuhi area terminal.
class TerminalSearchReveal extends StatefulWidget {
  const TerminalSearchReveal({
    super.key,
    required this.open,
    required this.bar,
    required this.button,
    this.buttonAt,
    this.onButtonMoved,
  });

  final bool open;
  final Widget bar;

  /// Tombol cari; panggilan gesernya diganti oleh widget ini (lihat [TerminalSearchButton]).
  final TerminalSearchButton button;

  /// Pojok tombol; null = kanan atas.
  final ButtonPosition? buttonAt;

  /// Tombol pindah ke pojok lain.
  final ValueChanged<ButtonPosition>? onButtonMoved;

  /// Jarak tombol dari tepi area terminal.
  static const double inset = TermulSpacing.space3;

  @override
  State<TerminalSearchReveal> createState() => TerminalSearchRevealState();
}

class TerminalSearchRevealState extends State<TerminalSearchReveal> with TickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: terminalSearchOpenDuration,
    reverseDuration: terminalSearchCloseDuration,
    value: widget.open ? 1 : 0,
  );
  late final CurvedAnimation _open = CurvedAnimation(
    parent: _c,
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeInCubic,
  );
  late final AnimationController _snap = AnimationController(vsync: this, duration: terminalSearchSnapDuration);
  late final CurvedAnimation _snapCurve = CurvedAnimation(parent: _snap, curve: Curves.easeOutCubic);

  /// Kemajuan buka, 0 (tombol) sampai 1 (kotak cari penuh); untuk tes.
  double get progress => _c.value;

  /// Pojok tombol (tujuan, bila sedang meluncur).
  late ButtonPosition _corner = nearestCorner(widget.buttonAt ?? (x: 1.0, y: 0.0));

  /// Posisi tombol saat diseret (pecahan bebas); null bila tidak diseret.
  ButtonPosition? _dragAt;

  /// Titik awal luncuran ke pojok.
  ButtonPosition? _snapFrom;

  /// Pojok tombol saat ini (untuk tes).
  ButtonPosition get corner => _corner;

  /// Ruang gerak tombol (lebar dan tinggi area dikurangi tombol dan jarak tepi) dari build terakhir.
  Size _room = Size.zero;

  /// Posisi tombol dalam piksel saat tekan tahan dimulai.
  Offset? _dragFrom;

  /// Posisi yang sedang tampil: mengikuti jari, meluncur, atau diam di pojok.
  ButtonPosition get _shown {
    final drag = _dragAt;
    if (drag != null) return drag;
    final from = _snapFrom;
    if (from == null || !_snap.isAnimating) return _corner;
    final t = _snapCurve.value;
    return (x: from.x + (_corner.x - from.x) * t, y: from.y + (_corner.y - from.y) * t);
  }

  Offset _pixels(ButtonPosition p) => Offset(p.x * _room.width, p.y * _room.height);

  void _dragStart() {
    final now = _shown;
    _snap.stop();
    _snapFrom = null;
    _dragFrom = _pixels(now);
    setState(() => _dragAt = now);
  }

  void _drag(Offset delta) {
    final from = _dragFrom;
    final at = _dragAt;
    if (from == null || at == null) return;
    final to = from + delta;
    setState(() {
      _dragAt = (
        x: _room.width <= 0 ? at.x : (to.dx / _room.width).clamp(0.0, 1.0),
        y: _room.height <= 0 ? at.y : (to.dy / _room.height).clamp(0.0, 1.0),
      );
    });
  }

  void _dragEnd(bool moved) {
    final at = _dragAt;
    _dragFrom = null;
    if (at == null) return;
    final target = nearestCorner(at);
    final changed = target != _corner;
    setState(() {
      _dragAt = null;
      _corner = target;
      _snapFrom = at;
    });
    if (MediaQuery.disableAnimationsOf(context)) {
      _snapFrom = null;
    } else if (at != target) {
      _snap.forward(from: 0);
    }
    if (moved && changed) widget.onButtonMoved?.call(target);
  }

  @override
  void didUpdateWidget(TerminalSearchReveal oldWidget) {
    super.didUpdateWidget(oldWidget);
    final at = widget.buttonAt;
    if (at != null && at != oldWidget.buttonAt && _dragAt == null) _corner = nearestCorner(at);
    if (oldWidget.open == widget.open) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.value = widget.open ? 1 : 0;
    } else if (widget.open) {
      _c.forward();
    } else {
      _c.reverse();
    }
  }

  @override
  void dispose() {
    _open.dispose();
    _snapCurve.dispose();
    _c.dispose();
    _snap.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        _room = Size(
          (constraints.maxWidth - 2 * TerminalSearchReveal.inset - TerminalSearchButton.size).clamp(
            0.0,
            double.infinity,
          ),
          (constraints.maxHeight - 2 * TerminalSearchReveal.inset - TerminalSearchButton.size).clamp(
            0.0,
            double.infinity,
          ),
        );
        return AnimatedBuilder(animation: Listenable.merge([_c, _snap]), builder: _build);
      },
    );
  }

  Widget _build(BuildContext context, Widget? _) {
    final b = widget.button;
    final button = TerminalSearchButton(
      key: b.key,
      onPressed: b.onPressed,
      onDragStart: _dragStart,
      onDrag: _drag,
      onDragEnd: _dragEnd,
    );
    final pos = _pixels(_shown);
    final t = _open.value;
    // Kotak cari di sisi atas atau bawah sesuai pojok tombol, membentang dari sisi kiri atau kanannya.
    final bottom = _corner.y == 1;
    final from = Alignment(_corner.x * 2 - 1, bottom ? 1 : -1);
    return Stack(
      fit: StackFit.expand,
      children: [
        if (t < 1)
          Positioned(
            left: TerminalSearchReveal.inset + pos.dx,
            top: TerminalSearchReveal.inset + pos.dy,
            child: IgnorePointer(
              ignoring: widget.open,
              child: Opacity(
                opacity: (1 - t * 2).clamp(0.0, 1.0),
                child: Transform.scale(scale: 1 - 0.4 * t, alignment: from, child: button),
              ),
            ),
          ),
        if (t > 0)
          Positioned(
            top: bottom ? null : 0,
            bottom: bottom ? 0 : null,
            left: 0,
            right: 0,
            child: IgnorePointer(
              ignoring: !widget.open,
              child: Align(
                alignment: from,
                child: ClipRect(
                  child: Align(
                    alignment: from,
                    widthFactor: 0.15 + 0.85 * t,
                    child: Opacity(opacity: t.clamp(0.0, 1.0), child: widget.bar),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
