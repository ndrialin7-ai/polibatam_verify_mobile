import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/pv_button.dart';

/// FV1 · Dialog panduan Fast Verify yang tampil saat masuk; isi sesuai peran (berkas / pembayaran).
class FastVerifyPetunjukDialog extends StatelessWidget {
  const FastVerifyPetunjukDialog({super.key, this.pembayaran = false});

  /// `true` untuk Admin Keuangan (Fast Verify Pembayaran).
  final bool pembayaran;

  static Future<void> show(BuildContext context, {bool pembayaran = false}) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => FastVerifyPetunjukDialog(pembayaran: pembayaran),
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
            _PetunjukItem(
              judul: 'Geser kanan',
              deskripsi: pembayaran
                  ? 'Periksa nominal, lalu konfirmasi Lunas'
                  : 'Centang semua kriteria, lalu tandai Valid',
            ),
            const SizedBox(height: AppSpacing.space12),
            _PetunjukItem(
              judul: 'Geser kiri',
              deskripsi: pembayaran ? 'Tolak pembayaran, pilih alasan' : 'Tolak dokumen, pilih alasan kriteria',
            ),
            const SizedBox(height: AppSpacing.space12),
            _PetunjukItem(
              judul: pembayaran ? 'Ketuk bukti transfer' : 'Ketuk dokumen',
              deskripsi: pembayaran ? 'Perbesar untuk dicocokkan dengan mutasi rekening' : 'Perbesar untuk dibaca',
            ),
            const SizedBox(height: AppSpacing.space16),
            Text(
              pembayaran
                  ? 'Kartu berisi satu tagihan yang berkasnya sudah Masuk Kuota. Keputusan langsung tersimpan dan tercatat di audit.'
                  : 'Kartu berisi satu dokumen. Setelah semua dokumen pendaftar diputuskan, muncul ringkasan untuk Selesaikan & lanjut. Keputusan langsung tersimpan dan tercatat di audit.',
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
