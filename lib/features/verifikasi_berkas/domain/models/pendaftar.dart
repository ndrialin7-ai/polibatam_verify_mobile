/// Status berkas pendaftar secara keseluruhan.
enum StatusBerkas {
  diajukan('Diajukan'),
  valid('Valid'),
  perluRevisi('Perlu Revisi');

  const StatusBerkas(this.label);
  final String label;
}

/// Status kuota peminatan pendaftar.
enum StatusKuota {
  tersedia,
  masuk,
  daftarTunggu,
  belumDitempatkan,
}

/// Status validasi tiap dokumen (KTP, Ijazah, SKHU).
enum StatusDokumen {
  belum('Belum'),
  valid('Valid'),
  ditolak('Ditolak');

  const StatusDokumen(this.label);
  final String label;
}

/// Model dokumen yang diunggah pendaftar.
class DokumenPendaftar {
  const DokumenPendaftar({
    required this.kode,
    required this.judulHeader,
    required this.labelRingkas,
    required this.status,
    this.alasanPenolakan = const [],
    this.catatanPenolakan,
  });

  final String kode;
  final String judulHeader;
  final String labelRingkas;
  final StatusDokumen status;
  final List<String> alasanPenolakan;
  final String? catatanPenolakan;

  DokumenPendaftar copyWith({
    StatusDokumen? status,
    List<String>? alasanPenolakan,
    String? catatanPenolakan,
    bool clearCatatanPenolakan = false,
  }) {
    return DokumenPendaftar(
      kode: kode,
      judulHeader: judulHeader,
      labelRingkas: labelRingkas,
      status: status ?? this.status,
      alasanPenolakan: alasanPenolakan ?? this.alasanPenolakan,
      catatanPenolakan: clearCatatanPenolakan
          ? null
          : (catatanPenolakan ?? this.catatanPenolakan),
    );
  }
}

/// Model data pendaftar untuk halaman Verifikasi Berkas (V1–V5 & T1–T4).
class Pendaftar {
  const Pendaftar({
    required this.nama,
    required this.noPendaftaran,
    required this.peminatan,
    required this.nik,
    required this.tanggalLahir,
    required this.asalSekolah,
    required this.statusBerkas,
    required this.statusKuota,
    required this.kuotaLabel,
    required this.dokumen,
    this.urutanTunggu,
    this.kuotaTerisi,
    this.kuotaMaksimal,
    this.riwayatWaktu,
    this.riwayatDeskripsi,
  });

  final String nama;
  final String noPendaftaran;
  final String peminatan;
  final String nik;
  final String tanggalLahir;
  final String asalSekolah;
  final StatusBerkas statusBerkas;
  final StatusKuota statusKuota;
  final String kuotaLabel;
  final List<DokumenPendaftar> dokumen;
  final int? urutanTunggu;
  final int? kuotaTerisi;
  final int? kuotaMaksimal;
  final String? riwayatWaktu;
  final String? riwayatDeskripsi;

  int get jumlahDokumenValid =>
      dokumen.where((d) => d.status == StatusDokumen.valid).length;

  int get jumlahDokumenDiputuskan =>
      dokumen.where((d) => d.status != StatusDokumen.belum).length;

  bool get semuaDokumenDiputuskan =>
      dokumen.isNotEmpty &&
      dokumen.every((d) => d.status != StatusDokumen.belum);

  bool get adaDokumenDitolak =>
      dokumen.any((d) => d.status == StatusDokumen.ditolak);

