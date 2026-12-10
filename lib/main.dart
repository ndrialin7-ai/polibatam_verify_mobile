import 'package:flutter/material.dart';

import 'core/api/api_client.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/app_bottom_nav.dart';
import 'core/widgets/pv_toast.dart';
import 'data/repository.dart';
import 'data/repository_scope.dart';
import 'features/auth/presentation/screens/login_error_screen.dart';
import 'features/auth/presentation/screens/login_screen.dart';
import 'features/auth/presentation/screens/splash_screen.dart';
import 'features/auth/presentation/screens/two_factor_screen.dart';
import 'features/dasbor/presentation/screens/dasbor_screen.dart';
import 'features/fast_verify_berkas/presentation/screens/fast_verify_screen.dart';
import 'features/fast_verify_pembayaran/presentation/screens/kartu_tagihan_screen.dart';
import 'features/pendaftaran/presentation/screens/pendaftaran_screen.dart';
import 'features/profil/presentation/screens/profil_screen.dart';
import 'features/verifikasi_berkas/verifikasi_berkas.dart';
import 'features/verifikasi_pembayaran/verifikasi_pembayaran.dart';

final navigatorKey = GlobalKey<NavigatorState>();

void main() {
  final PvRepository repository = ApiConfig.useMock
      ? MockRepository()
      : ApiRepository(ApiClient(
          tokenStore: SecureTokenStore(),
          // 401: token kedaluwarsa/dicabut → kembali ke login (PRD §5.2, HM-34).
          onUnauthorized: () => navigatorKey.currentState?.pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const HalamanMasuk(sesiBerakhir: true)),
            (_) => false,
          ),
        ));
  runApp(MyApp(repository: repository));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.repository});

  final PvRepository repository;

  @override
  Widget build(BuildContext context) {
    return RepositoryScope(
      repository: repository,
      child: MaterialApp(
        title: 'Polibatam Verify',
        navigatorKey: navigatorKey,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: Builder(
          builder: (context) => SplashScreen(onInitialized: () => _setelahSplash(context)),
        ),
      ),
    );
  }

  /// HM-01: token tersimpan masih berlaku → langsung ke dasbor; selain itu → login.
  Future<void> _setelahSplash(BuildContext context) async {
    final navigator = Navigator.of(context);
    Petugas? petugas;
    try {
      petugas = await repository.sesiTersimpan();
    } catch (_) {
      petugas = null;
    }
    navigator.pushReplacement(MaterialPageRoute(
      builder: (_) => petugas == null ? const HalamanMasuk() : HalamanUtama(petugas: petugas),
    ));
  }
}

/// HM-02/03: login tahap 1 (email + password → challenge_token).
class HalamanMasuk extends StatefulWidget {
  const HalamanMasuk({super.key, this.afterLogout = false, this.sesiBerakhir = false});

  final bool afterLogout;
  final bool sesiBerakhir;

  @override
  State<HalamanMasuk> createState() => _HalamanMasukState();
}

class _HalamanMasukState extends State<HalamanMasuk> {
  String? _galat;
  bool _memuat = false;

