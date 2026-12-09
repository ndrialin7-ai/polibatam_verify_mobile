import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:polibatam_verify_mobile/core/widgets/pv_search_field.dart';
import 'package:polibatam_verify_mobile/data/repository.dart';
import 'package:polibatam_verify_mobile/features/notifikasi/presentation/screens/notifikasi_screen.dart';
import 'package:polibatam_verify_mobile/features/pendaftaran/presentation/screens/pendaftaran_screen.dart';
import 'package:polibatam_verify_mobile/features/verifikasi_berkas/domain/models/pendaftar.dart';

import 'helpers.dart';

void main() {
  testWidgets('Antrean berkas dari API: cari, filter, item terpilih', (tester) async {
    PendaftaranItem? dipilih;
    await pasang(tester, PendaftaranScreen(onSelectItem: (i) => dipilih = i), MockRepository());

    expect(find.text('Antrean Berkas'), findsOneWidget);
    expect(find.text('Andi Pratama'), findsOneWidget);
    expect(find.text('Bella Safitri'), findsOneWidget);

    await tester.enterText(find.descendant(of: find.byType(PvSearchField), matching: find.byType(TextField)), 'bella');
    await tester.pumpAndSettle();
    expect(find.text('Andi Pratama'), findsNothing);
    await ketuk(tester, find.text('Bella Safitri'));
    expect(dipilih?.kunci, '2');
  });

  testWidgets('Antrean pembayaran memakai kode referensi sebagai kunci', (tester) async {
    PendaftaranItem? dipilih;
    await pasang(tester, PendaftaranScreen(isKeuangan: true, onSelectItem: (i) => dipilih = i), MockRepository());
    expect(find.text('Antrean Pembayaran'), findsOneWidget);
    expect(find.text('Siap diputuskan'), findsWidgets);
    await ketuk(tester, find.text('Atma Fauzilla'));
    expect(dipilih?.kunci, 'TG-2026-000001');
  });

  testWidgets('Antrean kosong (HM-37)', (tester) async {
    await pasang(tester, const PendaftaranScreen(), MockRepository(pendaftar: [Pendaftar.contoh(status: StatusBerkas.masukKuota)]));
    expect(find.text('Antrean kosong'), findsOneWidget);
  });

  testWidgets('Notifikasi: ketuk menandai dibaca', (tester) async {
    final repo = MockRepository();
    await pasang(tester, const NotifikasiScreen(), repo);
    expect(find.text('Revisi masuk'), findsOneWidget);
    await ketuk(tester, find.text('Revisi masuk'));
    expect(repo.log, ['dibaca n1']);
  });
}
