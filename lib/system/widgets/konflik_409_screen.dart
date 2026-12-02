// HM-33
import 'package:flutter/material.dart';

import '../../core/widgets/pv_toast.dart';
import 'pv_system_status_view.dart';

/// C1 · Konflik Data 409 — muncul ketika pendaftar sudah diputuskan admin lain.
class Konflik409Screen extends StatelessWidget {
  const Konflik409Screen({
    super.key,
    this.onReloadData,
    this.onBackToQueue,
  });

  final VoidCallback? onReloadData;
  final VoidCallback? onBackToQueue;

  @override
  Widget build(BuildContext context) {
    return PvSystemStatusView(
      badgeText: '409',
      title: 'Data Sudah Diperbarui',
      description:
          'Pendaftar ini baru saja diputuskan oleh admin lain. Muat ulang untuk melihat status terbaru sebelum melanjutkan.',
      primaryLabel: 'Muat Ulang Data',
      secondaryLabel: 'Kembali ke Antrean',
      onPrimaryPressed: onReloadData ??
          () => PvToast.show(context, 'Data dimuat ulang',
              type: PvToastType.info),
      onSecondaryPressed: onBackToQueue,
    );
  }
}
