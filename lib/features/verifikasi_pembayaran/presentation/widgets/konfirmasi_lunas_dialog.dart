import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/pv_button.dart';
import '../../domain/models/tagihan_pembayaran.dart';

/// VK3 · Dialog Konfirmasi Tandai Lunas.
class KonfirmasiLunasDialog extends StatelessWidget {
  const KonfirmasiLunasDialog({
    super.key,
    required this.tagihan,
  });

  final TagihanPembayaran tagihan;

  static Future<bool> show(
    BuildContext context,
    TagihanPembayaran tagihan,
  ) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (_) => KonfirmasiLunasDialog(tagihan: tagihan),
    );
    return result ?? false;
  }

  String _buildMessage() {
    if (tagihan.isSemester2) {
      return 'Tandai Lunas tagihan Semester 2 ${tagihan.nama} (${tagihan.nominalFormatted})? Status semester diperbarui menjadi aktif.';
    }
    if (tagihan.jenisTagihan == JenisTagihan.semester) {
      return 'Tandai Lunas tagihan Semester 1 ${tagihan.nama} (${tagihan.nominalFormatted})? NPD ${tagihan.npdKandidat} akan terbit.';
    }
    return 'Tandai Lunas tagihan formulir ${tagihan.nama} (${tagihan.nominalFormatted})? NPD ${tagihan.npdKandidat} terbit dan tagihan Semester 1 diterbitkan.';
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
              'Konfirmasi Tandai Lunas',
              style: AppTextStyles.title,
            ),
            const SizedBox(height: AppSpacing.space8),
            Text(
              _buildMessage(),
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
