import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wali_santri/screens/akademik_screen.dart';

/// Animasi ID card "digantung" di tab Akademik: saat tab dibuka,
/// kartu mulai jauh di atas posisi diam (baru jatuh), lalu mandek
/// tepat di posisi diam setelah animasi selesai.
void main() {
  testWidgets('ID card jatuh dari atas lalu diam di posisi akhir', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    Widget app(bool visible) => MaterialApp(
      home: Scaffold(
        body: AkademikScreen(isVisible: visible, onBayarAkademik: () {}),
      ),
    );

    // Transform terjauh ke atas (komponen translate animasi kartu)
    // dan sudut rotasi terbesar (komponen rotate-nya), dari seluruh
    // Transform di subtree AkademikScreen.
    ({double tyMin, double sinMax}) ekstrem() {
      var tyMin = 0.0;
      var sinMax = 0.0;
      for (final w in tester.widgetList<Transform>(
        find.descendant(
          of: find.byType(AkademikScreen),
          matching: find.byType(Transform),
        ),
      )) {
        final s = w.transform.storage;
        if (s[13] < tyMin) tyMin = s[13];
        if (s[1].abs() > sinMax) sinMax = s[1].abs();
      }
      return (tyMin: tyMin, sinMax: sinMax);
    }

    await tester.pumpWidget(app(false));
    await tester.pump();

    // Tab Akademik dibuka -> animasi berputar dari posisi jatuh.
    await tester.pumpWidget(app(true));
    await tester.pump();
    final awal = ekstrem();
    expect(
      awal.tyMin,
      lessThan(-200),
      reason: 'kartu harus mulai jauh di atas posisi diamnya',
    );

    // Masih fase jatuh: posisi naik menuju titik diam.
    await tester.pump(const Duration(milliseconds: 300));
    final jatuh = ekstrem();
    expect(jatuh.tyMin, greaterThan(awal.tyMin));
    expect(jatuh.tyMin, lessThan(0));

    // Selesai: kartu diam persis di tempatnya (tanpa rotasi/offset).
    await tester.pumpAndSettle();
    final akhir = ekstrem();
    expect(akhir.tyMin.abs(), lessThan(0.01));
    expect(akhir.sinMax, lessThan(0.001));
  });
}
