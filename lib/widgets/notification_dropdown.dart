import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../app/app_theme.dart';
import '../data/dummy_data.dart';
import '../widgets/common_widgets.dart';

/// Aset ilustrasi final Pusat Notifikasi (SVG, dipakai apa adanya
/// tanpa ColorFilter atau modifikasi warna).
const _bellAsset = 'assets/images/icons/notifications/notification_bell.svg';
const _billingAsset =
    'assets/images/icons/notifications/notification_billing.svg';
const _paymentSuccessAsset =
    'assets/images/icons/notifications/notification_payment_success.svg';
const _announcementAsset =
    'assets/images/icons/notifications/notification_announcement.svg';
const _academicAsset =
    'assets/images/icons/notifications/notification_academic.svg';
const _attendanceAsset =
    'assets/images/icons/notifications/notification_attendance.svg';

String _asetFor(KategoriNotifikasi kategori) => switch (kategori) {
  KategoriNotifikasi.tagihan => _billingAsset,
  KategoriNotifikasi.pembayaran => _paymentSuccessAsset,
  KategoriNotifikasi.akademik => _academicAsset,
  KategoriNotifikasi.kehadiran => _attendanceAsset,
  KategoriNotifikasi.pengumuman => _announcementAsset,
};

// Palet kategori final (aksen + latar pastel ikon). Varian gelap
// diderivasi dari token terang AppColors / turunan sepektrumnya.
const _tagihanAccent = Color(0xFFB7832F);
const _tagihanBg = Color(0xFFFBF0D4);
const _pembayaranAccent = Color(0xFF368E70);
const _pembayaranBg = Color(0xFFE0F2E9);
const _pengumumanAccent = Color(0xFF528DBB);
const _pengumumanBg = Color(0xFFE5EFFA);
const _akademikAccent = Color(0xFF8970B5);
const _akademikBg = Color(0xFFEFE7F8);
const _kehadiranAccent = Color(0xFFC77D5B);
const _kehadiranBg = Color(0xFFFBE9DF);

Color _accentFor(KategoriNotifikasi kategori, bool isDark) {
  if (!isDark) {
    return switch (kategori) {
      KategoriNotifikasi.tagihan => _tagihanAccent,
      KategoriNotifikasi.pembayaran => _pembayaranAccent,
      KategoriNotifikasi.akademik => _akademikAccent,
      KategoriNotifikasi.kehadiran => _kehadiranAccent,
      KategoriNotifikasi.pengumuman => _pengumumanAccent,
    };
  }
  return switch (kategori) {
    KategoriNotifikasi.tagihan => AppColors.warningLight,
    KategoriNotifikasi.pembayaran => AppColors.successLight,
    KategoriNotifikasi.akademik => const Color(0xFFB9A7E6),
    KategoriNotifikasi.kehadiran => const Color(0xFFE0A184),
    KategoriNotifikasi.pengumuman => AppColors.infoLight,
  };
}

Color _pastelBgFor(KategoriNotifikasi kategori) => switch (kategori) {
  KategoriNotifikasi.tagihan => _tagihanBg,
  KategoriNotifikasi.pembayaran => _pembayaranBg,
  KategoriNotifikasi.akademik => _akademikBg,
  KategoriNotifikasi.kehadiran => _kehadiranBg,
  KategoriNotifikasi.pengumuman => _pengumumanBg,
};

/// Kelompok waktu sebuah notifikasi diturunkan dari label waktu
/// existing ("Hari ini • …", "Kemarin • …", sisanya "Sebelumnya") —
/// tanggal dan urutan data tidak diubah.
String _grupWaktu(Notifikasi item) {
  if (item.waktu.startsWith('Hari ini')) return 'HARI INI';
  if (item.waktu.startsWith('Kemarin')) return 'KEMARIN';
  return 'SEBELUMNYA';
}

const _urutanGrup = ['HARI INI', 'KEMARIN', 'SEBELUMNYA'];

