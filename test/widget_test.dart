// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:polibatam_verify_mobile/features/verifikasi_berkas/presentation/screens/zoom_dokumen_screen.dart';
import 'package:polibatam_verify_mobile/main.dart';

void main() {
  testWidgets('app preview launcher renders', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('Preview UI Polibatam Verify'), findsOneWidget);
  });

  testWidgets('Preview Launcher opens V2 and V3', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    final zoomPreview = find.text('V2 · Zoom Dokumen');
    await tester.scrollUntilVisible(
      zoomPreview,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Penampil Berkas'), findsOneWidget);
    await tester.tap(zoomPreview);
    await tester.pumpAndSettle();
    expect(find.byType(ZoomDokumenScreen), findsOneWidget);
    expect(find.text('Andi Pratama'), findsOneWidget);

    await tester.tap(find.byTooltip('Tutup'));
    await tester.pumpAndSettle();

    final confirmationPreview = find.text('V3 · Konfirmasi Terima');
    await tester.scrollUntilVisible(
      confirmationPreview,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(confirmationPreview);
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsOneWidget);
    expect(find.text('Selesaikan Verifikasi'), findsOneWidget);

    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing);

    await tester.tap(confirmationPreview);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Selesaikan'));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing);
  });
}
