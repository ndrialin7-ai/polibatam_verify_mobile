import 'dart:typed_data';

import '../core/api/api_client.dart';
import '../features/verifikasi_berkas/domain/models/pendaftar.dart';
import '../features/verifikasi_pembayaran/domain/models/tagihan_pembayaran.dart';

/// Petugas yang masuk (`/me`). Menu & antrean mengikuti `role` dari server (PRD §5.2).
class Petugas {
  const Petugas({required this.nama, required this.email, required this.role, required this.labelRole});

  final String nama;
  final String email;

  /// `admin_silau` atau `admin_keuangan`.
  final String role;
  final String labelRole;

  bool get isKeuangan => role == 'admin_keuangan';

  factory Petugas.fromJson(Map<String, dynamic> j) => Petugas(
        nama: '${j['nama']}',
        email: '${j['email']}',
        role: '${j['role']}',
        labelRole: '${j['label_role']}',
      );
}

/// Ringkasan dasbor (`GET /dasbor/ringkasan`).
class RingkasanDasbor {
  const RingkasanDasbor({
    this.antreanBerkas = 0,
    this.revisiMasuk = 0,
    this.totalDiajukan = 0,
    this.masukKuota = 0,
    this.antreanPembayaran = 0,
    this.siapDiputuskan = 0,
    this.lunasHariIni = 0,
    this.notifikasiBelumDibaca = 0,
  });

  final int antreanBerkas;

  /// Antrean yang diajukan ulang setelah Perlu Revisi.
  final int revisiMasuk;

  /// Total diajukan dan Masuk Kuota (termasuk NPD Terbit) pada periode aktif.
  final int totalDiajukan;
  final int masukKuota;
  final int antreanPembayaran;
  final int siapDiputuskan;

  /// Nominal Rupiah yang dinyatakan Lunas hari ini (WIB).
  final int lunasHariIni;
  final int notifikasiBelumDibaca;

  factory RingkasanDasbor.fromJson(Map<String, dynamic> j) {
    int n(String k) => (j[k] as num?)?.toInt() ?? 0;
    return RingkasanDasbor(
      antreanBerkas: n('antrean_berkas'),
      revisiMasuk: n('revisi_masuk'),
      totalDiajukan: n('total_diajukan'),
      masukKuota: n('masuk_kuota'),
      antreanPembayaran: n('antrean_pembayaran'),
      siapDiputuskan: n('siap_diputuskan'),
      lunasHariIni: n('lunas_hari_ini'),
      notifikasiBelumDibaca: n('notifikasi_belum_dibaca'),
    );
  }
}

/// Notifikasi in-app (tanpa push, K-30).
class Notifikasi {
  const Notifikasi({required this.id, required this.judul, required this.isi, required this.dibaca, this.dibuatPada});

  final String id;
  final String judul;
  final String isi;
  final bool dibaca;
  final String? dibuatPada;

  factory Notifikasi.fromJson(Map<String, dynamic> j) => Notifikasi(
        id: '${j['id']}',
        judul: '${j['judul']}',
        isi: '${j['isi']}',
        dibaca: j['dibaca'] == true,
        dibuatPada: j['dibuat_pada'] as String?,
      );
}

/// Satu pintu data aplikasi. [ApiRepository] untuk backend nyata, [MockRepository] untuk `USE_MOCK` dan tes.
abstract class PvRepository {
  /// Tahap 1: password → `challenge_token`.
  Future<String> masuk(String email, String password, String perangkat);

  /// Tahap 2: kode TOTP / recovery code → token disimpan di secure storage.
  Future<Petugas> verifikasiDuaFaktor(String challengeToken, String kode);

  /// Petugas dari token tersimpan; null bila belum masuk / token tidak berlaku.
  Future<Petugas?> sesiTersimpan();
  Future<void> keluar();

  Future<RingkasanDasbor> ringkasan();
  Future<List<Notifikasi>> notifikasi();
  Future<void> tandaiDibaca(String id);

  /// [jenis]: null, `baru`, atau `revisi`.
  Future<List<AntreanBerkasItem>> antreanBerkas({String? jenis});
  Future<Pendaftar> detailBerkas(int id);

  /// Keputusan satu dokumen (BR-66). [kriteriaTerpenuhi] = ID kriteria yang dicentang.
  Future<DokumenPendaftar> putuskanDokumen(
    int pendaftaranId,
    DokumenPendaftar dokumen, {
    required bool valid,
    List<int> kriteriaTerpenuhi = const [],
    String? catatan,
  });

