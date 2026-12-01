import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:polibatam_verify_mobile/core/theme/app_theme.dart';
import 'package:polibatam_verify_mobile/features/penampil_berkas/penampil_berkas.dart';
import 'package:polibatam_verify_mobile/features/verifikasi_berkas/domain/models/pendaftar.dart';
import 'package:polibatam_verify_mobile/features/verifikasi_berkas/presentation/screens/verifikasi_berkas_screen.dart';

void main() {
  testWidgets(
    'Verifikasi membuka penampil, zoom dan pilihan dokumen berfungsi',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const VerifikasiBerkasScreen(pendaftar: Pendaftar.dummyV1),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('KARTU TANDA PENDUDUK'));
      await tester.pumpAndSettle();

      expect(find.byType(PenampilBerkasScreen), findsOneWidget);
      expect(find.text('Andi Pratama'), findsOneWidget);
      expect(find.text('2171••••••••0001'), findsOneWidget);
      expect(find.text('PROGRAM'), findsOneWidget);
      expect(find.text('150%'), findsOneWidget);
      expect(find.text('KTP'), findsWidgets);
      expect(find.text('Ijazah'), findsWidgets);
      expect(find.text('Transkrip'), findsOneWidget);

      final appBar = tester.widget<AppBar>(find.byType(AppBar).last);
      expect(
        appBar.systemOverlayStyle?.statusBarIconBrightness,
        Brightness.light,
      );

      await tester.tap(find.byTooltip('Perbesar'));
      await tester.pumpAndSettle();
      expect(find.text('175%'), findsOneWidget);

      await tester.tap(find.byTooltip('Perkecil'));
      await tester.pumpAndSettle();
      expect(find.text('150%'), findsOneWidget);

      final viewerCenter = tester
          .getRect(find.byType(InteractiveViewer))
          .center;
      final firstPointer = await tester.createGesture();
      final secondPointer = await tester.createGesture();
      await firstPointer.down(viewerCenter.translate(-40, 0));
      await secondPointer.down(viewerCenter.translate(40, 0));
      await tester.pump();
      await firstPointer.moveTo(viewerCenter.translate(-60, 0));
      await secondPointer.moveTo(viewerCenter.translate(60, 0));
      await tester.pumpAndSettle();
      await firstPointer.up();
      await secondPointer.up();
      await tester.pumpAndSettle();
      expect(find.text('225%'), findsOneWidget);

      for (var i = 0; i < 8; i++) {
        await tester.tap(find.byTooltip('Perbesar'));
        await tester.pump();
      }
      expect(find.text('300%'), findsOneWidget);

      for (var i = 0; i < 12; i++) {
        await tester.tap(find.byTooltip('Perkecil'));
        await tester.pump();
      }
      expect(find.text('100%'), findsOneWidget);

      await tester.tap(find.text('Ijazah').last);
      await tester.pumpAndSettle();
      expect(find.text('150%'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(AppBar).last,
          matching: find.text('Ijazah'),
        ),
        findsOneWidget,
      );

      await tester.tap(find.text('Transkrip'));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(AppBar).last,
          matching: find.text('Transkrip'),
        ),
        findsOneWidget,
      );

      await tester.tap(find.text('Unduh'));
      await tester.pumpAndSettle();
      expect(
        find.text('File asli untuk Transkrip belum tersedia untuk diunduh.'),
        findsOneWidget,
      );

      final documentCenter = tester.getCenter(find.text('CONTOH DOKUMEN'));
      await tester.tapAt(documentCenter);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tapAt(documentCenter);
      await tester.pumpAndSettle();
      expect(find.text('100%'), findsOneWidget);

      await tester.tap(find.byTooltip('Tutup'));
      await tester.pumpAndSettle();
      expect(find.byType(VerifikasiBerkasScreen), findsOneWidget);
    },
  );
}
