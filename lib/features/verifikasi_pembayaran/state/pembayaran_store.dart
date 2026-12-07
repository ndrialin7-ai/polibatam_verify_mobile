import 'package:flutter/foundation.dart';

import '../domain/models/tagihan_pembayaran.dart';

/// Statistik terhitung secara dinamis dari daftar tagihan pembayaran aktif.
extension TagihanPembayaranStats on List<TagihanPembayaran> {
  /// Menunggu verifikasi pembayaran dengan berkas sudah Valid (siap diputuskan).
  int get totalSiapDiputuskan => where(
        (item) =>
            item.statusPembayaran == StatusPembayaran.menungguVerifikasi &&
            item.statusBerkas == StatusBerkasPembayaran.valid,
      ).length;

  /// Seluruh tagihan yang masih berstatus Menunggu Verifikasi pembayaran.
  int get totalMenungguVerifikasi => where(
        (item) => item.statusPembayaran == StatusPembayaran.menungguVerifikasi,
      ).length;

  /// Tagihan yang telah diverifikasi Lunas.
  int get totalLunas => where(
        (item) => item.statusPembayaran == StatusPembayaran.lunas,
      ).length;

  /// Tagihan menunggu verifikasi pembayaran yang berkasnya belum Valid.
  int get totalMenungguBerkas => where(
        (item) =>
            item.statusPembayaran == StatusPembayaran.menungguVerifikasi &&
            item.statusBerkas == StatusBerkasPembayaran.menungguVerifikasi,
      ).length;

  /// Tagihan yang pembayarannya Ditolak.
  int get totalDitolak => where(
        (item) => item.statusPembayaran == StatusPembayaran.ditolak,
      ).length;
}

/// State holder global untuk daftar tagihan & keputusan verifikasi pembayaran.
///
/// Dikelola di level parent (di atas Dashboard Keuangan, Pendaftaran, Detail,
/// dan Fast Verify) agar setiap perubahan status (Lunas, Ditolak, dsb.) selalu
/// tersimpan secara persisten dan langsung menyinkronkan statistik Dasbor.
class PembayaranStore extends ChangeNotifier {
  PembayaranStore({List<TagihanPembayaran>? initialItems})
      : _items = List<TagihanPembayaran>.from(
          initialItems ?? TagihanPembayaran.defaultList,
        );

  List<TagihanPembayaran> _items;

  /// Daftar tagihan pembayaran terkini.
  List<TagihanPembayaran> get items => List<TagihanPembayaran>.unmodifiable(_items);

  /// Mengambil data tagihan terbaru berdasarkan `noPendaftaran`.
  TagihanPembayaran getDetail(TagihanPembayaran item) {
    final index = _items.indexWhere(
      (entry) => entry.noPendaftaran == item.noPendaftaran,
    );
    return index != -1 ? _items[index] : item;
  }

  /// Menyimpan perubahan status/detail tagihan [updated] secara global.
  void saveVerifikasi(TagihanPembayaran updated) {
    final index = _items.indexWhere(
      (item) => item.noPendaftaran == updated.noPendaftaran,
    );
    final nextItems = List<TagihanPembayaran>.from(_items);
    if (index != -1) {
      nextItems[index] = updated;
    } else {
      nextItems.add(updated);
    }
    _items = nextItems;
    notifyListeners();
  }
}