  /// Selesaikan verifikasi → status baru (Perlu Revisi / Masuk Kuota).
  Future<StatusBerkas> selesaikanVerifikasi(int pendaftaranId);

  /// [siap] = hanya yang lolos gerbang ganda (Fast Verify, BR-74).
  Future<List<AntreanTagihanItem>> antreanPembayaran({bool siap = false});
  Future<TagihanPembayaran> detailTagihan(String kodeReferensi);
  Future<void> tandaiLunas(TagihanPembayaran tagihan);
  Future<void> tolakPembayaran(TagihanPembayaran tagihan, {List<String> alasan = const [], String? catatan});

  /// Berkas (dokumen untuk SILAU, bukti untuk Keuangan) di memori saja (PRD §5.2: tidak disimpan permanen).
  Future<Uint8List> unduhBerkas(int id);
}

class ApiRepository implements PvRepository {
  ApiRepository(this.api);

  final ApiClient api;

  static Map<String, dynamic> _data(Map<String, dynamic> body) => body['data'] as Map<String, dynamic>? ?? const {};

  static List<Map<String, dynamic>> _daftar(Map<String, dynamic> body) =>
      [for (final x in (body['data'] as List? ?? const [])) x as Map<String, dynamic>];

  @override
  Future<String> masuk(String email, String password, String perangkat) async {
    final r = await api.post('/auth/login', {'email': email, 'password': password, 'nama_perangkat': perangkat});
    return '${_data(r)['challenge_token']}';
  }

  @override
  Future<Petugas> verifikasiDuaFaktor(String challengeToken, String kode) async {
    final pemulihan = kode.length > 8; // kode TOTP 6 digit; selain itu recovery code
    final r = await api.post('/auth/two-factor', {
      'challenge_token': challengeToken,
      if (pemulihan) 'recovery_code': kode else 'code': kode,
    });
    final d = _data(r);
    await api.tokenStore.simpan('${d['token']}');
    return Petugas.fromJson(d['pengguna'] as Map<String, dynamic>);
  }

  @override
  Future<Petugas?> sesiTersimpan() async {
    if (await api.tokenStore.baca() == null) return null;
    try {
      return Petugas.fromJson(_data(await api.get('/me')));
    } on ApiException catch (e) {
      if (e.tidakTerautentikasi) return null;
      rethrow;
    }
  }

  @override
  Future<void> keluar() async {
    try {
      await api.post('/auth/logout');
    } on ApiException {
      // Token tetap dihapus lokal walau server tidak terjangkau.
    }
    await api.tokenStore.hapus();
  }

  @override
  Future<RingkasanDasbor> ringkasan() async => RingkasanDasbor.fromJson(_data(await api.get('/dasbor/ringkasan')));

  @override
  Future<List<Notifikasi>> notifikasi() async =>
      _daftar(await api.get('/notifikasi', query: {'per_page': 50})).map(Notifikasi.fromJson).toList();

  @override
  Future<void> tandaiDibaca(String id) => api.patch('/notifikasi/$id/dibaca');

  @override
  Future<List<AntreanBerkasItem>> antreanBerkas({String? jenis}) async => _daftar(await api.get(
        '/verifikasi-berkas',
        query: {'per_page': 100, 'jenis': ?jenis},
      )).map(AntreanBerkasItem.fromJson).toList();

  @override
  Future<Pendaftar> detailBerkas(int id) async => Pendaftar.fromJson(_data(await api.get('/verifikasi-berkas/$id')));

  @override
  Future<DokumenPendaftar> putuskanDokumen(
    int pendaftaranId,
    DokumenPendaftar dokumen, {
    required bool valid,
    List<int> kriteriaTerpenuhi = const [],
    String? catatan,
  }) async {
    final d = _data(await api.put('/verifikasi-berkas/$pendaftaranId/dokumen/${dokumen.id}', {
      'keputusan': valid ? 'valid' : 'ditolak',
      'versi': dokumen.versi,
      'kriteria': valid ? [for (final k in dokumen.kriteria) k.id] : kriteriaTerpenuhi,
      'catatan': ?catatan,
    }));
    return dokumen.copyWith(status: StatusDokumen.dari(d['status'] as String?), versi: '${d['versi']}');
  }

