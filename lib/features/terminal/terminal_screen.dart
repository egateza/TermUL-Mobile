import 'dart:async';

import 'package:flutter/gestures.dart' show kTouchSlop;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:xterm/xterm.dart';

import '../../core/models/app_settings.dart' show CursorShape, QuickKeySettings, SelectionHandleStyle;
import '../../core/models/host_profile.dart';
import '../../core/models/snippet.dart';
import '../../core/platform/bell_vibrator.dart';
import '../../core/platform/screen_awake.dart';
import '../../core/storage/ui_state_repository.dart' show ButtonPosition;
import '../../core/theme/termul_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/pressable.dart';
import '../../shared/widgets/status_dot.dart';
import '../../shared/widgets/termul_banner.dart';
import '../../shared/widgets/termul_button.dart';
import '../../shared/widgets/termul_icon.dart';
import '../../shared/widgets/termul_icon_button.dart';
import '../../shared/widgets/termul_action_sheet.dart';
import '../../shared/widgets/termul_sheet.dart';
import '../../shared/widgets/termul_toast.dart';
import '../snippets/snippet_danger_sheet.dart';
import '../snippets/snippet_panel.dart';
import 'paste_analysis.dart';
import 'paste_popover.dart';
import 'quick_key_bar.dart';
import 'selection_bar.dart';
import 'selection_overlay.dart';
import 'terminal_bell.dart';
import 'terminal_cursor.dart';
import 'terminal_hold_menu.dart';
import 'terminal_palette.dart';
import 'terminal_search.dart';
import 'terminal_search_bar.dart';
import 'terminal_session.dart';
import 'terminal_transcript.dart';

/// Keadaan sambungan di bawah layar terminal.
enum TerminalLink {
  /// Tersambung (atau shell sedang dibuka di sambungan yang hidup).
  up,

  /// Sambungan putus dan sedang disambung ulang; riwayat layar tetap terlihat.
  reconnecting,

  /// Sambungan putus (atau sambung ulang gagal); menunggu pengguna menekan "Sambung sekarang".
  lost,
}

/// Layar terminal satu host. [session] dimiliki pemanggil (supaya riwayat layar bertahan saat sambungan diganti)
/// dan ditutup olehnya. Layar yang tingginya (di luar keyboard) kurang dari 480 dp memakai mode ringkas: tanpa
/// header, satu baris status, dan tombol cepat 36 dp (landscape).
class TerminalScreen extends StatefulWidget {
  const TerminalScreen({
    super.key,
    required this.profile,
    required this.session,
    this.link = TerminalLink.up,
    this.failureText,
    this.onReconnect,
    this.retryInSeconds,
    this.needsAuth = false,
    this.textStyle,
    this.handleStyle = SelectionHandleStyle.drop,
    this.confirmSingleLinePaste = true,
    this.bellVibrate = true,
    this.bellShake = true,
    this.bellVibrator = const MethodChannelBellVibrator(),
    this.cursorShape = CursorShape.underline,
    this.cursorBlink = true,
    this.searchButton,
    this.onSearchButtonMoved,
    this.quickKeys = const QuickKeySettings(),
    this.onKeepInBackground,
    this.keepAliveEnabled = true,
    this.onOpenSettings,
    this.onOpenSftp,
    this.sessionGroupTabs,
    this.snippets,
    this.onSnippetDetail,
    this.onManageSnippets,
    this.transcripts,
    this.screenAwake,
  });

  final HostProfile profile;
  final TerminalSession session;
  final TerminalLink link;

  /// Alasan sambung ulang terakhir gagal (judul galat yang sudah dilokalkan), bila ada.
  final String? failureText;

  /// Dipanggil oleh tombol "Sambung sekarang".
  final VoidCallback? onReconnect;

  /// Detik sampai sambung ulang otomatis berikutnya; null bila tidak sedang menunggu.
  final int? retryInSeconds;

  /// Sambung ulang menunggu pengguna menampilkan prompt biometrik; [onReconnect] menampilkannya.
  final bool needsAuth;

  /// Gaya huruf terminal; bawaan [termulTerminalStyle].
  final TerminalStyle? textStyle;

  /// Bentuk gagang seleksi teks (pengaturan Terminal).
  final SelectionHandleStyle handleStyle;

  /// Satu baris pendek yang aman tampil di popover dulu (true) atau langsung masuk ke prompt (false). Teks panjang,
  /// banyak baris, atau berisiko selalu lewat dialog konfirmasi.
  final bool confirmSingleLinePaste;

  /// HP bergetar saat server mengirim bell (pengaturan Terminal).
  final bool bellVibrate;

  /// Layar bergoyang saat server mengirim bell (pengaturan Terminal); diabaikan bila animasi dikurangi di sistem.
  final bool bellShake;

  /// Motor getar untuk bell; diganti di tes.
  final BellVibrator bellVibrator;

  /// Bentuk kursor (pengaturan Terminal).
  final CursorShape cursorShape;

  /// Kursor berkedip (pengaturan Terminal); tidak berkedip bila animasi dikurangi di sistem.
  final bool cursorBlink;

  /// Posisi tombol cari yang diingat; null = kanan atas.
  final ButtonPosition? searchButton;

  /// Tombol cari selesai digeser (tekan tahan lalu seret) ke posisi baru.
  final ValueChanged<ButtonPosition>? onSearchButtonMoved;

  /// Susunan dua baris tombol cepat dari Pengaturan > Tombol cepat.
  final QuickKeySettings quickKeys;

  /// Dipanggil bila pengguna memilih "Tetap terhubung" saat keluar: layar ditutup tanpa menutup sesi. Kosong =
  /// pilihan itu tidak ditawarkan (hanya Putuskan atau Batal).
  final VoidCallback? onKeepInBackground;

  /// Pengaturan "Pertahankan koneksi di latar belakang" menyala. Bila mati, dialog keluar memberi catatan bahwa
  /// Android bisa memutus sambungan di latar belakang.
  final bool keepAliveEnabled;

  /// Membuka Pengaturan > Koneksi (dari catatan di dialog keluar).
  final VoidCallback? onOpenSettings;

  /// Membuka SFTP lewat sambungan sesi ini (tombol folder di header). Kosong = tombol tidak ditampilkan.
  final VoidCallback? onOpenSftp;

  /// Tabs dan tombol tambah untuk beberapa koneksi yang dikelompokkan pengguna.
  final Widget? sessionGroupTabs;

