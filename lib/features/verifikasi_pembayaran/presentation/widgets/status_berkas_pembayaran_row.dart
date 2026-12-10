import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/pv_badge.dart';
import '../../../../core/widgets/pv_card.dart';
import '../../domain/models/tagihan_pembayaran.dart';

/// VK1, VK4, VK5, VK6 · Baris dua kartu status: Berkas dan Pembayaran.
class StatusBerkasPembayaranRow extends StatelessWidget {
  const StatusBerkasPembayaranRow({
    super.key,
    required this.tagihan,
  });

  final TagihanPembayaran tagihan;

  @override
  Widget build(BuildContext context) {
    final berkasVariant = switch (tagihan.statusBerkas) {
      StatusBerkasPembayaran.valid => PvBadgeVariant.approved,
      StatusBerkasPembayaran.menungguVerifikasi => PvBadgeVariant.pending,
    };

    final pembayaranVariant = switch (tagihan.statusPembayaran) {
      StatusPembayaran.lunas => PvBadgeVariant.approved,
      StatusPembayaran.menungguVerifikasi => PvBadgeVariant.pending,
      StatusPembayaran.belumBayar => PvBadgeVariant.neutral,
      StatusPembayaran.ditolak => PvBadgeVariant.rejected,
    };

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: PvCard(
              padding: const EdgeInsets.all(AppSpacing.space12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Berkas', style: AppTextStyles.caption),
                  const SizedBox(height: AppSpacing.space8),
                  PvBadge(
                    label: tagihan.statusBerkas.label,
                    variant: berkasVariant,
                    compact: true,
                    maxLines: 2,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.space12),
          Expanded(
            child: PvCard(
              padding: const EdgeInsets.all(AppSpacing.space12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Pembayaran', style: AppTextStyles.caption),
                  const SizedBox(height: AppSpacing.space8),
                  PvBadge(
                    label: tagihan.statusPembayaran.label,
                    variant: pembayaranVariant,
                    compact: true,
                    maxLines: 2,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