  @override
  Future<StatusBerkas> selesaikanVerifikasi(int pendaftaranId) async =>
      StatusBerkas.dari(_data(await api.post('/verifikasi-berkas/$pendaftaranId/selesai'))['status'] as String?);

  @override
  Future<List<AntreanTagihanItem>> antreanPembayaran({bool siap = false}) async => _daftar(await api.get(
        '/verifikasi-pembayaran',
        query: {'per_page': 100, if (siap) 'siap': 1},
      )).map(AntreanTagihanItem.fromJson).toList();

  @override
  Future<TagihanPembayaran> detailTagihan(String kodeReferensi) async =>
      TagihanPembayaran.fromJson(_data(await api.get('/verifikasi-pembayaran/$kodeReferensi')));

  @override
  Future<void> tandaiLunas(TagihanPembayaran tagihan) =>
      api.post('/verifikasi-pembayaran/${tagihan.kodeReferensi}/lunas', {'versi': tagihan.versi});

  @override
  Future<void> tolakPembayaran(TagihanPembayaran tagihan, {List<String> alasan = const [], String? catatan}) =>
      api.post('/verifikasi-pembayaran/${tagihan.kodeReferensi}/tolak',
          {'versi': tagihan.versi, 'alasan': alasan, 'catatan': ?catatan});

  @override
  Future<Uint8List> unduhBerkas(int id) async => api.unduh('${_data(await api.get('/berkas/$id/tautan'))['url']}');
}

/// Data contoh di memori (design-memory §9). Dipakai `--dart-define=USE_MOCK=true` dan widget test.
class MockRepository implements PvRepository {
  MockRepository({this.role = 'admin_silau', List<Pendaftar>? pendaftar, List<TagihanPembayaran>? tagihan})
      : _pendaftar = pendaftar ??
            [
              Pendaftar.contoh(),
              Pendaftar.contoh(id: 2, nama: 'Bella Safitri', nomor: 'PV-2026-000114'),
            ],
        _tagihan = tagihan ??
            [
              TagihanPembayaran.contoh(),
              TagihanPembayaran.contoh(kode: 'TG-2026-000002', nama: 'Bagas Saputra', lolosGerbang: false),
            ];

  String role;
  final List<Pendaftar> _pendaftar;
  final List<TagihanPembayaran> _tagihan;
  bool masukAktif = false;

  /// Isi untuk menguji alur konflik: keputusan berikutnya dijawab 409.
  bool konflikBerikutnya = false;

  /// Log panggilan untuk asersi tes.
  final List<String> log = [];

  void _cekKonflik() {
    if (konflikBerikutnya) {
      konflikBerikutnya = false;
      throw const ApiException('Data ini sudah diverifikasi admin lain. Muat ulang untuk melihat data terbaru.',
          status: 409, code: 'SUDAH_DIVERIFIKASI');
    }
  }

  Petugas get _petugas => role == 'admin_keuangan'
      ? const Petugas(nama: 'Budi Santoso', email: 'keuangan@polibatam.ac.id', role: 'admin_keuangan', labelRole: 'Admin Keuangan')
      : const Petugas(nama: 'Rina Lestari', email: 'silau@polibatam.ac.id', role: 'admin_silau', labelRole: 'Admin SILAU');

  @override
  Future<String> masuk(String email, String password, String perangkat) async {
    if (password.length < 6) {
      throw const ApiException('Data yang dikirim tidak valid.',
          status: 422, errors: {'email': ['Email atau password salah']});
    }
    if (email.contains('keuangan')) role = 'admin_keuangan';
    return 'tantangan-contoh';
  }

  @override
  Future<Petugas> verifikasiDuaFaktor(String challengeToken, String kode) async {
    if (kode.length != 6) {
      throw const ApiException('Data yang dikirim tidak valid.',
          status: 422, errors: {'code': ['Kode autentikator tidak valid.']});
    }
    masukAktif = true;
    return _petugas;
  }

  @override
  Future<Petugas?> sesiTersimpan() async => masukAktif ? _petugas : null;

  @override
  Future<void> keluar() async => masukAktif = false;

  @override
  Future<RingkasanDasbor> ringkasan() async => RingkasanDasbor(
        antreanBerkas: _pendaftar.where((p) => p.statusBerkas == StatusBerkas.diajukan).length,
        totalDiajukan: _pendaftar.length,
        masukKuota: _pendaftar.where((p) => p.statusBerkas == StatusBerkas.masukKuota).length,
        antreanPembayaran: _tagihan.where((t) => t.statusPembayaran == StatusPembayaran.menungguVerifikasi).length,
        siapDiputuskan: _tagihan
            .where((t) => t.statusPembayaran == StatusPembayaran.menungguVerifikasi && t.statusBerkas == StatusBerkasPembayaran.valid)
            .length,
        notifikasiBelumDibaca: 1,
      );

