import 'package:flutter/material.dart';

/// Design token aplikasi — "Premium Islamic Soft UI".
/// Palet terpusat di sini; halaman tidak boleh hardcode warna sendiri.
/// Token lama (`primary`, `lime`, dst.) dipertahankan sebagai alias
/// agar halaman existing tetap kompatibel.
class AppColors {
  AppColors._();

  // Palet inti (spesifikasi redesign)
  static const forest = Color(0xFF064E3B); // Primary Forest Green
  static const emerald = Color(0xFF059669); // Secondary Emerald
  static const deepGreen = Color(0xFF043D2D); // Deep Green
  static const softSage = Color(0xFFDDEBD9); // Soft Sage
  static const limeAccent = Color(0xFFDDF478); // Lime Accent
  static const softLime = Color(0xFFEAF2CD); // Soft Lime
  static const ivory = Color(0xFFF7F8F2); // Ivory Background
  static const cardSurface = Color(0xFFFFFFFF);
  static const primaryText = Color(0xFF153C2D);
  static const secondary = Color(0xFF69796D);
  static const borderColor = Color(0xFFE4E9E0);
  static const warningBgToken = Color(0xFFFCEFD4);
  static const warningTextToken = Color(0xFF9A6527);
  static const errorToken = Color(0xFFDC2626);

  // Alias token lama yang dipakai halaman existing
  static const primary = emerald;
  static const primaryDark = forest;
  static const primaryDeep = deepGreen;
  static const primaryLight = Color(0xFFECFDF5);
  static const textMuted = secondary;
  static const textDark = primaryText;
  static const secondaryText = secondary;
  static const lime = limeAccent;
  static const limeSoft = softLime;
  static const deepForest = deepGreen;
  static const accentTeal = Color(0xFF0F766E); // transisi gradien halus
  static const softEmerald = Color(0xFF128565); // emerald lembut (latar splash)
  // Palet geometric branding Splash/Login (token baru — token lama tidak diubah).
  static const primaryForest = Color(0xFF064536);
  static const secondaryEmerald = Color(0xFF0A503D);
  static const mutedSage = Color(0xFFA8C6A5);
  static const background = ivory;
  static const border = borderColor;
  static const backgroundDark = Color(0xFF0C1710);
  static const cardDark = Color(0xFF15211A);

  static const success = Color(0xFF10B981);
  static const warning = Color(0xFFE8A23A);
  // Varian terang untuk teks/aksen kecil di mode gelap — warna gelap
  // spektrum yang sama (emerald/biru/amber/rose pekat) nyaris tak
  // terbaca di atas permukaan gelap.
  static const successLight = Color(0xFF34D399);
  static const infoLight = Color(0xFF7DD3FC);
  static const warningLight = Color(0xFFFBBF24);
  static const dangerLight = Color(0xFFFB7185);
  static const error = errorToken;
  static const successText = forest;
  static const successBg = Color(0xFFD1FAE5);
  static const infoText = Color(0xFF075985);
  static const infoBg = Color(0xFFE0F2FE);
  static const dangerText = Color(0xFF9F1239);
  static const dangerBg = Color(0xFFFFE4E6);
  static const warningText = warningTextToken;
  static const warningBg = warningBgToken;

