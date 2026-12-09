/// Format tampilan (AE-15): Rupiah `Rp 1.500.000`, tanggal `21 November 2026`, waktu WIB.
abstract final class Format {
  static const _bulan = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
  ];

  static String rupiah(int nominal) {
    final s = nominal.abs().toString();
    final b = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
      b.write(s[i]);
    }
    return '${nominal < 0 ? '-' : ''}Rp $b';
  }

  /// `2026-11-21` atau ISO 8601 → `21 November 2026` (tanggal kalender WIB untuk ISO berwaktu).
  static String tanggal(String? nilai) {
    final t = _parse(nilai);
    return t == null ? '-' : '${t.day} ${_bulan[t.month - 1]} ${t.year}';
  }

  /// ISO 8601 UTC → `21 November 2026 09.15 WIB`.
  static String waktu(String? iso) {
    final t = _parse(iso);
    if (t == null) return '-';
    String dua(int n) => n.toString().padLeft(2, '0');
    return '${tanggal(iso)} ${dua(t.hour)}.${dua(t.minute)} WIB';
  }

  static DateTime? _parse(String? nilai) {
    if (nilai == null || nilai.isEmpty) return null;
    final t = DateTime.tryParse(nilai);
    if (t == null) return null;
    // Tanggal tanpa jam = tanggal kalender; dengan jam = UTC → WIB (UTC+7, NFR-30).
    return nilai.length <= 10 ? t : t.toUtc().add(const Duration(hours: 7));
  }
}
