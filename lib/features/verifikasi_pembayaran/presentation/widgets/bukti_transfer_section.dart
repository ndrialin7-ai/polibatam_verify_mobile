import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/pv_card.dart';

/// VK1–VK6 · Bagian pratinjau thumbnail Bukti Transfer yang dapat diketuk untuk zoom.
class BuktiTransferSection extends StatelessWidget {
  const BuktiTransferSection({
    super.key,
    required this.nominalLabel,
    required this.onTap,
  });

  final String nominalLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text('Bukti Transfer', style: AppTextStyles.subheading),
            const SizedBox(width: AppSpacing.space8),
            Expanded(
              child: Align(
                alignment: Alignment.centerRight,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.search_rounded,
                        size: 13,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: AppSpacing.space4),
                      Text(
                        'Ketuk untuk perbesar',
                        maxLines: 1,
                        softWrap: false,
                        style: AppTextStyles.micro.copyWith(
                          fontSize: 10.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.space8),
        PvCard(
          onTap: onTap,
          padding: const EdgeInsets.all(AppSpacing.space12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'BUKTI TRANSFER',
                style: AppTextStyles.micro.copyWith(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.space4),
              Text(
                nominalLabel,
                style: AppTextStyles.title,
              ),
              const SizedBox(height: AppSpacing.space8),
              Container(
                height: 3,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.borderStrong,
                  borderRadius: BorderRadius.circular(AppSpacing.space4),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
