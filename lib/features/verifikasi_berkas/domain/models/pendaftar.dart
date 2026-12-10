import '../../../../core/format.dart';

/// Status pendaftaran yang relevan bagi Admin SILAU (nama resmi design-memory §6).
enum StatusBerkas {
  diajukan('Diajukan'),
  perluRevisi('Perlu Revisi'),
  masukKuota('Masuk Kuota'),
  lainnya('Selesai');

  const StatusBerkas(this.label);
  final String label;

  static StatusBerkas dari(String? status) => switch (status) {
        'diajukan' => StatusBerkas.diajukan,
        'perlu_revisi' => StatusBerkas.perluRevisi,
        'masuk_kuota' => StatusBerkas.masukKuota,
        _ => StatusBerkas.lainnya,
      };
}

/// Status dokumen (A-73): Menunggu Verifikasi → Valid / Ditolak.
enum StatusDokumen {
  belum('Menunggu Verifikasi'),
  valid('Valid'),
  ditolak('Ditolak');

  const StatusDokumen(this.label);
  final String label;

  static StatusDokumen dari(String? status) => switch (status) {
        'valid' => StatusDokumen.valid,
        'ditolak' => StatusDokumen.ditolak,
        _ => StatusDokumen.belum,
      };
}

/// Kriteria checklist aktif per jenis dokumen (HW-48, A-64).
class Kriteria {
  const Kriteria({required this.id, required this.teks});

  final int id;
  final String teks;

  factory Kriteria.fromJson(Map<String, dynamic> j) =>
      Kriteria(id: j['id'] as int, teks: '${j['teks']}');
}

/// Dokumen pendaftar beserta versi optimistic lock (`versi`, BR-61).
class DokumenPendaftar {
  const DokumenPendaftar({
    required this.kode,
    required this.judulHeader,
    required this.labelRingkas,
    required this.status,
    this.id = 0,
    this.versi = '',
    this.berkasId,
    this.mime,
    this.kriteria = const [],
    this.alasanPenolakan = const [],
    this.catatanPenolakan,
  });

  /// Label dokumen (mis. "KTP").
  final String kode;
  final String judulHeader;
  final String labelRingkas;
  final StatusDokumen status;
  final int id;
  final String versi;

  /// ID versi berkas aktif; dipakai untuk `GET /berkas/{id}/tautan`.
  final int? berkasId;
  final String? mime;
  final List<Kriteria> kriteria;
  final List<String> alasanPenolakan;
  final String? catatanPenolakan;

  bool get isPdf => mime == 'application/pdf';

  factory DokumenPendaftar.fromJson(Map<String, dynamic> j) {
    final label = '${j['label']}';
    final berkas = j['berkas'] as Map<String, dynamic>?;
    return DokumenPendaftar(
      id: j['id'] as int,
      kode: label,
      judulHeader: label.toUpperCase(),
      labelRingkas: label,
      status: StatusDokumen.dari(j['status'] as String?),
      versi: '${j['versi']}',
      berkasId: berkas?['id'] as int?,
      mime: berkas?['mime'] as String?,
      kriteria: [
        for (final k in (j['kriteria'] as List? ?? const []))
          Kriteria.fromJson(k as Map<String, dynamic>),
      ],
    );
  }

  DokumenPendaftar copyWith({
    StatusDokumen? status,
    String? versi,
    List<String>? alasanPenolakan,
    String? catatanPenolakan,
    bool clearCatatanPenolakan = false,
  }) {
    return DokumenPendaftar(
      id: id,
      kode: kode,
      judulHeader: judulHeader,
      labelRingkas: labelRingkas,
      status: status ?? this.status,
      versi: versi ?? this.versi,
      berkasId: berkasId,
      mime: mime,
      kriteria: kriteria,
      alasanPenolakan: alasanPenolakan ?? this.alasanPenolakan,
      catatanPenolakan:
          clearCatatanPenolakan ? null : (catatanPenolakan ?? this.catatanPenolakan),
    );
  }
}

/// Ringkas pendaftar di antrean (`GET /verifikasi-berkas`).
class AntreanBerkasItem {
  const AntreanBerkasItem({
    required this.id,
    required this.nama,
    required this.noPendaftaran,
    required this.peminatan,
    required this.revisi,
    this.diajukanPada,
  });

  final int id;
  final String nama;
  final String noPendaftaran;
  final String peminatan;

  /// "Revisi masuk": pernah ada dokumen Ditolak (HW-25).
  final bool revisi;
  final String? diajukanPada;

  factory AntreanBerkasItem.fromJson(Map<String, dynamic> j) => AntreanBerkasItem(
        id: j['id'] as int,
        nama: '${j['nama']}',
        noPendaftaran: '${j['nomor_pendaftaran']}',
        peminatan: '${j['peminatan']}',
        revisi: j['revisi'] == true,
        diajukanPada: j['diajukan_pada'] as String?,
      );
}