/// Nominal tagihan ditampilkan terpisah hanya bila tertulis valid di
/// dalam isi notifikasi existing (mis. "sebesar Rp450.000") —
/// tidak ada nominal baru yang dikarang.
String? _nominalDari(Notifikasi item) {
  if (item.kategori != KategoriNotifikasi.tagihan) return null;
  return RegExp(r'Rp\d+(?:\.\d+)*').firstMatch(item.isi)?.group(0);
}

enum _Filter { semua, belumDibaca, sudahDibaca }

extension on _Filter {
  String get label => switch (this) {
    _Filter.semua => 'Semua',
    _Filter.belumDibaca => 'Belum dibaca',
    _Filter.sudahDibaca => 'Sudah dibaca',
  };

  bool cocok(Notifikasi item) => switch (this) {
    _Filter.semua => true,
    _Filter.belumDibaca => !item.sudahDibaca,
    _Filter.sudahDibaca => item.sudahDibaca,
  };
}

/// Buka Pusat Notifikasi:
/// - Mobile (<600dp): modal bottom sheet dengan drag handle,
///   slide-up, dan swipe-down untuk menutup.
/// - Tablet/desktop: panel melayang dari kanan atas yang terhubung
///   visual ke lonceng ([bellRect]), menutup lewat tombol close,
///   ketuk di luar, atau Escape.
///
/// Perubahan status dibaca diteruskan lewat callback existing agar
/// daftar di sini dan badge lonceng di halaman utama selalu sinkron.
Future<void> showNotifikasiDropdown(
  BuildContext context, {
  required List<Notifikasi> initialItems,
  required Rect bellRect,
  required ValueChanged<String> onItemRead,
  required VoidCallback onAllRead,
}) {
  final screen = MediaQuery.sizeOf(context);

  if (screen.width < AppBreakpoints.tablet) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      enableDrag: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.35),
      constraints: BoxConstraints(maxHeight: screen.height * 0.94),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.92,
        minChildSize: 0.55,
        maxChildSize: 0.94,
        snap: true,
        snapSizes: const [0.55, 0.92],
        builder: (context, scrollController) => _NotificationCenterPanel(
          initialItems: initialItems,
          onItemRead: onItemRead,
          onAllRead: onAllRead,
          scrollController: scrollController,
          isMobileSheet: true,
        ),
      ),
    );
  }

  final panelWidth = math.min(450.0, screen.width - 32);
  // Rata kanan ke tepi kanan lonceng, selalu sisakan margin tepi.
  final rightInset = math.max(16.0, screen.width - bellRect.right);
  final topInset = bellRect.bottom + 8;

  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Notifikasi',
    barrierColor: Colors.black.withValues(alpha: 0.12),
    transitionDuration: const Duration(milliseconds: 260),
    transitionBuilder: (context, animation, _, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.97, end: 1).animate(curved),
          child: child,
        ),
      );
    },
    pageBuilder: (dialogContext, _, _) {
      return Align(
        alignment: Alignment.topRight,
        child: Padding(
          padding: EdgeInsets.only(top: topInset, right: rightInset),
          child: Focus(
            autofocus: true,
            onKeyEvent: (node, event) {
              if (event is KeyDownEvent &&
                  event.logicalKey == LogicalKeyboardKey.escape) {
                Navigator.of(dialogContext).pop();
                return KeyEventResult.handled;
              }
              return KeyEventResult.ignored;
            },
            child: SizedBox(
              width: panelWidth,
              child: _NotificationCenterPanel(
                initialItems: initialItems,
                onItemRead: onItemRead,
                onAllRead: onAllRead,
                isMobileSheet: false,
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// Isi Pusat Notifikasi yang sama untuk kedua mode presentasi:
/// hero header, segmented filter, daftar kartu tergrup waktu, dan
/// footer tandai-semua. Status dibaca lokal diteruskan ke pemanggil
/// lewat callback existing.
class _NotificationCenterPanel extends StatefulWidget {
  const _NotificationCenterPanel({
    required this.initialItems,
    required this.onItemRead,
    required this.onAllRead,
    this.scrollController,
    required this.isMobileSheet,
  });

  final List<Notifikasi> initialItems;
  final ValueChanged<String> onItemRead;
  final VoidCallback onAllRead;

  /// Controller dari DraggableScrollableSheet (mobile), null di desktop.
  final ScrollController? scrollController;
  final bool isMobileSheet;

  @override
  State<_NotificationCenterPanel> createState() =>
      _NotificationCenterPanelState();
}

class _NotificationCenterPanelState extends State<_NotificationCenterPanel> {
  late final List<Notifikasi> _items;
  _Filter _filter = _Filter.semua;

  @override
  void initState() {
    super.initState();
    _items = List.of(widget.initialItems);
  }

  int get _belumDibaca => _items.where((n) => !n.sudahDibaca).length;

  List<Notifikasi> get _filtered =>
      _items.where((item) => _filter.cocok(item)).toList();

  void _tandaiDibaca(String id) {
    final index = _items.indexWhere((n) => n.id == id);
    if (index < 0 || _items[index].sudahDibaca) return;
    setState(() => _items[index] = _items[index].copyWith(sudahDibaca: true));
    widget.onItemRead(id);
  }

  void _tandaiSemuaDibaca() {
    if (_belumDibaca == 0) return;
    setState(() {
      for (var i = 0; i < _items.length; i++) {
        if (!_items[i].sudahDibaca) {
          _items[i] = _items[i].copyWith(sudahDibaca: true);
        }
      }
    });
    widget.onAllRead();
  }

  Widget _buildHero(bool isDark) {
    final belumDibaca = _belumDibaca;
    // Lonceng mengecil di layar sangat sempit agar kolom teks hero
    // tetap lapang (judul & pill tidak meluber).
    final bellSize = MediaQuery.sizeOf(context).width < 360 ? 80.0 : 104.0;
    Widget lingkaran(double size) => SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          for (final fraction in [1.0, 0.68, 0.38])
            Container(
              width: size * fraction,
              height: size * fraction,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.14),
                  width: 1.2,
                ),
              ),
            ),
        ],
      ),
    );

    return Container(
      decoration: BoxDecoration(
        gradient: AppColors.gradientSantri,
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppShadows.hero(),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            Positioned(right: -36, top: -44, child: lingkaran(170)),
            Positioned(right: 26, top: 34, child: lingkaran(92)),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 16, 18),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'PUSAT INFORMASI',
                          style: TextStyle(
                            color: AppColors.limeAccent,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 2,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Notifikasi',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 25,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3,
                            height: 1.1,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.22),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 7,
                                height: 7,
                                decoration: BoxDecoration(
                                  color: belumDibaca > 0
                                      ? AppColors.warning
                                      : AppColors.softSage,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  belumDibaca > 0
                                      ? '$belumDibaca belum dibaca'
                                      : 'Semua sudah dibaca',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: SvgPicture.asset(
                      _bellAsset,
                      width: bellSize,
                      height: bellSize,
                      fit: BoxFit.contain,
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              top: 10,
              right: 10,
              child: Material(
                color: Colors.white.withValues(alpha: 0.16),
                shape: const CircleBorder(),
                child: IconButton(
                  tooltip: 'Tutup',
                  iconSize: 18,
                  visualDensity: VisualDensity.compact,
                  constraints: const BoxConstraints(
                    minWidth: 34,
                    minHeight: 34,
                  ),
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSegmented(bool isDark) {
    final scheme = Theme.of(context).colorScheme;
    final trackColor = isDark
        ? scheme.surfaceContainerHighest
        : const Color(0xFFEDF2EA);
    final activeColor = isDark ? AppColors.successLight : AppColors.forest;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: trackColor,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final segWidth = constraints.maxWidth / _Filter.values.length;
          return SizedBox(
            height: 36,
            child: Stack(
              children: [
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 230),
                  curve: Curves.easeOutCubic,
                  left: segWidth * _filter.index,
                  top: 0,
                  bottom: 0,
                  width: segWidth,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: scheme.surface,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.08),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                ),
                Row(
                  children: [
                    for (final filter in _Filter.values)
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => setState(() => _filter = filter),
                          child: Center(
                            child: AnimatedDefaultTextStyle(
                              duration: const Duration(milliseconds: 230),
                              curve: Curves.easeOutCubic,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: _filter == filter
                                    ? FontWeight.w700
                                    : FontWeight.w600,
                                color: _filter == filter
                                    ? activeColor
                                    : mutedTextColor(context),
                              ),
                              child: Text(
                                filter.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Daftar kartu tergrup waktu (HARI INI / KEMARIN / SEBELUMNYA)
  /// mengikuti urutan data existing; grup kosong tidak ditampilkan.
  List<Widget> _buildGroupedCards(List<Notifikasi> items) {
    final widgets = <Widget>[];
    var cardIndex = 0;
    for (final group in _urutanGrup) {
      final groupItems = items
          .where((item) => _grupWaktu(item) == group)
          .toList();
      if (groupItems.isEmpty) continue;
      widgets.add(
        Padding(
          padding: EdgeInsets.only(top: widgets.isEmpty ? 2 : 16, bottom: 8),
          child: Text(
            group,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.4,
              color: mutedTextColor(context),
            ),
          ),
        ),
      );
      for (final item in groupItems) {
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _NotificationCard(
              key: ValueKey(item.id),
              item: item,
              animationIndex: cardIndex++,
              onTap: () => _tandaiDibaca(item.id),
            ),
          ),
        );
      }
    }
    return widgets;
  }

  Widget _buildEmptyState() {
    final message = switch (_filter) {
      _Filter.semua => 'Belum ada notifikasi',
      _Filter.belumDibaca => 'Tidak ada notifikasi belum dibaca',
      _Filter.sudahDibaca => 'Belum ada notifikasi yang sudah dibaca',
    };
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.notifications_none_outlined,
              size: 44,
              color: mutedTextColor(context),
            ),
            const SizedBox(height: AppSpacing.itemGap),
            Text(message),
          ],
        ),
      ),
    );
  }

  Widget _buildFooter(bool isDark) {
    final enabled = _belumDibaca > 0;
    final scheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: enabled ? _tandaiSemuaDibaca : null,
              icon: const Icon(Icons.done_all, size: 18),
              label: const Text('Tandai semua dibaca'),
              style: FilledButton.styleFrom(
                backgroundColor: isDark
                    ? AppColors.primary.withValues(alpha: 0.20)
                    : _pembayaranBg,
                foregroundColor: isDark
                    ? AppColors.successLight
                    : AppColors.forest,
                disabledBackgroundColor: scheme.surfaceContainerHighest,
                disabledForegroundColor: mutedTextColor(context),
                elevation: 0,
                minimumSize: const Size.fromHeight(50),
                shape: const StadiumBorder(),
                textStyle: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    final items = _filtered;
    final grouped = _buildGroupedCards(items);

    final content = Column(
      mainAxisSize: widget.isMobileSheet ? MainAxisSize.max : MainAxisSize.min,
      children: [
        if (widget.isMobileSheet)
          Padding(
            padding: const EdgeInsets.only(top: 10, bottom: 4),
            child: Center(
              child: Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: scheme.onSurfaceVariant.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
              ),
            ),
          ),
        Padding(
          padding: EdgeInsets.fromLTRB(
            14,
            widget.isMobileSheet ? 6 : 14,
            14,
            0,
          ),
          child: _buildHero(isDark),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
          child: _buildSegmented(isDark),
        ),
        if (widget.isMobileSheet)
          Expanded(
            child: items.isEmpty
                ? _buildEmptyState()
                : ListView(
                    controller: widget.scrollController,
                    padding: const EdgeInsets.fromLTRB(14, 4, 14, 14),
                    children: grouped,
                  ),
          )
        else
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: (MediaQuery.sizeOf(context).height * 0.72 - 280).clamp(
                180.0,
                520.0,
              ),
            ),
            child: items.isEmpty
                ? SizedBox(height: 200, child: _buildEmptyState())
                : ListView(
                    shrinkWrap: true,
                    padding: const EdgeInsets.fromLTRB(14, 4, 14, 14),
                    children: grouped,
                  ),
          ),
        _buildFooter(isDark),
      ],
    );

    if (widget.isMobileSheet) {
      return ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        child: ColoredBox(
          color: Theme.of(context).scaffoldBackgroundColor,
          child: content,
        ),
      );
    }

    return Material(
      elevation: 12,
      shadowColor: AppColors.primaryDeep.withValues(alpha: 0.25),
      color: scheme.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: content,
    );
  }
}

