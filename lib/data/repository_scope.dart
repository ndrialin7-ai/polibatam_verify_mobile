import 'package:flutter/material.dart';

import '../core/api/api_client.dart';
import '../core/widgets/pv_toast.dart';
import '../system/widgets/akses_ditolak_screen.dart';
import '../system/widgets/konflik_409_screen.dart';
import 'repository.dart';

/// Menyediakan [PvRepository] ke seluruh layar (tes mengganti dengan [MockRepository]).
class RepositoryScope extends InheritedWidget {
  const RepositoryScope({super.key, required this.repository, required super.child});

  final PvRepository repository;

  static PvRepository of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<RepositoryScope>()!.repository;

  @override
  bool updateShouldNotify(RepositoryScope oldWidget) => oldWidget.repository != repository;
}

/// Penanganan galat API yang seragam di layar (HM-33–HM-36).
/// - 409 → layar konflik; "Muat Ulang Data" memanggil [muatUlang] (PRD §5.2).
/// - 403 → akses ditolak.
/// - 401 sudah ditangani global (kembali ke login) oleh [ApiClient.onUnauthorized].
/// - lainnya (422, tanpa koneksi) → toast berisi pesan server.
Future<void> tanganiGalat(BuildContext context, Object galat, {VoidCallback? muatUlang}) async {
  if (galat is! ApiException) {
    PvToast.show(context, 'Terjadi kesalahan. Coba lagi.', type: PvToastType.error);
    return;
  }
  if (galat.tidakTerautentikasi) return;
  if (galat.konflik) {
    final navigator = Navigator.of(context);
    await navigator.push<void>(MaterialPageRoute(
      builder: (ctx) => Konflik409Screen(
        onReloadData: () {
          Navigator.of(ctx).pop();
          muatUlang?.call();
        },
        onBackToQueue: () => Navigator.of(ctx).popUntil((r) => r.isFirst),
      ),
    ));
    return;
  }
  if (galat.aksesDitolak) {
    await Navigator.of(context).push<void>(MaterialPageRoute(
      builder: (ctx) => AksesDitolakScreen(onBackToDashboard: () => Navigator.of(ctx).popUntil((r) => r.isFirst)),
    ));
    return;
  }
  PvToast.show(context, galat.pesanPertama, type: PvToastType.error);
}
