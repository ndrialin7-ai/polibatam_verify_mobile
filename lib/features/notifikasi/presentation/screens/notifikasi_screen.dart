// HM-05
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/pv_app_bar.dart';
import '../../../../core/widgets/pv_card.dart';

/// Model data notifikasi verifikator.
class NotifikasiItem {
  const NotifikasiItem({
    required this.title,
    required this.subtitle,
    this.isUnread = true,
  });

  final String title;
  final String subtitle;
  final bool isUnread;
}

/// N1 · Notifikasi — daftar pembaruan sistem dan antrean verifikasi.
class NotifikasiScreen extends StatelessWidget {
  const NotifikasiScreen({
    super.key,
    this.sectionTitle = 'Hari Ini',
    this.items = defaultItems,
    this.onBackPressed,
  });

  final String sectionTitle;
  final List<NotifikasiItem> items;
  final VoidCallback? onBackPressed;

  static const List<NotifikasiItem> defaultItems = [
    NotifikasiItem(
      title: 'Revisi masuk: Gita Permata mengunggah ulang KTP',
      subtitle: 'Akuntansi · 10 menit lalu',
    ),
    NotifikasiItem(
      title: '12 pendaftar baru menunggu verifikasi',
      subtitle: 'Rekayasa Perangkat Lunak · 10:42',
    ),
    NotifikasiItem(
      title: 'Kuota Rekayasa Perangkat Lunak penuh · Daftar Tunggu aktif',
      subtitle: 'Sistem · 5 menit lalu',
    ),
    NotifikasiItem(
      title: 'Sesi Anda berakhir dalam 5 menit',
      subtitle: 'Administrasi Bisnis · kemarin',
      isUnread: false,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: PvAppBar(
        title: 'Notifikasi',
        onBackPressed: onBackPressed,
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.space20),
          child: PvCard(
            padding: const EdgeInsets.all(AppSpacing.space16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  sectionTitle,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppSpacing.space12),
                for (var i = 0; i < items.length; i++) ...[
                  _NotifikasiRow(item: items[i]),
                  if (i < items.length - 1) ...[
                    const SizedBox(height: AppSpacing.space12),
                    const Divider(height: 1, color: AppColors.divider),
                    const SizedBox(height: AppSpacing.space12),
                  ],
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NotifikasiRow extends StatelessWidget {
  const _NotifikasiRow({required this.item});

  final NotifikasiItem item;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: item.isUnread
                  ? AppColors.accentCyan
                  : AppColors.borderNormal,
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
                item.title,
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                item.subtitle,
                style: AppTextStyles.caption,
              ),
            ],
          ),
        ),
      ],
    );
  }
}