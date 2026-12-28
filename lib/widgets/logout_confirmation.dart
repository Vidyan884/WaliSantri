import 'package:flutter/material.dart';

import '../app/app_theme.dart';

/// Dialog konfirmasi keluar yang sama dari semua titik masuk
/// (tombol power di navbar & tombol Keluar di Pengaturan).
/// Mengembalikan `true` bila pengguna memilih Keluar.
Future<bool> showLogoutConfirmation(BuildContext context) async {
  // Kedua tombol sengaja dibuat sama lebar (Expanded) dan sama
  // tinggi (48) agar seimbang: Batal = outline, Keluar = filled.
  final ya = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      final tombolBatal = OutlinedButton(
        onPressed: () => Navigator.pop(dialogContext, false),
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          side: BorderSide(color: AppColors.secondary.withValues(alpha: 0.4)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontFamily: appFontFamily,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
        child: const Text('Batal'),
      );
      final tombolKeluar = FilledButton(
        onPressed: () => Navigator.pop(dialogContext, true),
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontFamily: appFontFamily,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
        child: const Text('Keluar'),
      );
      return AlertDialog(
        title: const Text('Keluar dari WaliSantri?'),
        content: const Text(
          'Anda akan keluar dan kembali ke halaman login.',
        ),
        actions: [
          Row(
            children: [
              Expanded(child: tombolBatal),
              const SizedBox(width: 12),
              Expanded(child: tombolKeluar),
            ],
          ),
        ],
      );
    },
  );
  return ya == true;
}
