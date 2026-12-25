import 'package:flutter/material.dart';

import '../app/app_theme.dart';
import '../data/dummy_data.dart';
import '../widgets/common_widgets.dart';

/// Halaman Data Akademik — urutan: Pembayaran Akademik, Jadwal,
/// Kehadiran, Nilai.
class AkademikScreen extends StatelessWidget {
  const AkademikScreen({super.key, required this.onBayarAkademik});

  /// Pindah ke tab Bayar dengan kategori Akademik langsung terpilih.
  final VoidCallback onBayarAkademik;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        const _HeaderSantri(),
        const SizedBox(height: AppSpacing.sectionGap),
        _PembayaranAkademik(onBayar: onBayarAkademik),
        const SizedBox(height: 24),
        const _JadwalHariIni(),
        const SizedBox(height: 24),
        const _KehadiranBulanIni(),
        const SizedBox(height: 24),
        const _NilaiTerakhir(),
      ],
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
          trailing: SoftTag(
            label: 'Belum dibayar',
            backgroundColor: AppColors.warningBg,
            textColor: AppColors.warningText,
          ),
        ),
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.cardPadding),
            child: Column(
              children: [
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
  const _HeaderSantri();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.cardLargePadding),
      decoration: BoxDecoration(
        gradient: AppColors.gradientSantri,
        borderRadius: BorderRadius.circular(AppRadius.large),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -46,
            right: -28,
            child: Container(
              width: 130,
              height: 130,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.07),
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
                      radius: 30,
                      backgroundColor: Colors.white.withValues(alpha: 0.22),
                      child: Text(
                        santriContoh.inisial,
                        style: const TextStyle(
                          fontSize: 20,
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
                          style: const TextStyle(
                            fontSize: 18,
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
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(20),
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
  const _JadwalHariIni();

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
        for (var i = 0; i < jadwalContoh.length; i++)
          _JadwalTimelineItem(
            jadwal: jadwalContoh[i],
            isLast: i == jadwalContoh.length - 1,
          ),
      ],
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
                    color: AppColors.lime,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.primaryDeep, width: 2),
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

class _KehadiranBulanIni extends StatelessWidget {
  const _KehadiranBulanIni();

  static const _hadir = hadirContoh;
  static const _izin = izinContoh;
  static const _sakit = sakitContoh;
  static const _totalHari = totalHariEfektifContoh;

  @override
  Widget build(BuildContext context) {
    final muted = mutedTextColor(context);
    // Guard total 0 (data API kosong) dan clamp agar indikator tidak assert.
    final persen = _totalHari == 0
        ? 0.0
        : (_hadir / _totalHari).clamp(0.0, 1.0);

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
            child: Column(
              children: [
                Row(
                  children: [
                    SizedBox(
                      width: 104,
                      height: 104,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            width: 104,
                            height: 104,
                            child: CircularProgressIndicator(
                              value: persen,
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
                                '${(persen * 100).round()}%',
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                'hadir',
                                style: TextStyle(color: muted, fontSize: 12),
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
                            jumlah: _hadir,
                          ),
                          const SizedBox(height: 10),
                          _LegendaKehadiran(
                            warna: AppColors.infoText,
                            label: 'Izin',
                            jumlah: _izin,
                          ),
                          const SizedBox(height: 10),
                          _LegendaKehadiran(
                            warna: AppColors.warningText,
                            label: 'Sakit',
                            jumlah: _sakit,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Row(
                    children: [
                      // Expanded(flex: 0) melempar assertion — segmen
                      // bernilai 0 (mis. tidak ada izin) tidak digambar.
                      if (_hadir > 0)
                        Expanded(
                          flex: _hadir,
                          child: Container(
                            height: 10,
                            color: AppColors.primary,
                          ),
                        ),
                      if (_izin > 0)
                        Expanded(
                          flex: _izin,
                          child: Container(
                            height: 10,
                            color: AppColors.infoText,
                          ),
                        ),
                      if (_sakit > 0)
                        Expanded(
                          flex: _sakit,
                          child: Container(
                            height: 10,
                            color: AppColors.warningText,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Dari $_totalHari hari efektif bulan ini',
                  style: TextStyle(color: muted),
                ),
              ],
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

class _NilaiTerakhir extends StatelessWidget {
  const _NilaiTerakhir();

  static String get _rataRata {
    if (nilaiContoh.isEmpty) return '0,0';
    final total = nilaiContoh.fold<double>(0, (sum, n) => sum + n.nilai);
    return formatDesimal(total / nilaiContoh.length);
  }

  static Color _warnaNilai(double nilai) {
    if (nilai >= 85) return AppColors.primary;
    if (nilai >= 75) return AppColors.warningText;
    return AppColors.dangerText;
  }

  static Color _bgNilai(double nilai) {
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(
          icon: Icons.grade_outlined,
          title: 'Nilai terakhir',
          trailing: SoftTag(label: 'Rata-rata $_rataRata'),
        ),
        Card(
          margin: EdgeInsets.zero,
          child: Column(
            children: [
              for (var i = 0; i < nilaiContoh.length; i++) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: _bgNilai(nilaiContoh[i].nilai),
                        child: Text(
                          nilaiContoh[i].mapel.isEmpty
                              ? '?'
                              : nilaiContoh[i].mapel[0],
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: _warnaNilai(nilaiContoh[i].nilai),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              nilaiContoh[i].mapel,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 6),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: LinearProgressIndicator(
                                // Clamp: nilai di luar 0–100 dari API
                                // membuat assertion progress indicator gagal.
                                value: (nilaiContoh[i].nilai / 100).clamp(
                                  0.0,
                                  1.0,
                                ),
                                minHeight: 6,
                                backgroundColor: Theme.of(
                                  context,
                                ).colorScheme.outlineVariant,
                                valueColor: AlwaysStoppedAnimation(
                                  _warnaNilai(nilaiContoh[i].nilai),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      SizedBox(
                        width: 44,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              nilaiContoh[i].nilai.toStringAsFixed(0),
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: _warnaNilai(nilaiContoh[i].nilai),
                              ),
                            ),
                            Text(
                              'Predikat ${_predikat(nilaiContoh[i].nilai)}',
                              style: TextStyle(
                                color: mutedTextColor(context),
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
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
        ),
      ],
    );
  }
}
