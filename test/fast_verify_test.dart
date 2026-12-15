import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:polibatam_verify_mobile/core/widgets/pv_button.dart';
import 'package:polibatam_verify_mobile/data/repository.dart';
import 'package:polibatam_verify_mobile/features/fast_verify_berkas/fast_verify_berkas.dart';
import 'package:polibatam_verify_mobile/features/fast_verify_pembayaran/presentation/screens/kartu_tagihan_screen.dart';
import 'package:polibatam_verify_mobile/features/verifikasi_berkas/domain/models/pendaftar.dart';
import 'package:polibatam_verify_mobile/features/verifikasi_berkas/presentation/widgets/checklist_valid_sheet.dart';

import 'helpers.dart';

void main() {
  testWidgets('Fast Verify Berkas: petunjuk tanpa Urungkan, geser Valid via checklist, selesai', (tester) async {
    final repo = MockRepository(pendaftar: [Pendaftar.contoh()]);
    await pasang(tester, const FastVerifyScreen(), repo);

    expect(find.text('Cara Memakai Fast Verify'), findsOneWidget);
    expect(find.text('Urungkan'), findsNothing);
    await ketuk(tester, find.text('Mulai'));
    expect(find.text('1 dari 1 menunggu'), findsOneWidget);

    for (var i = 0; i < 3; i++) {
      await tester.drag(find.byType(PendaftarSwipeCard), const Offset(500, 0));
      await tester.pumpAndSettle();
      for (final cb in tester.widgetList<CheckboxListTile>(find.byType(CheckboxListTile)).toList()) {
        await tester.tap(find.text((cb.title! as Text).data!));
        await tester.pump();
      }
      await tester.tap(find.descendant(of: find.byType(ChecklistValidSheet), matching: find.text('Tandai Valid')));
      await tester.pumpAndSettle();
    }
    expect(repo.log, ['valid 11', 'valid 12', 'valid 13']);
    expect(find.text('Ringkasan pendaftar'), findsOneWidget);

    await ketuk(tester, find.text('Selesaikan & lanjut'));
    expect(repo.log.last, 'selesai 1');
    expect(find.text('Semua pendaftar menunggu sudah diperiksa'), findsOneWidget);
    expect(find.text('Sesi ini: 1 Valid · 0 Perlu Revisi'), findsOneWidget);
  });

  testWidgets('Fast Verify Pembayaran: hanya antrean lolos gerbang, Tandai Lunas lewat API', (tester) async {
    final repo = MockRepository(role: 'admin_keuangan');
    await pasang(tester, const KartuTagihanScreen(), repo);
    expect(find.text('Ketuk bukti transfer'), findsOneWidget); // panduan versi pembayaran
    await ketuk(tester, find.text('Mulai'));

    expect(find.text('Atma Fauzilla'), findsWidgets);
    expect(find.text('Bagas Saputra'), findsNothing); // belum lolos gerbang ganda (BR-74)
    await ketuk(tester, find.widgetWithText(PvButton, 'Tandai Lunas'));
    expect(repo.log, isEmpty); // HM-30: wajib konfirmasi dulu
    await ketuk(tester, find.widgetWithText(PvButton, 'Konfirmasi'));
    expect(repo.log, ['lunas TG-2026-000001']);
    expect(find.textContaining('1 Lunas'), findsOneWidget);
  });
}
