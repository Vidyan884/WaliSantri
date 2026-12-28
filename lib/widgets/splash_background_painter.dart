import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app/app_theme.dart';

/// Konstanta motion bersama transisi Splash → Login (shared element).
/// Dipakai SplashScreen (fase awal gerakan) dan LoginScreen (lanjutan
/// gerakan dari posisi yang sama persis) agar tidak ada lompatan/fade
/// pada logo dan wordmark saat halaman berganti.
abstract final class SplashLoginMotion {
  /// Durasi total gerakan logo + wordmark.
  static const movementDuration = Duration(milliseconds: 900);

  /// Fraksi master progress saat Splash menyerahkan ke Login (0.55):
  /// Splash menggerakkan elemen 0→0.55, Login melanjutkan 0.55→1 dengan
  /// kurva yang sama sehingga posisi kontinu tanpa jeda.
  static const swapAt = 0.55;

  /// Kurva gerakan bersama (easeOutCubic atas progress master linear).
  static double curved(double masterProgress) =>
      Curves.easeOutCubic.transform(masterProgress.clamp(0.0, 1.0));

  /// Skala uniform virtual canvas 300×550 → viewport aktual,
  /// contain-fit + center TANPA batas atas: branding selalu mengisi
  /// tinggi layar yang sebenarnya (fullscreen di tablet/desktop/
  /// browser), tidak berhenti di skala tinggi HP. Di layar HP biasa
  /// lebar yang membatasi sehingga tampilannya tidak berubah.
  static double scaleFor(Size size) =>
      math.min(size.width / 300, size.height / 550);

  /// Faktor fade-out elemen splash non-shared (AL-AMIEN/tagline/progress)
  /// selama 40% awal fase gerakan.
  static double fadeOutFactor(double phase2Raw) =>
      1 - (phase2Raw / 0.4).clamp(0.0, 1.0);
}

/// Background bersama Splash Screen & Login Screen — didesain ulang
/// dari pola arch lama menjadi komposisi geometris ala referensi
/// Crypto Wallet (gradasi lembut + glow + bentuk melayang), tetapi
/// tetap dalam palet aplikasi:
///
/// 1. Gradasi diagonal [AppColors.gradientSantri] memenuhi viewport,
///    ditambah tiga glow radial lime/sage di koordinat viewport
///    (tetap terasa di layar tinggi yang lebih besar dari kanvas virtual),
/// 2. Medali bintang delapan samar di tengah atas kanvas virtual
///    300×550 sebagai identitas Islami pengganti garis arch,
/// 3. Bentuk geometris melayang (ring, belah ketupat, titik) di tepi
///    kiri/kanan — echo koin & piramida referensi — yang muncul
///    bertahap mengikuti [shapesReveal],
/// 4. Enam sparkle lime dengan kemunculan staggered per-elemen.
///
/// Transformasi uniform contain-fit + center dari virtual canvas
/// 300×550 ke viewport aktual, sama seperti sebelumnya, sehingga
/// posisi branding Splash/Login tidak berubah.
class IslamicEmeraldBackground extends StatelessWidget {
  const IslamicEmeraldBackground({
    super.key,
    this.shapesReveal = 1,
    this.sparkleValues = _fullSparkles,
    this.twinklePhase = 0,
  });

  /// Fraksi bentuk geometris (medali + bentuk melayang) yang sudah
  /// terbentuk (0–1, fade + scale halus per bentuk).
  final double shapesReveal;

  /// Nilai kemunculan tiap sparkle (6 elemen, sudah curve per-elemen).
  final List<double> sparkleValues;

  /// Fase twinkle halus 0–1 (0 = statis pada ukuran akhir).
  final double twinklePhase;

  static const _fullSparkles = [1.0, 1.0, 1.0, 1.0, 1.0, 1.0];

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        painter: SplashBackgroundPainter(
          shapesReveal: shapesReveal,
          sparkleValues: sparkleValues,
          twinklePhase: twinklePhase,
        ),
      ),
    );
  }
}

class SplashBackgroundPainter extends CustomPainter {
  const SplashBackgroundPainter({
    this.shapesReveal = 1,
    this.sparkleValues = const [1, 1, 1, 1, 1, 1],
    this.twinklePhase = 0,
  });

  /// Fraksi bentuk geometris yang sudah terbentuk (0–1).
  final double shapesReveal;

  /// Nilai kemunculan tiap sparkle (6 elemen, sudah curve per-elemen).
  final List<double> sparkleValues;

  /// Fase twinkle halus 0–1 (0 = statis pada ukuran akhir).
  final double twinklePhase;

