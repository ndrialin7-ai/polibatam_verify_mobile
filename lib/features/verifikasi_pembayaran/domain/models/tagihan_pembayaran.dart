import '../../../../core/widgets/pv_badge.dart';

/// Jenis tagihan pembayaran (formulir pendaftaran atau biaya semester).
enum JenisTagihan {
  formulir('Biaya formulir', 'Biaya Formulir'),
  semester('Biaya semester', 'Biaya Semester 2');

  const JenisTagihan(this.ringkasLabel, this.detailLabel);
  final String ringkasLabel;
  final String detailLabel;
}

/// Status berkas pendaftar yang menjadi syarat gerbang ganda pembayaran.
enum StatusBerkasPembayaran {
  valid('Diterima'),
  menungguVerifikasi('Menunggu');

  const StatusBerkasPembayaran(this.label);
  final String label;
}

/// Status verifikasi pembayaran tagihan (sesuai status resmi Tagihan).
enum StatusPembayaran {
  menungguVerifikasi('Menunggu'),
  lunas('Diterima'),
  ditolak('Ditolak');

  const StatusPembayaran(this.label);
  final String label;
}

/// Entri riwayat keputusan pada verifikasi pembayaran.
class RiwayatPembayaranEntry {
  const RiwayatPembayaranEntry({
    required this.waktu,
    required this.deskripsi,
  });

  final String waktu;
  final String deskripsi;
}

/// Model data tagihan dan bukti transfer untuk PK1 serta VK1–VK6.
class TagihanPembayaran {
  const TagihanPembayaran({
    required this.nama,
    required this.noPendaftaran,
    required this.peminatan,
    required this.jenisTagihan,
    required this.keperluan,
    required this.nominalFormatted,
    required this.nominalThumbnail,
    required this.nominalCocokText,
    required this.rekeningTujuan,
    required this.kodeReferensi,
    required this.namaPengirim,
    required this.tanggalTransfer,
    required this.statusBerkas,
    required this.statusPembayaran,
    required this.statusDaftarLabel,
    required this.statusDaftarBadgeVariant,
    required this.riwayat,
    this.npd,
    this.npdKandidat = 'MC-2026-RPL-0001',
    this.bannerText,
    this.isSemester2 = false,
    this.alasanPenolakan = const [],
    this.catatanPenolakan,
  });

  final String nama;
  final String noPendaftaran;
  final String peminatan;
  final JenisTagihan jenisTagihan;
  final String keperluan;
  final String nominalFormatted;
  final String nominalThumbnail;
  final String nominalCocokText;
  final String rekeningTujuan;
  final String kodeReferensi;
  final String namaPengirim;
  final String tanggalTransfer;
  final StatusBerkasPembayaran statusBerkas;
  final StatusPembayaran statusPembayaran;
  final String statusDaftarLabel;
  final PvBadgeVariant statusDaftarBadgeVariant;
  final List<RiwayatPembayaranEntry> riwayat;
  final String? npd;
  final String npdKandidat;
  final String? bannerText;
  final bool isSemester2;
  final List<String> alasanPenolakan;
  final String? catatanPenolakan;

  String get headerSubtitle => npd != null && npd!.isNotEmpty && isSemester2
      ? 'NPD $npd \u00b7 $peminatan'
      : 'No. Pendaftaran $noPendaftaran \u00b7 $peminatan';

  /// Nominal tagihan lengkap beserta kode uniknya untuk ditampilkan pada
  /// pencocokan tagihan (terpisah dari [nominalThumbnail] pada Bukti Transfer).
  String get nominalDenganKodeUnik {
    final candidate = nominalCocokText.split(' \u00b7 ').first.trim();
    return candidate.isNotEmpty ? candidate : nominalFormatted;
  }

  /// Nominal untuk kartu daftar pembayaran (PK1):
  /// - [JenisTagihan.formulir]: tampil dengan kode unik (mis. Rp 350.284)
  /// - [JenisTagihan.semester]: tampil bersih/bulat tanpa kode unik (mis. Rp 1.500.000)
  String get nominalDaftarLabel => jenisTagihan == JenisTagihan.formulir
      ? nominalDenganKodeUnik
      : nominalFormatted;