  @override
  void initState() {
    super.initState();
    if (widget.sesiBerakhir) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) PvToast.show(context, 'Sesi berakhir. Silakan masuk kembali.', type: PvToastType.info);
      });
    }
  }

  Future<void> _submit(String email, String password) async {
    final repo = RepositoryScope.of(context);
    setState(() => _memuat = true);
    try {
      final tantangan = await repo.masuk(email.trim(), password, 'Aplikasi Polibatam Verify');
      if (!mounted) return;
      setState(() => _galat = null);
      await Navigator.of(context).push(MaterialPageRoute(builder: (_) => HalamanDuaFaktor(challengeToken: tantangan)));
    } on ApiException catch (e) {
      if (!mounted) return;
      // 403: role selain Admin SILAU & Admin Keuangan (AC-30.2).
      setState(() => _galat = e.aksesDitolak ? e.message : e.pesanPertama);
    } finally {
      if (mounted) setState(() => _memuat = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return _galat != null
        ? LoginErrorScreen(onSubmit: _submit, errorMessage: _galat!, isLoading: _memuat)
        : LoginScreen(showLogoutBanner: widget.afterLogout, onSubmit: _submit, isLoading: _memuat);
  }
}

/// HM-04: kode TOTP atau recovery code → token Sanctum 12 jam (disimpan di secure storage).
class HalamanDuaFaktor extends StatefulWidget {
  const HalamanDuaFaktor({super.key, required this.challengeToken});

  final String challengeToken;

  @override
  State<HalamanDuaFaktor> createState() => _HalamanDuaFaktorState();
}

class _HalamanDuaFaktorState extends State<HalamanDuaFaktor> {
  bool _memuat = false;

  Future<void> _verifikasi(String kode) async {
    final repo = RepositoryScope.of(context);
    final navigator = Navigator.of(context);
    setState(() => _memuat = true);
    try {
      final petugas = await repo.verifikasiDuaFaktor(widget.challengeToken, kode.trim());
      if (!mounted) return;
      PvToast.show(context, 'Login berhasil · Selamat datang, ${petugas.nama}');
      navigator.pushAndRemoveUntil(MaterialPageRoute(builder: (_) => HalamanUtama(petugas: petugas)), (_) => false);
    } on ApiException catch (e) {
      if (mounted) PvToast.show(context, e.pesanPertama, type: PvToastType.error);
    } finally {
      if (mounted) setState(() => _memuat = false);
    }
  }

  @override
  Widget build(BuildContext context) => TwoFactorScreen(onVerify: _verifikasi, isLoading: _memuat);
}

/// Shell utama: Dasbor · Antrean · Profil, isi mengikuti role dari server.
class HalamanUtama extends StatefulWidget {
  const HalamanUtama({super.key, required this.petugas});

  final Petugas petugas;

  @override
  State<HalamanUtama> createState() => _HalamanUtamaState();
}

class _HalamanUtamaState extends State<HalamanUtama> {
  int _index = 0;
  final _antreanKey = GlobalKey<PendaftaranScreenState>();
  final _dasborKey = GlobalKey<DasborScreenState>();

  Future<void> _segarkan() async {
    await _antreanKey.currentState?.muatUlang();
    await _dasborKey.currentState?.muatUlang();
  }

  Future<void> _bukaItem(PendaftaranItem item) async {
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => widget.petugas.isKeuangan
          ? DetailPembayaranScreen(kodeReferensi: item.kunci)
          : VerifikasiBerkasScreen(pendaftaranId: int.parse(item.kunci)),
    ));
    await _segarkan();
  }

  Future<void> _bukaFastVerify() async {
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (ctx) => widget.petugas.isKeuangan
          ? KartuTagihanScreen(
              onKembaliDashboard: () => Navigator.of(ctx).popUntil((r) => r.isFirst),
              onLihatPendaftaran: () {
                Navigator.of(ctx).popUntil((r) => r.isFirst);
                setState(() => _index = 1);
              },
            )
          : FastVerifyScreen(
              onKembaliDashboard: () => Navigator.of(ctx).popUntil((r) => r.isFirst),
              onLihatPendaftaran: () {
                Navigator.of(ctx).popUntil((r) => r.isFirst);
                setState(() => _index = 1);
              },
            ),
    ));
    await _segarkan();
  }

  Future<void> _keluar() async {
    final navigator = Navigator.of(context);
    await RepositoryScope.of(context).keluar();
    if (!mounted) return;
    PvToast.show(context, 'Anda telah keluar', type: PvToastType.info);
    navigator.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const HalamanMasuk(afterLogout: true)),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final petugas = widget.petugas;
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          DasborScreen(
            key: _dasborKey,
            namaPetugas: petugas.nama,
            subjudulPetugas: petugas.labelRole,
            isKeuangan: petugas.isKeuangan,
            onOpenDaftar: () => setState(() => _index = 1),
            onOpenFastVerify: _bukaFastVerify,
          ),
          PendaftaranScreen(
            key: _antreanKey,
            isKeuangan: petugas.isKeuangan,
            showBottomNav: false,
            onSelectItem: _bukaItem,
            onFastVerify: _bukaFastVerify,
          ),
          ProfilScreen(
            nama: petugas.nama,
            subteks: '${petugas.labelRole} · ${petugas.email}',
            akun: petugas.email.split('@').first,
            peran: petugas.labelRole,
            onLoggedOut: _keluar,
          ),
        ],
      ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
      ),
    );
  }
}
