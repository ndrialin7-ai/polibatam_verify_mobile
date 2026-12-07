// HM-05
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/pv_app_bar.dart';
import '../../../../core/widgets/pv_card.dart';
import '../../../verifikasi_pembayaran/domain/models/tagihan_pembayaran.dart';
import '../../../verifikasi_pembayaran/state/pembayaran_store.dart';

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

  /// Membentuk daftar notifikasi khusus Admin Keuangan yang sinkron dengan
  /// data mahasiswa, nominal, dan status aktif pada antrean pembayaran.
  static List<NotifikasiItem> buildKeuanganItems(
    List<TagihanPembayaran> pembayaranItems,
  ) {
    final result = <NotifikasiItem>[];

    final siapList = pembayaranItems
        .where(
          (t) =>
              t.statusPembayaran == StatusPembayaran.menungguVerifikasi &&
              t.statusBerkas == StatusBerkasPembayaran.valid,
        )
        .toList();
    if (siapList.isNotEmpty) {
      final firstSiap = siapList.first;
      result.add(
        NotifikasiItem(
          title:
              'Bukti transfer masuk: ${firstSiap.nama} (${firstSiap.nominalDaftarLabel})',
          subtitle: '${firstSiap.peminatan} \u00b7 10 menit lalu',
        ),
      );
    }

    final totalMenunggu = pembayaranItems.totalMenungguVerifikasi;
    final totalSiap = pembayaranItems.totalSiapDiputuskan;
    result.add(
      NotifikasiItem(
        title: totalMenunggu > 0
            ? '$totalMenunggu pembayaran menunggu verifikasi ($totalSiap siap diputuskan)'
            : 'Semua antrean tagihan telah diverifikasi',
        subtitle: 'Antrean Tagihan \u00b7 10:42',
        isUnread: totalMenunggu > 0,
      ),
    );

    final ditolakList = pembayaranItems
        .where((t) => t.statusPembayaran == StatusPembayaran.ditolak)
        .toList();
    for (final item in ditolakList) {
      result.add(
        NotifikasiItem(
          title: 'Pembayaran ditolak: ${item.nama} (${item.nominalDaftarLabel})',
          subtitle: '${item.peminatan} \u00b7 baru saja',
        ),
      );
    }

    final lunasList = pembayaranItems
        .where((t) => t.statusPembayaran == StatusPembayaran.lunas)
        .toList();
    for (final item in lunasList.take(2)) {
      result.add(
        NotifikasiItem(
          title: 'Pembayaran Lunas: ${item.nama} (${item.nominalDaftarLabel})',
          subtitle: '${item.peminatan} \u00b7 5 menit lalu',
        ),
      );
    }

    final semesterMenunggu = pembayaranItems
        .where(
          (t) =>
              t.jenisTagihan == JenisTagihan.semester &&
              t.statusPembayaran == StatusPembayaran.menungguVerifikasi,
        )
        .toList();
    if (semesterMenunggu.isNotEmpty) {
      final firstSem = semesterMenunggu.first;
      result.add(
        NotifikasiItem(
          title:
              'Tagihan Semester 2 masuk: ${firstSem.nama} (${firstSem.nominalDaftarLabel})',
          subtitle: '${firstSem.peminatan} \u00b7 kemarin',
          isUnread: false,
        ),
      );
    }

    return result;
  }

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