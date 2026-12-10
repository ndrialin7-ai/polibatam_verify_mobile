import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/models/pendaftar.dart';

/// Banner setelah verifikasi selesai: Berkas Valid · Masuk Kuota (tanpa Daftar Tunggu, K-42).
class VerifikasiKuotaBanner extends StatelessWidget {
  const VerifikasiKuotaBanner({
    super.key,
    required this.pendaftar,
  });

  final Pendaftar pendaftar;

  @override
  Widget build(BuildContext context) {
    if (pendaftar.statusBerkas != StatusBerkas.masukKuota) return const SizedBox.shrink();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.space12),
      decoration: BoxDecoration(
        color: AppColors.warningBg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
        border: Border.all(color: AppColors.warningBorder, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Berkas Valid · Masuk Kuota',
            style: AppTextStyles.labelCompact.copyWith(color: AppColors.warning),
          ),
          const SizedBox(height: AppSpacing.space4),
          Text(
            'Peserta diminta melunasi tagihan formulir. NPD terbit setelah pembayaran diverifikasi.',
            style: AppTextStyles.caption.copyWith(color: AppColors.warning),
          ),
        ],
      ),
    );
  }
}