  @override
  Future<List<Notifikasi>> notifikasi() async => const [
        Notifikasi(id: 'n1', judul: 'Revisi masuk', isi: 'Dewi Anggraini mengunggah ulang KTP.', dibaca: false,
            dibuatPada: '2026-11-21T02:15:00Z'),
      ];

  @override
  Future<void> tandaiDibaca(String id) async => log.add('dibaca $id');

  @override
  Future<List<AntreanBerkasItem>> antreanBerkas({String? jenis}) async => [
        for (final p in _pendaftar.where((p) => p.statusBerkas == StatusBerkas.diajukan))
          AntreanBerkasItem(id: p.id, nama: p.nama, noPendaftaran: p.noPendaftaran, peminatan: p.peminatan, revisi: false),
      ];

  @override
  Future<Pendaftar> detailBerkas(int id) async => _pendaftar.firstWhere((p) => p.id == id);

  @override
  Future<DokumenPendaftar> putuskanDokumen(
    int pendaftaranId,
    DokumenPendaftar dokumen, {
    required bool valid,
    List<int> kriteriaTerpenuhi = const [],
    String? catatan,
  }) async {
    _cekKonflik();
    log.add('${valid ? 'valid' : 'tolak'} ${dokumen.id}');
    final baru = dokumen.copyWith(status: valid ? StatusDokumen.valid : StatusDokumen.ditolak, versi: '${dokumen.versi}+');
    final i = _pendaftar.indexWhere((p) => p.id == pendaftaranId);
    _pendaftar[i] = _pendaftar[i].copyWith(dokumen: [
      for (final d in _pendaftar[i].dokumen) d.id == dokumen.id ? baru : d,
    ]);
    return baru;
  }

  @override
  Future<StatusBerkas> selesaikanVerifikasi(int pendaftaranId) async {
    _cekKonflik();
    log.add('selesai $pendaftaranId');
    final i = _pendaftar.indexWhere((p) => p.id == pendaftaranId);
    final status = _pendaftar[i].adaDokumenDitolak ? StatusBerkas.perluRevisi : StatusBerkas.masukKuota;
    _pendaftar[i] = _pendaftar[i].copyWith(statusBerkas: status);
    return status;
  }

  @override
  Future<List<AntreanTagihanItem>> antreanPembayaran({bool siap = false}) async => [
        for (final t in _tagihan.where((t) =>
            t.statusPembayaran == StatusPembayaran.menungguVerifikasi && (!siap || t.statusBerkas == StatusBerkasPembayaran.valid)))
          AntreanTagihanItem(
            kodeReferensi: t.kodeReferensi,
            nama: t.nama,
            noPendaftaran: t.noPendaftaran,
            peminatan: t.peminatan,
            keperluan: t.keperluan,
            nominalTotal: t.nominalTotal,
            lolosGerbang: t.statusBerkas == StatusBerkasPembayaran.valid,
          ),
      ];

  @override
  Future<TagihanPembayaran> detailTagihan(String kodeReferensi) async =>
      _tagihan.firstWhere((t) => t.kodeReferensi == kodeReferensi);

  void _ubahStatus(String kode, StatusPembayaran status) {
    final i = _tagihan.indexWhere((t) => t.kodeReferensi == kode);
    _tagihan[i] = _tagihan[i].copyWith(statusPembayaran: status);
  }

  @override
  Future<void> tandaiLunas(TagihanPembayaran tagihan) async {
    _cekKonflik();
    log.add('lunas ${tagihan.kodeReferensi}');
    _ubahStatus(tagihan.kodeReferensi, StatusPembayaran.lunas);
  }

  @override
  Future<void> tolakPembayaran(TagihanPembayaran tagihan, {List<String> alasan = const [], String? catatan}) async {
    _cekKonflik();
    log.add('tolak ${tagihan.kodeReferensi}');
    _ubahStatus(tagihan.kodeReferensi, StatusPembayaran.ditolak);
  }

  @override
  Future<Uint8List> unduhBerkas(int id) async => Uint8List(0);
}
