import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/pv_card.dart';

/// Model baris ringkas pembayaran terverifikasi terbaru pada Dashboard.
class PembayaranTerverifikasiItem {
  const PembayaranTerverifikasiItem({
    required this.judul,
    required this.subjudul,
    this.onTap,
  });

  final String judul;
  final String subjudul;
  final VoidCallback? onTap;
}

/// D2 · Kartu daftar pembayaran terverifikasi terbaru dengan titik indikator biru.
class PembayaranTerverifikasiList extends StatelessWidget {
  const PembayaranTerverifikasiList({
    super.key,
    this.items = defaultItems,
  });

  static const List<PembayaranTerverifikasiItem> defaultItems = [
    PembayaranTerverifikasiItem(
      judul: 'Andi Pratama \u00b7 Biaya formulir \u00b7 Rp 350.284',
      subjudul: 'Rekayasa Perangkat Lunak \u00b7 19 Nov 09:15',
    ),
    PembayaranTerverifikasiItem(
      judul: 'Chandra Wijaya \u00b7 Biaya formulir \u00b7 Rp 350.117',
      subjudul: 'Akuntansi \u00b7 18 Nov 16:20',
    ),
    PembayaranTerverifikasiItem(
      judul: 'Gita Permata \u00b7 Semester 2 \u00b7 Rp 1.500.000',
      subjudul: 'Akuntansi \u00b7 18 Nov 11:05',
    ),
  ];

  final List<PembayaranTerverifikasiItem> items;

  @override
  Widget build(BuildContext context) {
    return PvCard(
      padding: const EdgeInsets.all(AppSpacing.space16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Pembayaran Terverifikasi Terbaru',
            style: AppTextStyles.labelCompact,
          ),
          const SizedBox(height: AppSpacing.space12),
          for (var i = 0; i < items.length; i++) ...[
            _TerverifikasiRow(item: items[i]),
            if (i < items.length - 1) const SizedBox(height: AppSpacing.space12),
          ],
        ],
      ),
    );
  }
}

class _TerverifikasiRow extends StatelessWidget {
  const _TerverifikasiRow({required this.item});

  final PembayaranTerverifikasiItem item;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: item.onTap ?? () {},
        borderRadius: BorderRadius.circular(AppSpacing.space8),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: AppSpacing.space4,
            horizontal: AppSpacing.space4,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.space4),
                child: Container(
                  width: AppSpacing.space8,
                  height: AppSpacing.space8,
                  decoration: const BoxDecoration(
                    color: AppColors.accentCyan,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.space12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.judul,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.space4),
                    Text(
                      item.subjudul,
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}