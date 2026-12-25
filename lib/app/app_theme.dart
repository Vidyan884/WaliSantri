import 'package:flutter/material.dart';

/// Palet warna aplikasi — hijau emerald mengikuti brand SAS
/// (`alAmien/sas/src/style.css`): primary `#059669` (emerald-600),
/// gelap `#047857` (700), dalam `#065F46` (800), terang `#10B981` (500),
/// latar aksen `#ECFDF5` (50). Netral mengikuti slate SAS
/// (teks sekunder `#64748B`).
///
/// Redesign visual menambahkan aksen lime `#B7E629`, hijau hutan
/// `#102719`, latar terang lime lembut `#EEF6DF`, serta latar/kartu gelap
/// `#09150D`/`#14271A` — lime hanya dipakai sebagai aksen, bukan warna
/// utama. Nilai token `primary`, `primaryDark`, dan `textMuted`
/// sengaja dipertahankan persis: file bottom bar tidak diubah sama
/// sekali, dan token-token itulah yang memberi warna gradien serta
/// labelnya, sehingga tampilannya tetap identik seperti sebelum
/// redesign. Pasangan warna teks status (`successText`, `warningText`,
/// `dangerText`) dipertahankan lebih gelap demi keterbacaan teks kecil
/// di atas latar pastelnya masing-masing.
class AppColors {
  AppColors._();

  static const primary = Color(0xFF059669); // emerald-600 (brand SAS)
  static const primaryDark = Color(0xFF047857); // emerald-700
  static const textMuted = Color(0xFF64748B); // slate-500 (label bottom bar)

  static const primaryDeep = Color(0xFF065F46); // emerald-800 (dark green)
  static const primaryLight = Color(0xFFECFDF5); // emerald-50
  static const lime = Color(0xFFB7E629); // aksen lime (redesign visual)
  static const limeSoft = Color(
    0xFFE7F5BE,
  ); // lime lembut (kartu terpilih/stat)
  static const deepForest = Color(0xFF102719); // hijau hutan terdalam
  static const backgroundDark = Color(0xFF09150D); // latar aplikasi (gelap)
  static const cardDark = Color(0xFF14271A); // permukaan kartu (gelap)

  /// Gradasi kartu santri & header akademik: deep forest → dark green.
  static const gradientSantri = LinearGradient(
    colors: [Color(0xFF102719), Color(0xFF065F46)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Gradasi emerald untuk kotak ikon aksen (judul section, menu cepat).
  static const gradientPrimary = LinearGradient(
    colors: [Color(0xFF047857), Color(0xFF059669)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const textDark = Color(0xFF17251A); // teks utama
  static const secondaryText = Color(0xFF64748B); // slate-500 (teks sekunder)
  static const background = Color(
    0xFFEEF6DF,
  ); // latar aplikasi (terang, lime lembut)
  static const border = Color(0xFFE3EBDB); // border kartu/divider (terang)
  static const success = Color(0xFF10B981); // emerald-500 (indikator sukses)
  static const warning = Color(0xFFE8A23A); // indikator peringatan solid
  static const error = Color(0xFFD9534F); // indikator error solid
  static const successText = Color(
    0xFF065F46,
  ); // emerald-800 (teks di successBg)
  static const successBg = Color(0xFFD1FAE5); // emerald-100
  static const infoText = Color(0xFF075985); // sky-800
  static const infoBg = Color(0xFFE0F2FE); // sky-100
  static const dangerText = Color(0xFF9F1239); // teks bahaya di dangerBg
  static const dangerBg = Color(0xFFFFE4E6); // rose-100
  static const warningText = Color(0xFF92400E); // teks peringatan di warningBg
  static const warningBg = Color(0xFFFEF3C7); // amber-100
}

/// Token spacing & radius bersama agar ritme antarhalaman konsisten.
class AppSpacing {
  AppSpacing._();

  static const pageHorizontal = 16.0;
  static const sectionGap = 20.0;
  static const cardPadding = 16.0;
  static const cardLargePadding = 20.0;
  static const itemGap = 12.0;
  static const smallGap = 8.0;
  static const tinyGap = 4.0;
}

class AppRadius {
  AppRadius._();

  static const small = 10.0;
  static const medium = 12.0;
  static const card = 20.0;
  static const large = 24.0;
  static const pill = 28.0;
}

ThemeData buildAppTheme(Brightness brightness) {
  final isDark = brightness == Brightness.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.primary,
    brightness: brightness,
    primary: AppColors.primary,
    surface: isDark ? AppColors.cardDark : Colors.white,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: isDark
        ? AppColors.backgroundDark
        : AppColors.background,
    // Skala tipografi standar aplikasi. Warna dibiarkan mengikuti
    // onSurface tema agar otomatis menyesuaikan mode terang/gelap.
    textTheme: TextTheme(
      headlineSmall: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w800,
        color: isDark ? Colors.white : AppColors.textDark,
      ),
      headlineMedium: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w800,
        color: isDark ? Colors.white : AppColors.textDark,
      ),
      titleLarge: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: isDark ? Colors.white : AppColors.textDark,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: isDark ? Colors.white : AppColors.textDark,
      ),
      bodyLarge: TextStyle(
        fontSize: 16,
        color: isDark ? Colors.white : AppColors.textDark,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        color: isDark ? Colors.white : AppColors.textDark,
      ),
      bodySmall: TextStyle(
        fontSize: 12.5,
        color: isDark ? Colors.white : AppColors.textDark,
      ),
      labelLarge: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: isDark ? Colors.white : AppColors.textDark,
      ),
      labelSmall: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: isDark ? Colors.white : AppColors.textDark,
      ),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: isDark ? AppColors.backgroundDark : Colors.white,
      foregroundColor: isDark ? Colors.white : AppColors.textDark,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: isDark ? Colors.white : AppColors.textDark,
      ),
    ),
    cardTheme: CardThemeData(
      color: isDark ? AppColors.cardDark : Colors.white,
      elevation: isDark ? 0 : 1,
      shadowColor: AppColors.primaryDeep.withValues(alpha: 0.10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
        side: BorderSide(color: scheme.outlineVariant),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: isDark ? AppColors.cardDark : Colors.white,
      indicatorColor: AppColors.primary.withValues(alpha: 0.15),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return TextStyle(
          fontSize: 11,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          color: selected
              ? AppColors.primaryDark
              : (isDark ? Colors.white70 : AppColors.textMuted),
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          color: selected
              ? AppColors.primaryDark
              : (isDark ? Colors.white70 : AppColors.textMuted),
        );
      }),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        textStyle: const TextStyle(fontWeight: FontWeight.w600),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? Colors.white : null,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? AppColors.primary : null,
      ),
    ),
    chipTheme: ChipThemeData(
      selectedColor: AppColors.primary,
      checkmarkColor: Colors.white,
      labelStyle: TextStyle(
        color: isDark ? Colors.white : AppColors.textDark,
        fontWeight: FontWeight.w600,
      ),
      secondaryLabelStyle: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w600,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    dividerTheme: DividerThemeData(color: scheme.outlineVariant),
  );
}
