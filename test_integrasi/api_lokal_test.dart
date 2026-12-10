// Uji integrasi ApiRepository ↔ backend lokal (bukan bagian `flutter test` default).
// Jalankan: flutter test test_integrasi --dart-define-from-file=uji.json
//   (isi: TOKEN_SILAU, TOKEN_KEUANGAN, API_BASE_URL, opsional DOKUMEN_VERSI_ID & BUKTI_ID; token mengandung `|`).
import 'package:flutter_test/flutter_test.dart';
import 'package:polibatam_verify_mobile/core/api/api_client.dart';
import 'package:polibatam_verify_mobile/data/repository.dart';

class _Token implements TokenStore {
  _Token(this.token);
  final String token;
  @override
  Future<String?> baca() async => token;
  @override
  Future<void> simpan(String t) async {}
  @override
  Future<void> hapus() async {}
}

ApiRepository repo(String token) => ApiRepository(ApiClient(tokenStore: _Token(token)));

void main() {
  const silau = String.fromEnvironment('TOKEN_SILAU');
  const keuangan = String.fromEnvironment('TOKEN_KEUANGAN');

  test('SILAU: me, ringkasan, notifikasi, antrean & detail berkas, tautan berkas', () async {
    final r = repo(silau);
    final me = await r.sesiTersimpan();
    expect(me!.role, 'admin_silau');
    final ringkas = await r.ringkasan();
    final antrean = await r.antreanBerkas();
    expect(antrean.length, ringkas.antreanBerkas);
    await r.notifikasi();
    if (antrean.isNotEmpty) {
      final p = await r.detailBerkas(antrean.first.id);
      expect(p.noPendaftaran, antrean.first.noPendaftaran);
      expect(p.dokumen, isNotEmpty);
      expect(p.dokumen.first.versi, isNotEmpty);
      expect(p.dokumen.first.kriteria, isNotEmpty);
      // ignore: avoid_print
      print('berkas: ${p.nama} ${p.noPendaftaran} dok=${p.dokumen.length} kuota=${p.npdTerbit}/${p.kuotaMinimum}');
    }
  });

  test('Keuangan: antrean, siap, detail tagihan, bukti', () async {
    final r = repo(keuangan);
    expect((await r.sesiTersimpan())!.role, 'admin_keuangan');
    final ringkas = await r.ringkasan();
    final semua = await r.antreanPembayaran();
    final siap = await r.antreanPembayaran(siap: true);
    expect(semua.length, ringkas.antreanPembayaran);
    expect(siap.length, ringkas.siapDiputuskan);
    if (semua.isNotEmpty) {
      final t = await r.detailTagihan(semua.first.kodeReferensi);
      expect(t.versi, isNotEmpty);
      expect(t.alasanBaku.keys, containsAll(['mutasi_tidak_ditemukan', 'nominal_tidak_sesuai', 'bukti_tidak_terbaca']));
      // ignore: avoid_print
      print('tagihan: ${t.kodeReferensi} ${t.nama} ${t.nominalFormatted} gerbang=${t.statusBerkas} bukti=${t.buktiId}');
    }
  });

  // Data tes lokal sering tidak punya file fisik; beri ID yang filenya ada lewat --dart-define.
  const dokumenId = int.fromEnvironment('DOKUMEN_VERSI_ID');
  const buktiId = int.fromEnvironment('BUKTI_ID');
  test('Unduh berkas via tautan bertanda tangan ke memori', () async {
    if (dokumenId > 0) expect(await repo(silau).unduhBerkas(dokumenId), isNotEmpty);
    if (buktiId > 0) expect(await repo(keuangan).unduhBerkas(buktiId), isNotEmpty);
  }, skip: dokumenId == 0 && buktiId == 0 ? 'DOKUMEN_VERSI_ID/BUKTI_ID tidak diisi' : null);
}
