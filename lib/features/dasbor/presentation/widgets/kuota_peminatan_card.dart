import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/pv_card.dart';

/// Model data ringkas jumlah pendaftar dan kuota untuk tiap peminatan.
class KuotaPeminatanItem {
  const KuotaPeminatanItem({
    required this.nama,
    required this.pendaftar,
    required this.kuota,
  });

  final String nama;
  final int pendaftar;
  final int kuota;

  bool get isPenuh => pendaftar >= kuota;

  int get sisaKuota => isPenuh ? 0 : kuota - pendaftar;

  double get progress =>
      kuota <= 0 ? 0 : (pendaftar / kuota).clamp(0.0, 1.0).toDouble();

  String get statusLabel =>
      isPenuh ? 'Kuota penuh \u00b7 Daftar Tunggu aktif' : 'Sisa kuota $sisaKuota';
}

/// D1 · Kartu Pendaftar & Kuota per Peminatan dengan progress bar per jurusan.
class KuotaPeminatanCard extends StatelessWidget {
  const KuotaPeminatanCard({
    super.key,
    this.items = defaultItems,
  });

  static const List<KuotaPeminatanItem> defaultItems = [
    KuotaPeminatanItem(
      nama: 'Rekayasa Perangkat Lunak',
      pendaftar: 42,
      kuota: 25,
    ),
    KuotaPeminatanItem(
      nama: 'Rekayasa Multimedia',
      pendaftar: 35,
      kuota: 25,
    ),
    KuotaPeminatanItem(
      nama: 'Akuntansi',
      pendaftar: 29,
      kuota: 30,
    ),
    KuotaPeminatanItem(
      nama: 'Administrasi Bisnis',
      pendaftar: 22,
      kuota: 30,
    ),
  ];

  final List<KuotaPeminatanItem> items;

  @override
  Widget build(BuildContext context) {
    return PvCard(
      padding: const EdgeInsets.all(AppSpacing.space16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Pendaftar & Kuota per Peminatan',
            style: AppTextStyles.labelCompact,
          ),
          const SizedBox(height: AppSpacing.space8),
          const Text(
            'Verifikasi tetap berjalan; pendaftar di luar kuota masuk Daftar Tunggu sesuai urutan.',
            style: AppTextStyles.caption,
          ),
          const SizedBox(height: AppSpacing.space16),
          for (var i = 0; i < items.length; i++) ...[
            _KuotaPeminatanRow(item: items[i]),
            if (i < items.length - 1) const SizedBox(height: AppSpacing.space12),
          ],
        ],
      ),
    );
  }
}

class _KuotaPeminatanRow extends StatelessWidget {
  const _KuotaPeminatanRow({required this.item});

  final KuotaPeminatanItem item;

  @override
  Widget build(BuildContext context) {
    final barColor = item.isPenuh ? AppColors.primary : AppColors.warning;
    final statusColor = item.isPenuh ? AppColors.success : AppColors.warning;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Expanded(
              child: Text(
                item.nama,
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: AppSpacing.space8),
            Text(
              '${item.pendaftar} pendaftar \u00b7 kuota ${item.kuota}',
              style: AppTextStyles.caption,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.space8),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: item.progress,
            minHeight: 6,
            backgroundColor: AppColors.divider,
            valueColor: AlwaysStoppedAnimation<Color>(barColor),
          ),
        ),
        const SizedBox(height: AppSpacing.space4),
        Text(
          item.statusLabel,
          style: AppTextStyles.caption.copyWith(
            color: statusColor,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
