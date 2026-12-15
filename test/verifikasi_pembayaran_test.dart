import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:polibatam_verify_mobile/core/widgets/pv_button.dart';
import 'package:polibatam_verify_mobile/data/repository.dart';
import 'package:polibatam_verify_mobile/features/dasbor/dasbor.dart';
import 'package:polibatam_verify_mobile/features/verifikasi_pembayaran/presentation/screens/detail_pembayaran_screen.dart';
import 'package:polibatam_verify_mobile/system/widgets/konflik_409_screen.dart';

import 'helpers.dart';

Finder tombol(String label) => find.widgetWithText(PvButton, label);

void main() {
  testWidgets('Tandai Lunas: konfirmasi → API → status Lunas', (tester) async {
    final repo = MockRepository(role: 'admin_keuangan');
    await pasang(tester, const DetailPembayaranScreen(kodeReferensi: 'TG-2026-000001'), repo);
    expect(find.text('Atma Fauzilla'), findsWidgets);

    await ketuk(tester, tombol('Tandai Lunas'));
    expect(find.textContaining('NPD terbit dan tagihan Semester 1 diterbitkan'), findsOneWidget);
    await ketuk(tester, tombol('Konfirmasi'));
    expect(repo.log, ['lunas TG-2026-000001']);
    expect(tombol('Tandai Lunas'), findsNothing);
  });

  testWidgets('Gerbang ganda: Tandai Lunas nonaktif + pesan server (BR-39)', (tester) async {
    await pasang(tester, const DetailPembayaranScreen(kodeReferensi: 'TG-2026-000002'), MockRepository());
    await tampilkan(tester, tombol('Tandai Lunas'));
    expect(find.textContaining('setelah pendaftaran Masuk Kuota'), findsOneWidget);
    expect(tester.widget<PvButton>(tombol('Tandai Lunas')).onPressed, isNull);
  });

  testWidgets('Tolak: alasan baku dari server wajib dipilih atau catatan diisi', (tester) async {
    final repo = MockRepository();
    await pasang(tester, const DetailPembayaranScreen(kodeReferensi: 'TG-2026-000001'), repo);

    await ketuk(tester, tombol('Tolak'));
    await ketuk(tester, tombol('Tolak Pembayaran'));
    expect(repo.log, isEmpty);
    await ketuk(tester, find.text('Nominal tidak sesuai'));
    await ketuk(tester, tombol('Tolak Pembayaran'));
    await ketuk(tester, find.descendant(of: find.byType(Dialog), matching: tombol('Konfirmasi')));
    expect(repo.log, ['tolak TG-2026-000001']);
  });

  testWidgets('409 saat Tandai Lunas → layar konflik → muat ulang', (tester) async {
    final repo = MockRepository()..konflikBerikutnya = true;
    await pasang(tester, const DetailPembayaranScreen(kodeReferensi: 'TG-2026-000001'), repo);
    await ketuk(tester, tombol('Tandai Lunas'));
    await ketuk(tester, tombol('Konfirmasi'));
    expect(find.byType(Konflik409Screen), findsOneWidget);
    await ketuk(tester, find.text('Muat Ulang Data'));
    expect(find.byType(DetailPembayaranScreen), findsOneWidget);
    expect(repo.log, isEmpty);
  });

  testWidgets('HM-23: dasbor Keuangan menampilkan 4 kartu ringkasan', (tester) async {
    final repo = MockRepository(role: 'admin_keuangan');
    await pasang(tester, const DasborScreen(namaPetugas: 'Uji', subjudulPetugas: 'Admin Keuangan', isKeuangan: true), repo);
    final r = await repo.ringkasan();
    for (final label in ['Menunggu verifikasi', 'Siap diputuskan', 'Menunggu berkas', 'Lunas hari ini']) {
      expect(find.text(label), findsOneWidget);
    }
    expect(find.text('${r.antreanPembayaran - r.siapDiputuskan}'), findsWidgets);
  });
}
