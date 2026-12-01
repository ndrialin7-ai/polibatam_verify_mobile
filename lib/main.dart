import 'package:flutter/material.dart';

import 'core/theme/app_colors.dart';
import 'core/theme/app_spacing.dart';
import 'core/theme/app_text_styles.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/pv_alert_banner.dart';
import 'core/widgets/pv_app_bar.dart';
import 'core/widgets/pv_badge.dart';
import 'core/widgets/pv_bottom_nav.dart';
import 'core/widgets/pv_bottom_sheet.dart';
import 'core/widgets/pv_button.dart';
import 'core/widgets/pv_card.dart';
import 'core/widgets/pv_empty_state.dart';
import 'core/widgets/pv_list_item.dart';
import 'core/widgets/pv_search_field.dart';
import 'features/auth/presentation/screens/login_error_screen.dart';
import 'features/auth/presentation/screens/login_screen.dart';
import 'features/auth/presentation/screens/logout_dialog.dart';
import 'features/auth/presentation/screens/splash_screen.dart';
import 'features/auth/presentation/screens/two_factor_screen.dart';
import 'features/fast_verify_berkas/fast_verify_berkas.dart';
import 'features/notifikasi/presentation/screens/notifikasi_screen.dart';
import 'features/pendaftaran/presentation/screens/pendaftaran_screen.dart';
import 'features/profil/presentation/screens/profil_screen.dart';
<<<<<<< HEAD
import 'features/verifikasi_berkas/verifikasi_berkas.dart';
import 'features/verifikasi_pembayaran/verifikasi_pembayaran.dart';
=======
import 'features/verifikasi_berkas/domain/models/pendaftar.dart';
import 'features/verifikasi_berkas/presentation/screens/verifikasi_berkas_screen.dart';
import 'features/verifikasi_berkas/presentation/screens/zoom_dokumen_screen.dart';
import 'features/verifikasi_berkas/presentation/widgets/tolak_dokumen_sheet.dart';
import 'features/verifikasi_berkas/presentation/widgets/verifikasi_konfirmasi_dialog.dart';
>>>>>>> c863751 (membuat filter dan zoom dokumen)
import 'system/widgets/akses_ditolak_screen.dart';
import 'system/widgets/konflik_409_screen.dart';
import 'system/widgets/tanpa_koneksi_screen.dart';
import 'system/widgets/tidak_ditemukan_404_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Polibatam Verify',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const _PreviewLauncherScreen(),
      routes: {
        '/pendaftaran': (_) => const PendaftaranScreen(),
        '/fast-verify-berkas': (_) => const FastVerifyScreen(),
        '/fast-verify-berkas/selesai': (_) =>
            const FastVerifySelesaiScreen(validCount: 18, perluRevisiCount: 6),
        '/verifikasi-berkas': (_) =>
            const VerifikasiBerkasScreen(pendaftar: Pendaftar.dummyV1),
        '/verifikasi-berkas/siap-tolak': (_) =>
            const VerifikasiBerkasScreen(pendaftar: Pendaftar.dummyT3),
        '/verifikasi-berkas/perlu-revisi': (_) => const VerifikasiBerkasScreen(
<<<<<<< HEAD
              pendaftar: Pendaftar.dummyT4,
              showSavedSnackbarOnOpen: true,
            ),
        '/verifikasi-pembayaran/vk1': (_) =>
            const DetailPembayaranScreen(tagihan: TagihanPembayaran.dummyVk1),
        '/verifikasi-pembayaran/vk2': (_) =>
            const ZoomBuktiTransferScreen(tagihan: TagihanPembayaran.dummyVk1),
        '/verifikasi-pembayaran/vk3': (_) => const DetailPembayaranScreen(
              tagihan: TagihanPembayaran.dummyVk1,
              openKonfirmasiLunasOnOpen: true,
            ),
        '/verifikasi-pembayaran/vk4': (_) => const DetailPembayaranScreen(
              tagihan: TagihanPembayaran.dummyVk4,
              showSavedToastOnOpen: true,
            ),
        '/verifikasi-pembayaran/vk5': (_) =>
            const DetailPembayaranScreen(tagihan: TagihanPembayaran.dummyVk5),
        '/verifikasi-pembayaran/vk6': (_) => const DetailPembayaranScreen(
              tagihan: TagihanPembayaran.dummyVk6,
              showSavedToastOnOpen: true,
            ),
=======
          pendaftar: Pendaftar.dummyT4,
          showSavedSnackbarOnOpen: true,
        ),
