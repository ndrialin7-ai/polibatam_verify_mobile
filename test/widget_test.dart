import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:polibatam_verify_mobile/features/auth/presentation/screens/login_error_screen.dart';
import 'package:polibatam_verify_mobile/features/dasbor/presentation/screens/dasbor_screen.dart';
import 'package:polibatam_verify_mobile/features/verifikasi_berkas/verifikasi_berkas.dart';
import 'package:polibatam_verify_mobile/main.dart';

Future<void> _login(WidgetTester tester, String email, String password) async {
  await tester.enterText(find.byType(TextField).at(0), email);
  await tester.enterText(find.byType(TextField).at(1), password);
  await tester.tap(find.text('Masuk'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('splash -> login -> 2FA -> dashboard -> pendaftar -> logout',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MyApp());
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('Masuk'), findsOneWidget);

    await _login(tester, 'salah@gmail.com', 'x');
    expect(find.byType(LoginErrorScreen), findsOneWidget);
    expect(find.text('Email atau kata sandi salah'), findsOneWidget);

    await _login(tester, 'rina.lestari@polibatam.ac.id', 'password123');
    await tester.enterText(find.byType(TextField), '123456');
    await tester.tap(find.text('Verifikasi'));
    await tester.pumpAndSettle();
    expect(find.byType(DasborScreen), findsOneWidget);
    expect(
      find.text('Login berhasil · Selamat datang, Rina Lestari'),
      findsOneWidget,
    );

    await tester.tap(find.text('Pendaftaran').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Andi Pratama'));
    await tester.pumpAndSettle();
    expect(find.byType(VerifikasiBerkasScreen), findsOneWidget);

    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Profil').last);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Logout'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Logout'));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(
      of: find.byType(Dialog),
      matching: find.text('Logout'),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Masuk'), findsOneWidget);
  });
}
