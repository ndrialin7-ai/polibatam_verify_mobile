import 'package:flutter/foundation.dart';

import '../../verifikasi_berkas/domain/models/pendaftar.dart';
import '../presentation/screens/pendaftaran_screen.dart';

/// State holder bersama untuk daftar pendaftar dan cache detail verifikasi.
///
/// Dikelola di level parent (di atas Dashboard dan Pendaftaran) agar setiap
/// perubahan dokumen maupun keputusan verifikasi tetap persisten saat user
/// berpindah halaman, berganti tab, atau keluar masuk menu.
class PendaftaranStore extends ChangeNotifier {
  PendaftaranStore({List<PendaftaranItem>? initialItems})
      : _items = List<PendaftaranItem>.from(
          initialItems ?? PendaftaranScreen.defaultItems,
        );

  List<PendaftaranItem> _items;
  final Map<String, Pendaftar> _detailCache = <String, Pendaftar>{};

  /// Daftar pendaftar terkini yang dipakai bersama oleh Dashboard & Pendaftaran.
  List<PendaftaranItem> get items => List<PendaftaranItem>.unmodifiable(_items);

  /// Mengambil detail [Pendaftar] dari cache jika sudah pernah dibuka/diubah,
  /// atau memetakannya secara dinamis dari [PendaftaranItem].
  Pendaftar getDetail(PendaftaranItem item) {
    return _detailCache.putIfAbsent(
      item.noPendaftaran,
      () => item.toPendaftar(),
    );
  }

  /// Menyimpan perubahan verifikasi [updated] ke cache detail dan menyinkronkan
  /// status item terkait pada list pendaftar agar statistik Dashboard ikut update.
  void saveVerifikasi(Pendaftar updated) {
    _detailCache[updated.noPendaftaran] = updated;

    final index = _items.indexWhere(
      (item) => item.noPendaftaran == updated.noPendaftaran,
    );
    if (index != -1) {
      final current = _items[index];
      final nextStatus = switch (updated.statusBerkas) {
        StatusBerkas.valid => PendaftaranStatusFilter.valid,
        StatusBerkas.perluRevisi => PendaftaranStatusFilter.perluRevisi,
        StatusBerkas.diajukan => current.status,
      };
      if (current.status != nextStatus) {
        final nextItems = List<PendaftaranItem>.from(_items);
        nextItems[index] = current.copyWith(status: nextStatus);
        _items = nextItems;
      }
    }

    notifyListeners();
  }
}
