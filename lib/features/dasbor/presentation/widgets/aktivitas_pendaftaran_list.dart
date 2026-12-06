// HM-04 / Dashboard Aktivitas
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/pv_card.dart';

/// Model baris ringkas aktivitas pendaftaran terbaru pada Dashboard Admin SILAU.
class AktivitasPendaftaranItem {
  const AktivitasPendaftaranItem({
    required this.judul,
    required this.subjudul,
  });

  final String judul;
  final String subjudul;
}

/// D1 · Kartu daftar aktivitas pendaftaran terbaru dengan titik indikator cyan.
class AktivitasPendaftaranList extends StatelessWidget {
  const AktivitasPendaftaranList({
    super.key,
    this.items = defaultItems,
  });

  static const List<AktivitasPendaftaranItem> defaultItems = [
    AktivitasPendaftaranItem(
      judul: 'Gita Permata mengirim revisi berkas',
      subjudul: 'Akuntansi \u00b7 10 menit lalu',
    ),
    AktivitasPendaftaranItem(
      judul: 'Berkas Andi Pratama Valid (3/3 dokumen)',
      subjudul: 'Rekayasa Perangkat Lunak \u00b7 10:42',
    ),
    AktivitasPendaftaranItem(
      judul: 'Berkas Dewi Anggraini Perlu Revisi',
      subjudul: 'Rekayasa Perangkat Lunak \u00b7 kemarin',
    ),
    AktivitasPendaftaranItem(
      judul: 'Eko Saputra masuk Daftar Tunggu',
      subjudul: 'Administrasi Bisnis \u00b7 kemarin',
    ),
  ];

  final List<AktivitasPendaftaranItem> items;

  @override
  Widget build(BuildContext context) {
    return PvCard(
      padding: const EdgeInsets.all(AppSpacing.space16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Aktivitas Pendaftaran Terbaru',
            style: AppTextStyles.labelCompact,
          ),
          const SizedBox(height: AppSpacing.space12),
          for (var i = 0; i < items.length; i++) ...[
            _AktivitasRow(item: items[i]),
            if (i < items.length - 1) const SizedBox(height: AppSpacing.space12),
          ],
        ],
      ),
    );
  }
}

class _AktivitasRow extends StatelessWidget {
  const _AktivitasRow({required this.item});

  final AktivitasPendaftaranItem item;

  @override
  Widget build(BuildContext context) {
    return Row(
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
    );
  }
}