import 'package:flutter/material.dart';

import '../app/app_theme.dart';
import '../data/dummy_data.dart';
import '../widgets/common_widgets.dart';

/// Halaman Data Akademik — urutan: Pembayaran Akademik, Jadwal,
/// Kehadiran, Nilai. Bagian Nilai terakhir sendiri yang Coming Soon
/// (fitur Nilai/Rapor belum tersedia); Pembayaran, Jadwal, dan
/// Kehadiran sudah menampilkan data sungguhan.
class AkademikScreen extends StatefulWidget {
  const AkademikScreen({
    super.key,
    this.isVisible = false,
    required this.onBayarAkademik,
  });

  /// True saat tab Akademik sedang tampil.
  final bool isVisible;

  /// Pindah ke tab Bayar dengan kategori Akademik terpilih.
  final VoidCallback onBayarAkademik;

  @override
  State<AkademikScreen> createState() => _AkademikScreenState();
}

class _AkademikScreenState extends State<AkademikScreen> {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _kehadiranKey = GlobalKey();
  bool _kehadiranTerlihat = false;
  int _kehadiranPlay = 0;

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
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  /// Animasi bagian Kehadiran berjalan saat bagiannya masuk viewport
  /// karena scroll (atau sudah terlihat saat tab dibuka di layar
  /// tinggi). Keluar viewport mereset flag agar masuk berikutnya
  /// memutar ulang.
  void _periksaVisibilitas() {
    if (!mounted) return;
    if (!widget.isVisible) {
      _kehadiranTerlihat = false;
      return;
    }
    _kehadiranTerlihat = _periksaSatu(
      _kehadiranKey,
      _kehadiranTerlihat,
      () => setState(() => _kehadiranPlay++),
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
        // lebih lega dan jadwal/kehadiran menjadi grid dua kolom.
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
              // Bagian Nilai terakhir sendiri yang Coming Soon — fitur
              // Nilai/Rapor belum tersedia, jadi tidak ada daftar nilai
              // yang ditampilkan di sini dulu.
              const _ComingSoonNilai(),
            ],
          ),
        );
      },
    );
  }
}

/// Pembayaran akademik di halaman ini: daftar tagihan Akademik yang
/// belum dibayar beserta totalnya. Ketuk tombol bayar untuk pindah ke
/// tab Bayar dengan kategori Akademik terpilih — pembayaran di sini
/// bukan Coming Soon; yang Coming Soon hanya fitur Nilai/Rapor.
class _PembayaranAkademik extends StatelessWidget {
  const _PembayaranAkademik({required this.onBayar});

  /// Pindah ke tab Bayar (kategori Akademik terpilih).
  final VoidCallback onBayar;

