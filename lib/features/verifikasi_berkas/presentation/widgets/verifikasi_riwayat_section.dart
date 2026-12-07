import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/models/pendaftar.dart';

/// Bagian Riwayat Keputusan pada halaman Verifikasi Berkas.
class VerifikasiRiwayatSection extends StatelessWidget {
  const VerifikasiRiwayatSection({
    super.key,
    required this.pendaftar,
  });

  final Pendaftar pendaftar;

  @override
  Widget build(BuildContext context) {
    final isSelesai = pendaftar.statusBerkas != StatusBerkas.diajukan;
    const defaultWaktu = 'Rina Lestari \u00b7 18 Nov 2026 10:42';
    final defaultDeskripsi = pendaftar.statusBerkas == StatusBerkas.perluRevisi
        ? 'Berkas Perlu Revisi'
        : 'Berkas Valid (${pendaftar.jumlahDokumenValid}/${pendaftar.dokumen.length} dokumen) \u00b7 Masuk Kuota';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Riwayat Keputusan', style: AppTextStyles.title),
        const SizedBox(height: AppSpacing.space8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(top: AppSpacing.space4),
              child: Icon(
                Icons.schedule_rounded,
                size: 16,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(width: AppSpacing.space8),
            Expanded(
              child: isSelesai
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          pendaftar.riwayatWaktu ?? defaultWaktu,
                          style: AppTextStyles.caption,
                        ),
                        const SizedBox(height: AppSpacing.space4),
                        Text(
                          pendaftar.riwayatDeskripsi ?? defaultDeskripsi,
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    )
                  : Text(
                      '${pendaftar.jumlahDokumenDiputuskan} dari ${pendaftar.dokumen.length} dokumen diputuskan',
                      style: AppTextStyles.caption,
                    ),
            ),
          ],
        ),
      ],
    );
  }
}
