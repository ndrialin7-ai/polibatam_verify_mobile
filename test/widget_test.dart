import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:polibatam_verify_mobile/core/api/api_client.dart';
import 'package:polibatam_verify_mobile/features/auth/presentation/screens/login_error_screen.dart';
import 'package:polibatam_verify_mobile/features/dasbor/presentation/screens/dasbor_screen.dart';
import 'package:polibatam_verify_mobile/data/repository.dart';
import 'package:polibatam_verify_mobile/features/verifikasi_berkas/verifikasi_berkas.dart';
import 'package:polibatam_verify_mobile/main.dart';

Future<void> _login(WidgetTester tester, String email, String password) async {
  await tester.enterText(find.byType(TextField).at(0), email);
  await tester.enterText(find.byType(TextField).at(1), password);
  await tester.tap(find.text('Masuk'));
  await tester.pumpAndSettle();
}

class _TokenMemori implements TokenStore {
  String? token = 'lama';
  @override
  Future<String?> baca() async => token;
  @override
  Future<void> simpan(String t) async => token = t;
  @override
  Future<void> hapus() async => token = null;
}

/// Adapter palsu: menjawab setiap permintaan dengan [status] + body JSON.
class _Adapter implements HttpClientAdapter {
  _Adapter(this.status, this.body);
  final int status;
  final String body;
  RequestOptions? terakhir;

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<List<int>>? requestStream, Future<void>? cancelFuture) async {
    terakhir = options;
    return ResponseBody.fromString(body, status, headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    });
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  testWidgets('splash → login → 2FA → dasbor → antrean → detail → logout', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(MyApp(repository: MockRepository()));
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('Masuk'), findsOneWidget);

    await _login(tester, 'salah@polibatam.ac.id', 'x');
    expect(find.byType(LoginErrorScreen), findsOneWidget);
    expect(find.text('Email atau password salah'), findsOneWidget);

    await _login(tester, 'silau@polibatam.ac.id', 'password123');
    await tester.enterText(find.byType(TextField), '123456');
    await tester.tap(find.text('Verifikasi'));
    await tester.pumpAndSettle();
    expect(find.byType(DasborScreen), findsOneWidget);
    expect(find.text('2 berkas menunggu verifikasi'), findsOneWidget);
    for (final label in ['Total diajukan', 'Menunggu verifikasi', 'Revisi masuk', 'Masuk Kuota']) {
      expect(find.text(label), findsOneWidget); // HM-08: 4 kartu ringkasan
    }
    expect(find.byTooltip('Notifikasi, 1 belum dibaca'), findsOneWidget);

    await tester.tap(find.text('Pendaftaran').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Andi Pratama'));
    await tester.pumpAndSettle();
    expect(find.byType(VerifikasiBerkasScreen), findsOneWidget);

    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Profil').last);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Logout'), 200, scrollable: find.byType(Scrollable).last);
    await tester.tap(find.text('Logout'));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: find.byType(Dialog), matching: find.text('Logout')));
    await tester.pumpAndSettle();
    expect(find.text('Masuk'), findsOneWidget);
  });

  test('401 → token dihapus & onUnauthorized dipanggil (kembali ke login)', () async {
    final token = _TokenMemori();
    final adapter = _Adapter(401, '{"success":false,"message":"Sesi berakhir.","code":"TIDAK_TERAUTENTIKASI"}');
    var keLogin = false;
    final api = ApiClient(tokenStore: token, dio: Dio()..httpClientAdapter = adapter, onUnauthorized: () => keLogin = true);

    await expectLater(api.get('/me'), throwsA(isA<ApiException>().having((e) => e.tidakTerautentikasi, '401', isTrue)));
    expect(adapter.terakhir!.headers['Authorization'], 'Bearer lama');
    expect(token.token, isNull);
    expect(keLogin, isTrue);
  });

  test('409 diterjemahkan menjadi konflik dengan kode SUDAH_DIVERIFIKASI', () async {
    final api = ApiClient(
      tokenStore: _TokenMemori(),
      dio: Dio()..httpClientAdapter = _Adapter(409, '{"success":false,"message":"Sudah diverifikasi.","code":"SUDAH_DIVERIFIKASI"}'),
    );
    await expectLater(
      api.post('/verifikasi-pembayaran/TG/lunas', {'versi': 'x'}),
      throwsA(isA<ApiException>().having((e) => e.konflik, 'konflik', isTrue).having((e) => e.code, 'code', 'SUDAH_DIVERIFIKASI')),
    );
  });
}
