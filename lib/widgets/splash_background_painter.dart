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

  /// Skala uniform virtual canvas 300×550 → viewport, contain-fit +
  /// center, dibatasi 1.6 agar proporsi referensi tidak meledak pada
  /// tablet/desktop berukuran besar (warna dasar tetap mengisi viewport).
  static double scaleFor(Size size) =>
      math.min(math.min(size.width / 300, size.height / 550), 1.6);

  /// Faktor fade-out elemen splash non-shared (AL-AMIEN/tagline/progress)
  /// selama 40% awal fase gerakan.
  static double fadeOutFactor(double phase2Raw) =>
      1 - (phase2Raw / 0.4).clamp(0.0, 1.0);
}

/// Background geometris bersama Splash Screen & Login Screen — digambar
/// native dengan [CustomPainter] dari virtual canvas referensi 300×550:
/// bidang forest green, satu bidang Islamic arch besar, dua garis arch
/// konsentris (path SVG referensi apa adanya), dan enam sparkle lime pada
/// koordinat exact. Transformasi uniform contain-fit + center ke viewport
/// aktual; warna dasar diperluas memenuhi viewport.
///
/// Dipakai identik oleh Splash (dengan reveal animasi) dan Login (statis,
/// reveal penuh) sehingga perpindahan terasa satu kanvas yang sama.
class IslamicEmeraldBackground extends StatelessWidget {
  const IslamicEmeraldBackground({
    super.key,
    this.archReveal = 1,
    this.sparkleValues = _fullSparkles,
    this.twinklePhase = 0,
  });

  /// Fraksi garis arch yang sudah terbentuk (0–1, stroke reveal).
  final double archReveal;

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
          archReveal: archReveal,
          sparkleValues: sparkleValues,
          twinklePhase: twinklePhase,
        ),
      ),
    );
  }
}

class SplashBackgroundPainter extends CustomPainter {
  const SplashBackgroundPainter({
    this.archReveal = 1,
    this.sparkleValues = const [1, 1, 1, 1, 1, 1],
    this.twinklePhase = 0,
  });

  /// Fraksi garis arch yang sudah terbentuk (0–1, stroke reveal).
  final double archReveal;

  /// Nilai kemunculan tiap sparkle (6 elemen, sudah curve per-elemen).
  final List<double> sparkleValues;

  /// Fase twinkle halus 0–1 (0 = statis pada ukuran akhir).
  final double twinklePhase;

  // Koordinat exact pada virtual canvas 300 × 550:
  // (x, y, radius, jenis) — jenis: 0 primary star, 1 small star, 2 dot.
  static const _spots = <(double, double, double, int)>[
    (48, 115, 9, 0),
    (248, 82, 2.4, 2),
    (258, 185, 7, 0),
    (36, 292, 1.8, 2),
    (248, 365, 5, 1),
    (77, 407, 1.8, 2),
  ];

  /// Batas bawah virtual tempat sisi vertikal arch diperpanjang.
  /// Pada aspek referensi (300×550) perpanjangan ini terpotong viewport
  /// persis seperti path referensi; pada viewport lebih tinggi garis arch
  /// tetap berlanjut hingga batas bawah layar tanpa margin.
  static const _extendedBottom = 760.0;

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
    _paintArchField(canvas);
    _paintArchLines(canvas);
    _paintSparkles(canvas);
    canvas.restore();
  }

  /// Bidang utama forest green solid memenuhi viewport.
  void _paintBase(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = AppColors.primaryForest,
    );
  }

  /// Outer filled arch persis referensi (control point tidak diubah);
  /// hanya ujung vertikal bawah diperpanjang melewati canvas virtual.
  Path _outerArchPath() {
    return Path()
      ..moveTo(-80, _extendedBottom)
      ..lineTo(-80, 300)
      ..quadraticBezierTo(-80, 90, 150, -30)
      ..quadraticBezierTo(380, 90, 380, 300)
      ..lineTo(380, _extendedBottom)
      ..close();
  }

  /// Middle outline arch persis referensi.
  Path _middleArchPath() {
    return Path()
      ..moveTo(-35, _extendedBottom)
      ..lineTo(-35, 300)
      ..quadraticBezierTo(-35, 120, 150, 10)
      ..quadraticBezierTo(335, 120, 335, 300)
      ..lineTo(335, _extendedBottom);
  }

  /// Inner outline arch persis referensi.
  Path _innerArchPath() {
    return Path()
      ..moveTo(12, _extendedBottom)
      ..lineTo(12, 300)
      ..quadraticBezierTo(12, 150, 150, 55)
      ..quadraticBezierTo(288, 150, 288, 300)
      ..lineTo(288, _extendedBottom);
  }

  /// Satu bidang Islamic arch besar berwarna secondary emerald.
  void _paintArchField(Canvas canvas) {
    canvas.drawPath(
      _outerArchPath(),
      Paint()..color = AppColors.secondaryEmerald,
    );
  }

  /// Dua garis arch konsentris (middle #A8C6A5 α0.16, inner #DDEBD9 α0.24,
  /// stroke 1.2 virtual) dengan stroke reveal bertahap via PathMetric:
  /// hanya fraksi [archReveal] dari panjang path yang digambar.
  void _paintArchLines(Canvas canvas) {
    final reveal = archReveal.clamp(0.0, 1.0);
    if (reveal <= 0) return;

    final lines = <(Path, Color, double)>[
      (_middleArchPath(), AppColors.mutedSage, 0.16),
      (_innerArchPath(), AppColors.softSage, 0.24),
    ];
    for (final (path, color, alpha) in lines) {
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = color.withValues(alpha: alpha);

      if (reveal >= 1) {
        canvas.drawPath(path, paint);
      } else {
        for (final metric in path.computeMetrics()) {
          canvas.drawPath(metric.extractPath(0, metric.length * reveal), paint);
        }
      }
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
    return oldDelegate.archReveal != archReveal ||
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
