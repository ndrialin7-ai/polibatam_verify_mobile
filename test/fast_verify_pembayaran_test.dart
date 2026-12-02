import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:polibatam_verify_mobile/core/theme/app_theme.dart';
import 'package:polibatam_verify_mobile/features/fast_verify_pembayaran/presentation/screens/kartu_tagihan_screen.dart';
import 'package:polibatam_verify_mobile/main.dart';

void main() {
  testWidgets('Fast Verify Pembayaran: Lunas, Tolak, Lewati, lalu ringkasan',
      (tester) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const KartuTagihanScreen()),
    );

    // Antrean: Andi, Bella, Chandra (berkas Valid), Dewi, Eko (belum Valid).
    expect(find.text('1 dari 5 menunggu'), findsOneWidget);
    await tester.tap(find.text('Tandai Lunas'));
    await tester.pumpAndSettle();
    expect(find.text('Andi Pratama · Biaya Formulir Lunas'), findsOneWidget);

    await tester.tap(find.text('Tolak'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nominal tidak sesuai'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tolak Pembayaran').last);
    await tester.pumpAndSettle();
    expect(find.text('Bella Safitri · pembayaran ditolak'), findsOneWidget);

    await tester.tap(find.text('Tandai Lunas'));
    await tester.pumpAndSettle();

    expect(find.text('Lewati'), findsOneWidget);
    await tester.tap(find.text('Lewati'));
    await tester.pumpAndSettle();
    expect(
      find.text('Dewi Anggraini dilewati · berkas belum Valid'),
      findsOneWidget,
    );
    await tester.tap(find.text('Lewati'));
    await tester.pumpAndSettle();

    expect(
      find.text('Sesi ini: 2 Lunas · 1 Ditolak · 2 Dilewati'),
      findsOneWidget,
    );
  });

  testWidgets('Akun keuangan membuka Fast Verify Pembayaran dari dashboard',
      (tester) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MyApp());
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    await tester.enterText(
        find.byType(TextField).at(0), 'budi.santoso@polibatam.ac.id');
    await tester.enterText(find.byType(TextField).at(1), 'password123');
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '123456');
    await tester.tap(find.text('Verifikasi'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Fast Verify').first);
    await tester.pumpAndSettle();
    expect(find.byType(KartuTagihanScreen), findsOneWidget);
  });
}
