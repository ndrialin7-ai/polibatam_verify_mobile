import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:polibatam_verify_mobile/data/repository.dart';
import 'package:polibatam_verify_mobile/features/penampil_berkas/penampil_berkas.dart';
import 'package:polibatam_verify_mobile/features/verifikasi_berkas/presentation/screens/verifikasi_berkas_screen.dart';
import 'package:polibatam_verify_mobile/features/verifikasi_berkas/presentation/widgets/checklist_valid_sheet.dart';
import 'package:polibatam_verify_mobile/system/widgets/konflik_409_screen.dart';

import 'helpers.dart';

/// Buka dokumen ke-[i] di penampil lalu tekan [aksi] ('Valid' / 'Tolak').
Future<void> putuskan(WidgetTester tester, String label, String aksi) async {
  await ketuk(tester, find.text(label).first);
  expect(find.byType(PenampilBerkasScreen), findsOneWidget);
  await ketuk(tester, find.widgetWithText(InkWell, aksi).last);
}

Future<void> centangSemuaLaluValid(WidgetTester tester) async {
  final tombol = find.descendant(of: find.byType(ChecklistValidSheet), matching: find.text('Tandai Valid')).last;
  await tester.tap(tombol);
  await tester.pumpAndSettle();
  // Tombol nonaktif sebelum semua kriteria dicentang (A-64).
  expect(find.byType(ChecklistValidSheet), findsOneWidget);
  for (final cb in tester.widgetList<CheckboxListTile>(find.byType(CheckboxListTile)).toList()) {
    await tester.tap(find.text((cb.title! as Text).data!));
    await tester.pump();
  }
  await tester.tap(tombol);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Valid lewat checklist untuk semua dokumen lalu Selesaikan → Masuk Kuota', (tester) async {
    final repo = MockRepository();
    await pasang(tester, const VerifikasiBerkasScreen(pendaftaranId: 1), repo);
    expect(find.text('Andi Pratama'), findsWidgets);
    expect(find.text('4 / 10'), findsOneWidget);

    for (final label in ['KTP', 'IJAZAH / SKL / RAPOR', 'SKHU / DAFTAR NILAI']) {
      await putuskan(tester, label, 'Valid');
      await centangSemuaLaluValid(tester);
    }
    expect(repo.log, ['valid 11', 'valid 12', 'valid 13']);

    await ketuk(tester, find.text('Selesaikan verifikasi'));
    await ketuk(tester, find.widgetWithText(InkWell, 'Selesaikan').last);
    expect(repo.log.last, 'selesai 1');
    expect(find.text('Berkas Valid · Masuk Kuota'), findsOneWidget);
    expect(find.text('Selesaikan verifikasi'), findsNothing);
  });

  testWidgets('Tolak wajib kriteria tak terpenuhi atau catatan; berkas → Perlu Revisi', (tester) async {
    final repo = MockRepository();
    await pasang(tester, const VerifikasiBerkasScreen(pendaftaranId: 1), repo);

    await putuskan(tester, 'KTP', 'Tolak');
    await ketuk(tester, find.widgetWithText(InkWell, 'Tolak Dokumen').last);
    expect(find.text('Pilih minimal satu kriteria yang tidak terpenuhi atau isi catatan'), findsOneWidget);
    expect(repo.log, isEmpty);

    await ketuk(tester, find.text('NIK dan nama sesuai formulir'));
    await ketuk(tester, find.widgetWithText(InkWell, 'Tolak Dokumen').last);
    expect(repo.log, ['tolak 11']);

    // Belum semua dokumen diputuskan → tidak bisa diselesaikan.
    await ketuk(tester, find.text('Selesaikan verifikasi'));
    expect(repo.log.where((l) => l.startsWith('selesai')), isEmpty);

    for (final label in ['IJAZAH / SKL / RAPOR', 'SKHU / DAFTAR NILAI']) {
      await putuskan(tester, label, 'Valid');
      await centangSemuaLaluValid(tester);
    }
    await ketuk(tester, find.text('Selesaikan verifikasi'));
    await ketuk(tester, find.widgetWithText(InkWell, 'Selesaikan').last);
    expect(find.text('Perlu Revisi'), findsWidgets);
  });

  testWidgets('409 → layar konflik → Muat Ulang Data kembali ke detail', (tester) async {
    final repo = MockRepository()..konflikBerikutnya = true;
    await pasang(tester, const VerifikasiBerkasScreen(pendaftaranId: 1), repo);

    await putuskan(tester, 'KTP', 'Valid');
    await centangSemuaLaluValid(tester);
    expect(find.byType(Konflik409Screen), findsOneWidget);

    await ketuk(tester, find.text('Muat Ulang Data'));
    expect(find.byType(Konflik409Screen), findsNothing);
    expect(find.byType(VerifikasiBerkasScreen), findsOneWidget);
    expect(repo.log, isEmpty);
  });

  testWidgets('Penampil berkas memuat dari memori; tanpa tombol Unduh', (tester) async {
    await pasang(tester, const VerifikasiBerkasScreen(pendaftaranId: 1), MockRepository());
    await ketuk(tester, find.text('KTP').first);
    expect(find.text('Pratinjau KTP tidak tersedia.'), findsOneWidget);
    expect(find.text('Unduh'), findsNothing);
    expect(find.text('CONTOH DOKUMEN'), findsNothing);
  });
}
