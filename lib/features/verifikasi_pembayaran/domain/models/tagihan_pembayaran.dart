import '../../../../core/format.dart';
import '../../../../core/widgets/pv_badge.dart';

/// Jenis tagihan pembayaran (formulir pendaftaran atau semester ke-n).
enum JenisTagihan {
  formulir('Biaya formulir'),
  semester('Biaya semester');

  const JenisTagihan(this.ringkasLabel);
  final String ringkasLabel;
}

/// Gerbang ganda (BR-39): tagihan formulir hanya dapat Lunas setelah pendaftaran Masuk Kuota.
enum StatusBerkasPembayaran {
  valid('Masuk Kuota'),
  menungguVerifikasi('Menunggu Verifikasi Berkas');

  const StatusBerkasPembayaran(this.label);
  final String label;
}

/// Status tagihan (nama resmi design-memory §6).
enum StatusPembayaran {
  belumBayar('Belum Bayar'),
  menungguVerifikasi('Menunggu Verifikasi'),
  lunas('Lunas'),
  ditolak('Ditolak');

  const StatusPembayaran(this.label);
  final String label;

  static StatusPembayaran dari(String? s) => switch (s) {
        'lunas' => StatusPembayaran.lunas,
        'ditolak' => StatusPembayaran.ditolak,
        'belum_bayar' => StatusPembayaran.belumBayar,
        _ => StatusPembayaran.menungguVerifikasi,
      };

  PvBadgeVariant get badge => switch (this) {
        StatusPembayaran.lunas => PvBadgeVariant.approved,
        StatusPembayaran.ditolak => PvBadgeVariant.rejected,
        StatusPembayaran.belumBayar => PvBadgeVariant.neutral,
        StatusPembayaran.menungguVerifikasi => PvBadgeVariant.pending,
      };
}

/// Entri riwayat keputusan bukti pembayaran.
class RiwayatPembayaranEntry {
  const RiwayatPembayaranEntry({required this.waktu, required this.deskripsi});

  final String waktu;
  final String deskripsi;
}

/// Ringkas tagihan di antrean (`GET /verifikasi-pembayaran`).
class AntreanTagihanItem {
  const AntreanTagihanItem({
    required this.kodeReferensi,
    required this.nama,
    required this.noPendaftaran,
    required this.peminatan,
    required this.keperluan,
    required this.nominalTotal,
    required this.lolosGerbang,
  });

  final String kodeReferensi;
  final String nama;
  final String noPendaftaran;
  final String peminatan;
  final String keperluan;
  final int nominalTotal;
  final bool lolosGerbang;

  factory AntreanTagihanItem.fromJson(Map<String, dynamic> j) => AntreanTagihanItem(
        kodeReferensi: '${j['kode_referensi']}',
        nama: '${j['nama']}',
        noPendaftaran: '${j['nomor_pendaftaran']}',
        peminatan: '${j['peminatan']}',
        keperluan: j['jenis'] == 'semester' ? 'Semester ${j['semester_ke']}' : 'Formulir pendaftaran',
        nominalTotal: (j['nominal_total'] as num).toInt(),
        lolosGerbang: j['lolos_gerbang'] == true,
      );
}

/// Detail tagihan + bukti terakhir (`GET /verifikasi-pembayaran/{kode}`).
class TagihanPembayaran {
  const TagihanPembayaran({
    required this.nama,
    required this.noPendaftaran,
    required this.peminatan,
    required this.jenisTagihan,
    required this.keperluan,
    required this.nominalTotal,
    required this.rekeningTujuan,
    required this.kodeReferensi,
    required this.namaPengirim,
    required this.tanggalTransfer,
    required this.statusBerkas,
    required this.statusPembayaran,
    required this.riwayat,
    this.nominalTransfer,
    this.versi = '',
    this.buktiId,
    this.buktiPdf = false,
    this.pesanGerbang,
    this.alasanBaku = const {},
    this.bannerText,
  });

  final String nama;
  final String noPendaftaran;
  final String peminatan;
  final JenisTagihan jenisTagihan;

  /// Label jenis, mis. "Formulir pendaftaran" / "Semester 2".
  final String keperluan;
  final int nominalTotal;
  final int? nominalTransfer;
  final String rekeningTujuan;
  final String kodeReferensi;
  final String namaPengirim;
  final String tanggalTransfer;
  final StatusBerkasPembayaran statusBerkas;
  final StatusPembayaran statusPembayaran;
  final List<RiwayatPembayaranEntry> riwayat;
  final String versi;
  final int? buktiId;
  final bool buktiPdf;
  final String? pesanGerbang;

  /// Kunci → label alasan baku penolakan (BR-38).
  final Map<String, String> alasanBaku;
  final String? bannerText;

  bool get isSemester => jenisTagihan == JenisTagihan.semester;

  String get nominalFormatted => Format.rupiah(nominalTotal);

  String get nominalThumbnail => Format.rupiah(nominalTransfer ?? nominalTotal);

  /// BR-72: selisih nominal hanya peringatan.
  String get nominalCocokText => nominalTransfer == null
      ? '$nominalFormatted · nominal transfer tidak diisi'
      : nominalTransfer == nominalTotal
          ? '$nominalFormatted · cocok'
          : '$nominalFormatted · transfer ${Format.rupiah(nominalTransfer!)} (selisih)';

  String get statusDaftarLabel => statusPembayaran.label;

  PvBadgeVariant get statusDaftarBadgeVariant => statusPembayaran.badge;

  String get headerSubtitle => 'No. Pendaftaran $noPendaftaran · $peminatan';