  /// Snippet yang berlaku untuk host ini (panel snippet dari ikon di bilah tombol cepat). Null = ikon tidak ditampilkan.
  final List<Snippet>? snippets;

  /// Membuka detail snippet (isi variabel, Tempel & jalankan, Salin): untuk snippet berisi variabel dan tekan lama.
  final void Function(Snippet snippet)? onSnippetDetail;

  /// Membuka tab Snippet ("Kelola semua" di panel).
  final VoidCallback? onManageSnippets;

  /// Simpan dan bagikan transkrip dari menu tekan-tahan. Null: keduanya menampilkan toast gagal.
  final TranscriptExporter? transcripts;

  /// "Layar tetap menyala" dari menu tekan-tahan; dilepas saat layar ini ditutup. Null: saklar hanya mengubah tampilan.
  final ScreenAwake? screenAwake;

  static const compactBelowDp = 480.0;

  /// Jarak kiri-kanan isi terminal (`TerminalView.padding`); kursor sendiri ikut menggeser posisinya.
  static const terminalPadding = EdgeInsets.symmetric(horizontal: TermulSpacing.space2);

  @override
  State<TerminalScreen> createState() => _TerminalScreenState();
}

class _TerminalScreenState extends State<TerminalScreen> {
  TerminalSession get _session => widget.session;
  final _controller = TerminalController();
  final _scrollController = ScrollController();
  final _viewKey = GlobalKey<TerminalViewState>();
  final _focus = FocusNode();
  final _bellShake = GlobalKey<BellShakeState>();
  final _bellLimit = BellLimiter();
  final _bellClock = Stopwatch()..start();

  /// Panel snippet terbuka: keyboard sistem disembunyikan dan panel 240 dp tampil di bawah bilah tombol cepat.
  bool _snippetsOpen = false;
  bool _showScrollToBottom = false;
  final _bodyKey = GlobalKey();

  /// Popover Tempel di kursor prompt; null bila tertutup.
  _PasteMenu? _pasteMenu;

  /// Menu tekan-tahan sedang terbuka (seleksi kata dari tekan lama xterm yang datang belakangan dibuang).
  bool _holdMenuOpen = false;

  /// Saklar "Layar tetap menyala" di menu tekan-tahan; berlaku selama layar terminal ini terbuka.
  bool _keepOn = false;

  /// Panduan langkah setelah "Pilih teks"; hilang setelah gagang dilepas dua kali atau seleksi berakhir.
  SelectionGuide? _guide;

  /// Pencarian teks di terminal (tombol mengambang di pojok kanan atas, kotak cari seperti TermUL desktop).
  late final TerminalSearch _search = TerminalSearch(terminal: _session.terminal, controller: _controller)
    ..addListener(_revealMatch);
  int _revealedJumps = 0;

  /// Berapa kali kotak cari dibuka (kunci kotak cari).
  int _searchOpens = 0;

  /// Pojok tombol cari; kotak cari ikut di atas atau bawah area terminal.
  late ButtonPosition? _searchCorner = widget.searchButton == null ? null : nearestCorner(widget.searchButton!);

  void _searchButtonMoved(ButtonPosition corner) {
    setState(() => _searchCorner = corner);
    widget.onSearchButtonMoved?.call(corner);
  }

  /// Terminal memegang fokus (keyboard terbuka) saat kotak cari dibuka; dikembalikan saat ditutup.
  bool _focusBeforeSearch = false;

