import 'package:flutter/material.dart';

import '../app/app_theme.dart';
import '../data/dummy_data.dart';
import '../widgets/common_widgets.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    required this.onGoToTab,
    this.isVisible = false,
  });

  /// Pindah ke tab lain di bottom navigation (0=Dashboard, 1=Akademik,
  /// 2=Bayar, 3=History, 4=Pengaturan).
  final ValueChanged<int> onGoToTab;

  /// True saat tab Dashboard sedang tampil — memicu animasi nominal
  /// dan animasi Ringkasan Akademik saat bagiannya terlihat.
  final bool isVisible;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _ringkasanKey = GlobalKey();
  bool _ringkasanTerlihat = false;
  int _ringkasanPlay = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _periksaVisibilitas());
  }

  @override
  void didUpdateWidget(DashboardScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isVisible && !oldWidget.isVisible) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _periksaVisibilitas(),
      );
    } else if (!widget.isVisible && oldWidget.isVisible) {
      // Reset agar animasi berputar ulang saat Dashboard dibuka lagi.
      _ringkasanTerlihat = false;
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  /// Animasi Ringkasan Akademik berjalan saat bagiannya masuk viewport
  /// karena scroll (atau sudah terlihat saat Dashboard dibuka).
  /// Keluar viewport mereset flag agar masuk berikutnya memutar ulang.
  void _periksaVisibilitas() {
    if (!mounted) return;
    if (!widget.isVisible) {
      _ringkasanTerlihat = false;
      return;
    }
    final box = _ringkasanKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.attached) return;
    final topLeft = box.localToGlobal(Offset.zero);
    final screenHeight = MediaQuery.sizeOf(context).height;
    final terlihat =
        topLeft.dy < screenHeight - 60 && topLeft.dy + box.size.height > 0;
    if (terlihat && !_ringkasanTerlihat) {
      _ringkasanTerlihat = true;
      setState(() => _ringkasanPlay++);
    } else if (!terlihat && _ringkasanTerlihat) {
      _ringkasanTerlihat = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final horizontal = width >= AppBreakpoints.tablet ? 28.0 : 20.0;

        // Tagihan terdekat tampil besar di tengah header agar langsung terlihat.
        final tagihan = tagihanContoh.isEmpty ? null : tagihanContoh.first;

        return NotificationListener<ScrollNotification>(
          onNotification: (notification) {
            WidgetsBinding.instance.addPostFrameCallback(
              (_) => _periksaVisibilitas(),
            );
            return false;
          },
          child: ListView(
            controller: _scrollController,
            padding: EdgeInsets.only(bottom: 32),
            children: [
              _Entrance(
                child: _HeaderSantri(
                  tagihan: tagihan,
                  isVisible: widget.isVisible,
                  onBayar: () => widget.onGoToTab(2),
                  onLihatProfil: () => widget.onGoToTab(1),
                ),
              ),
              // Kartu menu cepat putih yang menimpa bagian bawah header.
              Transform.translate(
                offset: const Offset(0, -28),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: horizontal),
                  child: _Entrance(
                    child: _MenuCepat(onGoToTab: widget.onGoToTab),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: horizontal),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Identitas santri ringkas (label kartu santri tetap di sini).
                    _Entrance(
                      child: _KartuSantriRingkas(
                        onTap: () => widget.onGoToTab(1),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const SectionTitle(
                      icon: Icons.fact_check_outlined,
                      title: 'Ringkasan akademik',
                    ),
                    _Entrance(
                      child: _RingkasanAkademik(
                        key: _ringkasanKey,
                        playTrigger: _ringkasanPlay,
                      ),
                    ),
                    const SizedBox(height: 24),
                    const _Entrance(child: _Pengumuman()),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Animasi masuk halus: fade + slide-up ringan saat halaman pertama tampil.
class _Entrance extends StatelessWidget {
  const _Entrance({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOut,
      builder: (context, t, child) => Opacity(
        opacity: t.clamp(0, 1),
        child: Transform.translate(
          offset: Offset(0, (1 - t) * 14),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

/// Header hijau di bagian atas Dashboard: avatar wali & salam di kiri,
/// tagihan terdekat tampil besar di tengah (nominal + status + jatuh
/// tempo + tombol bayar) agar langsung terlihat. Nominalnya menghitung
/// naik beranimasi setiap kali Dashboard tampil. Bila tidak ada
/// tagihan, tengah header menampilkan nama santri sebagai pengganti.
/// Bagian bawahnya ditimpa kartu menu cepat.
class _HeaderSantri extends StatefulWidget {
  const _HeaderSantri({
    required this.tagihan,
    required this.isVisible,
    required this.onBayar,
    required this.onLihatProfil,
  });

  final Tagihan? tagihan;
  final bool isVisible;
  final VoidCallback onBayar;
  final VoidCallback onLihatProfil;

  @override
  State<_HeaderSantri> createState() => _HeaderSantriState();
}

class _HeaderSantriState extends State<_HeaderSantri>
    with SingleTickerProviderStateMixin {
  late final AnimationController _countController;
  late final Animation<double> _countAnim;

  @override
  void initState() {
    super.initState();
    _countController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _countAnim = CurvedAnimation(
      parent: _countController,
      curve: const Interval(0.0, 0.8, curve: Curves.easeOut),
    );
    if (widget.isVisible) _countController.forward();
  }

  @override
  void didUpdateWidget(_HeaderSantri oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isVisible && !oldWidget.isVisible) {
      _countController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _countController.dispose();
    super.dispose();
  }

  String get _inisialWali {
    final parts = santriContoh.namaWali
        .replaceAll('.', '')
        .split(' ')
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    return (parts.first[0] + (parts.length > 1 ? parts[1][0] : ''))
        .toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.only(
        bottomLeft: Radius.circular(32),
        bottomRight: Radius.circular(32),
      ),
      child: Container(
        decoration: BoxDecoration(gradient: AppColors.gradientSantri),
        child: Stack(
          children: [
            // Ornamen arch & lingkaran opacity rendah di belakang teks
            Positioned(
              top: -80,
              right: -30,
              child: Container(
                width: 220,
                height: 300,
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(130),
                    topRight: Radius.circular(130),
                  ),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.14),
                    width: 1.5,
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: -70,
              left: -30,
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  color: AppColors.accentTeal.withValues(alpha: 0.20),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Padding(
              // Padding bawah besar memberi ruang bagi kartu menu yang menimpa.
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 54),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.16),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.35),
                            width: 1.5,
                          ),
                        ),
                        child: Text(
                          _inisialWali,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Assalamu\'alaikum,',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: Colors.white.withValues(alpha: 0.75),
                              ),
                            ),
                            const SizedBox(height: 1),
                            Text(
                              santriContoh.namaWali,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  if (widget.tagihan != null) ...[
                    const Text(
                      'TAGIHAN TERDEKAT',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11,
                        letterSpacing: 1.6,
                        color: AppColors.limeAccent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    AnimatedBuilder(
                      animation: _countAnim,
                      builder: (context, _) => Text(
                        formatRupiah(
                          (widget.tagihan!.nominal * _countAnim.value).round(),
                        ),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 34,
                          height: 1.1,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.warningBg,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: const BoxDecoration(
                              color: AppColors.warning,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 7),
                          const Text(
                            'Belum dibayar',
                            style: TextStyle(
                              color: AppColors.warningText,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '${widget.tagihan!.label} • ${widget.tagihan!.kategori.label}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Jatuh tempo ${widget.tagihan!.jatuhTempo}',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.78),
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: widget.onBayar,
                      icon: const Icon(
                        Icons.account_balance_wallet_outlined,
                        size: 17,
                      ),
                      label: const Text('Pilih Cara Bayar'),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.limeAccent,
                        foregroundColor: AppColors.deepGreen,
                        minimumSize: const Size(0, 44),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 11,
                        ),
                        textStyle: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ] else ...[
                    Text(
                      santriContoh.nama,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        height: 1.15,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.4,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'NIS ${santriContoh.nis} • Kelas ${santriContoh.kelas} • ${santriContoh.tahunAjaran}',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.78),
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: widget.onLihatProfil,
                      icon: const Icon(Icons.arrow_forward, size: 16),
                      label: const Text('Lihat Profil'),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.limeAccent,
                        foregroundColor: AppColors.deepGreen,
                        minimumSize: const Size(0, 42),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 10,
                        ),
                        textStyle: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Kartu identitas santri yang ringkas: label kartu santri digital,
/// nama, NIS/kelas/tahun ajaran, dan tombol Lihat Profil. Ketuk kartu
/// untuk membuka halaman Akademik (profil santri ada di sana).
class _KartuSantriRingkas extends StatelessWidget {
  const _KartuSantriRingkas({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              gradient: AppColors.gradientPrimary,
              shape: BoxShape.circle,
            ),
            child: Text(
              santriContoh.inisial,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.itemGap),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'KARTU SANTRI DIGITAL',
                  style: TextStyle(
                    fontSize: 10.5,
                    letterSpacing: 1.1,
                    color: AppColors.primaryDark,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  santriContoh.nama,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'NIS ${santriContoh.nis} • Kelas ${santriContoh.kelas} • ${santriContoh.tahunAjaran}',
                  style: TextStyle(
                    color: mutedTextColor(context),
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.smallGap),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextButton(
                onPressed: onTap,
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(0, 36),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text('Lihat Profil'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Kartu putih berisi 4 menu cepat (menu kita, bukan menu referensi)
/// yang menimpa bagian bawah header hijau.
class _MenuCepat extends StatelessWidget {
  const _MenuCepat({required this.onGoToTab});

  final ValueChanged<int> onGoToTab;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final menus = <(IconData, String, int)>[
      (Icons.school_outlined, 'Akademik', 1),
      (Icons.account_balance_wallet_outlined, 'Bayar', 2),
      (Icons.history_outlined, 'History', 3),
      (Icons.settings_outlined, 'Pengaturan', 4),
    ];

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
        boxShadow: AppShadows.card(isDark: isDark),
      ),
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 8),
      child: Row(
        children: [
          for (final (icon, label, tab) in menus)
            Expanded(
              child: InkWell(
                onTap: () => onGoToTab(tab),
                borderRadius: BorderRadius.circular(18),
                hoverColor: AppColors.emerald.withValues(alpha: 0.06),
                splashColor: AppColors.emerald.withValues(alpha: 0.10),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Column(
                    children: [
                      Icon(
                        icon,
                        size: 26,
                        color: isDark ? AppColors.primary : AppColors.forest,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Ringkasan akademik yang "hidup": persentase kehadiran & rata-rata
/// nilai menghitung naik, jumlah hari ikut menghitung, dan kedua
/// progress bar terisi beranimasi. Berjalan setiap kali bagiannya
/// masuk viewport karena scroll ([playTrigger] bertambah dari parent),
/// kehadiran lebih dulu lalu rata-rata menyusul.
class _RingkasanAkademik extends StatefulWidget {
  const _RingkasanAkademik({super.key, required this.playTrigger});

  final int playTrigger;

  @override
  State<_RingkasanAkademik> createState() => _RingkasanAkademikState();
}

class _RingkasanAkademikState extends State<_RingkasanAkademik>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _hadirAnim;
  late final Animation<double> _nilaiAnim;

  static double get _fraksiHadir => totalHariEfektifContoh == 0
      ? 0
      : (hadirContoh / totalHariEfektifContoh).clamp(0.0, 1.0);

  static double get _rataNilai {
    if (nilaiContoh.isEmpty) return 0;
    final total = nilaiContoh.fold<double>(0, (sum, n) => sum + n.nilai);
    return total / nilaiContoh.length;
  }

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1300),
    );
    _hadirAnim = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.7, curve: Curves.easeOut),
    );
    _nilaiAnim = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.25, 0.95, curve: Curves.easeOut),
    );
    if (widget.playTrigger > 0) _controller.forward();
  }

  @override
  void didUpdateWidget(_RingkasanAkademik oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.playTrigger != oldWidget.playTrigger && widget.playTrigger > 0) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final hadirT = _hadirAnim.value;
        final nilaiT = _nilaiAnim.value;
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _StatCard(
                  icon: Icons.calendar_month_outlined,
                  label: 'Kehadiran bulan ini',
                  value: '${(_fraksiHadir * 100 * hadirT).round()}%',
                  sub: '${(hadirContoh * hadirT).round()} hari hadir',
                  tint: AppColors.softSage,
                  iconColor: AppColors.forest,
                  barColor: AppColors.forest,
                  progress: _fraksiHadir * hadirT,
                ),
              ),
              const SizedBox(width: AppSpacing.itemGap),
              Expanded(
                child: _StatCard(
                  icon: Icons.emoji_events_outlined,
                  label: 'Rata-rata nilai',
                  value: formatDesimal(_rataNilai * nilaiT),
                  sub: '${nilaiContoh.length} mata pelajaran',
                  tint: AppColors.softLime,
                  iconColor: AppColors.forest,
                  barColor: AppColors.emerald,
                  progress: (_rataNilai / 100 * nilaiT).clamp(0.0, 1.0),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Kartu statistik bento: latar sage/lime lembut, angka besar,
/// progress dari data aktual (bukan grafik dekoratif).
class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.sub,
    required this.tint,
    required this.iconColor,
    required this.barColor,
    this.progress,
  });

  final IconData icon;
  final String label;
  final String value;
  final String sub;
  final Color tint;
  final Color iconColor;
  final Color barColor;
  final double? progress;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AppCard(
      tint: tint,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.10)
                  : Colors.white.withValues(alpha: 0.65),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 19, color: iconColor),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
              color: isDark ? Colors.white : AppColors.deepGreen,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white70 : AppColors.primaryText,
            ),
          ),
          Text(
            sub,
            style: TextStyle(color: mutedTextColor(context), fontSize: 12),
          ),
          if (progress != null) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.pill),
              child: LinearProgressIndicator(
                value: progress!.clamp(0.0, 1.0),
                minHeight: 6,
                backgroundColor: isDark
                    ? Colors.white.withValues(alpha: 0.15)
                    : Colors.white.withValues(alpha: 0.65),
                valueColor: AlwaysStoppedAnimation(barColor),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Pengumuman bergaya kartu promo: kartu hijau gelap besar dengan
/// teks besar di kiri dan ornamen di kanan, pengumuman kedua di bawahnya.
class _Pengumuman extends StatelessWidget {
  const _Pengumuman();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionTitle(icon: Icons.campaign_outlined, title: 'Pengumuman'),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.large),
          child: Container(
            decoration: BoxDecoration(gradient: AppColors.gradientSantri),
            child: Stack(
              children: [
                Positioned(
                  top: -30,
                  right: -20,
                  child: Container(
                    width: 130,
                    height: 130,
                    decoration: BoxDecoration(
                      color: AppColors.limeAccent.withValues(alpha: 0.20),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Positioned(
                  bottom: -50,
                  right: 40,
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.07),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Pembayaran SPP Desember',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          height: 1.2,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Mohon dilunasi sebelum 10 Desember 2026 — pilih Bank Al-Amien atau Cash di menu Bayar.',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.78),
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.itemGap),
        AppCard(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: ListTile(
            leading: const IconTile(
              icon: Icons.event_outlined,
              size: 40,
              iconSize: 19,
            ),
            title: const Text(
              'Pertemuan wali santri',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: const Text(
              'Sabtu, 19 Desember 2026 pukul 09.00 di aula pondok.',
            ),
          ),
        ),
      ],
    );
  }
}
