import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/models/pendaftar.dart';

/// Bagian thumbnail dokumen (KTP, Ijazah, Transkrip) yang dapat diketuk untuk zoom/verifikasi.
class VerifikasiDokumenSection extends StatelessWidget {
  const VerifikasiDokumenSection({
    super.key,
    required this.pendaftar,
    required this.onTapDokumen,
    this.onLongPressDokumen,
    this.showStatusInline = true,
  });

  final Pendaftar pendaftar;
  final ValueChanged<int> onTapDokumen;
  final ValueChanged<int>? onLongPressDokumen;
  final bool showStatusInline;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text('Dokumen', style: AppTextStyles.title),
            const Spacer(),
            const Icon(
              Icons.search_rounded,
              size: 14,
              color: AppColors.textSecondary,
            ),
            const SizedBox(width: AppSpacing.space4),
            Flexible(
              child: Text(
                'Ketuk dokumen \u2192 Valid / Tolak',
                style: AppTextStyles.micro.copyWith(
                  color: AppColors.textSecondary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.space12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < pendaftar.dokumen.length; i++) ...[
              Expanded(
                child: _DokumenThumbnailCard(
                  dokumen: pendaftar.dokumen[i],
                  namaPendaftar: pendaftar.nama,
                  showStatusInline: showStatusInline,
                  onTap: () => onTapDokumen(i),
                  onLongPress: onLongPressDokumen != null
                      ? () => onLongPressDokumen!(i)
                      : null,
                ),
              ),
              if (i < pendaftar.dokumen.length - 1)
                const SizedBox(width: AppSpacing.space8),
            ],
          ],
        ),
      ],
    );
  }
}

class _DokumenThumbnailCard extends StatelessWidget {
  const _DokumenThumbnailCard({
    required this.dokumen,
    required this.namaPendaftar,
    required this.showStatusInline,
    required this.onTap,
    this.onLongPress,
  });

  final DokumenPendaftar dokumen;
  final String namaPendaftar;
  final bool showStatusInline;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final statusColor = switch (dokumen.status) {
      StatusDokumen.valid => AppColors.success,
      StatusDokumen.ditolak => AppColors.danger,
      StatusDokumen.belum => AppColors.textSecondary,
    };

    final statusPrefix = switch (dokumen.status) {
      StatusDokumen.valid => '\u2713 ',
      StatusDokumen.ditolak => '\u2715 ',
      StatusDokumen.belum => '\u2022 ',
    };

    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 64,
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.space8),
            decoration: BoxDecoration(
              color: AppColors.documentPreview,
              borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
              border: Border.all(color: AppColors.accentBorder, width: 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  dokumen.judulHeader,
                  style: AppTextStyles.micro.copyWith(
                    fontSize: 8,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  namaPendaftar,
                  style: AppTextStyles.micro.copyWith(
                    fontSize: 9,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const Spacer(),
                Container(
                  height: 3,
                  width: 36,
                  decoration: BoxDecoration(
                    color: AppColors.borderStrong,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.space4),
          if (showStatusInline)
            RichText(
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              text: TextSpan(
                style: AppTextStyles.micro.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
                children: [
                  TextSpan(text: '${dokumen.kode} '),
                  TextSpan(
                    text: '$statusPrefix${dokumen.status.label}',
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            )
          else
            Text(
              dokumen.labelRingkas,
              style: AppTextStyles.micro.copyWith(
                color: AppColors.textSecondary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
        ],
      ),
    );
  }
}
