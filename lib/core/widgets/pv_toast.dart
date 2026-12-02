import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

enum PvToastType { success, info, error }

/// Notifikasi singkat (floating SnackBar) untuk umpan balik setiap interaksi.
abstract final class PvToast {
  static void show(
    BuildContext context,
    String message, {
    PvToastType type = PvToastType.success,
  }) {
    final (bg, border, fg, icon) = switch (type) {
      PvToastType.success => (
          AppColors.successBg,
          AppColors.successBorder,
          AppColors.success,
          Icons.check_rounded,
        ),
      PvToastType.info => (
          AppColors.primaryTint,
          AppColors.accentBorder,
          AppColors.primary,
          Icons.info_outline_rounded,
        ),
      PvToastType.error => (
          AppColors.dangerBg,
          AppColors.dangerBorder,
          AppColors.danger,
          Icons.error_outline_rounded,
        ),
    };
    final media = MediaQuery.of(context);
    // Toast diangkat ke area atas agar tidak menutupi tombol aksi di bawah layar.
    final bottom = (media.size.height -
            media.padding.top -
            media.viewInsets.bottom -
            160)
        .clamp(AppSpacing.space16, double.infinity);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: bg,
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.fromLTRB(
            AppSpacing.space16,
            0,
            AppSpacing.space16,
            bottom,
          ),
          elevation: 0,
          duration: const Duration(seconds: 2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
            side: BorderSide(color: border, width: 1),
          ),
          content: Row(
            children: [
              Icon(icon, size: 16, color: fg),
              const SizedBox(width: AppSpacing.space8),
              Expanded(
                child: Text(
                  message,
                  style: AppTextStyles.labelCompact.copyWith(color: fg),
                ),
              ),
            ],
          ),
        ),
      );
  }
}
