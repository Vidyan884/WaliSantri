import 'package:flutter/material.dart';

import '../app/app_theme.dart';
import '../data/dummy_data.dart';
import '../widgets/common_widgets.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.isDarkMode,
    required this.onDarkModeChanged,
  });

  final bool isDarkMode;
  final ValueChanged<bool> onDarkModeChanged;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notifikasiAktif = true;

  void _segereHadir(String menu) {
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
        content: const Text(
          'Login wali santri belum dihubungkan ke backend, jadi tombol '
          'ini masih contoh.',
        ),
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
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Anda sudah keluar (contoh)')));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.cardPadding),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    gradient: AppColors.gradientPrimary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.person,
                    color: Colors.white,
                    size: 29,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        santriContoh.namaWali,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        '${santriContoh.hubunganWali} dari ${santriContoh.nama}',
                        style: TextStyle(color: mutedTextColor(context)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        const SectionTitle(icon: Icons.person_outline, title: 'Akun'),
        Card(
          margin: EdgeInsets.zero,
          child: _MenuTile(
            icon: Icons.person_outline,
            label: 'Profil wali santri',
            onTap: () => _segereHadir('Profil wali santri'),
          ),
        ),
        const SizedBox(height: 24),
        const SectionTitle(icon: Icons.tune_outlined, title: 'Preferensi'),
        Card(
          margin: EdgeInsets.zero,
          child: Column(
            children: [
              SwitchListTile(
                secondary: const IconTile(
                  icon: Icons.notifications_outlined,
                  size: 40,
                  iconSize: 19,
                ),
                title: const Text(
                  'Notifikasi pembayaran',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: const Text('Ingatkan tagihan sebelum jatuh tempo'),
                value: _notifikasiAktif,
                onChanged: (value) => setState(() => _notifikasiAktif = value),
              ),
              const Divider(height: 1),
              SwitchListTile(
                secondary: const IconTile(
                  icon: Icons.dark_mode_outlined,
                  size: 40,
                  iconSize: 19,
                ),
                title: const Text(
                  'Mode gelap',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: const Text('Tampilan gelap untuk seluruh aplikasi'),
                value: widget.isDarkMode,
                onChanged: widget.onDarkModeChanged,
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const SectionTitle(
          icon: Icons.help_outline,
          title: 'Bantuan & Informasi',
        ),
        Card(
          margin: EdgeInsets.zero,
          child: Column(
            children: [
              _MenuTile(
                icon: Icons.language_outlined,
                label: 'Bahasa',
                trailing: 'Indonesia',
                onTap: () => _segereHadir('Bahasa'),
              ),
              const Divider(height: 1),
              _MenuTile(
                icon: Icons.help_outline,
                label: 'Bantuan & dukungan',
                onTap: () => _segereHadir('Bantuan & dukungan'),
              ),
              const Divider(height: 1),
              _MenuTile(
                icon: Icons.info_outline,
                label: 'Tentang WaliSantri',
                trailing: 'v1.0.0',
                onTap: () => _segereHadir('Tentang WaliSantri'),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sectionGap),
        FilledButton.icon(
          onPressed: _konfirmasiKeluar,
          icon: const Icon(Icons.logout_outlined),
          label: const Text('Keluar'),
          style: FilledButton.styleFrom(
            backgroundColor: isDark
                ? AppColors.error.withValues(alpha: 0.20)
                : AppColors.dangerBg,
            foregroundColor: isDark ? Colors.white : AppColors.dangerText,
          ),
        ),
      ],
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.icon,
    required this.label,
    this.trailing,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String? trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: IconTile(icon: icon, size: 40, iconSize: 19),
      title: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (trailing != null)
            Text(trailing!, style: TextStyle(color: mutedTextColor(context))),
          const SizedBox(width: AppSpacing.tinyGap),
          Icon(Icons.chevron_right, color: mutedTextColor(context)),
        ],
      ),
      onTap: onTap,
    );
  }
}
