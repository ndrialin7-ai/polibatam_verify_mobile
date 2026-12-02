// HM-35
import 'package:flutter/material.dart';

import '../../core/widgets/pv_toast.dart';
import 'pv_system_status_view.dart';

/// C2 · Tanpa Koneksi — halaman ketika perangkat tidak terhubung ke internet.
class TanpaKoneksiScreen extends StatelessWidget {
  const TanpaKoneksiScreen({
    super.key,
    this.onRetry,
    this.onBackToDashboard,
  });

  final VoidCallback? onRetry;
  final VoidCallback? onBackToDashboard;

  @override
  Widget build(BuildContext context) {
    return PvSystemStatusView(
      badgeText: 'Offline',
      badgeFontSize: 22,
      title: 'Tidak Ada Koneksi Internet',
      description:
          'Periksa koneksi lalu coba lagi. Keputusan verifikasi hanya tersimpan setelah terkirim ke server.',
      primaryLabel: 'Coba Lagi',
      secondaryLabel: 'Kembali ke Dashboard',
      onPrimaryPressed: onRetry ??
          () => PvToast.show(context, 'Masih belum terhubung ke internet',
              type: PvToastType.error),
      onSecondaryPressed: onBackToDashboard,
    );
  }
}
