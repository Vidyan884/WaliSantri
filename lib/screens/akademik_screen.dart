import 'package:flutter/material.dart';

import '../app/app_theme.dart';
import '../data/dummy_data.dart';
import '../widgets/common_widgets.dart';

/// Halaman Data Akademik — urutan: Pembayaran Akademik, Jadwal,
/// Kehadiran, Nilai.
class AkademikScreen extends StatefulWidget {
  const AkademikScreen({
    super.key,
    required this.onBayarAkademik,
    this.isVisible = false,
  });

  /// Pindah ke tab Bayar dengan kategori Akademik langsung terpilih.
  final VoidCallback onBayarAkademik;

  /// True saat tab Akademik sedang tampil.
  final bool isVisible;

  @override
  State<AkademikScreen> createState() => _AkademikScreenState();
}

class _AkademikScreenState extends State<AkademikScreen> {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _kehadiranKey = GlobalKey();
  final GlobalKey _nilaiKey = GlobalKey();
  bool _kehadiranTerlihat = false;
  bool _nilaiTerlihat = false;
  int _kehadiranPlay = 0;
  int _nilaiPlay = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _periksaVisibilitas());
  }

  @override
  void didUpdateWidget(AkademikScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isVisible && !oldWidget.isVisible) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _periksaVisibilitas(),
      );
    } else if (!widget.isVisible && oldWidget.isVisible) {
      _kehadiranTerlihat = false;
      _nilaiTerlihat = false;
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  /// Animasi bagian (Kehadiran, Nilai) berjalan saat bagiannya masuk
  /// viewport karena scroll (atau sudah terlihat saat tab dibuka di
  /// layar tinggi). Keluar viewport mereset flag agar masuk berikutnya
  /// memutar ulang.
  void _periksaVisibilitas() {
    if (!mounted) return;
    if (!widget.isVisible) {
      _kehadiranTerlihat = false;
      _nilaiTerlihat = false;
      return;
    }
    _kehadiranTerlihat = _periksaSatu(
      _kehadiranKey,
      _kehadiranTerlihat,
      () => setState(() => _kehadiranPlay++),
    );
    _nilaiTerlihat = _periksaSatu(
      _nilaiKey,
      _nilaiTerlihat,
      () => setState(() => _nilaiPlay++),
    );
  }

  /// Mengembalikan status terlihat terbaru untuk satu bagian; memanggil
  /// [onEnter] hanya pada transisi tidak-terlihat → terlihat.
  bool _periksaSatu(GlobalKey key, bool sudahTerlihat, VoidCallback onEnter) {
    final box = key.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.attached) return sudahTerlihat;
    final topLeft = box.localToGlobal(Offset.zero);
    final screenHeight = MediaQuery.sizeOf(context).height;
    final terlihat =
        topLeft.dy < screenHeight - 60 && topLeft.dy + box.size.height > 0;
    if (terlihat && !sudahTerlihat) onEnter();
    return terlihat;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Responsif: <600 satu kolom (timeline jadwal), >=600 padding
        // lebih lega dan jadwal/nilai menjadi grid dua kolom.
        final isWide = constraints.maxWidth >= AppBreakpoints.tablet;
        final horizontal = isWide ? 28.0 : 20.0;

        return NotificationListener<ScrollNotification>(
          onNotification: (notification) {
            WidgetsBinding.instance.addPostFrameCallback(
              (_) => _periksaVisibilitas(),
            );
            return false;
          },
          child: ListView(
            controller: _scrollController,
            padding: EdgeInsets.fromLTRB(horizontal, 8, horizontal, 28),
            children: [
              _HeaderSantri(isWide: isWide),
              const SizedBox(height: AppSpacing.sectionGap),
              _PembayaranAkademik(onBayar: widget.onBayarAkademik),
              const SizedBox(height: 24),
              _JadwalHariIni(isWide: isWide),
              const SizedBox(height: 24),
              _KehadiranBulanIni(
                key: _kehadiranKey,
                isWide: isWide,
                playTrigger: _kehadiranPlay,
              ),
              const SizedBox(height: 24),
              _NilaiTerakhir(
                key: _nilaiKey,
                isWide: isWide,
                playTrigger: _nilaiPlay,
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Menu pembayaran di halaman ini: tagihan Akademik yang belum dibayar
/// beserta tombol yang membuka halaman Bayar (kategori Akademik terpilih).
class _PembayaranAkademik extends StatelessWidget {
  const _PembayaranAkademik({required this.onBayar});

  final VoidCallback onBayar;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final daftar = tagihanContoh
        .where((t) => t.kategori == KategoriTagihan.akademik)
        .toList();
    final total = daftar.fold<int>(0, (sum, t) => sum + t.nominal);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle(
          icon: Icons.payments_outlined,
          title: 'Pembayaran Akademik',
        ),
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.cardPadding),
            child: Column(
              children: [
                const Align(
                  alignment: Alignment.centerRight,
                  child: SoftTag(
                    label: 'Belum dibayar',
                    backgroundColor: AppColors.warningBg,
                    textColor: AppColors.warningText,
                  ),
                ),
                const SizedBox(height: AppSpacing.itemGap),
                for (var i = 0; i < daftar.length; i++) ...[
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          daftar[i].label,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.itemGap),
                      Text(
                        formatRupiah(daftar[i].nominal),
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: isDark
                              ? AppColors.primary
                              : AppColors.primaryDark,
                        ),
                      ),
                    ],
                  ),
                  if (i != daftar.length - 1)
                    const Padding(
                      padding: EdgeInsets.symmetric(
                        vertical: AppSpacing.smallGap,
                      ),
                      child: Divider(height: 1),
                    ),
                ],
                const SizedBox(height: AppSpacing.itemGap),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Total tagihan Akademik',
                        style: TextStyle(color: mutedTextColor(context)),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.itemGap),
                    Text(
                      formatRupiah(total),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.itemGap),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: onBayar,
                    icon: const Icon(Icons.account_balance_wallet_outlined),
                    label: const Text('Bayar Tagihan Akademik'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _HeaderSantri extends StatelessWidget {
  const _HeaderSantri({required this.isWide});

  final bool isWide;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(isWide ? 24 : 22),
      decoration: BoxDecoration(
        gradient: AppColors.gradientSantri,
        borderRadius: BorderRadius.circular(AppRadius.large),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDeep.withValues(alpha: 0.28),
            blurRadius: 26,
            spreadRadius: -8,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            top: -52,
            right: -32,
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.lime, width: 2),
                    ),
                    child: CircleAvatar(
                      radius: isWide ? 34 : 30,
                      backgroundColor: Colors.white.withValues(alpha: 0.22),
                      child: Text(
                        santriContoh.inisial,
                        style: TextStyle(
                          fontSize: isWide ? 22 : 20,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          santriContoh.nama,
                          style: TextStyle(
                            fontSize: isWide ? 20 : 18,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'NIS ${santriContoh.nis}',
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.school_outlined,
                    color: AppColors.lime,
                    size: 34,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _HeaderChip('Kelas ${santriContoh.kelas}'),
                  _HeaderChip('TA ${santriContoh.tahunAjaran}'),
                  _HeaderChip(santriContoh.asrama),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _HeaderDetail(
                        label: 'Wali kelas',
                        value: santriContoh.waliKelas,
                      ),
                    ),
                    Container(width: 1, height: 36, color: Colors.white24),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _HeaderDetail(
                        label: 'Tahun ajaran',
                        value: santriContoh.tahunAjaran,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeaderChip extends StatelessWidget {
  const _HeaderChip(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _HeaderDetail extends StatelessWidget {
  const _HeaderDetail({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: const TextStyle(
            fontSize: 10,
            letterSpacing: 1,
            color: Colors.white70,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _JadwalHariIni extends StatelessWidget {
  const _JadwalHariIni({required this.isWide});

  final bool isWide;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(
          icon: Icons.calendar_today_outlined,
          title: 'Jadwal hari ini',
          trailing: SoftTag(label: '${jadwalContoh.length} pelajaran'),
        ),
        if (!isWide)
          for (var i = 0; i < jadwalContoh.length; i++)
            _JadwalTimelineItem(
              jadwal: jadwalContoh[i],
              isLast: i == jadwalContoh.length - 1,
            )
        else
          // Lebar: dua kolom agar kartu tidak membentang kosong.
          for (var i = 0; i < jadwalContoh.length; i += 2) ...[
            if (i > 0) const SizedBox(height: AppSpacing.itemGap),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: _JadwalCard(jadwal: jadwalContoh[i])),
                  const SizedBox(width: AppSpacing.itemGap),
                  Expanded(
                    child: i + 1 < jadwalContoh.length
                        ? _JadwalCard(jadwal: jadwalContoh[i + 1])
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ],
      ],
    );
  }
}

/// Kartu jadwal versi lebar/grid: jam sebagai pill di atas, ruang di kanan.
class _JadwalCard extends StatelessWidget {
  const _JadwalCard({required this.jadwal});

  final JadwalPelajaran jadwal;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SoftTag(label: jadwal.jam),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.infoBg,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  jadwal.ruang,
                  style: const TextStyle(
                    color: AppColors.infoText,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            jadwal.mapel,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(
                Icons.person_outline,
                size: 15,
                color: mutedTextColor(context),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  jadwal.guru,
                  style: TextStyle(color: mutedTextColor(context)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _JadwalTimelineItem extends StatelessWidget {
  const _JadwalTimelineItem({required this.jadwal, required this.isLast});

  final JadwalPelajaran jadwal;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final parts = jadwal.jam.split(' - ');
    final muted = mutedTextColor(context);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 52,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  parts.first,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                Text(
                  parts.length > 1 ? parts[1] : '',
                  style: TextStyle(color: muted, fontSize: 12),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 20,
            child: Column(
              children: [
                Container(
                  width: 13,
                  height: 13,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: scheme.surface, width: 2.5),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.35),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(width: 2, color: scheme.outlineVariant),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 14),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: scheme.surface,
                  borderRadius: BorderRadius.circular(AppRadius.card),
                  border: Border.all(color: scheme.outlineVariant),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            jadwal.mapel,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.infoBg,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            jadwal.ruang,
                            style: const TextStyle(
                              color: AppColors.infoText,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.person_outline, size: 15, color: muted),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            jadwal.guru,
                            style: TextStyle(color: muted),
                          ),
                        ),
                      ],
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

/// Kehadiran bulan ini yang "hidup": lingkaran persentase berputar
/// mengisi sambil angkanya menghitung naik, legenda hari ikut
/// menghitung bergantian, dan bar segmentasinya tumbuh dari kiri.
/// Animasi berjalan setiap kali bagian ini masuk viewport saat
/// di-scroll ([playTrigger] bertambah dari parent).
class _KehadiranBulanIni extends StatefulWidget {
  const _KehadiranBulanIni({
    super.key,
    required this.isWide,
    required this.playTrigger,
  });

  final bool isWide;
  final int playTrigger;

  @override
  State<_KehadiranBulanIni> createState() => _KehadiranBulanIniState();
}

class _KehadiranBulanIniState extends State<_KehadiranBulanIni>
    with SingleTickerProviderStateMixin {
  static const _hadir = hadirContoh;
  static const _izin = izinContoh;
  static const _sakit = sakitContoh;
  static const _totalHari = totalHariEfektifContoh;

  late final AnimationController _controller;
  late final Animation<double> _circleAnim;
  late final Animation<double> _hadirAnim;
  late final Animation<double> _izinAnim;
  late final Animation<double> _sakitAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1300),
    );
    Animation<double> interval(double begin, double end) => CurvedAnimation(
      parent: _controller,
      curve: Interval(begin, end, curve: Curves.easeOut),
    );
    _circleAnim = interval(0.0, 0.65);
    _hadirAnim = interval(0.15, 0.75);
    _izinAnim = interval(0.35, 0.85);
    _sakitAnim = interval(0.50, 0.95);
    if (widget.playTrigger > 0) _controller.forward();
  }

  @override
  void didUpdateWidget(_KehadiranBulanIni oldWidget) {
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
    final muted = mutedTextColor(context);
    // Guard total 0 (data API kosong) dan clamp agar indikator tidak assert.
    final persen = _totalHari == 0
        ? 0.0
        : (_hadir / _totalHari).clamp(0.0, 1.0);
    final circleSize = widget.isWide ? 118.0 : 104.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle(
          icon: Icons.fact_check_outlined,
          title: 'Kehadiran bulan ini',
        ),
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                final circleT = _circleAnim.value;
                return Column(
                  children: [
                    Row(
                      children: [
                        SizedBox(
                          width: circleSize,
                          height: circleSize,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              SizedBox(
                                width: circleSize,
                                height: circleSize,
                                child: CircularProgressIndicator(
                                  value: persen * circleT,
                                  strokeWidth: 10,
                                  backgroundColor: Theme.of(
                                    context,
                                  ).colorScheme.outlineVariant,
                                  valueColor: const AlwaysStoppedAnimation(
                                    AppColors.primary,
                                  ),
                                ),
                              ),
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '${(persen * 100 * circleT).round()}%',
                                    style: const TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Text(
                                    'hadir',
                                    style: TextStyle(
                                      color: muted,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          child: Column(
                            children: [
                              _LegendaKehadiran(
                                warna: AppColors.primary,
                                label: 'Hadir',
                                jumlah: (_hadir * _hadirAnim.value).round(),
                              ),
                              const SizedBox(height: 10),
                              _LegendaKehadiran(
                                warna: AppColors.infoText,
                                label: 'Izin',
                                jumlah: (_izin * _izinAnim.value).round(),
                              ),
                              const SizedBox(height: 10),
                              _LegendaKehadiran(
                                warna: AppColors.warningText,
                                label: 'Sakit',
                                jumlah: (_sakit * _sakitAnim.value).round(),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    // Bar segmentasi yang tumbuh mengikuti angka animasi.
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final w = constraints.maxWidth;
                        double seg(int count, double t) =>
                            _totalHari == 0 || count == 0
                            ? 0
                            : w * (count / _totalHari) * t;
                        return Container(
                          height: 10,
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.outlineVariant,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: seg(_hadir, _hadirAnim.value),
                                  height: 10,
                                  child: const ColoredBox(
                                    color: AppColors.primary,
                                  ),
                                ),
                                SizedBox(
                                  width: seg(_izin, _izinAnim.value),
                                  height: 10,
                                  child: const ColoredBox(
                                    color: AppColors.infoText,
                                  ),
                                ),
                                SizedBox(
                                  width: seg(_sakit, _sakitAnim.value),
                                  height: 10,
                                  child: const ColoredBox(
                                    color: AppColors.warningText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Dari $_totalHari hari efektif bulan ini',
                      style: TextStyle(color: muted),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _LegendaKehadiran extends StatelessWidget {
  const _LegendaKehadiran({
    required this.warna,
    required this.label,
    required this.jumlah,
  });

  final Color warna;
  final String label;
  final int jumlah;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: warna, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Expanded(child: Text(label)),
        Text(
          '$jumlah hari',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

/// Nilai terakhir yang "hidup": bar tiap mata pelajaran tumbuh dan
/// angkanya menghitung naik berurutan ke bawah saat bagiannya masuk
/// viewport karena scroll ([playTrigger] bertambah dari parent).
class _NilaiTerakhir extends StatefulWidget {
  const _NilaiTerakhir({
    super.key,
    required this.isWide,
    required this.playTrigger,
  });

  final bool isWide;
  final int playTrigger;

  @override
  State<_NilaiTerakhir> createState() => _NilaiTerakhirState();
}

class _NilaiTerakhirState extends State<_NilaiTerakhir>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<Animation<double>> _rowAnims;

  static String get _rataRata {
    if (nilaiContoh.isEmpty) return '0,0';
    final total = nilaiContoh.fold<double>(0, (sum, n) => sum + n.nilai);
    return formatDesimal(total / nilaiContoh.length);
  }

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    // Tiap baris mulai bergantian ke bawah, durasi masing-masing 0.45.
    _rowAnims = [
      for (var i = 0; i < nilaiContoh.length; i++)
        CurvedAnimation(
          parent: _controller,
          curve: Interval(
            (i * 0.12).clamp(0.0, 0.55),
            (i * 0.12 + 0.45).clamp(0.0, 1.0),
            curve: Curves.easeOut,
          ),
        ),
    ];
    if (widget.playTrigger > 0) _controller.forward();
  }

  @override
  void didUpdateWidget(_NilaiTerakhir oldWidget) {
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(
          icon: Icons.grade_outlined,
          title: 'Nilai terakhir',
          trailing: SoftTag(label: 'Rata-rata $_rataRata'),
        ),
        AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            if (!widget.isWide) {
              return Card(
                margin: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (var i = 0; i < nilaiContoh.length; i++) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: _NilaiRow(
                          item: nilaiContoh[i],
                          progress: _rowAnims[i].value,
                        ),
                      ),
                      if (i != nilaiContoh.length - 1)
                        Divider(
                          height: 1,
                          indent: 72,
                          color: Theme.of(context).colorScheme.outlineVariant,
                        ),
                    ],
                  ],
                ),
              );
            }
            // Lebar: dua kolom agar bar nilai tidak terlalu panjang.
            return Column(
              children: [
                for (var i = 0; i < nilaiContoh.length; i += 2) ...[
                  if (i > 0) const SizedBox(height: AppSpacing.itemGap),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: AppCard(
                            padding: const EdgeInsets.all(14),
                            child: _NilaiRow(
                              item: nilaiContoh[i],
                              progress: _rowAnims[i].value,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.itemGap),
                        Expanded(
                          child: i + 1 < nilaiContoh.length
                              ? AppCard(
                                  padding: const EdgeInsets.all(14),
                                  child: _NilaiRow(
                                    item: nilaiContoh[i + 1],
                                    progress: _rowAnims[i + 1].value,
                                  ),
                                )
                              : const SizedBox.shrink(),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}

/// Baris nilai: avatar inisial, nama mapel + bar, angka + predikat.
/// Kolom predikat cukup lebar (54) dan satu baris agar teksnya
/// tidak patah di layar kecil. Bar & angka mengikuti [progress] animasi.
class _NilaiRow extends StatelessWidget {
  const _NilaiRow({required this.item, required this.progress});

  final NilaiMapel item;
  final double progress;

  static Color _warna(double nilai) {
    if (nilai >= 85) return AppColors.primary;
    if (nilai >= 75) return AppColors.warningText;
    return AppColors.dangerText;
  }

  static Color _bg(double nilai) {
    if (nilai >= 85) return AppColors.successBg;
    if (nilai >= 75) return AppColors.warningBg;
    return AppColors.dangerBg;
  }

  static String _predikat(double nilai) {
    if (nilai >= 90) return 'A';
    if (nilai >= 80) return 'B';
    if (nilai >= 70) return 'C';
    return 'D';
  }

  @override
  Widget build(BuildContext context) {
    final t = progress.clamp(0.0, 1.0);
    return Row(
      children: [
        CircleAvatar(
          radius: 22,
          backgroundColor: _bg(item.nilai),
          child: Text(
            item.mapel.isEmpty ? '?' : item.mapel[0],
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: _warna(item.nilai),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.mapel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  // Clamp: nilai di luar 0–100 dari API membuat
                  // assertion progress indicator gagal.
                  value: ((item.nilai / 100) * t).clamp(0.0, 1.0),
                  minHeight: 6,
                  backgroundColor: Theme.of(context).colorScheme.outlineVariant,
                  valueColor: AlwaysStoppedAnimation(_warna(item.nilai)),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 54,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                (item.nilai * t).round().toString(),
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: _warna(item.nilai),
                ),
              ),
              Text(
                'Predikat ${_predikat(item.nilai)}',
                maxLines: 1,
                softWrap: false,
                style: TextStyle(color: mutedTextColor(context), fontSize: 11),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
