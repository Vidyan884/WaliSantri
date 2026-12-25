import 'package:flutter/material.dart';

import '../app/app_theme.dart';
import '../data/dummy_data.dart';
import '../widgets/common_widgets.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.onGoToTab});

  /// Pindah ke tab lain di bottom navigation (0=Dashboard, 1=Akademik,
  /// 2=Bayar, 3=History, 4=Pengaturan).
  final ValueChanged<int> onGoToTab;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        Text(
          'Assalamu\'alaikum, ${santriContoh.namaWali}',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: AppSpacing.tinyGap),
        Text(
          'Berikut kabar dan tagihan ${santriContoh.nama.split(' ').first} hari ini.',
          style: TextStyle(color: mutedTextColor(context)),
        ),
        const SizedBox(height: AppSpacing.sectionGap),
        const _KartuSantri(),
        const SizedBox(height: AppSpacing.sectionGap),
        // .first pada daftar kosong melempar StateError — kartu tagihan
        // hanya digambar bila ada tagihan belum dibayar.
        if (tagihanContoh.isNotEmpty) ...[
          _TagihanCard(
            tagihan: tagihanContoh.first,
            onBayar: () => onGoToTab(2),
          ),
          const SizedBox(height: AppSpacing.sectionGap),
        ],
        const _RingkasanAkademik(),
        const SizedBox(height: AppSpacing.sectionGap),
        _MenuCepat(onGoToTab: onGoToTab),
        const SizedBox(height: 24),
        const _Pengumuman(),
      ],
    );
  }
}

class _KartuSantri extends StatelessWidget {
  const _KartuSantri();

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
          Positioned(
            top: 34,
            right: 52,
            child: Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: AppColors.lime.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.lime, width: 2),
                ),
                child: CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.white.withValues(alpha: 0.16),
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
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 28,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.lime,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.smallGap),
                    const Text(
                      'KARTU SANTRI DIGITAL',
                      style: TextStyle(
                        fontSize: 11,
                        letterSpacing: 1.2,
                        color: AppColors.lime,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.tinyGap),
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
                      'NIS ${santriContoh.nis}  •  Kelas ${santriContoh.kelas}',
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.school_outlined,
                  color: AppColors.lime,
                  size: 24,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TagihanCard extends StatelessWidget {
  const _TagihanCard({required this.tagihan, required this.onBayar});

  final Tagihan tagihan;
  final VoidCallback onBayar;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.warningBg,
                    borderRadius: BorderRadius.circular(AppRadius.small),
                  ),
                  child: const Icon(
                    Icons.payments_outlined,
                    color: AppColors.warningText,
                  ),
                ),
                const SizedBox(width: AppSpacing.itemGap),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Tagihan terdekat',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        '${tagihan.label} • jatuh tempo ${tagihan.jatuhTempo}',
                        style: TextStyle(color: mutedTextColor(context)),
                      ),
                    ],
                  ),
                ),
                const SoftTag(
                  label: 'Belum dibayar',
                  backgroundColor: AppColors.warningBg,
                  textColor: AppColors.warningText,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.itemGap),
            Text(
              formatRupiah(tagihan.nominal),
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: isDark ? AppColors.primary : AppColors.primaryDark,
              ),
            ),
            const SizedBox(height: AppSpacing.itemGap),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onBayar,
                icon: const Icon(Icons.account_balance_wallet_outlined),
                label: const Text('Pilih Cara Bayar'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RingkasanAkademik extends StatelessWidget {
  const _RingkasanAkademik();

  static String get _persenHadir => totalHariEfektifContoh == 0
      ? '0%'
      : '${(hadirContoh / totalHariEfektifContoh * 100).round()}%';

  static String get _rataRata {
    if (nilaiContoh.isEmpty) return '0,0';
    final total = nilaiContoh.fold<double>(0, (sum, n) => sum + n.nilai);
    return formatDesimal(total / nilaiContoh.length);
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            icon: Icons.fact_check_outlined,
            label: 'Kehadiran bulan ini',
            value: _persenHadir,
            sub: '$hadirContoh hari hadir',
          ),
        ),
        const SizedBox(width: AppSpacing.itemGap),
        Expanded(
          child: _StatCard(
            icon: Icons.grade_outlined,
            label: 'Rata-rata nilai',
            value: _rataRata,
            sub: '${nilaiContoh.length} mata pelajaran',
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.sub,
  });

  final IconData icon;
  final String label;
  final String value;
  final String sub;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.primary.withValues(alpha: 0.18)
                    : AppColors.limeSoft,
                borderRadius: BorderRadius.circular(AppRadius.small),
              ),
              child: Icon(
                icon,
                color: isDark ? AppColors.lime : AppColors.primaryDark,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 2),
            Text(label, style: TextStyle(color: mutedTextColor(context))),
            Text(
              sub,
              style: TextStyle(color: mutedTextColor(context), fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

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

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.cardPadding),
        child: Row(
          children: [
            for (final (icon, label, tab) in menus)
              Expanded(
                child: InkWell(
                  onTap: () => onGoToTab(tab),
                  borderRadius: BorderRadius.circular(AppRadius.card),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.itemGap),
                        decoration: const BoxDecoration(
                          gradient: AppColors.gradientPrimary,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          icon,
                          color: isDark ? AppColors.lime : Colors.white,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.smallGap),
                      Text(
                        label,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Pengumuman extends StatelessWidget {
  const _Pengumuman();

  @override
  Widget build(BuildContext context) {
    const items = [
      (
        Icons.campaign_outlined,
        'Pembayaran SPP Desember',
        'Mohon dilunasi sebelum 10 Desember 2026 — pilih Bank Al-Amien atau Cash di menu Bayar.',
      ),
      (
        Icons.event_outlined,
        'Pertemuan wali santri',
        'Sabtu, 19 Desember 2026 pukul 09.00 di aula pondok.',
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle(icon: Icons.campaign_outlined, title: 'Pengumuman'),
        Card(
          margin: EdgeInsets.zero,
          child: Column(
            children: [
              for (var i = 0; i < items.length; i++) ...[
                ListTile(
                  leading: Icon(items[i].$1, color: AppColors.primary),
                  title: Text(
                    items[i].$2,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(items[i].$3),
                ),
                if (i != items.length - 1) const Divider(height: 1),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