  // Koordinat exact pada virtual canvas 300 × 550 untuk sparkle:
  // (x, y, radius, jenis) — jenis: 0 primary star, 1 small star, 2 dot.
  static const _spots = <(double, double, double, int)>[
    (64, 150, 8, 0),
    (238, 66, 2.4, 2),
    (264, 248, 6.5, 0),
    (28, 392, 1.8, 2),
    (252, 338, 5, 1),
    (72, 492, 1.8, 2),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    // Warna dasar diperluas memenuhi seluruh viewport.
    _paintBase(canvas, size);

    // Transformasi uniform dari virtual canvas 300×550 ke viewport aktual:
    // contain-fit + center alignment (tanpa distorsi X/Y berbeda).
    final s = SplashLoginMotion.scaleFor(size);
    final dx = (size.width - 300 * s) / 2;
    final dy = (size.height - 550 * s) / 2;
    canvas.save();
    canvas.translate(dx, dy);
    canvas.scale(s);
    _paintMedallion(canvas);
    _paintFloatingShapes(canvas);
    _paintSparkles(canvas);
    canvas.restore();
  }

  /// Gradasi diagonal deep green → forest → emerald memenuhi viewport,
  /// ditambah glow radial lembut lime/sage di koordinat viewport agar
  /// layar yang lebih tinggi dari kanvas virtual tetap berpenghuni.
  void _paintBase(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()..shader = AppColors.gradientSantri.createShader(rect),
    );

