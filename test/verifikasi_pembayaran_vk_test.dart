import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:polibatam_verify_mobile/core/theme/app_theme.dart';
import 'package:polibatam_verify_mobile/features/verifikasi_pembayaran/verifikasi_pembayaran.dart';

void main() {
  testWidgets('Alur VK1 -> VK2 -> VK3 -> VK4 berjalan lengkap tanpa tombol Unduh',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const DetailPembayaranScreen(tagihan: TagihanPembayaran.dummyVk1),
      ),
    );

    // VK1: Verifikasi Pembayaran tampil dengan data tagihan.
    expect(find.text('Verifikasi Pembayaran'), findsOneWidget);
    expect(find.text('Andi Pratama'), findsOneWidget);
    expect(find.text('Valid'), findsOneWidget);
    expect(find.text('Menunggu Verifikasi'), findsOneWidget);
    expect(find.text('TG-2026-000412'), findsOneWidget);

    // VK2: Ketuk thumbnail Bukti Transfer -> buka ZoomBuktiTransferScreen.
    await tester.tap(find.text('BUKTI TRANSFER'));
    await tester.pumpAndSettle();

    expect(find.text('Transfer berhasil'), findsOneWidget);
    expect(find.text('150%'), findsOneWidget);
    // K-30 & Arsitektur §7: Tidak ada tombol Unduh/Simpan permanen.
    expect(find.text('Unduh'), findsNothing);

    // Kontrol zoom + menaikkan skala ke 175%.
    await tester.tap(find.byTooltip('Perbesar'));
    await tester.pumpAndSettle();
    expect(find.text('175%'), findsOneWidget);

    // Tutup VK2 kembali ke VK1.
    await tester.tap(find.byTooltip('Tutup'));
    await tester.pumpAndSettle();

    // VK3: Ketuk Tandai Lunas -> dialog Konfirmasi Tandai Lunas tampil.
    await tester.scrollUntilVisible(find.text('Tandai Lunas'), 200);
    await tester.tap(find.text('Tandai Lunas'));
    await tester.pumpAndSettle();

    expect(find.text('Konfirmasi Tandai Lunas'), findsOneWidget);
    expect(find.textContaining('MC-2026-RPL-0001'), findsOneWidget);

    // VK4: Konfirmasi -> status Pembayaran menjadi Lunas + banner & toast NPD.
    await tester.tap(find.text('Konfirmasi'));
    await tester.pumpAndSettle();

    expect(find.text('Lunas'), findsOneWidget);
    expect(
      find.text('Lunas \u00b7 NPD MC-2026-RPL-0001 terbit'),
      findsOneWidget,
    );
    expect(
      find.text('Lunas \u00b7 NPD terbit \u00b7 tagihan Semester 1 terbit'),
      findsWidgets,
    );
    expect(find.text('Tandai Lunas'), findsNothing);
  });

  testWidgets('VK5: Gerbang ganda menonaktifkan tombol Tandai Lunas (BR-39)',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const DetailPembayaranScreen(tagihan: TagihanPembayaran.dummyVk5),
      ),
    );

    expect(find.text('Menunggu Verifikasi'), findsNWidgets(2));
    await tester.scrollUntilVisible(find.text('Tandai Lunas'), 200);
    expect(
      find.text(
        'Tandai Lunas nonaktif \u2014 berkas belum valid (gerbang ganda)',
      ),
      findsOneWidget,
    );

    // Tap pada Tandai Lunas tidak memunculkan dialog konfirmasi.
    await tester.tap(find.text('Tandai Lunas'));
    await tester.pumpAndSettle();
    expect(find.text('Konfirmasi Tandai Lunas'), findsNothing);
  });

  testWidgets('VK6: Pembayaran Semester 2 tampil dengan status Lunas & Aktif Semester 2',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const DetailPembayaranScreen(
          tagihan: TagihanPembayaran.dummyVk6,
          showSavedToastOnOpen: true,
        ),
      ),
    );

    expect(
      find.text('NPD MC-2026-RPL-0001 \u00b7 Rekayasa Perangkat Lunak'),
      findsOneWidget,
    );
    expect(find.text('Biaya Semester 2'), findsOneWidget);
    expect(find.text('Lunas'), findsOneWidget);
    final banner = find.text('Status semester diperbarui \u00b7 Aktif Semester 2');
    await tester.scrollUntilVisible(banner, 200);
    expect(banner, findsOneWidget);
    final toast = find.text('Semester 2 Andi Pratama Lunas');
    await tester.scrollUntilVisible(toast, 200);
    expect(toast, findsOneWidget);
  });

  testWidgets('HM-26 & A-64: Tolak pembayaran mewajibkan alasan atau catatan',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const DetailPembayaranScreen(tagihan: TagihanPembayaran.dummyVk1),
      ),
    );

    await tester.scrollUntilVisible(find.text('Tolak'), 200);
    await tester.tap(find.text('Tolak'));
    await tester.pumpAndSettle();

    expect(find.byType(TolakPembayaranSheet), findsOneWidget);

    // Submit tanpa alasan -> muncul validasi.
    await tester.tap(find.text('Tolak Pembayaran').last);
    await tester.pumpAndSettle();
    expect(find.text('Pilih alasan penolakan terlebih dahulu'), findsOneWidget);

    // Pilih salah satu alasan baku lalu simpan & konfirmasi.
    await tester.tap(find.text('Nominal tidak sesuai'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tolak Pembayaran').last);
    await tester.pumpAndSettle();

    expect(find.text('Konfirmasi Tolak'), findsOneWidget);
    await tester.tap(find.text('Tolak').last);
    await tester.pumpAndSettle();

    expect(find.text('Ditolak'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(PembayaranStatusBanner),
        matching: find.text('Pembayaran Ditolak \u00b7 Nominal tidak sesuai'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('FR-61 / BR-61: Konflik 409 menampilkan layar Konflik409Screen',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const DetailPembayaranScreen(
          tagihan: TagihanPembayaran.dummyVk1,
          simulateConflict409: true,
        ),
      ),
    );

    await tester.scrollUntilVisible(find.text('Tandai Lunas'), 200);
    await tester.tap(find.text('Tandai Lunas'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Konfirmasi'));
    await tester.pumpAndSettle();

    expect(find.textContaining('409'), findsWidgets);
  });
}
