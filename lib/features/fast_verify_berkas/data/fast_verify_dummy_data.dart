import '../../verifikasi_berkas/domain/models/pendaftar.dart';

/// Data dummy 24 pendaftar menunggu untuk fitur Fast Verify Berkas.
abstract final class FastVerifyDummyData {
  static const List<DokumenPendaftar> _dokumenDefault = [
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
  ];

  static const List<({String nama, String no, String peminatan, String nik, String sekolah, String kuota})>
      _rawEntries = [
    (
      nama: 'Andi Pratama',
      no: 'PV-2026-000101',
      peminatan: 'Rekayasa Perangkat Lunak',
      nik: '2171••••••••0001',
      sekolah: 'SMKN 1 Batam',
      kuota: 'Sisa 12',
    ),
    (
      nama: 'Bella Safitri',
      no: 'PV-2026-000114',
      peminatan: 'Rekayasa Multimedia',
      nik: '2171••••••••0014',
      sekolah: 'SMKN 2 Batam',
      kuota: 'Sisa 12',
    ),
    (
      nama: 'Chandra Wijaya',
      no: 'PV-2026-000115',
      peminatan: 'Akuntansi',
      nik: '2171••••••••0015',
      sekolah: 'SMAN 1 Batam',
      kuota: 'Sisa 8',
    ),
    (
      nama: 'Dewi Anggraini',
      no: 'PV-2026-000116',
      peminatan: 'Rekayasa Perangkat Lunak',
      nik: '2171••••••••0016',
      sekolah: 'SMKN 3 Batam',
      kuota: 'Sisa 12',
    ),
    (
      nama: 'Eko Saputra',
      no: 'PV-2026-000117',
      peminatan: 'Administrasi Bisnis',
      nik: '2171••••••••0017',
      sekolah: 'SMKN 1 Batam',
      kuota: 'Sisa 5',
    ),
    (
      nama: 'Fajar Nugroho',
      no: 'PV-2026-000118',
      peminatan: 'Teknik Mesin',
      nik: '2171••••••••0018',
      sekolah: 'SMKN 5 Batam',
      kuota: 'Sisa 9',
    ),
    (
      nama: 'Gita Permata',
      no: 'PV-2026-000119',
      peminatan: 'Rekayasa Multimedia',
      nik: '2171••••••••0019',
      sekolah: 'SMAN 3 Batam',
      kuota: 'Sisa 12',
    ),
    (
      nama: 'Hendra Kusuma',
      no: 'PV-2026-000120',
      peminatan: 'Rekayasa Perangkat Lunak',
      nik: '2171••••••••0020',
      sekolah: 'SMKN 4 Batam',
      kuota: 'Sisa 12',
    ),
    (
      nama: 'Intan Maharani',
      no: 'PV-2026-000121',
      peminatan: 'Akuntansi',
      nik: '2171••••••••0021',
      sekolah: 'SMKN 2 Batam',
      kuota: 'Sisa 8',
    ),
    (
      nama: 'Joko Susilo',
      no: 'PV-2026-000122',
      peminatan: 'Teknik Mesin',
      nik: '2171••••••••0022',
      sekolah: 'SMKN 1 Batam',
      kuota: 'Sisa 9',
    ),
    (
      nama: 'Kartika Sari',
      no: 'PV-2026-000123',
      peminatan: 'Administrasi Bisnis',
      nik: '2171••••••••0023',
      sekolah: 'SMAN 4 Batam',
      kuota: 'Sisa 5',
    ),
    (
      nama: 'Lukman Hakim',
      no: 'PV-2026-000124',
      peminatan: 'Rekayasa Perangkat Lunak',
      nik: '2171••••••••0024',
      sekolah: 'SMKN 7 Batam',
      kuota: 'Sisa 12',
    ),
    (
      nama: 'Maya Puspita',
      no: 'PV-2026-000125',
      peminatan: 'Rekayasa Multimedia',
      nik: '2171••••••••0025',
      sekolah: 'SMKN 6 Batam',
      kuota: 'Sisa 12',
    ),
    (
      nama: 'Nanda Pratama',
      no: 'PV-2026-000126',
      peminatan: 'Akuntansi',
      nik: '2171••••••••0026',
      sekolah: 'SMAN 1 Batam',
      kuota: 'Sisa 8',
    ),
    (
      nama: 'Oktavia Rahma',
      no: 'PV-2026-000127',
      peminatan: 'Rekayasa Perangkat Lunak',
      nik: '2171••••••••0027',
      sekolah: 'SMKN 1 Batam',
      kuota: 'Sisa 12',
    ),
    (
      nama: 'Putra Ramadhan',
      no: 'PV-2026-000128',
      peminatan: 'Teknik Mesin',
      nik: '2171••••••••0028',
      sekolah: 'SMKN 5 Batam',
      kuota: 'Sisa 9',
    ),
    (
      nama: 'Qori Aulia',
      no: 'PV-2026-000129',
      peminatan: 'Administrasi Bisnis',
      nik: '2171••••••••0029',
      sekolah: 'SMKN 2 Batam',
      kuota: 'Sisa 5',
    ),
    (
      nama: 'Rizky Maulana',
      no: 'PV-2026-000130',
      peminatan: 'Rekayasa Perangkat Lunak',
      nik: '2171••••••••0030',
      sekolah: 'SMKN 3 Batam',
      kuota: 'Sisa 12',
    ),
    (
      nama: 'Sinta Dewi',
      no: 'PV-2026-000131',
      peminatan: 'Rekayasa Multimedia',
      nik: '2171••••••••0031',
      sekolah: 'SMAN 2 Batam',
      kuota: 'Sisa 12',
    ),
    (
      nama: 'Taufik Hidayat',
      no: 'PV-2026-000132',
      peminatan: 'Teknik Mesin',
      nik: '2171••••••••0032',
      sekolah: 'SMKN 1 Batam',
      kuota: 'Sisa 9',
    ),
    (
      nama: 'Umi Kalsum',
      no: 'PV-2026-000133',
      peminatan: 'Akuntansi',
      nik: '2171••••••••0033',
      sekolah: 'SMKN 2 Batam',
      kuota: 'Sisa 8',
    ),
    (
      nama: 'Vina Melati',
      no: 'PV-2026-000134',
      peminatan: 'Administrasi Bisnis',
      nik: '2171••••••••0034',
      sekolah: 'SMAN 5 Batam',
      kuota: 'Sisa 5',
    ),
    (
      nama: 'Wahyu Setiawan',
      no: 'PV-2026-000135',
      peminatan: 'Rekayasa Perangkat Lunak',
      nik: '2171••••••••0035',
      sekolah: 'SMKN 4 Batam',
      kuota: 'Sisa 12',
    ),
    (
      nama: 'Yuni Astuti',
      no: 'PV-2026-000136',
      peminatan: 'Rekayasa Multimedia',
      nik: '2171••••••••0036',
      sekolah: 'SMKN 6 Batam',
      kuota: 'Sisa 12',
    ),
  ];

  /// Menghasilkan salinan segar 24 pendaftar menunggu untuk sesi Fast Verify.
  static List<Pendaftar> buildAntrean() {
    return _rawEntries
        .map(
          (item) => Pendaftar(
            nama: item.nama,
            noPendaftaran: item.no,
            peminatan: item.peminatan,
            nik: item.nik,
            tanggalLahir: '12 Mar 2006',
            asalSekolah: item.sekolah,
            statusBerkas: StatusBerkas.diajukan,
            statusKuota: StatusKuota.tersedia,
            kuotaLabel: item.kuota,
            dokumen: _dokumenDefault
                .map(
                  (doc) => DokumenPendaftar(
                    kode: doc.kode,
                    judulHeader: doc.judulHeader,
                    labelRingkas: doc.labelRingkas,
                    status: doc.status,
                  ),
                )
                .toList(),
          ),
        )
        .toList();
  }
}