    final glowR = math.min(size.width, size.height);
    void glow(Offset center, double radius, Color color) {
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..shader = RadialGradient(
            colors: [color, const Color(0x00000000)],
          ).createShader(Rect.fromCircle(center: center, radius: radius)),
      );
    }

    glow(
      Offset(size.width * 0.06, size.height * 0.08),
      glowR * 0.55,
      AppColors.limeAccent.withValues(alpha: 0.16),
    );
    glow(
      Offset(size.width * 0.94, size.height * 0.32),
      glowR * 0.5,
      AppColors.softSage.withValues(alpha: 0.12),
    );
    glow(
      Offset(size.width * 0.08, size.height * 0.96),
      glowR * 0.45,
      AppColors.mutedSage.withValues(alpha: 0.10),
    );
  }

  /// Medali geometris samar (persegi terotasi 45° + ring dalam)
  /// di tengah atas kanvas — identitas Islami pengganti arch.
  /// Persegi tegaknya sengaja tidak digambar: garis vertikal/
  /// horizontalnya terlihat “kotak” memotong di belakang wordmark.
  void _paintMedallion(Canvas canvas) {
    final reveal = shapesReveal.clamp(0.0, 1.0);
    if (reveal <= 0) return;
    final center = const Offset(150, 185);
    const r = 105.0;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..color = AppColors.softSage.withValues(alpha: 0.09 * reveal);

    canvas.save();
    canvas.translate(center.dx, center.dy);
    final scale = 0.92 + 0.08 * reveal;
    canvas.scale(scale);
    canvas.translate(-center.dx, -center.dy);

    for (final turn in const [math.pi / 4]) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(turn);
      final half = r * 0.72;
      final square = Rect.fromCenter(
        center: Offset.zero,
        width: half * 2,
        height: half * 2,
      );
      canvas.drawRect(square, paint);
      canvas.restore();
    }
    canvas.drawCircle(center, r * 0.58, paint);
    canvas.restore();
  }

  /// Bentuk geometris melayang di tepi kiri/kanan kanvas virtual —
  /// echo koin & piramida pada referensi, dalam palet sage/lime:
  /// ring garis, belah ketupat garis/isi, dan titik kecil.
  /// Muncul bertahap mengikuti [shapesReveal] (fade + scale halus).
  void _paintFloatingShapes(Canvas canvas) {
    final reveal = shapesReveal.clamp(0.0, 1.0);
    if (reveal <= 0) return;

    Paint stroke(Color color, double alpha) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = color.withValues(alpha: alpha * reveal);
    Paint fill(Color color, double alpha) =>
        Paint()..color = color.withValues(alpha: alpha * reveal);

    void scaled(Offset center, void Function() draw) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      final scale = 0.75 + 0.25 * reveal;
      canvas.scale(scale);
      canvas.translate(-center.dx, -center.dy);
      draw();
      canvas.restore();
    }

    // Ring garis (koin referensi tanpa isinya).
    scaled(const Offset(27, 58), () {
      canvas.drawCircle(
        const Offset(27, 58),
        13,
        stroke(AppColors.softSage, 0.50),
      );
    });
    scaled(const Offset(266, 140), () {
      canvas.drawCircle(
        const Offset(266, 140),
        8,
        stroke(AppColors.limeAccent, 0.45),
      );
    });
    scaled(const Offset(255, 415), () {
      canvas.drawCircle(
        const Offset(255, 415),
        17,
        stroke(AppColors.softSage, 0.28),
      );
    });
    scaled(const Offset(36, 455), () {
      canvas.drawCircle(
        const Offset(36, 455),
        7,
        stroke(AppColors.limeAccent, 0.35),
      );
    });

    // Belah ketupat (piramida referensi yang disederhanakan).
    Path diamond(Offset c, double d) => Path()
      ..moveTo(c.dx, c.dy - d)
      ..lineTo(c.dx + d, c.dy)
      ..lineTo(c.dx, c.dy + d)
      ..lineTo(c.dx - d, c.dy)
      ..close();
    scaled(const Offset(244, 190), () {
      canvas.drawPath(
        diamond(const Offset(244, 190), 17),
        stroke(AppColors.limeAccent, 0.50),
      );
    });
    scaled(const Offset(38, 235), () {
      canvas.drawPath(
        diamond(const Offset(38, 235), 9),
        fill(AppColors.softSage, 0.35),
      );
    });

    // Titik kecil penyeimbang.
    for (final (x, y, r, color, alpha) in const [
      (90.0, 80.0, 2.2, AppColors.softSage, 0.6),
      (210.0, 105.0, 1.8, AppColors.limeAccent, 0.7),
      (60.0, 330.0, 2.0, AppColors.softSage, 0.5),
      (225.0, 300.0, 2.4, AppColors.softSage, 0.5),
      (120.0, 480.0, 2.0, AppColors.limeAccent, 0.5),
    ]) {
      canvas.drawCircle(Offset(x, y), r, fill(color, alpha));
    }
  }

  /// Enam sparkle lime (2 primary, 1 small, 3 dot) dengan kemunculan
  /// staggered per-elemen: fade + scale 0→1 + rotasi ringan menuju lurus,
  /// ditambah twinkle sangat halus setelah semua muncul (fase dari pemanggil).
  void _paintSparkles(Canvas canvas) {
    for (var i = 0; i < _spots.length; i++) {
      final t = (i < sparkleValues.length ? sparkleValues[i] : 1.0).clamp(
        0.0,
        1.0,
      );
      if (t <= 0) continue;
      // Koordinat & radius dalam satuan virtual canvas (ditransformasi
      // canvas oleh pemanggil), persis tabel referensi.
      final (vx, vy, r, kind) = _spots[i];
      final center = Offset(vx, vy);

      // Twinkle: satu pulsa halus mengikuti fase (kembali ke ukuran akhir
      // pada fase 1), berbeda per elemen.
      final tw = twinklePhase <= 0
          ? 0.0
          : math.sin(twinklePhase * math.pi * 2 + i * 1.7);
      final scaleT = t * (1 + 0.07 * tw);
      final radius = r * scaleT;
      if (radius <= 0) continue;

      final baseAlpha = kind == 2 ? 0.85 : 1.0;
      final paint = Paint()
        ..style = PaintingStyle.fill
        ..color = AppColors.limeAccent.withValues(
          alpha: (baseAlpha * t * (1 + 0.10 * tw)).clamp(0.0, 1.0),
        );

      if (kind == 2) {
        canvas.drawCircle(center, radius, paint);
      } else {
        // Rotasi ringan (-14° → 0°) selama kemunculan, lurus di posisi akhir.
        final rotation = (1 - t) * -0.244 + tw * 0.03;
        canvas.save();
        canvas.translate(center.dx, center.dy);
        canvas.rotate(rotation);
        canvas.drawPath(_fourPointStar(Offset.zero, radius), paint);
        canvas.restore();
      }
    }
  }

  /// Sparkle empat titik cekung dengan ujung meruncing dan sisi melengkung.
  Path _fourPointStar(Offset c, double r) {
    final path = Path();
    final tips = [
      Offset(c.dx, c.dy - r),
      Offset(c.dx + r, c.dy),
      Offset(c.dx, c.dy + r),
      Offset(c.dx - r, c.dy),
    ];
    path.moveTo(tips[0].dx, tips[0].dy);
    for (var i = 0; i < 4; i++) {
      final next = tips[(i + 1) % 4];
      path.quadraticBezierTo(c.dx, c.dy, next.dx, next.dy);
    }
    path.close();
    return path;
  }

  @override
  bool shouldRepaint(covariant SplashBackgroundPainter oldDelegate) {
    return oldDelegate.shapesReveal != shapesReveal ||
        oldDelegate.twinklePhase != twinklePhase ||
        !_listEquals(oldDelegate.sparkleValues, sparkleValues);
  }
}

bool _listEquals(List<double> a, List<double> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
