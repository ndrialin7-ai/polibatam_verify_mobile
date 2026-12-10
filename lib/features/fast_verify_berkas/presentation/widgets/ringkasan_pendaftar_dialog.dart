import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/pv_button.dart';
import '../../../verifikasi_berkas/domain/models/pendaftar.dart';

/// FV10 & FV11 · Dialog konfirmasi ringkasan keputusan semua dokumen satu pendaftar.
class RingkasanPendaftarDialog extends StatelessWidget {
  const RingkasanPendaftarDialog({
    super.key,
    required this.pendaftar,
  });

  final Pendaftar pendaftar;

  static Future<bool> show(BuildContext context, Pendaftar pendaftar) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => RingkasanPendaftarDialog(pendaftar: pendaftar),
    );
    return result ?? false;
  }

  String _buildSummaryText() {
    final ringkasanDok = pendaftar.dokumen
        .map((doc) => '${doc.kode} ${doc.status.label}')
        .join(' \u00b7 ');

    if (pendaftar.adaDokumenDitolak) {
      return '$ringkasanDok \u2192 berkas Perlu Revisi. Selesaikan dan lanjut?';
    }
    return '$ringkasanDok \u2192 berkas Masuk Kuota. Selesaikan dan lanjut ke pendaftar berikutnya?';
  }

  @override
  Widget build(BuildContext context) {
    final adaTolak = pendaftar.adaDokumenDitolak;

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
              'Ringkasan pendaftar',
              style: AppTextStyles.title,
            ),
            const SizedBox(height: AppSpacing.space8),
            Text(
              _buildSummaryText(),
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
                    label: 'Selesaikan & lanjut',
                    variant: adaTolak
                        ? PvButtonVariant.danger
                        : PvButtonVariant.primary,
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
