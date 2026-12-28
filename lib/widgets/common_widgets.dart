import 'package:flutter/material.dart';

import '../app/app_theme.dart';
import '../data/dummy_data.dart';

/// Warna teks sekunder yang menyesuaikan mode terang/gelap.
Color mutedTextColor(BuildContext context) =>
    Theme.of(context).colorScheme.onSurfaceVariant;

/// Kotak ikon lembut seragam: latar berwarna pucat (bukan gradien solid),
/// ikon berwarna utama. Dipakai judul section, menu, dan daftar.
class IconTile extends StatelessWidget {
  const IconTile({
    super.key,
    required this.icon,
    this.size = 38,
    this.iconSize = 19,
    this.backgroundColor,
    this.iconColor,
    this.radius = AppRadius.small,
  });

  final IconData icon;
  final double size;
  final double iconSize;
  final Color? backgroundColor;
  final Color? iconColor;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = backgroundColor ?? AppColors.primary;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: isDark ? bg.withValues(alpha: 0.20) : bg.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Icon(
        icon,
        size: iconSize,
        color:
            iconColor ?? (isDark ? AppColors.primary : AppColors.primaryDark),
      ),
    );
  }
}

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
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.itemGap),
      child: Row(
        children: [
          if (icon != null) ...[
            IconTile(icon: icon!, size: 34, iconSize: 17),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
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
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          // Tag emerald default memakai hijau terang di mode gelap;
          // warna teks eksplisit lain (mis. peringatan) dipertahankan.
          color: isDark && textColor == AppColors.primaryDark
              ? AppColors.successLight
              : textColor,
          fontSize: 11.5,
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
    final dotColor = lunas ? AppColors.success : AppColors.warning;
    final textColor = lunas
        ? (isDark ? AppColors.success : AppColors.successText)
        : (isDark ? AppColors.warning : AppColors.warningText);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: isDark
            ? dotColor.withValues(alpha: 0.18)
            : (lunas ? AppColors.successBg : AppColors.warningBg),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            lunas ? 'Lunas' : 'Menunggu',
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}

/// Kartu putih standar: radius 24, border halus, soft shadow.
/// [tint] = warna latar lembut opsional (soft sage / soft lime untuk bento).
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.cardPadding),
    this.tint,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? tint;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    final bg = tint == null
        ? scheme.surface
        : (isDark ? tint!.withValues(alpha: 0.16) : tint!);
    final content = Padding(padding: padding, child: child);
    return Container(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: scheme.outlineVariant),
        boxShadow: tint == null ? AppShadows.card(isDark: isDark) : null,
      ),
      child: onTap == null
          ? content
          : InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(AppRadius.card),
              hoverColor: AppColors.emerald.withValues(alpha: 0.06),
              child: content,
            ),
    );
  }
}

/// Tombol utama aplikasi: pill 20px, tinggi minimal 52 (touch target),
/// ikon opsional di kiri label.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    if (icon == null) {
      return FilledButton(onPressed: onPressed, child: Text(label));
    }
    return FilledButton.icon(
      onPressed: onPressed,
      icon: Icon(icon),
      label: Text(label),
    );
  }
}
