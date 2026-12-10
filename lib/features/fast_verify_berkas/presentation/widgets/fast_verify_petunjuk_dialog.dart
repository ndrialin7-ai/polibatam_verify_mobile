import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/pv_button.dart';

/// FV1 · Dialog panduan penggunaan Fast Verify yang tampil pertama kali masuk.
class FastVerifyPetunjukDialog extends StatelessWidget {
  const FastVerifyPetunjukDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const FastVerifyPetunjukDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
      ),
      insetPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.space24),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Cara Memakai Fast Verify',
              style: AppTextStyles.title,
            ),
            const SizedBox(height: AppSpacing.space16),
            const _PetunjukItem(
              judul: 'Geser kanan',
              deskripsi: 'Centang semua kriteria, lalu tandai Valid',
            ),
            const SizedBox(height: AppSpacing.space12),
            const _PetunjukItem(
              judul: 'Geser kiri',
              deskripsi: 'Tolak dokumen, pilih alasan kriteria',
            ),
            const SizedBox(height: AppSpacing.space12),
            const _PetunjukItem(
              judul: 'Ketuk dokumen',
              deskripsi: 'Perbesar untuk dibaca',
            ),
            const SizedBox(height: AppSpacing.space16),
            const Text(
              'Kartu berisi satu dokumen. Setelah semua dokumen pendaftar diputuskan, muncul ringkasan untuk Selesaikan & lanjut. Keputusan langsung tersimpan dan tercatat di audit.',
              style: AppTextStyles.caption,
            ),
            const SizedBox(height: AppSpacing.space20),
            PvButton(
              label: 'Mulai',
              variant: PvButtonVariant.primary,
              size: PvButtonSize.medium,
              isFullWidth: true,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}

class _PetunjukItem extends StatelessWidget {
  const _PetunjukItem({
    required this.judul,
    required this.deskripsi,
  });

  final String judul;
  final String deskripsi;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          judul,
          style: AppTextStyles.labelCompact.copyWith(
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: AppSpacing.space4),
        Text(
          deskripsi,
          style: AppTextStyles.caption,
        ),
      ],
    );
  }
}
