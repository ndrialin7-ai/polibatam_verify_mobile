import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/pv_badge.dart';
import '../../../../core/widgets/pv_card.dart';
import '../../domain/models/pendaftar.dart';

/// Baris 2 kartu ringkas: status berkas dan kuota peminatan.
class VerifikasiStatusKuotaRow extends StatelessWidget {
  const VerifikasiStatusKuotaRow({
    super.key,
    required this.pendaftar,
  });

  final Pendaftar pendaftar;

  @override
  Widget build(BuildContext context) {
    final berkasVariant = switch (pendaftar.statusBerkas) {
      StatusBerkas.valid => PvBadgeVariant.approved,
      StatusBerkas.perluRevisi => PvBadgeVariant.rejected,
      StatusBerkas.diajukan =>
        pendaftar.statusKuota == StatusKuota.daftarTunggu
            ? PvBadgeVariant.neutral
            : PvBadgeVariant.pending,
    };

    final kuotaVariant = switch (pendaftar.statusKuota) {
      StatusKuota.tersedia => PvBadgeVariant.pending,
      StatusKuota.masuk => PvBadgeVariant.pending,
      StatusKuota.belumDitempatkan => PvBadgeVariant.pending,
      StatusKuota.daftarTunggu => PvBadgeVariant.neutral,
    };

    final kuotaLabel = switch (pendaftar.statusKuota) {
      StatusKuota.daftarTunggu => 'Daftar Tunggu',
      StatusKuota.belumDitempatkan => 'Belum ditempatkan',
      StatusKuota.masuk => 'Masuk',
      StatusKuota.tersedia =>
        pendaftar.kuotaLabel.isNotEmpty ? pendaftar.kuotaLabel : 'Sisa 12',
    };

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
                const Text('Kuota peminatan', style: AppTextStyles.caption),
                const SizedBox(height: AppSpacing.space8),
                PvBadge(
                  label: kuotaLabel,
                  variant: kuotaVariant,
                  compact: true,
                  maxLines: 2,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
