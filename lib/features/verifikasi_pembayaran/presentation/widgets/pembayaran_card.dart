import 'package:flutter/material.dart';

import '../../../../core/widgets/pv_badge.dart';
import '../../../../core/widgets/pv_list_item.dart';
import '../../domain/models/tagihan_pembayaran.dart';

/// PK1 · Kartu item tagihan pembayaran pada daftar pembayaran.
class PembayaranCard extends StatelessWidget {
  const PembayaranCard({
    super.key,
    required this.tagihan,
    required this.onTap,
  });

  final TagihanPembayaran tagihan;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final jenisLabel = tagihan.jenisTagihan == JenisTagihan.semester
        ? (tagihan.isSemester2 ? 'Semester 2' : 'Semester 1')
        : tagihan.jenisTagihan.ringkasLabel;

    final (badgeLabel, badgeVariant) = switch (tagihan.statusPembayaran) {
      StatusPembayaran.lunas => ('Lunas', PvBadgeVariant.approved),
      StatusPembayaran.ditolak => ('Ditolak', PvBadgeVariant.rejected),
      StatusPembayaran.menungguVerifikasi =>
        tagihan.statusBerkas == StatusBerkasPembayaran.valid
            ? ('Siap diputuskan', PvBadgeVariant.pending)
            : (tagihan.statusDaftarLabel, tagihan.statusDaftarBadgeVariant),
    };

    return PvListItem(
      title: tagihan.nama,
      subtitle: '$jenisLabel \u00b7 ${tagihan.nominalDaftarLabel}',
      badge: PvBadge(
        label: badgeLabel,
        variant: badgeVariant,
        compact: true,
      ),
      onTap: onTap,
    );
  }
}
