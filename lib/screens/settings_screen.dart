import 'package:flutter/material.dart';

import '../app/app_theme.dart';
import '../data/dummy_data.dart';
import '../widgets/common_widgets.dart';

/// Halaman Pengaturan: kartu profil wali (badge terverifikasi +
/// tombol Ubah Profil), lalu grup menu Akun & Keamanan, Preferensi
/// (toggle notifikasi + mode gelap + bahasa), dan Bantuan &
/// Informasi. Item yang belum terhubung backend menampilkan dialog
/// "segera hadir" yang sama seperti sebelumnya.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.isDarkMode,
    required this.onDarkModeChanged,
    required this.onLogout,
  });

  final bool isDarkMode;
  final ValueChanged<bool> onDarkModeChanged;

  /// Kembali ke halaman login setelah konfirmasi keluar.
  final VoidCallback onLogout;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notifikasiAktif = true;

  void _segeraHadir(String menu) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(menu),
        content: const Text(
          'Halaman ini belum terhubung ke backend. Akan dibuat pada '
          'tahap fitur berikutnya.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  Future<void> _konfirmasiKeluar() async {
    final ya = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Keluar dari WaliSantri?'),
        content: const Text('Anda akan keluar dan kembali ke halaman login.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (!mounted || ya != true) return;
    widget.onLogout();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return LayoutBuilder(
      builder: (context, constraints) {
        final horizontal = constraints.maxWidth >= AppBreakpoints.tablet
            ? 28.0
            : 20.0;
        return ListView(
          padding: EdgeInsets.fromLTRB(horizontal, 4, horizontal, 28),
          children: [
            _KartuProfil(onUbahProfil: () => _segeraHadir('Ubah Profil')),
            const SizedBox(height: 22),
            const _LabelBagian('Akun & Keamanan'),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _MenuTile(
                    icon: Icons.person_outline,
                    label: 'Profil Wali Santri',
                    subtitle: 'Informasi pribadi, nomor HP, dan alamat',
                    onTap: () => _segeraHadir('Profil Wali Santri'),
                  ),
                  const _PembatasBaris(),
                  _MenuTile(
                    icon: Icons.school_outlined,
                    label: 'Data Santri',
                    subtitle: '${santriContoh.nama} • Detail kelas & asrama',
                    onTap: () => _segeraHadir('Data Santri'),
                  ),
                  const _PembatasBaris(),
                  _MenuTile(
                    icon: Icons.lock_outline,
                    label: 'Keamanan & PIN',
                    subtitle: 'Ubah kata sandi dan PIN pembayaran',
                    onTap: () => _segeraHadir('Keamanan & PIN'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            const _LabelBagian('Preferensi'),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _BarisSwitch(
                    icon: Icons.notifications_outlined,
                    label: 'Notifikasi pembayaran',
                    subtitle: 'Ingatkan tagihan sebelum jatuh tempo',
                    value: _notifikasiAktif,
                    onChanged: (value) =>
                        setState(() => _notifikasiAktif = value),
                  ),
                  const _PembatasBaris(),
                  _BarisSwitch(
                    icon: Icons.dark_mode_outlined,
                    label: 'Mode gelap',
                    subtitle: 'Tampilan gelap untuk seluruh aplikasi',
                    value: widget.isDarkMode,
                    onChanged: widget.onDarkModeChanged,
                  ),
                  const _PembatasBaris(),
                  _MenuTile(
                    icon: Icons.language_outlined,
                    label: 'Bahasa',
                    subtitle: 'Bahasa Indonesia',
                    onTap: () => _segeraHadir('Bahasa'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            const _LabelBagian('Bantuan & Informasi'),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _MenuTile(
                    icon: Icons.help_outline,
                    label: 'Pusat Bantuan & FAQ',
                    subtitle: 'Panduan pembayaran dan penggunaan aplikasi',
                    onTap: () => _segeraHadir('Pusat Bantuan & FAQ'),
                  ),
                  const _PembatasBaris(),
                  _MenuTile(
                    icon: Icons.chat_bubble_outline,
                    label: 'Hubungi Admin Pondok',
                    subtitle: 'Layanan bantuan wali santri via WhatsApp',
                    onTap: () => _segeraHadir('Hubungi Admin Pondok'),
                  ),
                  const _PembatasBaris(),
                  _MenuTile(
                    icon: Icons.info_outline,
                    label: 'Tentang Aplikasi',
                    subtitle: 'Versi 1.0.0 • Kebijakan privasi',
                    onTap: () => _segeraHadir('Tentang Aplikasi'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sectionGap),
            OutlinedButton.icon(
              onPressed: _konfirmasiKeluar,
              icon: const Icon(Icons.logout_outlined, size: 19),
              label: const Text('Keluar'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                foregroundColor: isDark
                    ? AppColors.error
                    : AppColors.dangerText,
                backgroundColor: Theme.of(context).colorScheme.surface,
                side: BorderSide(
                  color: isDark
                      ? AppColors.error.withValues(alpha: 0.45)
                      : AppColors.dangerText.withValues(alpha: 0.35),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.card),
                ),
                textStyle: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Label grup kecil (tanpa ikon) di atas tiap kartu menu, seperti
/// contoh: "Akun & Keamanan", "Preferensi", "Bantuan & Informasi".
class _LabelBagian extends StatelessWidget {
  const _LabelBagian(this.teks);

  final String teks;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        teks,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w800,
          color: Theme.of(context).colorScheme.onSurface,
        ),
      ),
    );
  }
}

/// Garis pemisah antarbaris menu, menjorok dari tepi ikon.
class _PembatasBaris extends StatelessWidget {
  const _PembatasBaris();

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      indent: AppSpacing.cardPadding + 40 + AppSpacing.itemGap,
      endIndent: AppSpacing.cardPadding,
      color: Theme.of(context).colorScheme.outlineVariant,
    );
  }
}

/// Kartu profil wali: gradien mint lembut, avatar dengan titik
/// hijau, nama + ringkasan santri, badge "Wali Terverifikasi",
/// dan tombol pill "Ubah Profil" di kanan. Di layar sempit tombol
/// turun ke baris bawah agar teks tidak terjepit.
class _KartuProfil extends StatelessWidget {
  const _KartuProfil({required this.onUbahProfil});

  final VoidCallback onUbahProfil;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final asrama = santriContoh.asrama.split(' - ').first.trim();
    final ringkasan =
        'Wali dari ${santriContoh.nama} • Kelas ${santriContoh.kelas} '
        '($asrama)';

    final tombol = OutlinedButton.icon(
      onPressed: onUbahProfil,
      icon: const Icon(Icons.edit_outlined, size: 14),
      label: const Text('Ubah Profil'),
      style: OutlinedButton.styleFrom(
        foregroundColor: isDark ? AppColors.primary : AppColors.primaryDark,
        side: BorderSide(color: scheme.outlineVariant),
        backgroundColor: isDark
            ? Colors.transparent
            : Colors.white.withValues(alpha: 0.55),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    );

    final identitas = Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 56,
              height: 56,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                gradient: AppColors.gradientPrimary,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.person, color: Colors.white, size: 29),
            ),
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: AppColors.success,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                santriContoh.namaWali,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 2),
              Text(
                ringkasan,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: mutedTextColor(context),
                  fontSize: 12.5,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 7),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.success.withValues(alpha: 0.18)
                      : Colors.white.withValues(alpha: 0.65),
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  border: Border.all(
                    color: isDark
                        ? AppColors.success.withValues(alpha: 0.35)
                        : AppColors.success.withValues(alpha: 0.30),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: AppColors.success,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'Wali Terverifikasi',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: isDark
                              ? AppColors.success
                              : AppColors.primaryDark,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? const [Color(0xFF1D3226), AppColors.cardDark]
              : const [AppColors.primaryLight, AppColors.softSage],
        ),
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.cardPadding),
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Di bawah ~400px tombol Ubah Profil turun ke baris
            // sendiri; di atasnya sejajar kanan seperti contoh.
            if (constraints.maxWidth < 400) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [identitas, const SizedBox(height: 12), tombol],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(child: identitas),
                const SizedBox(width: 12),
                tombol,
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Baris menu contoh: ikon dalam kotak lembut, judul + subjudul,
/// dan chevron. Seluruh baris bisa diketuk.
class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      hoverColor: AppColors.emerald.withValues(alpha: 0.05),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.cardPadding,
          vertical: 12,
        ),
        child: Row(
          children: [
            IconTile(icon: icon, size: 40, iconSize: 19),
            const SizedBox(width: AppSpacing.itemGap),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: mutedTextColor(context),
                      fontSize: 12.5,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(Icons.chevron_right, size: 20, color: mutedTextColor(context)),
          ],
        ),
      ),
    );
  }
}

/// Baris menu dengan switch di kanan (notifikasi & mode gelap).
/// Ketukan di mana pun pada baris ikut mengubah nilai.
class _BarisSwitch extends StatelessWidget {
  const _BarisSwitch({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String label;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: () => onChanged(!value),
      hoverColor: AppColors.emerald.withValues(alpha: 0.05),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.cardPadding,
          vertical: 12,
        ),
        child: Row(
          children: [
            IconTile(icon: icon, size: 40, iconSize: 19),
            const SizedBox(width: AppSpacing.itemGap),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: mutedTextColor(context),
                      fontSize: 12.5,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Switch(
              value: value,
              onChanged: onChanged,
              activeTrackColor: AppColors.emerald,
              activeThumbColor: Colors.white,
              inactiveTrackColor: isDark
                  ? const Color(0xFF3A4A3F)
                  : const Color(0xFFE2E8F0),
              inactiveThumbColor: Colors.white,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ],
        ),
      ),
    );
  }
}
