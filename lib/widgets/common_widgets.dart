import 'package:flutter/material.dart';

import '../app/app_theme.dart';
import '../data/dummy_data.dart';

/// Warna teks sekunder yang menyesuaikan mode terang/gelap.
Color mutedTextColor(BuildContext context) =>
    Theme.of(context).colorScheme.onSurfaceVariant;

/// Judul bagian yang dipakai seragam di seluruh halaman.
/// Bila [icon] diberikan, tampil dalam kotak lembut di kiri judul.
class SectionTitle extends StatelessWidget {
  const SectionTitle({
    super.key,
    required this.title,
    this.icon,
    this.trailing,
  });

  final String title;
  final IconData? icon;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.itemGap),
      child: Row(
        children: [
          if (icon != null) ...[
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: AppColors.gradientPrimary,
                borderRadius: BorderRadius.circular(AppRadius.small),
              ),
              child: Icon(
                icon,
                size: 18,
                color: isDark ? AppColors.lime : Colors.white,
              ),
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

/// Chip kecil berwarna lembut untuk label ringkas (ruang, jumlah, dsb).
class SoftTag extends StatelessWidget {
  const SoftTag({
    super.key,
    required this.label,
    this.backgroundColor = AppColors.primaryLight,
    this.textColor = AppColors.primaryDark,
  });

  final String label;
  final Color backgroundColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: isDark
            ? backgroundColor.withValues(alpha: 0.16)
            : backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          // Tag emerald default memakai hijau terang di mode gelap;
          // warna teks eksplisit lain (mis. peringatan) dipertahankan.
          color: isDark && textColor == AppColors.primaryDark
              ? AppColors.primary
              : textColor,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});

  final StatusPembayaran status;

  @override
  Widget build(BuildContext context) {
    final lunas = status == StatusPembayaran.lunas;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isDark
            ? (lunas ? AppColors.success : AppColors.warning).withValues(
                alpha: 0.18,
              )
            : (lunas ? AppColors.successBg : AppColors.warningBg),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        lunas ? 'Lunas' : 'Menunggu',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: lunas
              ? (isDark ? AppColors.success : AppColors.successText)
              : (isDark ? AppColors.warning : AppColors.warningText),
        ),
      ),
    );
  }
}