  TagihanPembayaran copyWith({
    StatusBerkasPembayaran? statusBerkas,
    StatusPembayaran? statusPembayaran,
    String? statusDaftarLabel,
    PvBadgeVariant? statusDaftarBadgeVariant,
    List<RiwayatPembayaranEntry>? riwayat,
    String? npd,
    String? bannerText,
    List<String>? alasanPenolakan,
    String? catatanPenolakan,
  }) {
    return TagihanPembayaran(
      nama: nama,
      noPendaftaran: noPendaftaran,
      peminatan: peminatan,
      jenisTagihan: jenisTagihan,
      keperluan: keperluan,
      nominalFormatted: nominalFormatted,
      nominalThumbnail: nominalThumbnail,
      nominalCocokText: nominalCocokText,
      rekeningTujuan: rekeningTujuan,
      kodeReferensi: kodeReferensi,
      namaPengirim: namaPengirim,
      tanggalTransfer: tanggalTransfer,
      statusBerkas: statusBerkas ?? this.statusBerkas,
      statusPembayaran: statusPembayaran ?? this.statusPembayaran,
      statusDaftarLabel: statusDaftarLabel ?? this.statusDaftarLabel,
      statusDaftarBadgeVariant:
          statusDaftarBadgeVariant ?? this.statusDaftarBadgeVariant,
      riwayat: riwayat ?? this.riwayat,
      npd: npd ?? this.npd,
      npdKandidat: npdKandidat,
      bannerText: bannerText ?? this.bannerText,
      isSemester2: isSemester2,
      alasanPenolakan: alasanPenolakan ?? this.alasanPenolakan,
      catatanPenolakan: catatanPenolakan ?? this.catatanPenolakan,
    );
  }

  /// Dummy VK1 · Andi Pratama (Biaya Semester 1, Menunggu).
  static const TagihanPembayaran dummyVk1 = TagihanPembayaran(
    nama: 'Andi Pratama',
    noPendaftaran: 'PV-2026-000101',
    peminatan: 'Rekayasa Perangkat Lunak',
    jenisTagihan: JenisTagihan.semester,
    keperluan: 'Biaya Semester 1',
    nominalFormatted: 'Rp 1.500.000',
    nominalThumbnail: 'Rp 1.500.000',
    nominalCocokText: 'Rp 1.500.101 \u00b7 cocok \u2713 (kode unik 101)',
    rekeningTujuan: 'BNI 0123456789',
    kodeReferensi: 'PV-2026-000101\u2013S1',
    namaPengirim: 'Andi Pratama \u00b7 BNI \u2022\u20224521',
    tanggalTransfer: '16 Nov 2026',
    statusBerkas: StatusBerkasPembayaran.valid,
    statusPembayaran: StatusPembayaran.menungguVerifikasi,
    statusDaftarLabel: 'Siap diputuskan',
    statusDaftarBadgeVariant: PvBadgeVariant.pending,
    npdKandidat: 'MC-2026-RPL-0001',
    riwayat: [
      RiwayatPembayaranEntry(
        waktu: 'Rina Lestari \u00b7 18 Nov 2026 10:42',
        deskripsi: 'Berkas Valid (3/3 dokumen) \u00b7 Masuk Kuota',
      ),
    ],
  );

  /// Dummy VK4 · Andi Pratama (Lunas · NPD terbit).
  static const TagihanPembayaran dummyVk4 = TagihanPembayaran(
    nama: 'Andi Pratama',
    noPendaftaran: 'PV-2026-000101',
    peminatan: 'Rekayasa Perangkat Lunak',
    jenisTagihan: JenisTagihan.semester,
    keperluan: 'Biaya Semester 1',
    nominalFormatted: 'Rp 1.500.000',
    nominalThumbnail: 'Rp 1.500.000',
    nominalCocokText: 'Rp 1.500.101 \u00b7 cocok \u2713 (kode unik 101)',
    rekeningTujuan: 'BNI 0123456789',
    kodeReferensi: 'PV-2026-000101\u2013S1',
    namaPengirim: 'Andi Pratama \u00b7 BNI \u2022\u20224521',
    tanggalTransfer: '16 Nov 2026',
    statusBerkas: StatusBerkasPembayaran.valid,
    statusPembayaran: StatusPembayaran.lunas,
    statusDaftarLabel: 'Lunas',
    statusDaftarBadgeVariant: PvBadgeVariant.approved,
    npd: 'MC-2026-RPL-0001',
    bannerText: 'Lunas \u00b7 NPD MC-2026-RPL-0001 terbit',
    riwayat: [
      RiwayatPembayaranEntry(
        waktu: 'Rina Lestari \u00b7 18 Nov 2026 10:42',
        deskripsi: 'Berkas Valid (3/3 dokumen) \u00b7 Masuk Kuota',
      ),
      RiwayatPembayaranEntry(
        waktu: 'Budi Santoso \u00b7 19 Nov 2026 09:15',
        deskripsi: 'Pembayaran Semester 1 diterima \u00b7 NPD terbit',
      ),
    ],
  );

