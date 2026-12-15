import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/pv_badge.dart';
import '../../../../core/widgets/pv_card.dart';
import '../../../verifikasi_berkas/domain/models/pendaftar.dart';
import '../../../verifikasi_pembayaran/presentation/widgets/pendaftar_header_card.dart';
import 'fast_verify_swipe_background.dart';

/// FV2, FV3, FV4 · Kartu pendaftar: geser kanan (Valid) atau kiri (Tolak).
/// Tata letak sama dengan kartu Fast Verify Pembayaran (HM-29): header identitas, badge, kartu data, berkas.
class PendaftarSwipeCard extends StatelessWidget {
  const PendaftarSwipeCard({
    super.key,
    required this.pendaftar,
    required this.activeDocIndex,
    required this.onSwipeRight,
    required this.onSwipeLeft,
    required this.onTapDokumen,
    this.enabled = true,
  });

  final Pendaftar pendaftar;
  final int activeDocIndex;
  final VoidCallback onSwipeRight;
  final VoidCallback onSwipeLeft;
  final ValueChanged<int> onTapDokumen;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final berkasVariant = switch (pendaftar.statusBerkas) {
      StatusBerkas.masukKuota => PvBadgeVariant.approved,
      StatusBerkas.perluRevisi => PvBadgeVariant.rejected,
      StatusBerkas.diajukan => PvBadgeVariant.pending,
      StatusBerkas.lainnya => PvBadgeVariant.neutral,
    };

    return Dismissible(
      key: ValueKey('${pendaftar.noPendaftaran}-$activeDocIndex'),
      direction: enabled ? DismissDirection.horizontal : DismissDirection.none,
      confirmDismiss: (direction) async {
        direction == DismissDirection.startToEnd ? onSwipeRight() : onSwipeLeft();
        return false; // kartu tetap; layar memuat dokumen/pendaftar berikutnya
      },
      background: const FastVerifySwipeBackground.valid(),
      secondaryBackground: const FastVerifySwipeBackground.tolak(),
      child: PvCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PendaftarHeaderCard(
              nama: pendaftar.nama,
              subtitle: 'No. Pendaftaran ${pendaftar.noPendaftaran} \u00b7 ${pendaftar.peminatan}',
            ),
            const SizedBox(height: AppSpacing.space12),
            Align(
              alignment: Alignment.centerLeft,
              child: PvBadge(label: pendaftar.statusBerkas.label, variant: berkasVariant, compact: true),
            ),
            const SizedBox(height: AppSpacing.space12),
            PvInfoCard(
              title: 'Data Pendaftar',
              items: [
                PvKeyValueItem(label: 'Nama sesuai KTP', value: pendaftar.nama),
                PvKeyValueItem(label: 'NIK', value: pendaftar.nik),
                PvKeyValueItem(label: 'Peminatan', value: pendaftar.peminatan),
                PvKeyValueItem(
                  label: 'NPD terbit / kuota min.',
                  value: '${pendaftar.npdTerbit} / ${pendaftar.kuotaMinimum}',
                  valueColor: pendaftar.npdTerbit >= pendaftar.kuotaMinimum ? AppColors.success : null,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.space12),
            Row(
              children: [
                Text(
                  'Dokumen ${activeDocIndex + 1} dari ${pendaftar.dokumen.length}',
                  style: AppTextStyles.subheading,
                ),
                const SizedBox(width: AppSpacing.space8),
                // Sama dengan BuktiTransferSection: petunjuk mengecil agar tidak meluap di layar sempit.
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.search_rounded, size: 13, color: AppColors.textSecondary),
                          const SizedBox(width: AppSpacing.space4),
                          Text(
                            'Ketuk untuk perbesar',
                            maxLines: 1,
                            softWrap: false,
                            style: AppTextStyles.micro.copyWith(fontSize: 10.5, color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.space8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < pendaftar.dokumen.length; i++) ...[
                  Expanded(
                    child: _FastVerifyDocThumbnail(
                      dokumen: pendaftar.dokumen[i],
                      namaPendaftar: pendaftar.nama,
                      isActive: i == activeDocIndex,
                      onTap: () => onTapDokumen(i),
                    ),
                  ),
                  if (i < pendaftar.dokumen.length - 1) const SizedBox(width: AppSpacing.space8),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FastVerifyDocThumbnail extends StatelessWidget {
  const _FastVerifyDocThumbnail({
    required this.dokumen,
    required this.namaPendaftar,
    required this.isActive,
    required this.onTap,
  });

  final DokumenPendaftar dokumen;
  final String namaPendaftar;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bgColor =
        isActive ? AppColors.documentPreview : AppColors.surfaceSubtle;
    final borderColor = isActive ? AppColors.primary : AppColors.border;

    final statusColor = switch (dokumen.status) {
      StatusDokumen.valid => AppColors.success,
      StatusDokumen.ditolak => AppColors.danger,
      StatusDokumen.belum => AppColors.textSecondary,
    };
    final statusSuffix = switch (dokumen.status) {
      StatusDokumen.valid => ' \u2713',
      StatusDokumen.ditolak => ' \u2715',
      StatusDokumen.belum => '',
    };

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 64,
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.space8),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
              border: Border.all(
                color: borderColor,
                width: isActive ? 1.5 : 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  dokumen.judulHeader,
                  style: AppTextStyles.micro.copyWith(
                    fontSize: 8,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpacing.space4),
                Text(
                  namaPendaftar,
                  style: AppTextStyles.micro.copyWith(
                    fontSize: 9,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const Spacer(),
                Container(
                  height: 3,
                  width: 36,
                  decoration: BoxDecoration(
                    color: AppColors.borderStrong,
                    borderRadius: BorderRadius.circular(AppSpacing.space4),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.space4),
          RichText(
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            text: TextSpan(
              style: AppTextStyles.micro.copyWith(
                color: isActive ? AppColors.textPrimary : AppColors.textSecondary,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
              ),
              children: [
                TextSpan(text: dokumen.kode),
                if (statusSuffix.isNotEmpty)
                  TextSpan(
                    text: statusSuffix,
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
