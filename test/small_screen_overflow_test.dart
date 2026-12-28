import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wali_santri/main.dart';

Future<void> _login(WidgetTester tester) async {
  await tester.enterText(find.byType(TextField).first, 'H. Abdul Rahman');
  await tester.enterText(find.byType(TextField).last, '2024-001');
  await tester.ensureVisible(find.text('Masuk'));
  // Scroll hasil ensureVisible di sheet login diterapkan setelah pump.
  await tester.pumpAndSettle();
  await tester.tap(find.text('Masuk'));
  await tester.pumpAndSettle();
  // Lewati stepper onboarding setelah login pertama.
  await tester.tap(find.text('Lewati'));
  await tester.pumpAndSettle();
}

void _check(WidgetTester tester, String label) {
  final e = tester.takeException();
  if (e != null) {
    // ignore: avoid_print
    print('EXCEPTION[$label]: $e');
    fail('Exception di $label: $e');
  }
}

void main() {
  for (final size in [
    const Size(320, 568),
    const Size(360, 640),
    const Size(412, 915),
  ]) {
    testWidgets('semua tab tanpa error di ${size.width}x${size.height}', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const WaliSantriApp());
      await tester.pumpAndSettle();
      _check(tester, 'splash/login $size');
      await _login(tester);
      _check(tester, 'dashboard $size');

      // Scroll dashboard sampai bawah
      for (var i = 0; i < 6; i++) {
        await tester.drag(find.byType(Scrollable).first, const Offset(0, -400));
        await tester.pumpAndSettle();
        _check(tester, 'dashboard scroll $i $size');
      }

      await tester.tap(find.text('Akademik').last);
      await tester.pumpAndSettle();
      _check(tester, 'akademik $size');
      for (var i = 0; i < 10; i++) {
        await tester.drag(find.byType(Scrollable).first, const Offset(0, -400));
        await tester.pumpAndSettle();
        _check(tester, 'akademik scroll $i $size');
      }

      await tester.tap(find.text('Bayar').last);
      await tester.pumpAndSettle();
      _check(tester, 'bayar kategori $size');
      await tester.tap(find.text('Akademik').first);
      await tester.pumpAndSettle();
      _check(tester, 'bayar akademik $size');
      for (var i = 0; i < 8; i++) {
        await tester.drag(find.byType(Scrollable).first, const Offset(0, -400));
        await tester.pumpAndSettle();
        _check(tester, 'bayar akademik scroll $i $size');
      }
      // tap cash (jalur ini sudah teruji di widget_test; di sini cukup
      // pastikan tak ada error layout saat menampilkannya bila terjangkau)
      final cash = find.text('Cash (Tunai)').first;
      if (cash.evaluate().isNotEmpty) {
        await tester.scrollUntilVisible(cash, 200);
        await tester.pumpAndSettle();
        await tester.tap(cash, warnIfMissed: false);
        await tester.pumpAndSettle();
        _check(tester, 'bayar cash $size');
      }

      await tester.tap(find.text('History'));
      await tester.pumpAndSettle();
      _check(tester, 'history $size');

      await tester.tap(find.text('Pengaturan').last);
      await tester.pumpAndSettle();
      _check(tester, 'pengaturan $size');
      // dark mode (scroll dulu: baris Mode gelap bisa di bawah
      // cache extent ListView di layar kecil)
      await tester.scrollUntilVisible(find.text('Mode gelap'), 200);
      await tester.pumpAndSettle();
      await tester.tap(find.byType(Switch).last, warnIfMissed: false);
      await tester.pumpAndSettle();
      _check(tester, 'darkmode $size');
      await tester.tap(find.text('Akademik').last);
      await tester.pumpAndSettle();
      _check(tester, 'akademik dark $size');
      await tester.tap(find.text('Bayar').last);
      await tester.pumpAndSettle();
      _check(tester, 'bayar dark $size');
    });
  }
}
