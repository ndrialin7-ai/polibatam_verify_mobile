import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:polibatam_verify_mobile/core/theme/app_theme.dart';
import 'package:polibatam_verify_mobile/core/widgets/pv_search_field.dart';
import 'package:polibatam_verify_mobile/features/pendaftaran/presentation/screens/pendaftaran_screen.dart';

void main() {
  Future<void> pumpPendaftaran(
    WidgetTester tester, {
    required PendaftaranPreviewVariant variant,
    String initialQuery = '',
    PendaftaranStatusFilter initialStatus = PendaftaranStatusFilter.semua,
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: PendaftaranScreen(
          key: ValueKey('${variant.name}-$initialQuery-${initialStatus.name}'),
          previewVariant: variant,
          initialQuery: initialQuery,
          initialStatus: initialStatus,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('P4 combines search, status, and peminatan filters', (
    WidgetTester tester,
  ) async {
    await pumpPendaftaran(
      tester,
      variant: PendaftaranPreviewVariant.peminatanFilter,
    );

    expect(find.byType(PvSearchField), findsOneWidget);
    expect(find.text('Cari nama atau pendaftaran'), findsOneWidget);

    await tester.tap(find.text('Peminatan: Semua'));
    await tester.pumpAndSettle();

    for (final label in [
      'Semua Peminatan',
      'Data Science',
      'Cyber Security',
      'Web Development',
      'UI/UX Design',
      'Internet of Things',
    ]) {
      expect(find.text(label), findsWidgets);
    }

    await tester.tap(find.text('Data Science').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Fadli');
    await tester.pumpAndSettle();
    expect(find.text('Fadli Nugraha'), findsOneWidget);

    await tester.tap(find.text('Status: Semua'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Diterima').last);
    await tester.pumpAndSettle();

    expect(find.text('Status: Diterima'), findsOneWidget);
    expect(find.text('Peminatan: Data Science'), findsOneWidget);
    expect(find.text('Fadli Nugraha'), findsNothing);

    await tester.tap(find.text('Status: Diterima'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Menunggu Verifikasi').last);
    await tester.pumpAndSettle();

    expect(find.text('Status: Menunggu Verifikasi'), findsOneWidget);
    expect(find.text('Peminatan: Data Science'), findsOneWidget);
    expect(find.text('Fadli Nugraha'), findsOneWidget);
  });

  testWidgets('P3 empty state and P5 status preset remain functional', (
    WidgetTester tester,
  ) async {
    await pumpPendaftaran(
      tester,
      variant: PendaftaranPreviewVariant.standard,
      initialQuery: 'xyz123',
      initialStatus: PendaftaranStatusFilter.perluRevisi,
    );
    expect(find.text('Tidak ada pendaftar ditemukan'), findsOneWidget);

    await pumpPendaftaran(
      tester,
      variant: PendaftaranPreviewVariant.standard,
      initialStatus: PendaftaranStatusFilter.diajukanBaru,
    );
    expect(find.text('Andi Pratama'), findsOneWidget);
    expect(find.text('Bella Safitri'), findsOneWidget);
    expect(find.text('Chandra Wijaya'), findsNothing);
  });
}
