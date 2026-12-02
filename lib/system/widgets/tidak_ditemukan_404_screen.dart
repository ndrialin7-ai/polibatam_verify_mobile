import 'package:flutter/material.dart';

import '../../core/widgets/pv_toast.dart';
import 'pv_system_status_view.dart';

/// H2 · 404 — halaman sistem ketika tautan kedaluwarsa atau halaman tidak ditemukan.
class TidakDitemukan404Screen extends StatelessWidget {
  const TidakDitemukan404Screen({
    super.key,
    this.onBackHome,
    this.onRefresh,
  });

  final VoidCallback? onBackHome;
  final VoidCallback? onRefresh;

  @override
  Widget build(BuildContext context) {
    return PvSystemStatusView(
      badgeText: '404',
      title: 'Halaman Tidak Ditemukan',
      description:
          'Maaf, tautan yang Anda akses mungkin sudah kedaluwarsa atau halaman tidak tersedia di perangkat verifikator.',
      primaryLabel: 'Kembali Ke Beranda',
      secondaryLabel: 'Segarkan Halaman',
      onPrimaryPressed: onBackHome,
      onSecondaryPressed: onRefresh ??
          () => PvToast.show(context, 'Halaman disegarkan',
              type: PvToastType.info),
    );
  }
}