/// Kartu satu notifikasi: ilustrasi SVG kategori di atas latar pastel
/// rounded-square, label kategori uppercase, judul, deskripsi,
/// waktu, dan indikator belum dibaca (titik + aksen kategori).
/// Kartu tagihan menampilkan nominal terpisah beraksen amber bila
/// nominal tertulis di data existing. Ketuk menandai sudah dibaca
/// (callback existing) dengan efek press scale 0.98.
class _NotificationCard extends StatefulWidget {
  const _NotificationCard({
    super.key,
    required this.item,
    required this.animationIndex,
    required this.onTap,
  });

  final Notifikasi item;
  final int animationIndex;
  final VoidCallback onTap;

  @override
  State<_NotificationCard> createState() => _NotificationCardState();
}

class _NotificationCardState extends State<_NotificationCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    final accent = _accentFor(item.kategori, isDark);
    final belumDibaca = !item.sudahDibaca;
    final isTagihan = item.kategori == KategoriNotifikasi.tagihan;
    final nominal = _nominalDari(item);

    final card = Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        boxShadow: AppShadows.card(isDark: isDark),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Material(
          color: scheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(
              color: belumDibaca
                  ? accent.withValues(alpha: 0.5)
                  : scheme.outlineVariant,
              width: belumDibaca ? 1.2 : 1,
            ),
          ),
          child: InkWell(
            onTap: widget.onTap,
            onTapDown: (_) => setState(() => _pressed = true),
            onTapUp: (_) => setState(() => _pressed = false),
            onTapCancel: () => setState(() => _pressed = false),
            hoverColor: AppColors.emerald.withValues(alpha: 0.05),
            splashColor: AppColors.emerald.withValues(alpha: 0.10),
            child: Stack(
              children: [
                if (isTagihan && belumDibaca)
                  Positioned(
                    left: 0,
                    top: 14,
                    bottom: 14,
                    width: 3,
                    child: Container(
                      decoration: BoxDecoration(
                        color: accent,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 58,
                        height: 58,
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: isDark
                              ? accent.withValues(alpha: 0.16)
                              : _pastelBgFor(item.kategori),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: SvgPicture.asset(
                          _asetFor(item.kategori),
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Text(
                                    item.kategori.label.toUpperCase(),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: accent,
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 1.1,
                                    ),
                                  ),
                                ),
                                Text(
                                  item.waktu,
                                  style: TextStyle(
                                    color: mutedTextColor(context),
                                    fontSize: 11,
                                  ),
                                ),
                                if (belumDibaca) ...[
                                  const SizedBox(width: 6),
                                  Container(
                                    margin: const EdgeInsets.only(top: 4),
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      color: isDark
                                          ? AppColors.successLight
                                          : AppColors.primary,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(
                              item.judul,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: belumDibaca
                                    ? FontWeight.w700
                                    : FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              item.isi,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: mutedTextColor(context),
                                fontSize: 12.5,
                                height: 1.35,
                              ),
                            ),
                            if (nominal != null) ...[
                              const SizedBox(height: 6),
                              Text(
                                nominal,
                                style: TextStyle(
                                  color: accent,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    return Semantics(
      button: true,
      label: belumDibaca ? 'Tandai sudah dibaca: ${item.judul}' : item.judul,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: Duration(
          milliseconds: 280 + widget.animationIndex.clamp(0, 6) * 45,
        ),
        curve: Curves.easeOut,
        builder: (context, t, child) => Opacity(
          opacity: t.clamp(0, 1),
          child: Transform.translate(
            offset: Offset(0, (1 - t) * 10),
            child: child,
          ),
        ),
        child: AnimatedScale(
          scale: _pressed ? 0.98 : 1,
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOut,
          child: card,
        ),
      ),
    );
  }
}
