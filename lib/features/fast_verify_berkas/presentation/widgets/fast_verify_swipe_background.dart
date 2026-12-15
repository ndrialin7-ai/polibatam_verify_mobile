import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';

/// Latar kartu Fast Verify saat digeser: hijau ✓ ke kanan, merah ✕ ke kiri (berkas & pembayaran).
class FastVerifySwipeBackground extends StatelessWidget {
  const FastVerifySwipeBackground.valid({super.key})
      : color = AppColors.successBg,
        icon = Icons.check_rounded,
        iconColor = AppColors.success,
        alignment = Alignment.centerLeft;

  const FastVerifySwipeBackground.tolak({super.key})
      : color = AppColors.dangerBg,
        icon = Icons.close_rounded,
        iconColor = AppColors.danger,
        alignment = Alignment.centerRight;

  final Color color;
  final IconData icon;
  final Color iconColor;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space24),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
      ),
      child: Icon(icon, color: iconColor, size: 32),
    );
  }
}
