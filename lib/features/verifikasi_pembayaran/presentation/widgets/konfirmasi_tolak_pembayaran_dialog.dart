import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/pv_button.dart';
import '../../domain/models/tagihan_pembayaran.dart';

/// Dialog Konfirmasi Tolak Pembayaran sebelum status diubah menjadi Ditolak.
class KonfirmasiTolakPembayaranDialog extends StatelessWidget {
  const KonfirmasiTolakPembayaranDialog({
    super.key,
    required this.tagihan,
    required this.alasan,
  });

  final TagihanPembayaran tagihan;
  final List<String> alasan;

  static Future<bool> show(
    BuildContext context, {
    required TagihanPembayaran tagihan,
    required List<String> alasan,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (_) => KonfirmasiTolakPembayaranDialog(
        tagihan: tagihan,
        alasan: alasan,
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final ringkasanAlasan = alasan.join(', ');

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
            const Text('Konfirmasi Tolak', style: AppTextStyles.title),
            const SizedBox(height: AppSpacing.space8),
            Text(
              'Tolak bukti pembayaran ${tagihan.nama} (${tagihan.nominalFormatted})? Alasan: $ringkasanAlasan.',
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
                    label: 'Konfirmasi',
                    variant: PvButtonVariant.danger,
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
