import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'core/widgets/app_bottom_nav.dart';
import 'core/widgets/pv_toast.dart';
import 'features/auth/presentation/screens/login_error_screen.dart';
import 'features/auth/presentation/screens/login_screen.dart';
import 'features/auth/presentation/screens/splash_screen.dart';
import 'features/auth/presentation/screens/two_factor_screen.dart';
import 'features/dasbor/presentation/screens/dasbor_screen.dart';
import 'features/fast_verify_pembayaran/presentation/screens/kartu_tagihan_screen.dart';
import 'features/pendaftaran/presentation/screens/pendaftaran_screen.dart';
import 'features/pendaftaran/state/pendaftaran_store.dart';
import 'features/profil/presentation/screens/profil_screen.dart';
import 'features/verifikasi_berkas/verifikasi_berkas.dart';
import 'features/verifikasi_pembayaran/verifikasi_pembayaran.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final PendaftaranStore _pendaftaranStore = PendaftaranStore();
  final PembayaranStore _pembayaranStore = PembayaranStore();

  @override
  void dispose() {
    _pendaftaranStore.dispose();
    _pembayaranStore.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Polibatam Verify',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: Builder(
        builder: (context) => SplashScreen(
          onInitialized: () => Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (_) => _LoginPage(
                store: _pendaftaranStore,
                pembayaranStore: _pembayaranStore,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Petugas yang sedang masuk; perannya menentukan isi dasbor dan detail.
class _Petugas {
  const _Petugas({
    required this.nama,
    required this.email,
    required this.peran,
    required this.peranLengkap,
    required this.unit,
  });

  final String nama;
  final String email;
  final String peran;
  final String peranLengkap;
  final String unit;

  bool get isKeuangan => peran == 'Admin Keuangan';

  // shortcut: peran ditebak dari email karena belum ada API auth, ganti saat backend tersedia.
  factory _Petugas.fromEmail(String email) {
    final keuangan = email.startsWith('budi') || email.contains('keuangan');
    return keuangan
        ? _Petugas(
            nama: 'Budi Santoso',
            email: email,
            peran: 'Admin Keuangan',
            peranLengkap: 'Admin Keuangan Microcredential',
            unit: 'Bagian Keuangan',
          )
        : _Petugas(
            nama: 'Rina Lestari',
            email: email,
            peran: 'Admin SILAU',
            peranLengkap: 'Admin SILAU Microcredential',
            unit: 'Pusat Informasi',
          );
  }
}

class _LoginPage extends StatefulWidget {
  const _LoginPage({
    required this.store,
    required this.pembayaranStore,
    this.afterLogout = false,
  });

  final PendaftaranStore store;
  final PembayaranStore pembayaranStore;
  final bool afterLogout;

  @override
  State<_LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<_LoginPage> {
  bool _hasError = false;

  void _submit(String email, String password) {
    final valid =
        email.toLowerCase().endsWith('@polibatam.ac.id') && password.length >= 6;
    if (!valid) {
      setState(() => _hasError = true);
      PvToast.show(context, 'Email atau kata sandi salah',
          type: PvToastType.error);
      return;
    }
    PvToast.show(context, 'Masukkan kode 2FA untuk melanjutkan',
        type: PvToastType.info);
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _TwoFactorPage(
          petugas: _Petugas.fromEmail(email),
          store: widget.store,
          pembayaranStore: widget.pembayaranStore,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _hasError
        ? LoginErrorScreen(onSubmit: _submit)
        : LoginScreen(showLogoutBanner: widget.afterLogout, onSubmit: _submit);
  }
}

class _TwoFactorPage extends StatelessWidget {
  const _TwoFactorPage({
    required this.petugas,
    required this.store,
    required this.pembayaranStore,
  });

  final _Petugas petugas;
  final PendaftaranStore store;
  final PembayaranStore pembayaranStore;

  @override
  Widget build(BuildContext context) {
    return TwoFactorScreen(
      onVerify: (code) {
        if (code.length != 6) {
          PvToast.show(context, 'Masukkan 6 digit kode verifikasi',
              type: PvToastType.error);
          return;
        }
        PvToast.show(context, 'Login berhasil · Selamat datang, ${petugas.nama}');
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (_) => _MainShell(
              petugas: petugas,
              store: store,
              pembayaranStore: pembayaranStore,
            ),
          ),
          (_) => false,
        );
      },
    );
  }
}

class _MainShell extends StatefulWidget {
  const _MainShell({
    required this.petugas,
    required this.store,
    required this.pembayaranStore,
  });

  final _Petugas petugas;
  final PendaftaranStore store;
  final PembayaranStore pembayaranStore;

  @override
  State<_MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<_MainShell> {
  int _index = 0;
  PendaftaranStatusFilter _pendaftaranStatus = PendaftaranStatusFilter.semua;
  int _pendaftaranNavSeq = 0;
  String? _pembayaranStatus;
  int _pembayaranNavSeq = 0;

  void _navigateToPendaftaran(PendaftaranStatusFilter status) {
    setState(() {
      _pendaftaranStatus = status;
      _pendaftaranNavSeq += 1;
      _index = 1;
    });
  }

  void _navigateToPembayaran(String status) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    setState(() {
      _pembayaranStatus = status;
      _pembayaranNavSeq += 1;
      _index = 1;
    });
  }

  void _openFastVerifyPembayaran() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => KartuTagihanScreen(
          initialQueue: widget.pembayaranStore.items,
          onTagihanChanged: widget.pembayaranStore.saveVerifikasi,
          onKembaliDashboard: () {
            Navigator.of(context).pop();
            setState(() => _index = 0);
          },
          onLihatPendaftaran: () {
            Navigator.of(context).pop();
            setState(() {
              _pembayaranStatus = null;
              _pembayaranNavSeq += 1;
              _index = 1;
            });
          },
        ),
      ),
    );
  }

  void _openPendaftar(PendaftaranItem item) {
    final Widget page = widget.petugas.isKeuangan
        ? DetailPembayaranScreen(
            tagihan: widget.pembayaranStore.getDetail(
              item.status == PendaftaranStatusFilter.valid
                  ? TagihanPembayaran.dummyVk1
                  : TagihanPembayaran.dummyVk5,
            ),
            onTagihanChanged: widget.pembayaranStore.saveVerifikasi,
          )
        : VerifikasiBerkasScreen(
            pendaftar: widget.store.getDetail(item),
            onPendaftarChanged: widget.store.saveVerifikasi,
          );
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }

  void _logout() {
    PvToast.show(context, 'Anda telah keluar', type: PvToastType.info);
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => _LoginPage(
          store: widget.store,
          pembayaranStore: widget.pembayaranStore,
          afterLogout: true,
        ),
      ),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final petugas = widget.petugas;
    return ListenableBuilder(
      listenable: Listenable.merge([widget.store, widget.pembayaranStore]),
      builder: (context, _) {
        final pendaftarList = widget.store.items;
        final pembayaranList = widget.pembayaranStore.items;
        return Scaffold(
          body: IndexedStack(
            index: _index,
            children: [
              DasborScreen(
                namaPetugas: petugas.nama,
                subjudulPetugas:
                    petugas.isKeuangan ? petugas.peran : 'Admin SILAU',
                isKeuangan: petugas.isKeuangan,
                items: pendaftarList,
                pembayaranItems: pembayaranList,
                onTagihanChanged: widget.pembayaranStore.saveVerifikasi,
                onOpenDaftar: () =>
                    _navigateToPendaftaran(PendaftaranStatusFilter.semua),
                onNavigateToPendaftaran: _navigateToPendaftaran,
                onNavigateToPembayaran: _navigateToPembayaran,
                onOpenFastVerify:
                    petugas.isKeuangan ? _openFastVerifyPembayaran : null,
              ),
              petugas.isKeuangan
                  ? AntreanPembayaranScreen(
                      key: ValueKey('$_pembayaranStatus#$_pembayaranNavSeq'),
                      items: pembayaranList,
                      initialStatus: _pembayaranStatus,
                      showBottomNav: false,
                      onTagihanChanged: widget.pembayaranStore.saveVerifikasi,
                      onFastVerify: _openFastVerifyPembayaran,
                    )
                  : PendaftaranScreen(
                      key: ValueKey('$_pendaftaranStatus#$_pendaftaranNavSeq'),
                      items: pendaftarList,
                      initialStatus: _pendaftaranStatus,
                      showBottomNav: false,
                      onSelectItem: _openPendaftar,
                    ),
              ProfilScreen(
                nama: petugas.nama,
                subteks: petugas.peranLengkap,
                akun: petugas.email.split('@').first,
                peran: petugas.peran,
                unit: petugas.unit,
                onLoggedOut: _logout,
              ),
            ],
          ),
          bottomNavigationBar: AppBottomNav(
            currentIndex: _index,
            onTap: (i) {
              if (i == 1) {
                ScaffoldMessenger.of(context).hideCurrentSnackBar();
              }
              setState(() {
                if (i == 1) {
                  _pendaftaranStatus = PendaftaranStatusFilter.semua;
                  _pendaftaranNavSeq += 1;
                  _pembayaranStatus = null;
                  _pembayaranNavSeq += 1;
                }
                _index = i;
              });
            },
          ),
        );
      },
    );
  }
}
