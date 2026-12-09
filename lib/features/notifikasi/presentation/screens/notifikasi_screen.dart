// HM-05
import 'package:flutter/material.dart';

import '../../../../core/format.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/pv_app_bar.dart';
import '../../../../core/widgets/pv_card.dart';
import '../../../../core/widgets/pv_pemuat.dart';
import '../../../../data/repository.dart';
import '../../../../data/repository_scope.dart';

/// HM-05 · Notifikasi in-app (`GET /notifikasi`, tanpa push K-30). Ketuk untuk menandai dibaca.
class NotifikasiScreen extends StatelessWidget {
  const NotifikasiScreen({super.key, this.onBackPressed});

  final VoidCallback? onBackPressed;

  @override
  Widget build(BuildContext context) {
    final repo = RepositoryScope.of(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: PvAppBar(title: 'Notifikasi', onBackPressed: onBackPressed),
      body: SafeArea(
        top: false,
        child: PvPemuat<List<Notifikasi>>(
          muat: repo.notifikasi,
          builder: (context, items, muatUlang) => RefreshIndicator(
            onRefresh: muatUlang,
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.space20),
              children: [
                if (items.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(top: AppSpacing.space32),
                    child: Text('Belum ada notifikasi.', style: AppTextStyles.bodyMuted, textAlign: TextAlign.center),
                  )
                else
                  PvCard(
                    padding: const EdgeInsets.all(AppSpacing.space16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (var i = 0; i < items.length; i++) ...[
                          _NotifikasiRow(
                            item: items[i],
                            onTap: items[i].dibaca
                                ? null
                                : () async {
                                    await repo.tandaiDibaca(items[i].id);
                                    await muatUlang();
                                  },
                          ),
                          if (i < items.length - 1) ...[
                            const SizedBox(height: AppSpacing.space12),
                            const Divider(height: 1, color: AppColors.divider),
                            const SizedBox(height: AppSpacing.space12),
                          ],
                        ],
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NotifikasiRow extends StatelessWidget {
  const _NotifikasiRow({required this.item, this.onTap});

  final Notifikasi item;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: item.dibaca ? AppColors.borderNormal : AppColors.accentCyan,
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
                  style: AppTextStyles.bodySmall.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(item.isi, style: AppTextStyles.caption),
                if (item.dibuatPada != null) ...[
                  const SizedBox(height: 2),
                  Text(Format.waktu(item.dibuatPada), style: AppTextStyles.caption),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