  /// Dummy VK5 · Gerbang ganda (Berkas belum Valid, Tandai Lunas nonaktif).
  static const TagihanPembayaran dummyVk5 = TagihanPembayaran(
    nama: 'Andi Pratama',
    noPendaftaran: 'PV-2026-000101',
    peminatan: 'Rekayasa Perangkat Lunak',
    jenisTagihan: JenisTagihan.semester,
    keperluan: 'Biaya Semester 1',
    nominalFormatted: 'Rp 1.500.000',
    nominalThumbnail: 'Rp 1.500.000',
    nominalCocokText: 'Rp 1.500.101 \u00b7 cocok \u2713 (kode unik 101)',
    rekeningTujuan: 'BNI 0123456789 (Rek. institusi)',
    kodeReferensi: 'PV-2026-000101\u2013S1',
    namaPengirim: 'Andi Pratama \u00b7 BNI \u2022\u20224521 \u00b7 16 Nov',
    tanggalTransfer: '16 Nov 2026',
    statusBerkas: StatusBerkasPembayaran.menungguVerifikasi,
    statusPembayaran: StatusPembayaran.menungguVerifikasi,
    statusDaftarLabel: 'Menunggu berkas',
    statusDaftarBadgeVariant: PvBadgeVariant.neutral,
    riwayat: [],
  );

  /// Dummy VK6 · Pembayaran Semester 2 (Lunas · Semester 2 aktif).
  static const TagihanPembayaran dummyVk6 = TagihanPembayaran(
    nama: 'Andi Pratama',
    noPendaftaran: 'PV-2026-000101',
    peminatan: 'Rekayasa Perangkat Lunak',
    jenisTagihan: JenisTagihan.semester,
    keperluan: 'Biaya Semester 2',
    nominalFormatted: 'Rp 1.500.000',
    nominalThumbnail: 'Rp 1.500.000',
    nominalCocokText: 'Rp 1.500.101 \u00b7 cocok \u2713 (kode unik 101)',
    rekeningTujuan: 'BNI 0123456789 (Rek. institusi)',
    kodeReferensi: 'PV-2026-000101\u2013S1',
    namaPengirim: 'Andi Pratama \u00b7 BNI \u2022\u20224521 \u00b7 16 Nov',
    tanggalTransfer: '16 Nov 2026',
    statusBerkas: StatusBerkasPembayaran.valid,
    statusPembayaran: StatusPembayaran.lunas,
    statusDaftarLabel: 'Lunas',
    statusDaftarBadgeVariant: PvBadgeVariant.approved,
    npd: 'MC-2026-RPL-0001',
    isSemester2: true,
    bannerText: 'Status semester diperbarui \u00b7 Semester 2 aktif',
    riwayat: [
      RiwayatPembayaranEntry(
        waktu: 'Budi Santoso \u00b7 19 Nov 2026 09:15',
        deskripsi: 'Pembayaran Semester 1 diterima \u00b7 NPD MC-2026-RPL-0001',
      ),
      RiwayatPembayaranEntry(
        waktu: 'Budi Santoso \u00b7 20 Feb 2027 10:05',
        deskripsi: 'Pembayaran Semester 2 diterima \u00b7 Semester 2 aktif',
      ),
    ],
  );