/// Detail verifikasi berkas (`GET /verifikasi-berkas/{id}`). Tanpa kuota maksimum/Daftar Tunggu (K-42).
class Pendaftar {
  const Pendaftar({
    required this.nama,
    required this.noPendaftaran,
    required this.peminatan,
    required this.nik,
    required this.tanggalLahir,
    required this.asalSekolah,
    required this.statusBerkas,
    required this.dokumen,
    this.id = 0,
    this.track = '',
    this.kuotaMinimum = 0,
    this.npdTerbit = 0,
    this.diajukanPada,
  });

  final int id;
  final String nama;
  final String noPendaftaran;
  final String track;
  final String peminatan;

  /// NIK tersamar dari server (BR-62).
  final String nik;
  final String tanggalLahir;
  final String asalSekolah;
  final StatusBerkas statusBerkas;
  final List<DokumenPendaftar> dokumen;
  final int kuotaMinimum;
  final int npdTerbit;
  final String? diajukanPada;

  int get jumlahDokumenValid => dokumen.where((d) => d.status == StatusDokumen.valid).length;

  int get jumlahDokumenDiputuskan => dokumen.where((d) => d.status != StatusDokumen.belum).length;

  bool get adaDokumenDitolak => dokumen.any((d) => d.status == StatusDokumen.ditolak);

  bool get semuaDiputuskan => dokumen.every((d) => d.status != StatusDokumen.belum);

  factory Pendaftar.fromJson(Map<String, dynamic> j) {
    final bio = j['biodata'] as Map<String, dynamic>? ?? const {};
    final kuota = j['kuota'] as Map<String, dynamic>? ?? const {};
    return Pendaftar(
      id: j['id'] as int,
      nama: '${bio['nama_lengkap'] ?? ''}',
      noPendaftaran: '${j['nomor_pendaftaran']}',
      track: '${j['track'] ?? ''}',
      peminatan: '${j['peminatan'] ?? ''}',
      nik: '${bio['nik'] ?? '-'}',
      tanggalLahir: Format.tanggal(bio['tanggal_lahir'] as String?),
      asalSekolah: '${bio['asal_sekolah'] ?? '-'}',
      statusBerkas: StatusBerkas.dari(j['status'] as String?),
      kuotaMinimum: (kuota['minimum'] as num?)?.toInt() ?? 0,
      npdTerbit: (kuota['npd_terbit'] as num?)?.toInt() ?? 0,
      diajukanPada: j['diajukan_pada'] as String?,
      dokumen: [
        for (final d in (j['dokumen'] as List? ?? const []))
          DokumenPendaftar.fromJson(d as Map<String, dynamic>),
      ],
    );
  }

  Pendaftar copyWith({StatusBerkas? statusBerkas, List<DokumenPendaftar>? dokumen}) {
    return Pendaftar(
      id: id,
      nama: nama,
      noPendaftaran: noPendaftaran,
      track: track,
      peminatan: peminatan,
      nik: nik,
      tanggalLahir: tanggalLahir,
      asalSekolah: asalSekolah,
      statusBerkas: statusBerkas ?? this.statusBerkas,
      kuotaMinimum: kuotaMinimum,
      npdTerbit: npdTerbit,
      diajukanPada: diajukanPada,
      dokumen: dokumen ?? this.dokumen,
    );
  }

  /// Contoh data (design-memory §9) untuk mode `USE_MOCK` dan tes.
  static Pendaftar contoh({
    int id = 1,
    String nama = 'Andi Pratama',
    String nomor = 'PV-2026-000101',
    StatusBerkas status = StatusBerkas.diajukan,
    StatusDokumen statusDokumen = StatusDokumen.belum,
  }) {
    DokumenPendaftar dok(int i, String label, List<String> kriteria) => DokumenPendaftar(
          id: id * 10 + i,
          kode: label,
          judulHeader: label.toUpperCase(),
          labelRingkas: label,
          status: statusDokumen,
          versi: '2026-11-26 03:00:00.000000',
          berkasId: id * 10 + i,
          mime: 'image/png',
          kriteria: [
            for (var k = 0; k < kriteria.length; k++) Kriteria(id: i * 10 + k, teks: kriteria[k]),
          ],
        );
    return Pendaftar(
      id: id,
      nama: nama,
      noPendaftaran: nomor,
      track: 'Teknik Informatika',
      peminatan: 'Rekayasa Perangkat Lunak',
      nik: '2171••••••••0001',
      tanggalLahir: '12 Maret 2006',
      asalSekolah: 'SMKN 1 Batam',
      statusBerkas: status,
      kuotaMinimum: 10,
      npdTerbit: 4,
      diajukanPada: '2026-11-20T02:00:00Z',
      dokumen: [
        dok(1, 'KTP', ['Foto dan tulisan terbaca jelas', 'NIK dan nama sesuai formulir']),
        dok(2, 'Ijazah / SKL / Rapor', ['Dokumen terbaca jelas', 'Nama sesuai formulir']),
        dok(3, 'SKHU / Daftar Nilai', ['Dokumen terbaca jelas']),
      ],
    );
  }
}
