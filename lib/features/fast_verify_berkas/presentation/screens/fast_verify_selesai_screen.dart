import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/pv_app_bar.dart';
import '../../../../core/widgets/pv_button.dart';

/// FV9 · Layar selesai setelah seluruh antrean Fast Verify diperiksa.
class FastVerifySelesaiScreen extends StatelessWidget {
  const FastVerifySelesaiScreen({
    super.key,
    required this.validCount,
    required this.perluRevisiCount,
    this.onKembaliDashboard,
    this.onLihatPendaftaran,
    this.ringkasan,
  });

  final int validCount;
  final int perluRevisiCount;
  final String? ringkasan;
  final VoidCallback? onKembaliDashboard;
  final VoidCallback? onLihatPendaftaran;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const PvAppBar(title: 'Fast Verify'),
      body: SafeArea(
        top: false,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.space24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: AppSpacing.space64,
                  height: AppSpacing.space64,
                  decoration: BoxDecoration(
                    color: AppColors.successBg,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
                    border: Border.all(
                      color: AppColors.successBorder,
                      width: 1,
                    ),
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    size: 28,
                    color: AppColors.success,
                  ),
                ),
                const SizedBox(height: AppSpacing.space20),
                const Text(
                  'Semua pendaftar menunggu sudah diperiksa',
                  style: AppTextStyles.title,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.space8),
                Text(
                  ringkasan ??
                      'Sesi ini: $validCount Valid \u00b7 $perluRevisiCount Perlu Revisi',
                  style: AppTextStyles.bodyMuted,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.space24),
                PvButton(
                  label: 'Kembali ke Dashboard',
                  variant: PvButtonVariant.primary,
                  size: PvButtonSize.large,
                  isFullWidth: true,
                  onPressed: onKembaliDashboard ??
                      () => Navigator.of(context)
                          .popUntil((route) => route.isFirst),
                ),
                const SizedBox(height: AppSpacing.space12),
                PvButton(
                  label: 'Lihat Daftar Pendaftaran',
                  variant: PvButtonVariant.secondary,
                  size: PvButtonSize.large,
                  isFullWidth: true,
                  onPressed: onLihatPendaftaran ??
                      () => Navigator.of(context).maybePop(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