  /// Daftar dummy PK1 (7 pendaftar pembayaran yang sama dengan Admin SILAU).
  static const List<TagihanPembayaran> defaultList = [
    TagihanPembayaran(
      nama: 'Andi Pratama',
      noPendaftaran: 'PV-2026-000101',
      peminatan: 'Rekayasa Perangkat Lunak',
      jenisTagihan: JenisTagihan.formulir,
      keperluan: 'Biaya Formulir',
      nominalFormatted: 'Rp 350.000',
      nominalThumbnail: 'Rp 350.000',
      nominalCocokText: 'Rp 350.284 \u00b7 cocok \u2713 (kode unik 284)',
      rekeningTujuan: 'BNI 0123456789',
      kodeReferensi: 'PV-2026-000101\u2013FM',
      namaPengirim: 'Andi Pratama \u00b7 BNI \u2022\u20224521',
      tanggalTransfer: '16 Nov 2026',
      statusBerkas: StatusBerkasPembayaran.valid,
      statusPembayaran: StatusPembayaran.menungguVerifikasi,
      statusDaftarLabel: 'Siap diputuskan',
      statusDaftarBadgeVariant: PvBadgeVariant.pending,
      npdKandidat: 'MC-2026-RPL-0001',
      riwayat: [
        RiwayatPembayaranEntry(
          waktu: 'Rina Lestari \u00b7 18 Nov 2026 10:42',
          deskripsi: 'Berkas Valid (3/3 dokumen) \u00b7 Masuk Kuota',
        ),
      ],
    ),
    TagihanPembayaran(
      nama: 'Bella Safitri',
      noPendaftaran: 'PV-2026-000114',
      peminatan: 'Rekayasa Multimedia',
      jenisTagihan: JenisTagihan.formulir,
      keperluan: 'Biaya Formulir',
      nominalFormatted: 'Rp 350.000',
      nominalThumbnail: 'Rp 350.000',
      nominalCocokText: 'Rp 350.117 \u00b7 cocok \u2713 (kode unik 117)',
      rekeningTujuan: 'BNI 0123456789',
      kodeReferensi: 'PV-2026-000114\u2013FM',
      namaPengirim: 'Bella Safitri \u00b7 BNI \u2022\u20227712',
      tanggalTransfer: '17 Nov 2026',
      statusBerkas: StatusBerkasPembayaran.valid,
      statusPembayaran: StatusPembayaran.menungguVerifikasi,
      statusDaftarLabel: 'Siap diputuskan',
      statusDaftarBadgeVariant: PvBadgeVariant.pending,
      npdKandidat: 'MC-2026-RMM-0002',
      riwayat: [
        RiwayatPembayaranEntry(
          waktu: 'Rina Lestari \u00b7 18 Nov 2026 11:10',
          deskripsi: 'Berkas Valid (3/3 dokumen) \u00b7 Masuk Kuota',
        ),
      ],
    ),
    TagihanPembayaran(
      nama: 'Chandra Wijaya',
      noPendaftaran: 'PV-2026-000123',
      peminatan: 'Akuntansi',
      jenisTagihan: JenisTagihan.formulir,
      keperluan: 'Biaya Formulir',
      nominalFormatted: 'Rp 350.000',
      nominalThumbnail: 'Rp 350.000',
      nominalCocokText: 'Rp 350.284 \u00b7 cocok \u2713 (kode unik 284)',
      rekeningTujuan: 'BNI 0123456789',
      kodeReferensi: 'PV-2026-000123\u2013FM',
      namaPengirim: 'Chandra Wijaya \u00b7 BRI \u2022\u20221209',
      tanggalTransfer: '17 Nov 2026',
      statusBerkas: StatusBerkasPembayaran.valid,
      statusPembayaran: StatusPembayaran.lunas,
      statusDaftarLabel: 'Lunas',
      statusDaftarBadgeVariant: PvBadgeVariant.approved,
      npd: 'MC-2026-AKT-0003',
      npdKandidat: 'MC-2026-AKT-0003',
      bannerText: 'Lunas \u00b7 NPD MC-2026-AKT-0003 terbit',
      riwayat: [
        RiwayatPembayaranEntry(
          waktu: 'Rina Lestari \u00b7 18 Nov 2026 11:30',
          deskripsi: 'Berkas Valid (3/3 dokumen) \u00b7 Masuk Kuota',
        ),
        RiwayatPembayaranEntry(
          waktu: 'Budi Santoso \u00b7 19 Nov 2026 09:40',
          deskripsi: 'Tagihan formulir Lunas \u00b7 NPD MC-2026-AKT-0003 terbit',
        ),
      ],
    ),
    TagihanPembayaran(
      nama: 'Dewi Anggraini',
      noPendaftaran: 'PV-2026-000131',
      peminatan: 'Rekayasa Perangkat Lunak',
      jenisTagihan: JenisTagihan.semester,
      keperluan: 'Biaya Semester 2',
      nominalFormatted: 'Rp 1.500.000',
      nominalThumbnail: 'Rp 1.500.000',
      nominalCocokText: 'Rp 1.500.000 \u00b7 cocok \u2713',
      rekeningTujuan: 'BNI 0123456789 (Rek. institusi)',
      kodeReferensi: 'PV-2026-000131\u2013S2',
      namaPengirim: 'Dewi Anggraini \u00b7 Mandiri \u2022\u20228831',
      tanggalTransfer: '18 Nov 2026',
      statusBerkas: StatusBerkasPembayaran.menungguVerifikasi,
      statusPembayaran: StatusPembayaran.menungguVerifikasi,
      statusDaftarLabel: 'Menunggu berkas',
      statusDaftarBadgeVariant: PvBadgeVariant.rejected,
      isSemester2: true,
      riwayat: [],
    ),
    TagihanPembayaran(
      nama: 'Eko Saputra',
      noPendaftaran: 'PV-2026-000142',
      peminatan: 'Administrasi Bisnis',
      jenisTagihan: JenisTagihan.formulir,
      keperluan: 'Biaya Formulir',
      nominalFormatted: 'Rp 350.000',
      nominalThumbnail: 'Rp 350.000',
      nominalCocokText: 'Rp 350.117 \u00b7 cocok \u2713 (kode unik 117)',
      rekeningTujuan: 'BNI 0123456789',
      kodeReferensi: 'PV-2026-000142\u2013FM',
      namaPengirim: 'Eko Saputra \u00b7 BNI \u2022\u20225510',
      tanggalTransfer: '18 Nov 2026',
      statusBerkas: StatusBerkasPembayaran.menungguVerifikasi,
      statusPembayaran: StatusPembayaran.menungguVerifikasi,
      statusDaftarLabel: 'Menunggu berkas',
      statusDaftarBadgeVariant: PvBadgeVariant.neutral,
      riwayat: [],
    ),
    TagihanPembayaran(
      nama: 'Fadli Nugraha',
      noPendaftaran: 'PV-2026-000153',
      peminatan: 'Teknik Mesin',
      jenisTagihan: JenisTagihan.formulir,
      keperluan: 'Biaya Formulir',
      nominalFormatted: 'Rp 350.000',
      nominalThumbnail: 'Rp 350.000',
      nominalCocokText: 'Rp 350.284 \u00b7 cocok \u2713 (kode unik 284)',
      rekeningTujuan: 'BNI 0123456789',
      kodeReferensi: 'PV-2026-000153\u2013FM',
      namaPengirim: 'Fadli Nugraha \u00b7 BCA \u2022\u20223341',
      tanggalTransfer: '18 Nov 2026',
      statusBerkas: StatusBerkasPembayaran.valid,
      statusPembayaran: StatusPembayaran.menungguVerifikasi,
      statusDaftarLabel: 'Siap diputuskan',
      statusDaftarBadgeVariant: PvBadgeVariant.pending,
      npdKandidat: 'MC-2026-TM-0006',
      riwayat: [
        RiwayatPembayaranEntry(
          waktu: 'Rina Lestari \u00b7 18 Nov 2026 13:15',
          deskripsi: 'Berkas Valid (3/3 dokumen) \u00b7 Masuk Kuota',
        ),
      ],
    ),
    TagihanPembayaran(
      nama: 'Gita Permata',
      noPendaftaran: 'PV-2026-000164',
      peminatan: 'Akuntansi',
      jenisTagihan: JenisTagihan.semester,
      keperluan: 'Biaya Semester 2',
      nominalFormatted: 'Rp 1.500.000',
      nominalThumbnail: 'Rp 1.500.000',
      nominalCocokText: 'Rp 1.500.000 \u00b7 cocok \u2713',
      rekeningTujuan: 'BNI 0123456789 (Rek. institusi)',
      kodeReferensi: 'PV-2026-000164\u2013S2',
      namaPengirim: 'Gita Permata \u00b7 BNI \u2022\u20226620',
      tanggalTransfer: '19 Nov 2026',
      statusBerkas: StatusBerkasPembayaran.menungguVerifikasi,
      statusPembayaran: StatusPembayaran.menungguVerifikasi,
      statusDaftarLabel: 'Menunggu berkas',
      statusDaftarBadgeVariant: PvBadgeVariant.neutral,
      isSemester2: true,
      riwayat: [],
    ),
  ];
}