  @override
  void initState() {
    super.initState();
    _session.onInput = _clearSelectionOnInput;
    _session.onBell = _onBell;
    _session.onExit = _onExit;
    _session.terminal.addListener(_closeMenuIfCursorMoved);
    _scrollController.addListener(_onTerminalScroll);
    _controller.addListener(_dropSelectionWhileMenuOpen);
    _controller.addListener(_dropGuideWithoutSelection);
    // Buka shell setelah layout pertama supaya PTY langsung berukuran layar sebenarnya, bukan 80x24.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _session.start();
    });
  }

  @override
  void dispose() {
    _session.terminal.removeListener(_closeMenuIfCursorMoved);
    _scrollController.removeListener(_onTerminalScroll);
    _controller.removeListener(_dropSelectionWhileMenuOpen);
    _controller.removeListener(_dropGuideWithoutSelection);
    _longPressTimer?.cancel();
    if (_keepOn) widget.screenAwake?.release(this);
    if (_session.onInput == _clearSelectionOnInput) _session.onInput = null;
    if (_session.onBell == _onBell) _session.onBell = null;
    if (_session.onExit == _onExit) _session.onExit = null;
    _search.dispose();
    _controller.dispose();
    _focus.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  /// Layar ini benar-benar terlihat: aplikasi tidak di latar belakang dan layar ini tidak tertutup layar lain (mis.
  /// SFTP di atasnya). Sheet di atas terminal tidak menghalangi karena terminal masih terlihat.
  bool get _seen {
    if (!mounted) return false;
    final life = WidgetsBinding.instance.lifecycleState;
    if (life == AppLifecycleState.hidden || life == AppLifecycleState.paused || life == AppLifecycleState.detached) {
      return false;
    }
    return TickerMode.valuesOf(context).enabled;
  }

  /// Bell dari server: getar dan/atau goyang, paling sering sekali per jeda [BellLimiter], hanya bila [_seen].
  void _onBell() {
    if (!(widget.bellVibrate || widget.bellShake) || !_seen) return;
    if (!_bellLimit.allow(_bellClock.elapsed)) return;
    if (widget.bellVibrate) widget.bellVibrator.vibrate();
    if (widget.bellShake && !MediaQuery.disableAnimationsOf(context)) _bellShake.currentState?.shake();
  }

  /// Shell keluar sendiri (`exit`, `logout`, Ctrl+D): getar sekali tanpa goyang, mengikuti saklar "Getar saat bell".
  /// Sambungan putus tidak bergetar (sudah ada banner sambung ulang). Tombol kembali: [_confirmLeave].
  void _onExit() {
    if (widget.bellVibrate && _seen) widget.bellVibrator.vibrate();
  }

  /// Mengetik (atau menekan Enter, tombol cepat, tempel) mengakhiri seleksi.
  void _clearSelectionOnInput() {
    _closePasteMenu();
    if (_controller.selection != null) _controller.clearSelection();
  }

  void _closePasteMenu() {
    if (_pasteMenu == null) return;
    if (mounted) setState(() => _pasteMenu = null);
  }

  void _onTerminalScroll() {
    _closePasteMenu();
    final c = _scrollController;
    if (!c.hasClients || !c.position.hasContentDimensions) return;
    final show = c.position.maxScrollExtent - c.position.pixels > 24;
    if (show != _showScrollToBottom && mounted) setState(() => _showScrollToBottom = show);
  }

  void _openSearch() {
    _focusBeforeSearch = _focus.hasFocus;
    _closePasteMenu();
    setState(() {
      _searchOpens++;
      _search.open();
    });
  }

  void _closeSearch() {
    setState(_search.close);
    // Kotak cari masih tampil selama animasi tutup; fokusnya dilepas sekarang supaya keyboard ikut tertutup.
    if (_focusBeforeSearch) {
      _focus.requestFocus();
    } else {
      FocusManager.instance.primaryFocus?.unfocus();
    }
  }

  /// Menggulir terminal ke hasil cari yang dipilih bila belum terlihat (tidak tertutup kotak cari), lalu
  /// menaruhnya di tengah. Hanya setelah aksi pengguna ([TerminalSearch.jumps]), bukan saat keluaran baru masuk.
  void _revealMatch() {
    if (_search.jumps == _revealedJumps) return;
    _revealedJumps = _search.jumps;
    final m = _search.currentMatch;
    final view = _viewKey.currentState;
    final c = _scrollController;
    if (m == null || view == null || !c.hasClients || !c.position.hasContentDimensions) return;
    final lineH = view.renderTerminal.lineHeight;
    final p = c.position;
    final top = m.startY * lineH;
    final bottom = (m.endY + 1) * lineH;
    // Kotak cari menutupi bagian atas atau bawah area terminal, mengikuti pojok tombol cari.
    final atBottom = searchCornerAtBottom(_searchCorner);
    final coverTop = atBottom ? 0.0 : TerminalSearchBar.overlap;
    final coverBottom = atBottom ? TerminalSearchBar.overlap : 0.0;
    if (top >= p.pixels + coverTop && bottom <= p.pixels + p.viewportDimension - coverBottom) return;
    final target = top - (p.viewportDimension - (bottom - top)) / 2;
    c.jumpTo(target.clamp(p.minScrollExtent, p.maxScrollExtent));
  }

  void _scrollToBottom() {
    final c = _scrollController;
    if (!c.hasClients) return;
    c.animateTo(c.position.maxScrollExtent, duration: const Duration(milliseconds: 220), curve: Curves.easeOut);
  }

  void _closeMenuIfCursorMoved() {
    final menu = _pasteMenu;
    if (menu == null) return;
    final b = _session.terminal.buffer;
    if (b.cursorX != menu.cursorX || b.absoluteCursorY != menu.cursorY) _closePasteMenu();
  }

  Offset? _downAt;
  Timer? _longPressTimer;

  /// Tekan-tahan membuka menu terminal; ditunggu sedikit lebih singkat dari tekan lama xterm (500 ms) supaya seleksi
  /// kata bawaannya bisa dibuang.
  static const _emptyHold = Duration(milliseconds: 450);

  void _onPointerDown(PointerDownEvent e) {
    _downAt = e.position;
    _longPressTimer?.cancel();
    final at = e.position;
    _longPressTimer = Timer(_emptyHold, () => _onHoldAt(at));
  }

  void _onPointerMove(PointerMoveEvent e) {
    final at = _downAt;
    if (at != null && (e.position - at).distance > kTouchSlop) _longPressTimer?.cancel();
  }

  void _onPointerEnd(PointerEvent e) {
    _longPressTimer?.cancel();
    _downAt = null;
  }

  /// Tempel dan snippet hanya saat sesi berjalan; menu sendiri tetap bisa dibuka saat sambungan putus (salin dan
  /// simpan transkrip tetap berguna).
  bool get _canType => _alive && _session.state == TerminalSessionState.running;

  final _menuKey = GlobalKey();

  /// Ketukan di mana saja di luar popover menutupnya. Dibaca di tingkat layar (pointer mentah) supaya juga
  /// berlaku untuk bar atas, tombol cepat, dan terminal.
  void _onAnyPointerDown(PointerDownEvent e) {
    if (_pasteMenu == null) return;
    final box = _menuKey.currentContext?.findRenderObject();
    if (box is RenderBox && box.attached && box.paintBounds.contains(box.globalToLocal(e.position))) return;
    _closePasteMenu();
  }

  /// Tekan-tahan di mana saja di terminal (di atas teks maupun area kosong, juga di `tmux`, `vim`, `htop`) membuka
  /// menu terminal (prototipe `TerminalHoldMenu`). Selama ada seleksi, tekan lama dibiarkan ke xterm (memilih kata).
  Future<void> _onHoldAt(Offset global) async {
    if (!mounted || _downAt == null || _pasteMenu != null || _holdMenuOpen) return;
    if (_controller.selection != null) return;
    final view = _viewKey.currentState;
    if (view == null || !view.renderTerminal.attached) return;
    _downAt = null;
    HapticFeedback.selectionClick();
    await _openHoldMenu(global);
  }

  Future<void> _openHoldMenu(Offset global) async {
    setState(() => _holdMenuOpen = true);
    String? clip;
    try {
      clip = (await Clipboard.getData(Clipboard.kTextPlain))?.text;
    } on Object {
      clip = null;
    }
    if (!mounted) return;
    final terminal = _session.terminal;
    final p = widget.profile;
    final action = await showTerminalHoldMenu(
      context,
      target: '${p.username}@${p.host}',
      lineCount: TerminalTranscript.of(terminal).lineCount,
      keepScreenOn: _keepOn,
      onKeepScreenOn: _setKeepOn,
      clipText: clip,
      canPaste: _canType,
      canSnippets: _canType && widget.snippets != null,
      canClear: !terminal.isUsingAltBuffer,
    );
    if (!mounted) return;
    setState(() => _holdMenuOpen = false);
    if (_controller.selection != null) _controller.clearSelection();
    switch (action) {
      case null:
        return;
      case TerminalMenuAction.select:
        _startSelectAt(global);
      case TerminalMenuAction.copyAll:
        await _copyAll();
      case TerminalMenuAction.paste:
        // Tempel dipilih sendiri dari menu: satu baris aman langsung masuk; selain itu dialog seperti biasa.
        await _pasteText(clip ?? '', direct: true);
      case TerminalMenuAction.snippets:
        setState(() => _snippetsOpen = true);
        _focus.unfocus();
      case TerminalMenuAction.saveTranscript:
        await _saveTranscript();
      case TerminalMenuAction.shareTranscript:
        await _shareTranscript();
      case TerminalMenuAction.clear:
        _clearScreen();
    }
  }

  void _setKeepOn(bool on) {
    if (on == _keepOn || !mounted) return;
    setState(() => _keepOn = on);
    final awake = widget.screenAwake;
    if (awake == null) return;
    on ? awake.acquire(this) : awake.release(this);
  }

  /// "Pilih teks": kata di bawah jari terpilih (satu sel bila jari di ruang kosong), lalu panduan dua langkah.
  void _startSelectAt(Offset global) {
    final view = _viewKey.currentState;
    if (view == null || !view.renderTerminal.attached) return;
    final render = view.renderTerminal;
    final local = render.globalToLocal(global);
    render.selectWord(local);
    final range = _controller.selection?.normalized;
    if (range == null || range.isCollapsed) render.selectCharacters(local);
    if (_controller.selection == null) return;
    setState(() => _guide = const SelectionGuide(1));
  }

  void _advanceGuide() {
    final g = _guide;
    if (g == null || !mounted) return;
    setState(() => _guide = g.step == 1 ? const SelectionGuide(2) : null);
  }

  void _dropGuideWithoutSelection() {
    if (_guide != null && _controller.selection == null && mounted) setState(() => _guide = null);
  }

  double get _toastOffset => TermulSize.tapMin + TermulSpacing.space3 * 3;

  /// Mengambil transkrip; kosong menampilkan toast dan menghasilkan null.
  TerminalTranscript? _transcriptOrToast(AppLocalizations l, ScaffoldMessengerState messenger) {
    final t = TerminalTranscript.of(_session.terminal);
    if (!t.isEmpty) return t;
    showTermulToastOn(messenger, l.terminalTranscriptEmpty, icon: TermulIconName.warning, bottomOffset: _toastOffset);
    return null;
  }

  Future<void> _copyAll() async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final t = _transcriptOrToast(l, messenger);
    if (t == null) return;
    try {
      await Clipboard.setData(ClipboardData(text: t.text));
    } on Object {
      return;
    }
    showTermulToastOn(messenger, l.terminalCopiedLines(t.lineCount), bottomOffset: _toastOffset);
  }

  String get _transcriptName => TerminalTranscript.fileName(widget.profile.name, DateTime.now());

  Future<void> _saveTranscript() async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final t = _transcriptOrToast(l, messenger);
    if (t == null) return;
    final exporter = widget.transcripts;
    try {
      if (exporter == null) throw StateError('transcripts');
      final saved = await exporter.save(_transcriptName, t.text);
      showTermulToastOn(messenger, l.terminalTranscriptSaved(saved.location, saved.name), bottomOffset: _toastOffset);
    } on Object {
      showTermulToastOn(
        messenger,
        l.terminalTranscriptSaveFailed,
        icon: TermulIconName.warning,
        bottomOffset: _toastOffset,
      );
    }
  }

  Future<void> _shareTranscript() async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final t = _transcriptOrToast(l, messenger);
    if (t == null) return;
    final exporter = widget.transcripts;
    try {
      if (exporter == null) throw StateError('transcripts');
      await exporter.share(_transcriptName, t.text, title: l.terminalTranscriptShareTitle);
    } on Object {
      showTermulToastOn(
        messenger,
        l.terminalTranscriptShareFailed,
        icon: TermulIconName.warning,
        bottomOffset: _toastOffset,
      );
    }
  }

  /// Bersihkan layar di HP saja (tidak dikirim ke server): scrollback dihapus dan baris kursor (prompt) digeser ke
  /// atas layar, jadi prompt tetap terlihat dan ketikan berikutnya berlanjut di tempat yang sama. Tidak dipakai di
  /// layar alternatif (`vim`, `htop`), karena programnya menggambar layar sendiri.
  void _clearScreen() {
    final terminal = _session.terminal;
    if (terminal.isUsingAltBuffer) return;
    final b = terminal.buffer;
    final y = b.cursorY;
    terminal.write('\x1b[3J${y > 0 ? '\x1b[${y}S' : ''}\x1b[1;${b.cursorX + 1}H');
    showTermulToastOn(
      ScaffoldMessenger.of(context),
      AppLocalizations.of(context).terminalCleared,
      bottomOffset: _toastOffset,
    );
  }

  /// Titik tempat popover muncul bila dipicu tombol Tempel di panel: di atas baris prompt (kursor), supaya baris
  /// itu tetap terlihat dan teks yang akan masuk bisa dibandingkan dengan konteksnya.
  Rect? _defaultPasteAnchor() {
    final view = _viewKey.currentState;
    if (view == null || !view.renderTerminal.attached) return null;
    return view.globalCursorRect;
  }

  /// Menampilkan popover berisi [text] di atas [anchorGlobal] (koordinat layar); [onPaste] menempel.
  void _showPasteMenu(Rect anchorGlobal, String text, VoidCallback onPaste) {
    final area = _bodyKey.currentContext?.findRenderObject();
    if (area is! RenderBox || !area.attached) return;
    final b = _session.terminal.buffer;
    setState(
      () => _pasteMenu = _PasteMenu(
        cursorX: b.cursorX,
        cursorY: b.absoluteCursorY,
        anchor: area.globalToLocal(anchorGlobal.topLeft) & anchorGlobal.size,
        text: text,
        onPaste: () {
          _closePasteMenu();
          onPaste();
        },
      ),
    );
  }

  /// Seleksi kata dari tekan lama xterm yang terlambat datang saat popover atau menu terbuka dibuang.
  void _dropSelectionWhileMenuOpen() {
    if ((_pasteMenu != null || _holdMenuOpen) && _controller.selection != null) _controller.clearSelection();
  }

  Widget _pasteMenuOverlay(BuildContext context) {
    final menu = _pasteMenu!;
    if (MediaQuery.sizeOf(context) != menu.screenSize) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _closePasteMenu());
      return const SizedBox.shrink();
    }
    return CustomSingleChildLayout(
      delegate: _PopoverLayout(menu.anchor, MediaQuery.paddingOf(context)),
      child: PastePopover(key: _menuKey, text: menu.text, onPaste: menu.onPaste),
    );
  }

  bool get _alive =>
      widget.link == TerminalLink.up &&
      (_session.state == TerminalSessionState.opening || _session.state == TerminalSessionState.running);

  void _closeSnippets({bool refocus = true}) {
    if (!_snippetsOpen) return;
    setState(() => _snippetsOpen = false);
    if (refocus) _focus.requestFocus();
  }

  /// Ketuk baris snippet: snippet berisi variabel membuka detail untuk diisi; snippet yang ditandai berbahaya meminta
  /// peringatan dulu; selain itu menempel lewat alur tempel (satu baris aman langsung masuk, banyak baris atau berisiko
  /// ditampilkan dulu).
  Future<void> _pickSnippet(Snippet s) async {
    if (s.variables.isNotEmpty) {
      _closeSnippets(refocus: false);
      widget.onSnippetDetail?.call(s);
      return;
    }
    _closeSnippets(refocus: !s.dangerous);
    if (s.dangerous) {
      final l = AppLocalizations.of(context);
      showSnippetDangerSheet(
        context,
        command: s.command,
        confirmLabel: l.snippetDangerWarnPaste,
        onConfirm: () => _pasteText(s.command, direct: true),
      );
      return;
    }
    await _pasteText(s.command, direct: true);
  }

  /// Tempel dari papan klip. Satu baris tanpa tanda bahaya langsung masuk ke prompt; selain itu isi dan akibatnya
  /// ditampilkan dulu (layar 2b dan 2c di desain).
  Future<void> _paste({Rect? anchor}) async {
    ClipboardData? clip;
    try {
      clip = await Clipboard.getData(Clipboard.kTextPlain);
    } on Object {
      clip = null;
    }
    if (!mounted) return;
    await _pasteText(clip?.text ?? '', anchor: anchor);
  }

  /// Menempel [raw] lewat alur tempel yang sama untuk papan klip dan snippet: teks dibersihkan, lalu langsung masuk ke
  /// prompt atau ditampilkan dulu bila banyak baris, panjang, atau berisiko. [direct] melewati popover satu baris
  /// (snippet yang sengaja dipilih tidak perlu dikonfirmasi lagi).
  Future<void> _pasteText(String raw, {Rect? anchor, bool direct = false}) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final offset = TermulSize.tapMin + TermulSpacing.space3 * 2 + TermulSpacing.space3;
    if (raw.isEmpty) {
      showTermulToastOn(messenger, l.pasteEmpty, icon: TermulIconName.warning, bottomOffset: offset);
      return;
    }
    if (raw.length > PasteAnalysis.maxChars) {
      showTermulToastOn(messenger, l.pasteTooLarge, icon: TermulIconName.warning, bottomOffset: offset);
      return;
    }
    final analysis = PasteAnalysis.of(raw, bracketed: _session.terminal.bracketedPasteMode);
    if (analysis.isEmpty) {
      showTermulToastOn(messenger, l.pasteEmpty, icon: TermulIconName.warning, bottomOffset: offset);
      return;
    }
    void send() {
      _session.paste(analysis.outgoing);
      showTermulToastOn(
        messenger,
        analysis.runsImmediately ? l.pasteDoneRunning(analysis.lineCount) : l.pasteDone(analysis.lineCount),
        bottomOffset: offset,
      );
    }

    if (!analysis.needsConfirm) {
      final at = anchor ?? _defaultPasteAnchor();
      if (!widget.confirmSingleLinePaste || at == null || direct) {
        send();
      } else {
        _showPasteMenu(at, analysis.text, send);
      }
      return;
    }
    await showTermulSheet<void>(
      context,
      title: l.pasteTitle(analysis.lineCount),
      child: _PasteDetails(analysis: analysis),
      cancelLabel: l.actionCancel,
      confirmLabel: l.pasteConfirm,
      cancelIsPrimary: analysis.cancelIsPrimary,
      onConfirm: send,
    );
  }

  /// Salin teks terpilih ke papan klip, lalu hapus seleksi.
  Future<void> _copySelection() async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final range = _controller.selection?.normalized;
    if (range == null) return;
    final text = _session.terminal.buffer.getText(range);
    _controller.clearSelection();
    if (text.isEmpty) return;
    try {
      await Clipboard.setData(ClipboardData(text: text));
    } on Object {
      return;
    }
    if (!mounted) return;
    showTermulToastOn(
      messenger,
      l.selectionCopied(text.length),
      bottomOffset: TermulSize.tapMin + TermulSpacing.space3 * 3,
    );
  }

  /// Memilih seluruh isi terminal sampai baris terakhir yang berisi teks.
  void _selectAll() {
    final buffer = _session.terminal.buffer;
    var last = buffer.lines.length - 1;
    while (last > 0 && buffer.lines[last].getText().trim().isEmpty) {
      last--;
    }
    _controller.setSelection(
      buffer.createAnchorFromOffset(CellOffset(0, 0)),
      buffer.createAnchorFromOffset(CellOffset(_session.terminal.viewWidth, last)),
    );
  }

  /// Kembali saat sesi hidup: getar sekali (saklar "Getar saat bell") saat dialog keluar muncul, apa pun pilihan
  /// berikutnya (keputusan pemilik 2026-12-16; bukan saat Putuskan).
  Future<void> _confirmLeave() async {
    if (widget.bellVibrate) widget.bellVibrator.vibrate();
    final l = AppLocalizations.of(context);
    final navigator = Navigator.of(context);
    final keep = widget.onKeepInBackground;
    if (keep == null) {
      await showTermulSheet<void>(
        context,
        title: l.terminalLeaveTitle,
        child: Text(l.terminalLeaveBody, style: TermulText.body.copyWith(color: TermulPalette.inkSoft)),
        cancelLabel: l.actionCancel,
        confirmLabel: l.actionDisconnect,
        confirmIsDanger: true,
        onConfirm: navigator.pop,
      );
      return;
    }
    await showTermulActions(
      context,
      title: l.terminalLeaveChoiceTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: TermulSpacing.space4,
        children: [
          Text(l.terminalLeaveChoiceBody, style: TermulText.body.copyWith(color: TermulPalette.inkSoft)),
          if (!widget.keepAliveEnabled)
            TermulBanner(
              tone: BannerTone.warn,
              action: widget.onOpenSettings == null
                  ? null
                  : TermulButton(
                      label: l.terminalLeaveOpenSettings,
                      size: TermulButtonSize.sm,
                      expand: false,
                      onPressed: () {
                        // Tutup sheet lalu buka Pengaturan; sheet ada di atas layar ini.
                        navigator.pop();
                        widget.onOpenSettings!();
                      },
                    ),
              child: Text(l.terminalLeaveKeepAliveOff),
            ),
        ],
      ),
      actions: [
        SheetAction(label: l.terminalLeaveKeep, primary: true, onSelected: keep),
        SheetAction(label: l.actionDisconnect, danger: true, onSelected: navigator.pop),
        SheetAction(label: l.actionCancel, onSelected: () {}),
      ],
    );
  }

  Widget _linkBanner(AppLocalizations l, {required bool compact, required bool showBody}) {
    if (widget.link == TerminalLink.reconnecting) {
      return TermulBanner(
        compact: compact,
        showBody: showBody,
        tone: BannerTone.warn,
        title: l.reconnectingTitle,
        icon: TermulIconName.refresh,
        child: Text(l.reconnectingBody),
      );
    }
    if (widget.needsAuth) {
      return TermulBanner(
        compact: compact,
        showBody: showBody,
        tone: BannerTone.warn,
        title: l.reconnectAuthTitle,
        action: widget.onReconnect == null
            ? null
            : TermulButton(
                label: l.reconnectShowPrompt,
                variant: TermulButtonVariant.primary,
                size: TermulButtonSize.sm,
                expand: false,
                onPressed: widget.onReconnect,
              ),
        child: Text(l.reconnectAuthBody),
      );
    }
    final failure = widget.failureText;
    final retry = widget.retryInSeconds;
    return TermulBanner(
      compact: compact,
      showBody: showBody,
      tone: failure == null || retry != null ? BannerTone.warn : BannerTone.risk,
      title: retry != null
          ? l.reconnectWaitingTitle
          : (failure == null ? l.reconnectLostTitle : l.reconnectFailedTitle),
      action: widget.onReconnect == null
          ? null
          : TermulButton(
              label: l.reconnectNow,
              variant: TermulButtonVariant.primary,
              size: TermulButtonSize.sm,
              expand: false,
              onPressed: widget.onReconnect,
            ),
      child: Text(retry != null ? l.reconnectWaitingBody(retry) : (failure ?? l.reconnectLostBody)),
    );
  }

  (HostStatus, String) _status(AppLocalizations l) => switch (widget.link) {
    TerminalLink.reconnecting => (HostStatus.busy, l.terminalStatusReconnecting),
    TerminalLink.lost => (HostStatus.offline, l.terminalStatusLost),
    TerminalLink.up => _sessionStatus(l),
  };

  (HostStatus, String) _sessionStatus(AppLocalizations l) => switch (_session.state) {
    TerminalSessionState.opening => (HostStatus.busy, l.terminalStatusOpening),
    TerminalSessionState.running => (HostStatus.online, l.terminalStatusConnected),
    TerminalSessionState.ended => (HostStatus.offline, l.terminalStatusEnded),
    TerminalSessionState.failed => (HostStatus.offline, l.terminalStatusFailed),
  };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final mq = MediaQuery.of(context);
    final compact = mq.size.height - mq.viewInsets.bottom < TerminalScreen.compactBelowDp;
    final keyboardOpen = mq.viewInsets.bottom > 0;
    return ListenableBuilder(
      listenable: _session,
      builder: (context, _) {
        final (status, word) = _status(l);
        return PopScope(
          canPop: !_alive && !_search.active,
          onPopInvokedWithResult: (didPop, _) {
            if (didPop) return;
            // Tombol kembali menutup kotak cari lebih dulu.
            if (_search.active) {
              _closeSearch();
            } else {
              _confirmLeave();
            }
          },
          child: Listener(
            behavior: HitTestBehavior.translucent,
            onPointerDown: _onAnyPointerDown,
            child: Scaffold(
              backgroundColor: TermulPalette.ground,
              // Popover digambar di atas seluruh isi layar (bukan hanya area terminal): di landscape dengan keyboard
              // terbuka area terminal hanya sekitar 65 dp, lebih rendah daripada popover.
              body: BellShake(
                key: _bellShake,
                child: Stack(
                  key: _bodyKey,
                  fit: StackFit.expand,
                  children: [
                    Column(
                      children: [
                        if (compact)
                          _CompactBar(
                            profile: widget.profile,
                            status: status,
                            word: word,
                            showBack: !keyboardOpen,
                            onBack: Navigator.of(context).maybePop,
                          )
                        else
                          _Header(
                            profile: widget.profile,
                            status: status,
                            word: word,
                            onBack: Navigator.of(context).maybePop,
                            onOpenSftp: widget.onOpenSftp,
                            keepOn: _keepOn,
                          ),
                        if (widget.sessionGroupTabs != null) widget.sessionGroupTabs!,
                        if (widget.link != TerminalLink.up)
                          Padding(
                            padding: EdgeInsets.fromLTRB(
                              TermulSpacing.space5,
                              0,
                              TermulSpacing.space5,
                              compact && keyboardOpen ? TermulSpacing.space1 : TermulSpacing.space3,
                            ),
                            child: _linkBanner(l, compact: compact, showBody: !(compact && keyboardOpen)),
                          ),
                        Expanded(
                          // TerminalView mengurangi MediaQuery.padding dari tinggi barisnya; buang padding atas dan bawah
                          // supaya tidak terpotong dua kali (spike K5). Sisi kiri-kanan tetap dijaga (lekukan layar).
                          child: SafeArea(
                            top: false,
                            bottom: false,
                            child: MediaQuery.removePadding(
                              context: context,
                              removeTop: true,
                              removeBottom: true,
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  // Tekan-tahan dibaca dari pointer mentah: tidak ikut arena gestur, jadi ketuk, gulir, dan seleksi
                                  // xterm tidak terganggu (`TerminalView.onTapUp` juga tidak pernah dipanggil di xterm 4.0.0).
                                  // ClipRect: saat area menyusut (keyboard di landscape) xterm menggambar barisnya sampai melewati
                                  // batas atas, menimpa label profil di bar atas.
                                  ClipRect(
                                    child: Listener(
                                      behavior: HitTestBehavior.translucent,
                                      onPointerDown: _onPointerDown,
                                      onPointerMove: _onPointerMove,
                                      onPointerCancel: _onPointerEnd,
                                      onPointerUp: _onPointerEnd,
                                      child: TerminalView(
                                        _session.terminal,
                                        key: _viewKey,
                                        controller: _controller,
                                        scrollController: _scrollController,
                                        theme: termulTerminalViewTheme,
                                        textStyle: widget.textStyle ?? termulTerminalStyle,
                                        padding: TerminalScreen.terminalPadding,
                                        autofocus: true,
                                        focusNode: _focus,
                                        backgroundOpacity: 1,
                                      ),
                                    ),
                                  ),
                                  ClipRect(
                                    child: TerminalCursorOverlay(
                                      terminal: _session.terminal,
                                      viewKey: _viewKey,
                                      scrollController: _scrollController,
                                      focusNode: _focus,
                                      textStyle: widget.textStyle ?? termulTerminalStyle,
                                      padding: TerminalScreen.terminalPadding,
                                      shape: widget.cursorShape,
                                      blink: widget.cursorBlink,
                                    ),
                                  ),
                                  SelectionHandles(
                                    terminal: _session.terminal,
                                    controller: _controller,
                                    scrollController: _scrollController,
                                    viewKey: _viewKey,
                                    style: widget.handleStyle,
                                    onDragEnd: _advanceGuide,
                                  ),
                                  TerminalSearchReveal(
                                    open: _search.active,
                                    // Kunci baru tiap dibuka: dibuka lagi selagi animasi tutup berjalan tetap mulai
                                    // dengan kolom kosong.
                                    bar: TerminalSearchBar(
                                      key: ValueKey(_searchOpens),
                                      search: _search,
                                      onClose: _closeSearch,
                                    ),
                                    button: TerminalSearchButton(onPressed: _openSearch),
                                    buttonAt: _searchCorner,
                                    onButtonMoved: _searchButtonMoved,
                                  ),
                                  if (_showScrollToBottom)
                                    Positioned(
                                      // Tombol cari di pojok kanan bawah: "Ke bawah" bergeser ke kirinya. Kotak cari di bawah:
                                      // "Ke bawah" naik ke atasnya.
                                      right: !_search.active && _searchCorner == (x: 1.0, y: 1.0)
                                          ? 2 * TermulSpacing.space3 + TerminalSearchButton.size
                                          : TermulSpacing.space3,
                                      bottom: _search.active && searchCornerAtBottom(_searchCorner)
                                          ? TerminalSearchBar.overlap + TermulSpacing.space3
                                          : TermulSpacing.space3,
                                      child: Pressable(
                                        onPressed: _scrollToBottom,
                                        semanticLabel: l.terminalScrollToBottom,
                                        minHeight: 44,
                                        radius: 22,
                                        builder: (context, pressed) => Container(
                                          constraints: const BoxConstraints(minHeight: 44),
                                          padding: const EdgeInsets.symmetric(horizontal: TermulSpacing.space5),
                                          decoration: BoxDecoration(
                                            color: pressed ? TermulPalette.accent : TermulPalette.surfaceRaised,
                                            border: Border.all(color: TermulPalette.accent),
                                            borderRadius: BorderRadius.circular(22),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              TermulIcon(
                                                TermulIconName.arrowDown,
                                                size: 18,
                                                color: pressed ? TermulPalette.onAccent : TermulPalette.accent,
                                              ),
                                              const SizedBox(width: TermulSpacing.space2),
                                              Text(
                                                l.terminalScrollToBottom,
                                                style: TermulText.label.copyWith(
                                                  color: pressed ? TermulPalette.onAccent : TermulPalette.accent,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        SafeArea(
                          top: false,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ListenableBuilder(
                                listenable: _controller,
                                builder: (context, _) {
                                  final range = _controller.selection?.normalized;
                                  if (range == null || range.isCollapsed) {
                                    return QuickKeyBar(
                                      session: _session,
                                      layout: widget.quickKeys,
                                      compact: compact,
                                      onPaste: widget.link == TerminalLink.up ? _paste : null,
                                    );
                                  }
                                  return SelectionBar(
                                    count: _session.terminal.buffer.getText(range).length,
                                    compact: compact,
                                    onCopy: _copySelection,
                                    onSelectAll: _selectAll,
                                    onCancel: _controller.clearSelection,
                                    guide: _guide,
                                  );
                                },
                              ),
                              // Tombol Snippet di bilah tombol cepat dihapus (keputusan pemilik 2026-10-27); panel menunggu
                              // titik masuk dari prototipe Snippet berikutnya, jadi untuk sementara tidak pernah terbuka.
                              if (_snippetsOpen && widget.link == TerminalLink.up && widget.snippets != null)
                                SnippetPanel(
                                  snippets: widget.snippets!,
                                  onPick: _pickSnippet,
                                  onDetail: (s) {
                                    _closeSnippets(refocus: false);
                                    widget.onSnippetDetail?.call(s);
                                  },
                                  onManage: () {
                                    _closeSnippets(refocus: false);
                                    widget.onManageSnippets?.call();
                                  },
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (_pasteMenu != null) _pasteMenuOverlay(context),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.profile,
    required this.status,
    required this.word,
    required this.onBack,
    this.onOpenSftp,
    this.keepOn = false,
  });

  final HostProfile profile;
  final HostStatus status;
  final String word;
  final VoidCallback onBack;
  final VoidCallback? onOpenSftp;

  /// "Layar tetap menyala" aktif: chip "menyala" di kanan judul.
  final bool keepOn;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          TermulSpacing.space3,
          TermulSpacing.space5,
          onOpenSftp == null ? TermulSpacing.space8 : TermulSpacing.space3,
          TermulSpacing.space3,
        ),
        child: Row(
          children: [
            TermulIconButton(icon: TermulIconName.chevronLeft, label: l.actionBack, onPressed: onBack),
            const SizedBox(width: TermulSpacing.space3),
            Expanded(
              child: Semantics(
                container: true,
                label: l.terminalHostLabel(profile.name, word),
                excludeSemantics: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TermulText.title.copyWith(color: TermulPalette.ink),
                    ),
                    const SizedBox(height: 2),
                    StatusDot(status: status, label: word),
                  ],
                ),
              ),
            ),
            if (keepOn)
              Semantics(
                label: l.terminalKeepOnChipAria,
                excludeSemantics: true,
                child: Container(
                  height: 28,
                  padding: const EdgeInsets.symmetric(horizontal: TermulSpacing.space3),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(TermulRadius.radiusPill),
                    border: Border.all(color: TermulPalette.lineStrong),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: TermulSpacing.space1,
                    children: [
                      const TermulIcon(TermulIconName.keepAwake, size: 14, color: TermulPalette.inkSoft),
                      Text(l.terminalKeepOnChip, style: TermulText.caption.copyWith(color: TermulPalette.inkSoft)),
                    ],
                  ),
                ),
              ),
            if (onOpenSftp != null)
              TermulIconButton(icon: TermulIconName.sftp, label: l.terminalOpenSftp, onPressed: onOpenSftp),
          ],
        ),
      ),
    );
  }
}

/// Pengganti header di landscape: satu baris 20 dp (keyboard terbuka) atau 32 dp dengan tombol kembali.
class _CompactBar extends StatelessWidget {
  const _CompactBar({
    required this.profile,
    required this.status,
    required this.word,
    required this.showBack,
    required this.onBack,
  });

  final HostProfile profile;
  final HostStatus status;
  final String word;
  final bool showBack;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SafeArea(
      bottom: false,
      child: SizedBox(
        height: showBack ? 32 : 20,
        child: Row(
          children: [
            if (showBack)
              Pressable(
                onPressed: onBack,
                semanticLabel: l.actionBack,
                minWidth: 32,
                minHeight: 32,
                builder: (context, pressed) => SizedBox(
                  width: 32,
                  height: 32,
                  child: Center(
                    child: TermulIcon(
                      TermulIconName.chevronLeft,
                      size: 18,
                      color: pressed ? TermulPalette.accent : TermulPalette.ink,
                    ),
                  ),
                ),
              )
            else
              const SizedBox(width: TermulSpacing.space5),
            Expanded(
              child: Text(
                profile.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TermulText.caption.copyWith(color: TermulPalette.inkSoft),
              ),
            ),
            StatusDot(status: status, label: word),
            const SizedBox(width: TermulSpacing.space5),
          ],
        ),
      ),
    );
  }
}

/// Isi dialog tempel: peringatan akibat, daftar baris (yang berisiko diberi kata "berisiko"), dan catatan.
class _PasteDetails extends StatelessWidget {
  const _PasteDetails({required this.analysis});

  final PasteAnalysis analysis;

  /// Baris yang ditampilkan paling banyak; sisanya diringkas supaya dialog tetap ringan.
  static const _maxShown = 50;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final shown = analysis.lines.take(_maxShown).toList();
    final hidden = analysis.lineCount - shown.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: TermulSpacing.space5,
      children: [
        if (analysis.hasRisk)
          TermulBanner(tone: BannerTone.risk, child: Text(l.pasteRiskNote(analysis.riskCount)))
        else if (analysis.runsImmediately)
          TermulBanner(tone: BannerTone.risk, child: Text(l.pasteUnsafeNote)),
        if (analysis.hasRisk && analysis.runsImmediately)
          TermulBanner(tone: BannerTone.risk, child: Text(l.pasteUnsafeNote)),
        if (analysis.removedControls > 0)
          TermulBanner(tone: BannerTone.warn, child: Text(l.pasteControlRemoved(analysis.removedControls))),
        Container(
          key: const ValueKey('paste-lines'),
          padding: const EdgeInsets.all(TermulSpacing.space4),
          decoration: BoxDecoration(
            color: TermulPalette.groundDeep,
            borderRadius: BorderRadius.circular(TermulRadius.radiusMd),
            border: Border.all(color: TermulPalette.line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final line in shown)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 24,
                        child: Text(
                          '${line.number}',
                          style: TermulText.terminalSm.copyWith(color: TermulPalette.inkFaint),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          line.text.isEmpty ? ' ' : line.text,
                          style: TermulText.terminalSm.copyWith(
                            color: line.risky ? TermulPalette.bad : TermulPalette.terminalInk,
                          ),
                        ),
                      ),
                      if (line.risky)
                        Padding(
                          padding: const EdgeInsets.only(left: TermulSpacing.space3),
                          child: Text(l.pasteRiskTag, style: TermulText.caption.copyWith(color: TermulPalette.bad)),
                        ),
                    ],
                  ),
                ),
              if (hidden > 0)
                Padding(
                  padding: const EdgeInsets.only(top: TermulSpacing.space3),
                  child: Text(
                    l.pasteMoreLines(hidden),
                    style: TermulText.caption.copyWith(color: TermulPalette.inkMuted),
                  ),
                ),
            ],
          ),
        ),
        if (!analysis.runsImmediately)
          Text(l.pasteSafeNote, style: TermulText.caption.copyWith(color: TermulPalette.inkMuted)),
      ],
    );
  }
}

/// Keadaan popover Tempel: posisi kursor saat dibuka (untuk menutupnya bila kursor pindah), area jangkar di
/// koordinat area terminal (jari atau tombol Tempel), teks yang akan ditempel, dan aksi menempel.
class _PasteMenu {
  _PasteMenu({
    required this.cursorX,
    required this.cursorY,
    required this.anchor,
    required this.text,
    required this.onPaste,
  }) : screenSize =
           WidgetsBinding.instance.platformDispatcher.views.first.physicalSize /
           WidgetsBinding.instance.platformDispatcher.views.first.devicePixelRatio;

  final int cursorX;
  final int cursorY;
  final Rect anchor;
  final String text;
  final VoidCallback onPaste;

  /// Ukuran layar saat dibuka; berubah (putar layar, keyboard) menutup popover karena posisinya usang.
  final Size screenSize;
}

/// Menaruh popover di atas [anchor], dipusatkan pada jangkar dan dibatasi 8 dp dari tepi area serta dari area aman
/// [safe] (bilah status, lekukan layar, bilah gestur); bila tidak muat di atas, di bawahnya.
class _PopoverLayout extends SingleChildLayoutDelegate {
  const _PopoverLayout(this.anchor, this.safe);

  final Rect anchor;
  final EdgeInsets safe;

  static const _margin = 8.0;
  static const _gap = 6.0;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) => BoxConstraints(
    maxWidth: constraints.maxWidth - safe.horizontal - _margin * 2,
    maxHeight: constraints.maxHeight - safe.vertical - _margin * 2,
  );

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final minX = safe.left + _margin;
    final maxX = size.width - safe.right - _margin - childSize.width;
    final x = (anchor.center.dx - childSize.width / 2).clamp(minX, maxX < minX ? minX : maxX);
    final minY = safe.top + _margin;
    final maxY = size.height - safe.bottom - _margin - childSize.height;
    final above = anchor.top - childSize.height - _gap;
    final below = anchor.bottom + _gap;
    final y = above >= minY ? above : below;
    return Offset(x, y.clamp(minY, maxY < minY ? minY : maxY));
  }

  @override
  bool shouldRelayout(_PopoverLayout old) => old.anchor != anchor || old.safe != safe;
}
