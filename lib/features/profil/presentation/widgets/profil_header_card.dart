import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/pv_card.dart';

/// R1 · Kartu header profil dengan avatar lingkaran biru muda, nama, dan subteks peran.
class ProfilHeaderCard extends StatelessWidget {
  const ProfilHeaderCard({
    super.key,
    required this.nama,
    required this.subteks,
    this.onTap,
  });

  final String nama;
  final String subteks;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return PvCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space20,
        vertical: AppSpacing.space24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: AppSpacing.space64,
            height: AppSpacing.space64,
            decoration: const BoxDecoration(
              color: AppColors.primaryTint,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.person_outline_rounded,
              size: 28,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.space16),
          Text(
            nama,
            style: AppTextStyles.headingMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.space4),
          Text(
            subteks,
            style: AppTextStyles.caption,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
