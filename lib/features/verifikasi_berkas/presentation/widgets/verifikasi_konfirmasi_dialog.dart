import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/pv_button.dart';
import '../../domain/models/pendaftar.dart';

/// V3 · Dialog Konfirmasi Selesaikan Verifikasi menggunakan showDialog.
class VerifikasiKonfirmasiDialog extends StatelessWidget {
  const VerifikasiKonfirmasiDialog({
    super.key,
    required this.pendaftar,
  });

  final Pendaftar pendaftar;

  static Future<bool> show(BuildContext context, Pendaftar pendaftar) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (_) => VerifikasiKonfirmasiDialog(pendaftar: pendaftar),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final total = pendaftar.dokumen.length;
    final validCount = pendaftar.jumlahDokumenValid == 0
        ? total
        : pendaftar.jumlahDokumenValid;
    final daftarDokumen = pendaftar.dokumen.map((d) => d.kode).join(', ');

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
              'Selesaikan Verifikasi',
              style: AppTextStyles.title,
            ),
            const SizedBox(height: AppSpacing.space8),
            Text(
              'Hasil: $daftarDokumen \u2014 $validCount/$total Valid \u2192 status berkas Valid. Keputusan dicatat pada riwayat.',
              style: AppTextStyles.bodyMuted,
            ),
            const SizedBox(height: AppSpacing.space20),
            Row(
              children: [
                Expanded(
                  child: PvButton(
                    label: 'Batal',
                    variant: PvButtonVariant.secondary,
                    size: PvButtonSize.medium,
                    onPressed: () => Navigator.of(context).pop(false),
                  ),
                ),
                const SizedBox(width: AppSpacing.space12),
                Expanded(
                  child: PvButton(
                    label: 'Selesaikan',
                    variant: PvButtonVariant.primary,
                    size: PvButtonSize.medium,
                    onPressed: () => Navigator.of(context).pop(true),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
