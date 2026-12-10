import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/pv_badge.dart';
import '../../../../core/widgets/pv_card.dart';
import '../../domain/models/pendaftar.dart';

/// Baris 2 kartu ringkas: status berkas dan kuota minimum peminatan (K-42).
class VerifikasiStatusKuotaRow extends StatelessWidget {
  const VerifikasiStatusKuotaRow({
    super.key,
    required this.pendaftar,
  });

  final Pendaftar pendaftar;

  @override
  Widget build(BuildContext context) {
    final berkasVariant = switch (pendaftar.statusBerkas) {
      StatusBerkas.masukKuota => PvBadgeVariant.approved,
      StatusBerkas.perluRevisi => PvBadgeVariant.rejected,
      StatusBerkas.diajukan => PvBadgeVariant.pending,
      StatusBerkas.lainnya => PvBadgeVariant.neutral,
    };

    // K-42: tanpa kuota maksimum; tampilkan NPD Terbit terhadap kuota minimum (BR-75).
    final minimumTercapai = pendaftar.npdTerbit >= pendaftar.kuotaMinimum;

    return Row(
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
                  label: pendaftar.statusBerkas.label,
                  variant: berkasVariant,
                  compact: true,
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
                const Text('NPD terbit / kuota min.', style: AppTextStyles.caption),
                const SizedBox(height: AppSpacing.space8),
                PvBadge(
                  label: '${pendaftar.npdTerbit} / ${pendaftar.kuotaMinimum}',
                  variant: minimumTercapai ? PvBadgeVariant.approved : PvBadgeVariant.pending,
                  compact: true,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
