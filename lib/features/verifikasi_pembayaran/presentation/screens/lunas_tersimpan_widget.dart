import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';

/// HM-28 (VK4 & VK6) · Widget toast/badge konfirmasi Lunas tersimpan.
class LunasTersimpanWidget extends StatelessWidget {
  const LunasTersimpanWidget({
    super.key,
    required this.message,
  });

  final String message;

  /// Menampilkan [LunasTersimpanWidget] sebagai floating SnackBar.
  static void showSnackbar(BuildContext context, {required String message}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: AppColors.successBg,
          behavior: SnackBarBehavior.floating,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
            side: const BorderSide(color: AppColors.successBorder, width: 1),
          ),
          content: Row(
            children: [
              const Icon(
                Icons.check_rounded,
                size: 16,
                color: AppColors.success,
              ),
              const SizedBox(width: AppSpacing.space8),
              Expanded(
                child: Text(
                  message,
                  style: AppTextStyles.labelCompact.copyWith(
                    color: AppColors.success,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space12,
        vertical: AppSpacing.space8,
      ),
      decoration: BoxDecoration(
        color: AppColors.successBg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
        border: Border.all(color: AppColors.successBorder, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.check_rounded,
            size: 16,
            color: AppColors.success,
          ),
          const SizedBox(width: AppSpacing.space8),
          Flexible(
            child: Text(
              message,
              style: AppTextStyles.labelCompact.copyWith(
                color: AppColors.success,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