  factory TagihanPembayaran.fromJson(Map<String, dynamic> j) {
    final pemilik = j['pemilik'] as Map<String, dynamic>? ?? const {};
    final rek = j['rekening_tujuan'] as Map<String, dynamic>? ?? const {};
    final gerbang = j['gerbang'] as Map<String, dynamic>? ?? const {};
    final bukti = [for (final b in (j['bukti'] as List? ?? const [])) b as Map<String, dynamic>];
    final terakhir = bukti.isEmpty ? null : bukti.last;
    final alasanBaku = <String, String>{};
    (j['alasan_baku'] as Map? ?? const {}).forEach((k, v) => alasanBaku['$k'] = '$v');

    return TagihanPembayaran(
      kodeReferensi: '${j['kode_referensi']}',
      nama: '${pemilik['nama'] ?? ''}',
      noPendaftaran: '${pemilik['nomor_pendaftaran'] ?? ''}',
      peminatan: '${pemilik['peminatan'] ?? ''}',
      jenisTagihan: j['jenis'] == 'semester' ? JenisTagihan.semester : JenisTagihan.formulir,
      keperluan: '${j['label']}',
      nominalTotal: (j['nominal_total'] as num).toInt(),
      nominalTransfer: (terakhir?['nominal_transfer'] as num?)?.toInt(),
      rekeningTujuan: '${rek['bank'] ?? '-'} ${rek['nomor'] ?? ''} a.n. ${rek['atas_nama'] ?? '-'}',
      namaPengirim: '${terakhir?['nama_pengirim'] ?? '-'} (${terakhir?['bank_pengirim'] ?? '-'})',
      tanggalTransfer: Format.tanggal(terakhir?['tanggal_transfer'] as String?),
      statusBerkas: gerbang['lolos'] == true
          ? StatusBerkasPembayaran.valid
          : StatusBerkasPembayaran.menungguVerifikasi,
      pesanGerbang: gerbang['pesan'] as String?,
      statusPembayaran: StatusPembayaran.dari(j['status'] as String?),
      versi: '${j['versi']}',
      buktiId: terakhir?['id'] as int?,
      buktiPdf: terakhir?['mime'] == 'application/pdf',
      alasanBaku: alasanBaku,
      riwayat: [
        for (final b in bukti)
          RiwayatPembayaranEntry(
            waktu: Format.waktu(b['diunggah_pada'] as String?),
            deskripsi: switch (b['keputusan']) {
              'diterima' => 'Bukti diterima · Lunas',
              'ditolak' => 'Bukti ditolak · ${b['alasan'] ?? '-'}',
              _ => 'Bukti diunggah · menunggu verifikasi',
            },
          ),
      ],
    );
  }

  TagihanPembayaran copyWith({StatusPembayaran? statusPembayaran, String? bannerText}) {
    return TagihanPembayaran(
      nama: nama,
      noPendaftaran: noPendaftaran,
      peminatan: peminatan,
      jenisTagihan: jenisTagihan,
      keperluan: keperluan,
      nominalTotal: nominalTotal,
      nominalTransfer: nominalTransfer,
      rekeningTujuan: rekeningTujuan,
      kodeReferensi: kodeReferensi,
      namaPengirim: namaPengirim,
      tanggalTransfer: tanggalTransfer,
      statusBerkas: statusBerkas,
      statusPembayaran: statusPembayaran ?? this.statusPembayaran,
      riwayat: riwayat,
      versi: versi,
      buktiId: buktiId,
      buktiPdf: buktiPdf,
      pesanGerbang: pesanGerbang,
      alasanBaku: alasanBaku,
      bannerText: bannerText ?? this.bannerText,
    );
  }

  /// Contoh data untuk mode `USE_MOCK` dan tes.
  static TagihanPembayaran contoh({
    String kode = 'TG-2026-000001',
    String nama = 'Atma Fauzilla',
    bool lolosGerbang = true,
    JenisTagihan jenis = JenisTagihan.formulir,
  }) {
    return TagihanPembayaran(
      kodeReferensi: kode,
      nama: nama,
      noPendaftaran: 'PV-2026-000102',
      peminatan: 'Rekayasa Perangkat Lunak',
      jenisTagihan: jenis,
      keperluan: jenis == JenisTagihan.formulir ? 'Formulir pendaftaran' : 'Semester 2',
      nominalTotal: 300123,
      nominalTransfer: 300123,
      rekeningTujuan: 'Bank Negara Indonesia (BNI) 0123456789 a.n. Politeknik Negeri Batam',
      namaPengirim: '$nama (Bank BNI)',
      tanggalTransfer: '21 November 2026',
      statusBerkas: lolosGerbang ? StatusBerkasPembayaran.valid : StatusBerkasPembayaran.menungguVerifikasi,
      pesanGerbang: lolosGerbang
          ? null
          : 'Menunggu verifikasi berkas: tagihan formulir hanya dapat dinyatakan Lunas setelah pendaftaran Masuk Kuota.',
      statusPembayaran: StatusPembayaran.menungguVerifikasi,
      versi: '2026-11-26 03:00:00.000000',
      buktiId: 1,
      alasanBaku: const {
        'mutasi_tidak_ditemukan': 'Mutasi tidak ditemukan',
        'nominal_tidak_sesuai': 'Nominal tidak sesuai',
        'bukti_tidak_terbaca': 'Bukti tidak terbaca',
      },
      riwayat: const [
        RiwayatPembayaranEntry(waktu: '21 November 2026 09.15 WIB', deskripsi: 'Bukti diunggah · menunggu verifikasi'),
      ],
    );
  }
}