  Pendaftar copyWith({
    StatusBerkas? statusBerkas,
    StatusKuota? statusKuota,
    String? kuotaLabel,
    List<DokumenPendaftar>? dokumen,
    String? riwayatWaktu,
    String? riwayatDeskripsi,
  }) {
    return Pendaftar(
      nama: nama,
      noPendaftaran: noPendaftaran,
      peminatan: peminatan,
      nik: nik,
      tanggalLahir: tanggalLahir,
      asalSekolah: asalSekolah,
      statusBerkas: statusBerkas ?? this.statusBerkas,
      statusKuota: statusKuota ?? this.statusKuota,
      kuotaLabel: kuotaLabel ?? this.kuotaLabel,
      dokumen: dokumen ?? this.dokumen,
      urutanTunggu: urutanTunggu,
      kuotaTerisi: kuotaTerisi,
      kuotaMaksimal: kuotaMaksimal,
      riwayatWaktu: riwayatWaktu ?? this.riwayatWaktu,
      riwayatDeskripsi: riwayatDeskripsi ?? this.riwayatDeskripsi,
    );
  }

  /// Dummy V1 · Diajukan (Andi Pratama).
  static const Pendaftar dummyV1 = Pendaftar(
    nama: 'Andi Pratama',
    noPendaftaran: 'PV-2026-000101',
    peminatan: 'Rekayasa Perangkat Lunak',
    nik: '2171••••••••0001',
    tanggalLahir: '12 Mar 2006',
    asalSekolah: 'SMKN 1 Batam',
    statusBerkas: StatusBerkas.diajukan,
    statusKuota: StatusKuota.tersedia,
    kuotaLabel: 'Sisa 12',
    dokumen: [
      DokumenPendaftar(
        kode: 'KTP',
        judulHeader: 'KARTU TANDA PENDUDUK',
        labelRingkas: 'KTP',
        status: StatusDokumen.valid,
      ),
      DokumenPendaftar(
        kode: 'Ijazah',
        judulHeader: 'IJAZAH / SKL / RAPOR',
        labelRingkas: 'Ijazah',
        status: StatusDokumen.valid,
      ),
      DokumenPendaftar(
        kode: 'SKHU',
        judulHeader: 'SKHU / DAFTAR NILAI',
        labelRingkas: 'SKHU / Daftar Nilai',
        status: StatusDokumen.belum,
      ),
    ],
  );

  /// Dummy V4 · Diterima & Masuk Kuota (Andi Pratama).
  static const Pendaftar dummyV4 = Pendaftar(
    nama: 'Andi Pratama',
    noPendaftaran: 'PV-2026-000101',
    peminatan: 'Rekayasa Perangkat Lunak',
    nik: '2171••••••••0001',
    tanggalLahir: '12 Mar 2006',
    asalSekolah: 'SMKN 1 Batam',
    statusBerkas: StatusBerkas.valid,
    statusKuota: StatusKuota.masuk,
    kuotaLabel: 'Masuk',
    riwayatWaktu: 'Rina Lestari · 18 Nov 2026 10:42',
    riwayatDeskripsi: 'Berkas Valid (3/3 dokumen) · Masuk Kuota',
    dokumen: [
      DokumenPendaftar(
        kode: 'KTP',
        judulHeader: 'KARTU TANDA PENDUDUK',
        labelRingkas: 'KTP',
        status: StatusDokumen.valid,
      ),
      DokumenPendaftar(
        kode: 'Ijazah',
        judulHeader: 'IJAZAH / SKL / RAPOR',
        labelRingkas: 'Ijazah',
        status: StatusDokumen.valid,
      ),
      DokumenPendaftar(
        kode: 'SKHU',
        judulHeader: 'SKHU / DAFTAR NILAI',
        labelRingkas: 'SKHU / Daftar Nilai',
        status: StatusDokumen.valid,
      ),
    ],
  );

