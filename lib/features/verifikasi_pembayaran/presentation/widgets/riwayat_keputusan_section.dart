import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/models/tagihan_pembayaran.dart';

/// VK1, VK4, VK6 · Bagian Riwayat Keputusan pembayaran (mendukung satu atau beberapa entri).
class RiwayatKeputusanSection extends StatelessWidget {
  const RiwayatKeputusanSection({
    super.key,
    required this.entries,
    this.emptyText = 'Belum ada keputusan pembayaran',
  });

  final List<RiwayatPembayaranEntry> entries;
  final String emptyText;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Riwayat Keputusan', style: AppTextStyles.title),
        const SizedBox(height: AppSpacing.space8),
        if (entries.isEmpty)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 1),
                child: Icon(
                  Icons.schedule_rounded,
                  size: 16,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(width: AppSpacing.space8),
              Expanded(
                child: Text(emptyText, style: AppTextStyles.caption),
              ),
            ],
          )
        else
          for (var i = 0; i < entries.length; i++) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: AppSpacing.space4),
                  child: Icon(
                    Icons.schedule_rounded,
                    size: 16,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(width: AppSpacing.space8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(entries[i].waktu, style: AppTextStyles.caption),
                      const SizedBox(height: AppSpacing.space4),
                      Text(
                        entries[i].deskripsi,
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (i < entries.length - 1) const SizedBox(height: AppSpacing.space12),
          ],
      ],
    );
  }
}