>>>>>>> c863751 (membuat filter dan zoom dokumen)
      },
    );
  }
}

class _PreviewLauncherScreen extends StatelessWidget {
  const _PreviewLauncherScreen();

  void _open(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const PvAppBar(
        title: 'Preview Polibatam Verify',
        subtitle: 'Auth Screens, Theme & Core Widgets',
        showBackButton: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.space20),
        children: [
          const PvGreetingHeader(
            greeting: 'Preview UI Polibatam Verify',
            subtitle: 'Pilih halaman atau galeri komponen di bawah ini',
          ),
          const SizedBox(height: AppSpacing.space20),
          const Text(
            'Halaman Auth (lib/features/auth)',
            style: AppTextStyles.label,
          ),
          const SizedBox(height: AppSpacing.space8),
          PvListItem(
            title: 'H1 · Splash Screen',
            subtitle: 'splash_screen.dart (HM-01)',
            badge: const PvBadge(
              label: 'HM-01',
              variant: PvBadgeVariant.info,
              compact: true,
            ),
            onTap: () => _open(context, const SplashScreen()),
          ),
          const SizedBox(height: AppSpacing.space8),
          PvListItem(
            title: 'L1 · Login (Kosong)',
            subtitle: 'login_screen.dart (HM-02)',
            badge: const PvBadge(
              label: 'HM-02',
              variant: PvBadgeVariant.info,
              compact: true,
            ),
            onTap: () => _open(context, const LoginScreen()),
          ),
          const SizedBox(height: AppSpacing.space8),
          PvListItem(
            title: 'L2 · Login (Terisi)',
            subtitle: 'login_screen.dart dengan email & sandi terisi',
            badge: const PvBadge(
              label: 'HM-02',
              variant: PvBadgeVariant.info,
              compact: true,
            ),
            onTap: () => _open(
              context,
              const LoginScreen(
                initialEmail: 'rina.lestari@polibatam.ac.id',
                initialPassword: 'password123',
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.space8),
          PvListItem(
            title: 'L3 · Login · Kredensial Salah',
            subtitle: 'login_error_screen.dart (HM-03)',
            badge: const PvBadge(
              label: 'HM-03',
              variant: PvBadgeVariant.rejected,
              compact: true,
            ),
            onTap: () => _open(
              context,
              const LoginErrorScreen(initialPassword: 'salah123'),
            ),
          ),
          const SizedBox(height: AppSpacing.space8),
          PvListItem(
            title: 'L4 · Setelah Logout',
            subtitle: 'login_screen.dart dengan banner info logout',
            badge: const PvBadge(
              label: 'HM-02',
              variant: PvBadgeVariant.info,
              compact: true,
            ),
            onTap: () =>
                _open(context, const LoginScreen(showLogoutBanner: true)),
          ),
          const SizedBox(height: AppSpacing.space8),
          PvListItem(
            title: 'L5 · Verifikasi 2FA',
            subtitle: 'two_factor_screen.dart (HM-04)',
            badge: const PvBadge(
              label: 'HM-04',
              variant: PvBadgeVariant.info,
              compact: true,
            ),
            onTap: () => _open(context, const TwoFactorScreen()),
          ),
          const SizedBox(height: AppSpacing.space8),
          PvListItem(
            title: 'N1 · Notifikasi',
            subtitle: 'notifikasi_screen.dart (HM-05)',
            badge: const PvBadge(
              label: 'HM-05',
              variant: PvBadgeVariant.info,
              compact: true,
            ),
            onTap: () => _open(context, const NotifikasiScreen()),
          ),
          const SizedBox(height: AppSpacing.space8),
          PvListItem(
            title: 'R6 · Konfirmasi Logout',
            subtitle: 'logout_dialog.dart (HM-07)',
            badge: const PvBadge(
              label: 'HM-07',
              variant: PvBadgeVariant.pending,
              compact: true,
            ),
            onTap: () => LogoutDialog.show(context),
          ),
          const SizedBox(height: AppSpacing.space8),
          PvListItem(
            title: 'R2 · Profil Akun',
            subtitle: 'profil_screen.dart (HM-06)',
            badge: const PvBadge(
              label: 'HM-06',
              variant: PvBadgeVariant.info,
              compact: true,
            ),
            onTap: () => _open(context, const ProfilScreen()),
          ),
          const SizedBox(height: AppSpacing.space8),
          PvListItem(
            title: 'H2 · 404 Halaman Tidak Ditemukan',
            subtitle: 'tidak_ditemukan_404_screen.dart',
            badge: const PvBadge(
              label: '404',
              variant: PvBadgeVariant.rejected,
              compact: true,
            ),
            onTap: () => _open(context, const TidakDitemukan404Screen()),
          ),
          const SizedBox(height: AppSpacing.space8),
          PvListItem(
            title: 'C1 · Konflik Data 409',
            subtitle: 'konflik_409_screen.dart (HM-33)',
            badge: const PvBadge(
              label: 'HM-33',
              variant: PvBadgeVariant.pending,
              compact: true,
            ),
            onTap: () => _open(context, const Konflik409Screen()),
          ),
          const SizedBox(height: AppSpacing.space8),
          PvListItem(
            title: 'C2 · Tanpa Koneksi',
            subtitle: 'tanpa_koneksi_screen.dart (HM-35)',
            badge: const PvBadge(
              label: 'HM-35',
              variant: PvBadgeVariant.pending,
              compact: true,
            ),
            onTap: () => _open(context, const TanpaKoneksiScreen()),
          ),
          const SizedBox(height: AppSpacing.space8),
          PvListItem(
            title: 'C3 · Akses Ditolak 403',
            subtitle: 'akses_ditolak_screen.dart (HM-36)',
            badge: const PvBadge(
              label: 'HM-36',
              variant: PvBadgeVariant.rejected,
              compact: true,
            ),
            onTap: () => _open(context, const AksesDitolakScreen()),
          ),
          const SizedBox(height: AppSpacing.space8),
          PvListItem(
            title: 'P1 · Daftar Pendaftaran',
            subtitle: 'pendaftaran_screen.dart (Filter & Fast Verify)',
            badge: const PvBadge(
              label: 'P1',
              variant: PvBadgeVariant.info,
              compact: true,
            ),
            onTap: () => _open(context, const PendaftaranScreen()),
          ),
          const SizedBox(height: AppSpacing.space8),
          PvListItem(
            title: 'P4 · Filter Peminatan',
            subtitle: 'pendaftaran_screen.dart (Pencarian & Filter Peminatan)',
            badge: const PvBadge(
              label: 'P4',
              variant: PvBadgeVariant.info,
              compact: true,
            ),
            onTap: () => _open(
              context,
              const PendaftaranScreen(
                previewVariant: PendaftaranPreviewVariant.peminatanFilter,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.space8),
          PvListItem(
            title: 'P3 · Pendaftaran Kosong',
            subtitle: 'pendaftaran_screen.dart (Empty State)',
            badge: const PvBadge(
              label: 'P3',
              variant: PvBadgeVariant.neutral,
              compact: true,
            ),
            onTap: () => _open(
              context,
              const PendaftaranScreen(
                initialQuery: 'xyz123',
                initialStatus: PendaftaranStatusFilter.perluRevisi,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.space8),
          PvListItem(
            title: 'P5 · Filter Status Diajukan',
            subtitle: 'pendaftaran_screen.dart (Diajukan baru)',
            badge: const PvBadge(
              label: 'P5',
              variant: PvBadgeVariant.pending,
              compact: true,
            ),
            onTap: () => _open(
              context,
              const PendaftaranScreen(
                initialStatus: PendaftaranStatusFilter.diajukanBaru,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.space8),
          PvListItem(
            title: 'V1 · Verifikasi Berkas (Diajukan)',
            subtitle: 'verifikasi_berkas_screen.dart (Andi Pratama)',
            badge: const PvBadge(
              label: 'V1',
              variant: PvBadgeVariant.pending,
              compact: true,
            ),
            onTap: () => _open(
              context,
              const VerifikasiBerkasScreen(pendaftar: Pendaftar.dummyV1),
            ),
          ),
          const SizedBox(height: AppSpacing.space8),
          PvListItem(
            title: 'V2 · Zoom Dokumen',
            subtitle: 'Penampil Berkas',
            badge: const PvBadge(
              label: 'V2',
              variant: PvBadgeVariant.info,
              compact: true,
            ),
            onTap: () => _open(
              context,
              const ZoomDokumenScreen(pendaftar: Pendaftar.dummyV1),
            ),
          ),
          const SizedBox(height: AppSpacing.space8),
          PvListItem(
            title: 'V3 · Konfirmasi Terima',
            subtitle: 'Dialog Konfirmasi Selesaikan Verifikasi',
            badge: const PvBadge(
              label: 'V3',
              variant: PvBadgeVariant.approved,
              compact: true,
            ),
            onTap: () =>
                VerifikasiKonfirmasiDialog.show(context, Pendaftar.dummyV1),
          ),
          const SizedBox(height: AppSpacing.space8),
          PvListItem(
            title: 'V4 · Diterima & Masuk Kuota',
            subtitle: 'verifikasi_berkas_screen.dart + Snackbar tersimpan',
            badge: const PvBadge(
              label: 'V4',
              variant: PvBadgeVariant.approved,
              compact: true,
            ),
            onTap: () => _open(
              context,
              const VerifikasiBerkasScreen(
                pendaftar: Pendaftar.dummyV4,
                showSavedSnackbarOnOpen: true,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.space8),
          PvListItem(
            title: 'V5 · Menunggu Kuota (Daftar Tunggu)',
            subtitle: 'verifikasi_berkas_screen.dart (Eko Saputra)',
            badge: const PvBadge(
              label: 'V5',
              variant: PvBadgeVariant.neutral,
              compact: true,
            ),
            onTap: () => _open(
              context,
              const VerifikasiBerkasScreen(pendaftar: Pendaftar.dummyV5),
            ),
          ),
          const SizedBox(height: AppSpacing.space8),
          PvListItem(
            title: 'T1–T2 · Form Penolakan Dokumen (KTP)',
            subtitle: 'tolak_dokumen_sheet.dart (Validasi Alasan)',
            badge: const PvBadge(
              label: 'T1–T2',
              variant: PvBadgeVariant.rejected,
              compact: true,
            ),
            onTap: () => TolakDokumenSheet.show(context, jenisDokumen: 'KTP'),
          ),
          const SizedBox(height: AppSpacing.space8),
          PvListItem(
            title: 'T3 · Verifikasi Berkas (Siap Konfirmasi Tolak)',
            subtitle:
                'verifikasi_berkas_screen.dart + konfirmasi_tolak_dialog.dart',
            badge: const PvBadge(
              label: 'T3',
              variant: PvBadgeVariant.rejected,
              compact: true,
            ),
            onTap: () =>
                Navigator.of(context)
                    .pushNamed('/verifikasi-berkas/siap-tolak'),
          ),
          const SizedBox(height: AppSpacing.space8),
          PvListItem(
            title: 'T4 · Berkas Perlu Revisi (Ditolak Tersimpan)',
            subtitle: 'verifikasi_berkas_screen.dart + Banner & Snackbar',
            badge: const PvBadge(
              label: 'T4',
              variant: PvBadgeVariant.rejected,
              compact: true,
            ),
            onTap: () =>
                Navigator.of(context)
                    .pushNamed('/verifikasi-berkas/perlu-revisi'),
          ),
          const SizedBox(height: AppSpacing.space8),
          PvListItem(
            title: 'FV1–FV11 · Fast Verify Berkas',
            subtitle: 'fast_verify_screen.dart (24 pendaftar antrean)',
            badge: const PvBadge(
              label: 'FV1–11',
              variant: PvBadgeVariant.info,
              compact: true,
            ),
            onTap: () => Navigator.of(context).pushNamed('/fast-verify-berkas'),
          ),
          const SizedBox(height: AppSpacing.space8),
          PvListItem(
            title: 'FV9 · Fast Verify Selesai',
            subtitle:
                'fast_verify_selesai_screen.dart (18 Valid · 6 Perlu Revisi)',
            badge: const PvBadge(
              label: 'FV9',
              variant: PvBadgeVariant.approved,
              compact: true,
            ),
            onTap: () =>
                Navigator.of(context).pushNamed('/fast-verify-berkas/selesai'),
          ),
          const SizedBox(height: AppSpacing.space24),
          const Text(
            'Verifikasi Pembayaran (lib/features/verifikasi_pembayaran)',
            style: AppTextStyles.label,
          ),
          const SizedBox(height: AppSpacing.space8),
          PvListItem(
            title: 'VK1 · Verifikasi Pembayaran',
            subtitle: 'detail_pembayaran_screen.dart (HM-25 · Siap diputuskan)',
            badge: const PvBadge(label: 'VK1', variant: PvBadgeVariant.pending, compact: true),
            onTap: () => Navigator.of(context).pushNamed('/verifikasi-pembayaran/vk1'),
          ),
          const SizedBox(height: AppSpacing.space8),
          PvListItem(
            title: 'VK2 · Zoom Bukti Transfer',
            subtitle: 'zoom_bukti_transfer_screen.dart (HM-25 · Tanpa simpan)',
            badge: const PvBadge(label: 'VK2', variant: PvBadgeVariant.info, compact: true),
            onTap: () => Navigator.of(context).pushNamed('/verifikasi-pembayaran/vk2'),
          ),
          const SizedBox(height: AppSpacing.space8),
          PvListItem(
            title: 'VK3 · Konfirmasi Tandai Lunas',
            subtitle: 'konfirmasi_lunas_dialog.dart (HM-27)',
            badge: const PvBadge(label: 'VK3', variant: PvBadgeVariant.info, compact: true),
            onTap: () => Navigator.of(context).pushNamed('/verifikasi-pembayaran/vk3'),
          ),
          const SizedBox(height: AppSpacing.space8),
          PvListItem(
            title: 'VK4 · Lunas Tersimpan · NPD Terbit',
            subtitle: 'detail_pembayaran_screen.dart + lunas_tersimpan_widget.dart (HM-28)',
            badge: const PvBadge(label: 'VK4', variant: PvBadgeVariant.approved, compact: true),
            onTap: () => Navigator.of(context).pushNamed('/verifikasi-pembayaran/vk4'),
          ),
          const SizedBox(height: AppSpacing.space8),
          PvListItem(
            title: 'VK5 · Verifikasi Biaya Formulir (Gerbang Ganda)',
            subtitle: 'detail_pembayaran_screen.dart (Berkas belum Valid · BR-39)',
            badge: const PvBadge(label: 'VK5', variant: PvBadgeVariant.neutral, compact: true),
            onTap: () => Navigator.of(context).pushNamed('/verifikasi-pembayaran/vk5'),
          ),
          const SizedBox(height: AppSpacing.space8),
          PvListItem(
            title: 'VK6 · Pembayaran Semester 2',
            subtitle: 'detail_pembayaran_screen.dart (Lunas · Aktif Semester 2)',
            badge: const PvBadge(label: 'VK6', variant: PvBadgeVariant.approved, compact: true),
            onTap: () => Navigator.of(context).pushNamed('/verifikasi-pembayaran/vk6'),
          ),
          const SizedBox(height: AppSpacing.space24),
          const Text('Komponen & Tema (lib/core)', style: AppTextStyles.label),
          const SizedBox(height: AppSpacing.space8),
          PvListItem(
            title: 'Galeri Core Widgets',
            subtitle: 'AppBar, BottomNav, Badge, Button, Card, Banner, Sheet',
            badge: const PvBadge(
              label: '10 Widget',
              variant: PvBadgeVariant.approved,
              compact: true,
            ),
            onTap: () => _open(context, const _WidgetGalleryScreen()),
          ),
        ],
      ),
    );
  }
}

class _WidgetGalleryScreen extends StatefulWidget {
  const _WidgetGalleryScreen();

  @override
  State<_WidgetGalleryScreen> createState() => _WidgetGalleryScreenState();
}

class _WidgetGalleryScreenState extends State<_WidgetGalleryScreen> {
  int _navIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const PvAppBar(
        title: 'Galeri Core Widgets',
        subtitle: 'lib/core/widgets & lib/core/theme',
      ),
      bottomNavigationBar: PvBottomNav(
        currentIndex: _navIndex,
        onTap: (index) => setState(() => _navIndex = index),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.space20),
        children: [
          const PvAlertBanner(
            title: '24 pendaftar menunggu verifikasi',
            message: 'Segera lakukan verifikasi',
            type: PvAlertType.warning,
          ),
          const SizedBox(height: AppSpacing.space12),
          const PvAlertBanner(
            message: 'Verifikasi tersimpan — Registrasi Selesai',
            type: PvAlertType.success,
          ),
          const SizedBox(height: AppSpacing.space16),
          const PvSearchField(),
          const SizedBox(height: AppSpacing.space16),
          const Row(
            children: [
              Expanded(
                child: PvStatCard(
                  value: '128',
                  label: 'Total Pendaftar',
                  icon: Icons.description_outlined,
                ),
              ),
              SizedBox(width: AppSpacing.space12),
              Expanded(
                child: PvStatCard(
                  value: '24',
                  label: 'Menunggu Verifikasi',
                  icon: Icons.schedule_rounded,
                  iconColor: AppColors.primary,
                  highlighted: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.space16),
          const Wrap(
            spacing: AppSpacing.space8,
            runSpacing: AppSpacing.space8,
            children: [
              PvBadge(label: 'Menunggu', variant: PvBadgeVariant.pending),
              PvBadge(
                label: 'Diterima',
                variant: PvBadgeVariant.approved,
                icon: Icons.check_rounded,
              ),
              PvBadge(label: 'Ditolak', variant: PvBadgeVariant.rejected),
              PvBadge(label: 'Info', variant: PvBadgeVariant.info),
            ],
          ),
          const SizedBox(height: AppSpacing.space16),
          Row(
            children: [
              Expanded(
                child: PvButton(
                  label: 'Tolak',
                  variant: PvButtonVariant.danger,
                  onPressed: () {
                    PvBottomSheet.show<void>(
                      context,
                      title: 'Tolak Pendaftaran',
                      subtitle: 'Contoh modal PvBottomSheet',
                      child: const Text(
                        'Pilih alasan penolakan atau tambahkan catatan untuk pendaftar.',
                        style: AppTextStyles.bodySmall,
                      ),
                      actions: [
                        PvButton(
                          label: 'Batal',
                          variant: PvButtonVariant.secondary,
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                        PvButton(
                          label: 'Tolak Berkas',
                          variant: PvButtonVariant.danger,
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(width: AppSpacing.space8),
              Expanded(
                child: PvButton(
                  label: 'Tunda',
                  variant: PvButtonVariant.warning,
                  onPressed: () {},
                ),
              ),
              const SizedBox(width: AppSpacing.space8),
              Expanded(
                child: PvButton(
                  label: 'Terima',
                  variant: PvButtonVariant.primary,
                  onPressed: () {},
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.space16),
          const PvInfoCard(
            title: 'Data Peserta',
            items: [
              PvKeyValueItem(label: 'Nama Lengkap', value: 'Andi Pratama'),
              PvKeyValueItem(label: 'NIK', value: '2171040001'),
              PvKeyValueItem(label: 'Program', value: 'D4 Informatika'),
            ],
          ),
          const SizedBox(height: AppSpacing.space16),
          const PvCard(
            child: PvEmptyState(
              title: 'Belum ada keputusan',
              subtitle: 'Riwayat verifikasi akan tampil di sini.',
              compact: true,
            ),
          ),
        ],
      ),
    );
  }
}