  @override
  Widget build(BuildContext context) {
    final tagihan = tagihanContoh
        .where((t) => t.kategori == KategoriTagihan.akademik)
        .toList();
    final total = tagihan.fold<int>(0, (sum, t) => sum + t.nominal);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(
          icon: Icons.payments_outlined,
          title: 'Pembayaran Akademik',
          trailing: SoftTag(label: '${tagihan.length} tagihan'),
        ),
        AppCard(
          child: tagihan.isEmpty
              ? Row(
                  children: [
                    const IconTile(
                      icon: Icons.task_alt_outlined,
                      size: 44,
                      iconSize: 22,
                    ),
                    const SizedBox(width: AppSpacing.itemGap),
                    Expanded(
                      child: Text(
                        'Tidak ada tagihan akademik yang belum dibayar.',
                        style: TextStyle(
                          color: mutedTextColor(context),
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < tagihan.length; i++) ...[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const IconTile(
                            icon: Icons.receipt_long_outlined,
                            size: 44,
                            iconSize: 22,
                          ),
                          const SizedBox(width: AppSpacing.itemGap),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  tagihan[i].label,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Jatuh tempo ${tagihan[i].jatuhTempo}',
                                  style: TextStyle(
                                    color: mutedTextColor(context),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSpacing.smallGap),
                          Text(
                            formatRupiah(tagihan[i].nominal),
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color:
                                  Theme.of(context).brightness ==
                                      Brightness.dark
                                  ? AppColors.primary
                                  : AppColors.primaryDark,
                            ),
                          ),
                        ],
                      ),
                      if (i != tagihan.length - 1) ...[
                        const SizedBox(height: AppSpacing.itemGap),
                        Divider(
                          height: 1,
                          color: Theme.of(context).colorScheme.outlineVariant,
                        ),
                        const SizedBox(height: AppSpacing.itemGap),
                      ],
                    ],
                    const SizedBox(height: AppSpacing.cardPadding),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Total tagihan Akademik',
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ),
                        Text(
                          formatRupiah(total),
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.cardPadding),
                    PrimaryButton(
                      label: 'Bayar Tagihan Akademik',
                      icon: Icons.account_balance_wallet_outlined,
                      onPressed: onBayar,
                    ),
                  ],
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
/// Di bawahnya ada kehadiran per mata pelajaran yang mengikuti
/// jadwal pelajaran ([_KehadiranMapelRow]).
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

  /// Animasi bar kehadiran per mata pelajaran, bergantian ke bawah
  /// mengikuti urutan jadwal (satu interval per mapel).
  late final List<Animation<double>> _mapelAnims;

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
    // Tiap mapel mulai bergantian, durasi masing-masing 0.35 —
    // mengikuti pola animasi baris Nilai di bawahnya.
    _mapelAnims = [
      for (var i = 0; i < kehadiranPerMapelContoh.length; i++)
        interval(
          (0.20 + i * 0.15).clamp(0.0, 0.65),
          (0.55 + i * 0.15).clamp(0.0, 1.0),
        ),
    ];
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

  /// Jam pelajaran satu mapel dari jadwal hari ini; null bila mapelnya
  /// tidak ada di jadwal (mis. data API berubah) — baris tetap tampil
  /// tanpa label jam.
  static String? _jamUntuk(String mapel) {
    for (final jadwal in jadwalContoh) {
      if (jadwal.mapel == mapel) return jadwal.jam;
    }
    return null;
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
                    const SizedBox(height: 20),
                    Divider(
                      height: 1,
                      color: Theme.of(context).colorScheme.outlineVariant,
                    ),
                    const SizedBox(height: 16),
                    // Kehadiran per mata pelajaran, mengikuti jadwal
                    // pelajaran (jam diambil dari jadwalContoh per mapel).
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Kehadiran per mata pelajaran',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Ketuk mata pelajaran untuk melihat absensi per tanggal',
                      style: TextStyle(color: muted, fontSize: 12),
                    ),
                    const SizedBox(height: AppSpacing.itemGap),
                    if (!widget.isWide)
                      for (
                        var i = 0;
                        i < kehadiranPerMapelContoh.length;
                        i++
                      ) ...[
                        if (i > 0) const SizedBox(height: AppSpacing.itemGap),
                        _KehadiranMapelRow(
                          item: kehadiranPerMapelContoh[i],
                          jam: _jamUntuk(kehadiranPerMapelContoh[i].mapel),
                          progress: _mapelAnims[i].value,
                          onTap: () => _bukaDetailKehadiranMapel(
                            context,
                            kehadiranPerMapelContoh[i],
                          ),
                        ),
                      ]
                    else
                      // Lebar: dua kolom seperti jadwal & nilai di halaman ini.
                      for (
                        var i = 0;
                        i < kehadiranPerMapelContoh.length;
                        i += 2
                      ) ...[
                        if (i > 0) const SizedBox(height: AppSpacing.itemGap),
                        IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                child: _KehadiranMapelRow(
                                  item: kehadiranPerMapelContoh[i],
                                  jam: _jamUntuk(
                                    kehadiranPerMapelContoh[i].mapel,
                                  ),
                                  progress: _mapelAnims[i].value,
                                  onTap: () => _bukaDetailKehadiranMapel(
                                    context,
                                    kehadiranPerMapelContoh[i],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 24),
                              Expanded(
                                child: i + 1 < kehadiranPerMapelContoh.length
                                    ? _KehadiranMapelRow(
                                        item: kehadiranPerMapelContoh[i + 1],
                                        jam: _jamUntuk(
                                          kehadiranPerMapelContoh[i + 1].mapel,
                                        ),
                                        progress: _mapelAnims[i + 1].value,
                                        onTap: () => _bukaDetailKehadiranMapel(
                                          context,
                                          kehadiranPerMapelContoh[i + 1],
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

/// Baris kehadiran satu mata pelajaran: nama mapel + jam dari jadwal,
/// jumlah pertemuan yang dihadiri dan persentasenya, serta bar yang
/// terisi mengikuti [progress] animasi kartu Kehadiran. Rincian izin/
/// sakit hanya disebut bila ada, dan ikut menghitung naik bersama bar.
/// Ketuk baris membuka daftar absensi per tanggal ([onTap]).
class _KehadiranMapelRow extends StatelessWidget {
  const _KehadiranMapelRow({
    required this.item,
    required this.jam,
    required this.progress,
    required this.onTap,
  });

  final KehadiranMapel item;

  /// Jam pelajaran di jadwal hari ini, mis. "07.00 - 08.30"; null bila
  /// mapel tidak ditemukan di jadwal.
  final String? jam;

  final double progress;

  /// Buka halaman detail absensi per tanggal mata pelajaran ini.
  final VoidCallback onTap;

  // Ambang warna kehadiran: baik = emerald, sedang = kuning
  // gelap, rendah = merah gelap.
  static Color _warna(double fraksi) {
    if (fraksi >= 0.90) return AppColors.primary;
    if (fraksi >= 0.75) return AppColors.warningText;
    return AppColors.dangerText;
  }

  @override
  Widget build(BuildContext context) {
    final t = progress.clamp(0.0, 1.0);
    final warna = _warna(item.fraksiHadir);

    final rincian = <String>[
      if (item.izin > 0) 'Izin ${(item.izin * t).round()}',
      if (item.sakit > 0) 'Sakit ${(item.sakit * t).round()}',
    ];

    return Semantics(
      button: true,
      label: 'Lihat absensi ${item.mapel} per tanggal',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        hoverColor: AppColors.emerald.withValues(alpha: 0.06),
        splashColor: AppColors.emerald.withValues(alpha: 0.10),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      item.mapel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  if (jam != null) ...[
                    const SizedBox(width: AppSpacing.smallGap),
                    SoftTag(label: jam!),
                  ],
                  const SizedBox(width: AppSpacing.tinyGap),
                  Icon(
                    Icons.chevron_right,
                    size: 18,
                    color: mutedTextColor(context),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                '${(item.hadir * t).round()}/${item.totalPertemuan} pertemuan'
                ' • ${(item.fraksiHadir * 100 * t).round()}%'
                '${rincian.isEmpty ? '' : ' • ${rincian.join(' • ')}'}',
                style: TextStyle(color: mutedTextColor(context), fontSize: 12),
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  // fraksiHadir sudah di-clamp 0–1 di modelnya.
                  value: (item.fraksiHadir * t).clamp(0.0, 1.0),
                  minHeight: 6,
                  backgroundColor: Theme.of(context).colorScheme.outlineVariant,
                  valueColor: AlwaysStoppedAnimation(warna),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Filter daftar absensi per tanggal di [_DetailAbsensiMapelScreen].
enum _FilterAbsensi { semua, hadir, izin, sakit }

extension on _FilterAbsensi {
  String get label => switch (this) {
    _FilterAbsensi.semua => 'Semua',
    _FilterAbsensi.hadir => StatusKehadiranHarian.hadir.label,
    _FilterAbsensi.izin => StatusKehadiranHarian.izin.label,
    _FilterAbsensi.sakit => StatusKehadiranHarian.sakit.label,
  };

  StatusKehadiranHarian? get status => switch (this) {
    _FilterAbsensi.semua => null,
    _FilterAbsensi.hadir => StatusKehadiranHarian.hadir,
    _FilterAbsensi.izin => StatusKehadiranHarian.izin,
    _FilterAbsensi.sakit => StatusKehadiranHarian.sakit,
  };
}

// Warna & ikon per status absensi harian — selaras legenda kartu
// Kehadiran (hadir = emerald, izin = biru info, sakit = kuning gelap).
Color _warnaStatusHarian(StatusKehadiranHarian status) => switch (status) {
  StatusKehadiranHarian.hadir => AppColors.primary,
  StatusKehadiranHarian.izin => AppColors.infoText,
  StatusKehadiranHarian.sakit => AppColors.warningText,
};

Color _bgStatusHarian(StatusKehadiranHarian status) => switch (status) {
  StatusKehadiranHarian.hadir => AppColors.successBg,
  StatusKehadiranHarian.izin => AppColors.infoBg,
  StatusKehadiranHarian.sakit => AppColors.warningBg,
};

IconData _ikonStatusHarian(StatusKehadiranHarian status) => switch (status) {
  StatusKehadiranHarian.hadir => Icons.check,
  StatusKehadiranHarian.izin => Icons.assignment_outlined,
  StatusKehadiranHarian.sakit => Icons.healing_outlined,
};

/// Buka halaman detail absensi per tanggal satu mata pelajaran.
/// Jadwal hariannya (jam/guru/ruang) dicari dari [jadwalContoh];
/// null bila mapel tidak ada di jadwal.
void _bukaDetailKehadiranMapel(BuildContext context, KehadiranMapel item) {
  JadwalPelajaran? jadwal;
  for (final j in jadwalContoh) {
    if (j.mapel == item.mapel) jadwal = j;
  }
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => _DetailAbsensiMapelScreen(item: item, jadwal: jadwal),
    ),
  );
}

/// Halaman detail absensi satu mata pelajaran: ringkasan hadir/izin/
/// sakit bulan ini, filter status, lalu daftar tanggal per pertemuan
/// ([KehadiranMapel.riwayat]) urut dari tanggal paling awal.
class _DetailAbsensiMapelScreen extends StatefulWidget {
  const _DetailAbsensiMapelScreen({required this.item, this.jadwal});

  final KehadiranMapel item;

  /// Jadwal pelajaran mapel ini; null bila tidak ditemukan di jadwal.
  final JadwalPelajaran? jadwal;

  @override
  State<_DetailAbsensiMapelScreen> createState() =>
      _DetailAbsensiMapelScreenState();
}

class _DetailAbsensiMapelScreenState extends State<_DetailAbsensiMapelScreen> {
  _FilterAbsensi _filter = _FilterAbsensi.semua;

  KehadiranMapel get _item => widget.item;

  List<AbsensiHarian> get _terfilter {
    final status = _filter.status;
    if (status == null) return _item.riwayat;
    return _item.riwayat.where((a) => a.status == status).toList();
  }

  int _jumlah(_FilterAbsensi filter) {
    final status = filter.status;
    if (status == null) return _item.totalPertemuan;
    return _item.riwayat.where((a) => a.status == status).length;
  }

  int _jumlahStatus(StatusKehadiranHarian status) =>
      _item.riwayat.where((a) => a.status == status).length;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final jadwal = widget.jadwal;
    final items = _terfilter;

    return Scaffold(
      appBar: AppBar(title: Text('Absensi ${_item.mapel}')),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.cardLargePadding),
                decoration: BoxDecoration(
                  gradient: AppColors.gradientSantri,
                  borderRadius: BorderRadius.circular(AppRadius.large),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryDeep.withValues(alpha: 0.25),
                      blurRadius: 24,
                      spreadRadius: -8,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.20),
                            ),
                          ),
                          child: const Icon(
                            Icons.fact_check_outlined,
                            color: AppColors.lime,
                            size: 23,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.itemGap),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _item.mapel,
                                style: Theme.of(context).textTheme.titleLarge
                                    ?.copyWith(color: Colors.white),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                jadwal == null
                                    ? 'Kehadiran bulan ini'
                                    : '${jadwal.jam} • ${jadwal.ruang}'
                                          ' • ${jadwal.guru}',
                                style: const TextStyle(color: Colors.white70),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.cardPadding),
                    Row(
                      children: [
                        for (
                          var i = 0;
                          i < StatusKehadiranHarian.values.length;
                          i++
                        ) ...[
                          if (i > 0) const SizedBox(width: AppSpacing.smallGap),
                          Expanded(
                            child: _RingkasanJumlahHarian(
                              label: StatusKehadiranHarian.values[i].label,
                              jumlah: _jumlahStatus(
                                StatusKehadiranHarian.values[i],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.cardPadding),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final filter in _FilterAbsensi.values)
                      Padding(
                        padding: const EdgeInsets.only(
                          right: AppSpacing.smallGap,
                        ),
                        child: ChoiceChip(
                          label: Text('${filter.label} (${_jumlah(filter)})'),
                          selected: _filter == filter,
                          showCheckmark: false,
                          onSelected: (_) => setState(() => _filter = filter),
                          selectedColor: AppColors.primary,
                          side: BorderSide(
                            color: _filter == filter
                                ? Colors.transparent
                                : Theme.of(context).colorScheme.outlineVariant,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                          labelStyle: TextStyle(
                            color: _filter == filter
                                ? Colors.white
                                : (isDark ? Colors.white : AppColors.textDark),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.cardPadding),
              if (items.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 48),
                  child: Column(
                    children: [
                      Icon(
                        Icons.receipt_long_outlined,
                        size: 48,
                        color: mutedTextColor(context),
                      ),
                      const SizedBox(height: AppSpacing.itemGap),
                      Text(
                        _item.riwayat.isEmpty
                            ? 'Belum ada data absensi bulan ini'
                            : 'Tidak ada absensi '
                                  '${_filter.label.toLowerCase()} bulan ini',
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                )
              else
                Card(
                  margin: EdgeInsets.zero,
                  child: Column(
                    children: [
                      for (var i = 0; i < items.length; i++) ...[
                        _BarisAbsensiHarian(
                          absensi: items[i],
                          mapel: _item.mapel,
                          jam: jadwal?.jam,
                        ),
                        if (i != items.length - 1)
                          Divider(
                            height: 1,
                            indent: 72,
                            color: Theme.of(context).colorScheme.outlineVariant,
                          ),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Kotak ringkasan satu status (Hadir/Izin/Sakit) di header detail.
class _RingkasanJumlahHarian extends StatelessWidget {
  const _RingkasanJumlahHarian({required this.label, required this.jumlah});

  final String label;
  final int jumlah;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.20)),
      ),
      child: Column(
        children: [
          Text(
            '$jumlah',
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(color: Colors.white70)),
        ],
      ),
    );
  }
}

/// Satu baris absensi per tanggal: ikon status, tanggal & mapel/jam,
/// serta label status di kanan.
class _BarisAbsensiHarian extends StatelessWidget {
  const _BarisAbsensiHarian({
    required this.absensi,
    required this.mapel,
    this.jam,
  });

  final AbsensiHarian absensi;
  final String mapel;
  final String? jam;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final status = absensi.status;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.cardPadding,
        vertical: AppSpacing.itemGap,
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: isDark
                  ? _warnaStatusHarian(status).withValues(alpha: 0.18)
                  : _bgStatusHarian(status),
              borderRadius: BorderRadius.circular(AppRadius.medium),
            ),
            child: Icon(
              _ikonStatusHarian(status),
              color: _warnaStatusHarian(status),
            ),
          ),
          const SizedBox(width: AppSpacing.itemGap),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  absensi.tanggal,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(
                  jam == null ? mapel : '$mapel • $jam',
                  style: TextStyle(color: mutedTextColor(context)),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.itemGap),
          SoftTag(
            label: status.label,
            backgroundColor: _bgStatusHarian(status),
            textColor: _warnaStatusHarian(status),
          ),
        ],
      ),
    );
  }
}

/// Bagian Nilai terakhir: Coming Soon. Fitur Nilai/Rapor lengkap
/// belum tersedia, jadi di posisi nilai terakhir hanya tampil kartu
/// penanda ini (bukan daftar nilai). Coming Soon HANYA untuk Nilai —
/// Pembayaran, Jadwal, dan Kehadiran bukan Coming Soon.
class _ComingSoonNilai extends StatelessWidget {
  const _ComingSoonNilai();

  static const _fitur = <(IconData, String, String)>[
    (
      Icons.assignment_outlined,
      'Rapor & hasil ujian',
      'Nilai lengkap per semester langsung dari pondok',
    ),
  ];

  void _ingatkan(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Siap! Kami akan kabari saat fitur nilai tersedia.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle(
          icon: Icons.grade_outlined,
          title: 'Nilai terakhir',
          trailing: SoftTag(label: 'Segera hadir'),
        ),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.large),
          child: Container(
            decoration: const BoxDecoration(gradient: AppColors.gradientSantri),
            child: Stack(
              children: [
                // Ornamen lingkaran & arch samar, selaras kartu lain di aplikasi.
                Positioned(
                  top: -50,
                  right: -30,
                  child: Container(
                    width: 170,
                    height: 170,
                    decoration: BoxDecoration(
                      color: AppColors.limeAccent.withValues(alpha: 0.16),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Positioned(
                  bottom: -70,
                  left: -40,
                  child: Container(
                    width: 160,
                    height: 160,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.07),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Positioned(
                  top: -60,
                  right: 110,
                  child: Container(
                    width: 110,
                    height: 150,
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(80),
                        topRight: Radius.circular(80),
                      ),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.12),
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'COMING SOON',
                        style: TextStyle(
                          color: AppColors.limeAccent,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 2.2,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Nilai & Rapor Segera Hadir',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(color: Colors.white, height: 1.15),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Rapor dan hasil ujian lengkap sedang kami siapkan '
                        'dan akan terhubung langsung dengan data pondok. '
                        'Terima kasih sudah menunggu.',
                        style: TextStyle(color: Colors.white70, height: 1.45),
                      ),
                      const SizedBox(height: AppSpacing.cardPadding),
                      for (var i = 0; i < _fitur.length; i++) ...[
                        if (i > 0) const SizedBox(height: AppSpacing.smallGap),
                        _FiturComingSoon(
                          icon: _fitur[i].$1,
                          judul: _fitur[i].$2,
                          subjudul: _fitur[i].$3,
                        ),
                      ],
                      const SizedBox(height: AppSpacing.cardPadding),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: FilledButton.icon(
                          onPressed: () => _ingatkan(context),
                          icon: const Icon(
                            Icons.notifications_active_outlined,
                            size: 17,
                          ),
                          label: const Text('Ingatkan Saya'),
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.limeAccent,
                            foregroundColor: AppColors.deepGreen,
                            minimumSize: const Size(0, 48),
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                AppRadius.pill,
                              ),
                            ),
                            textStyle: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ],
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

/// Satu fitur yang akan datang di kartu [_ComingSoonNilai]:
/// baris ikon + teks.
class _FiturComingSoon extends StatelessWidget {
  const _FiturComingSoon({
    required this.icon,
    required this.judul,
    required this.subjudul,
  });

  final IconData icon;
  final String judul;
  final String subjudul;

  @override
  Widget build(BuildContext context) {
    final kotakIkon = Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.limeAccent.withValues(alpha: 0.20),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, size: 20, color: AppColors.limeAccent),
    );
    final teks = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          judul,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          subjudul,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
            height: 1.35,
          ),
        ),
      ],
    );

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
      ),
      child: Row(
        children: [
          kotakIkon,
          const SizedBox(width: AppSpacing.itemGap),
          Expanded(child: teks),
        ],
      ),
    );
  }
}