  /// Gradasi hero: deep green → forest → emerald (subtle, tidak mencolok).
  static const gradientSantri = LinearGradient(
    colors: [deepGreen, forest, emerald],
    stops: [0, 0.55, 1],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Gradasi tombol/ikon aksen: emerald → forest.
  static const gradientPrimary = LinearGradient(
    colors: [emerald, forest],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

/// Token spacing system: 4, 8, 12, 16, 20, 24, 32, 40.
class AppSpacing {
  AppSpacing._();

  static const pageHorizontal = 16.0;
  static const tinyGap = 4.0;
  static const smallGap = 8.0;
  static const itemGap = 12.0;
  static const cardPadding = 16.0;
  static const sectionGap = 20.0;
  static const cardLargePadding = 24.0;
  static const largeGap = 32.0;
  static const pagePaddingMobile = 20.0;
  static const pagePaddingTablet = 28.0;
}

class AppRadius {
  AppRadius._();

  static const small = 12.0;
  static const medium = 16.0;
  static const card = 24.0;
  static const large = 28.0;
  static const nav = 32.0;
  static const pill = 999.0;
}

/// Shadow lembut alami untuk kartu & hero (dipakai konsisten).
class AppShadows {
  AppShadows._();

  static List<BoxShadow> card({bool isDark = false}) => [
    BoxShadow(
      color: AppColors.forest.withValues(alpha: isDark ? 0.35 : 0.07),
      blurRadius: 20,
      spreadRadius: -8,
      offset: const Offset(0, 8),
    ),
  ];

  static List<BoxShadow> hero() => [
    BoxShadow(
      color: AppColors.deepGreen.withValues(alpha: 0.28),
      blurRadius: 26,
      spreadRadius: -10,
      offset: const Offset(0, 14),
    ),
  ];
}

/// Breakpoint responsive: mobile <600, tablet 600–1023, desktop ≥1024.
class AppBreakpoints {
  AppBreakpoints._();

  static const tablet = 600.0;
  static const desktop = 1024.0;

  static bool isMobile(BuildContext context) =>
      MediaQuery.sizeOf(context).width < tablet;

  static bool isDesktop(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= desktop;
}

/// Keluarga font utama aplikasi.
const String appFontFamily = 'PlusJakartaSans';

ThemeData buildAppTheme(Brightness brightness) {
  final isDark = brightness == Brightness.dark;
  final scheme =
      ColorScheme.fromSeed(
        seedColor: AppColors.emerald,
        brightness: brightness,
        primary: AppColors.emerald,
        surface: isDark ? AppColors.cardDark : AppColors.cardSurface,
      ).copyWith(
        outlineVariant: isDark
            ? const Color(0xFF24352B)
            : AppColors.borderColor,
        surfaceContainerHighest: isDark
            ? const Color(0xFF1B2A21)
            : const Color(0xFFEEF3EE),
      );

  final mainText = isDark ? Colors.white : AppColors.primaryText;
  final muted = isDark ? Colors.white70 : AppColors.secondary;

  TextStyle jakarta(
    double size,
    FontWeight weight, {
    Color? color,
    double? letterSpacing,
    double? height,
  }) => TextStyle(
    fontFamily: appFontFamily,
    fontSize: size,
    fontWeight: weight,
    color: color ?? mainText,
    letterSpacing: letterSpacing,
    height: height,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    fontFamily: appFontFamily,
    scaffoldBackgroundColor: isDark
        ? AppColors.backgroundDark
        : AppColors.ivory,
    textTheme: TextTheme(
      // Hero heading 26–32, page heading 22–28, section 18–20,
      // card title 14–16, body 13–15, caption 11–12.
      headlineMedium: jakarta(28, FontWeight.w800, letterSpacing: -0.5),
      headlineSmall: jakarta(25, FontWeight.w800, letterSpacing: -0.4),
      titleLarge: jakarta(21, FontWeight.w800, letterSpacing: -0.3),
      titleMedium: jakarta(16, FontWeight.w700, letterSpacing: -0.2),
      titleSmall: jakarta(14, FontWeight.w700),
      bodyLarge: jakarta(15, FontWeight.w400, height: 1.4),
      bodyMedium: jakarta(14, FontWeight.w400, height: 1.4),
      bodySmall: jakarta(12, FontWeight.w400, color: muted, height: 1.35),
      labelLarge: jakarta(14, FontWeight.w700),
      labelMedium: jakarta(12, FontWeight.w600, color: muted),
      labelSmall: jakarta(11, FontWeight.w600, color: muted),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.ivory,
      foregroundColor: mainText,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: jakarta(20, FontWeight.w800, letterSpacing: -0.3),
    ),
    cardTheme: CardThemeData(
      color: scheme.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shadowColor: AppColors.forest.withValues(alpha: 0.08),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
        side: BorderSide(color: scheme.outlineVariant),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: scheme.surface,
      indicatorColor: AppColors.emerald.withValues(alpha: 0.12),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return jakarta(
          11,
          selected ? FontWeight.w700 : FontWeight.w500,
          color: selected ? AppColors.forest : muted,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          color: selected ? AppColors.forest : muted,
          size: 23,
        );
      }),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.emerald,
        foregroundColor: Colors.white,
        elevation: 0,
        minimumSize: const Size.fromHeight(52),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        textStyle: jakarta(15, FontWeight.w700, color: Colors.white),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        side: BorderSide(color: scheme.outlineVariant),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        textStyle: jakarta(15, FontWeight.w700, color: mainText),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.forest,
        textStyle: jakarta(14, FontWeight.w700, color: AppColors.forest),
      ),
    ),
    // Fallback bila ada SnackBar polos di tempat lain — toast utama
    // memakai AppToast (lib/widgets/app_toast.dart).
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: isDark ? AppColors.cardDark : AppColors.forest,
      elevation: 8,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      contentTextStyle: jakarta(13.5, FontWeight.w500, color: Colors.white),
      actionTextColor: AppColors.limeAccent,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? Colors.white : null,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? AppColors.emerald : null,
      ),
      trackOutlineColor: WidgetStateProperty.resolveWith(
        (s) => AppColors.borderColor,
      ),
    ),
    chipTheme: ChipThemeData(
      selectedColor: AppColors.emerald,
      checkmarkColor: Colors.white,
      backgroundColor: scheme.surface,
      side: BorderSide(color: scheme.outlineVariant),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      labelStyle: jakarta(13, FontWeight.w600),
      secondaryLabelStyle: jakarta(13, FontWeight.w600, color: Colors.white),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
    ),
    checkboxTheme: CheckboxThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      side: BorderSide(color: scheme.outlineVariant, width: 1.5),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      linearTrackColor: scheme.surfaceContainerHighest,
      linearMinHeight: 6,
      borderRadius: BorderRadius.circular(AppRadius.pill),
    ),
    dividerTheme: DividerThemeData(color: scheme.outlineVariant),
    listTileTheme: ListTileThemeData(
      iconColor: AppColors.forest,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: scheme.outlineVariant),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: scheme.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.emerald, width: 1.5),
      ),
      filled: true,
      fillColor: scheme.surface,
    ),
  );
}