  /// Dummy V5 · Menunggu Kuota / Daftar Tunggu (Eko Saputra).
  static const Pendaftar dummyV5 = Pendaftar(
    nama: 'Eko Saputra',
    noPendaftaran: 'PV-2026-000142',
    peminatan: 'Administrasi Bisnis',
    nik: '2171••••••••0042',
    tanggalLahir: '03 Jan 2006',
    asalSekolah: 'SMKN 1 Batam',
    statusBerkas: StatusBerkas.diajukan,
    statusKuota: StatusKuota.daftarTunggu,
    kuotaLabel: 'Daftar Tunggu',
    urutanTunggu: 3,
    kuotaTerisi: 30,
    kuotaMaksimal: 30,
    dokumen: [
      DokumenPendaftar(
        kode: 'KTP',
        judulHeader: 'KARTU TANDA PENDUDUK',
        labelRingkas: 'KTP',
        status: StatusDokumen.belum,
      ),
      DokumenPendaftar(
        kode: 'Ijazah',
        judulHeader: 'IJAZAH / SKL / RAPOR',
        labelRingkas: 'Ijazah',
        status: StatusDokumen.belum,
      ),
      DokumenPendaftar(
        kode: 'SKHU',
        judulHeader: 'SKHU / DAFTAR NILAI',
        labelRingkas: 'SKHU / Daftar Nilai',
        status: StatusDokumen.belum,
      ),
    ],
  );

  /// Dummy T3 · Siap Konfirmasi Tolak (KTP Ditolak, Ijazah Valid, SKHU Valid).
  static const Pendaftar dummyT3 = Pendaftar(
    nama: 'Andi Pratama',
    noPendaftaran: 'PV-2026-000101',
    peminatan: 'Rekayasa Perangkat Lunak',
    nik: '2171••••••••0001',
    tanggalLahir: '12 Mar 2006',
    asalSekolah: 'SMKN 1 Batam',
    statusBerkas: StatusBerkas.diajukan,
    statusKuota: StatusKuota.tersedia,
    kuotaLabel: 'Sisa 12',
    dokumen: [
      DokumenPendaftar(
        kode: 'KTP',
        judulHeader: 'KARTU TANDA PENDUDUK',
        labelRingkas: 'KTP',
        status: StatusDokumen.ditolak,
        alasanPenolakan: ['Scan buram / tidak terbaca'],
      ),
      DokumenPendaftar(
        kode: 'Ijazah',
        judulHeader: 'IJAZAH / SKL / RAPOR',
        labelRingkas: 'Ijazah',
        status: StatusDokumen.valid,
      ),
      DokumenPendaftar(
        kode: 'SKHU',
        judulHeader: 'SKHU / DAFTAR NILAI',
        labelRingkas: 'SKHU / Daftar Nilai',
        status: StatusDokumen.valid,
      ),
    ],
  );

  /// Dummy T4 · Perlu Revisi (Andi Pratama).
  static const Pendaftar dummyT4 = Pendaftar(
    nama: 'Andi Pratama',
    noPendaftaran: 'PV-2026-000101',
    peminatan: 'Rekayasa Perangkat Lunak',
    nik: '2171••••••••0001',
    tanggalLahir: '12 Mar 2006',
    asalSekolah: 'SMKN 1 Batam',
    statusBerkas: StatusBerkas.perluRevisi,
    statusKuota: StatusKuota.belumDitempatkan,
    kuotaLabel: 'Belum ditempatkan',
    riwayatWaktu: 'Rina Lestari · 18 Nov 2026 10:42',
    riwayatDeskripsi:
        'Berkas Perlu Revisi · KTP ditolak: Scan buram / tidak terbaca',
    dokumen: [
      DokumenPendaftar(
        kode: 'KTP',
        judulHeader: 'KARTU TANDA PENDUDUK',
        labelRingkas: 'KTP',
        status: StatusDokumen.ditolak,
        alasanPenolakan: ['Scan buram / tidak terbaca'],
      ),
      DokumenPendaftar(
        kode: 'Ijazah',
        judulHeader: 'IJAZAH / SKL / RAPOR',
        labelRingkas: 'Ijazah',
        status: StatusDokumen.valid,
      ),
      DokumenPendaftar(
        kode: 'SKHU',
        judulHeader: 'SKHU / DAFTAR NILAI',
        labelRingkas: 'SKHU / Daftar Nilai',
        status: StatusDokumen.valid,
      ),
    ],
  );
}
